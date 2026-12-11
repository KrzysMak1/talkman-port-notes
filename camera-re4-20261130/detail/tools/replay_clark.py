"""Replay local ARM32 CPP and provider ELF with explicit import stubs."""
import hashlib
from io import BytesIO
import json
from pathlib import Path
import struct
import sys

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
sys.path.insert(0, str(WORK / "windows-rear-camera-20261030/pythonlib"))
from elftools.elf.elffile import ELFFile
from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB, UC_HOOK_CODE
from unicorn.arm_const import *

LIB = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib"
CPP = LIB / "libmmcamera2_cpp_module.so"
BASE = 0x100000
PROFILE = 0x200000
SET = 0x220000
HW = 0x240000
AEC = 0x260000
STOP = 0x270000
STUB = 0x280000
STACK = 0x30f000


class Arm:
    def __init__(self, binary, properties=()):
        self.u = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
        self.u.ctl_set_cpu_model(UC_CPU_ARM_CORTEX_A15)
        self.u.reg_write(UC_ARM_REG_C1_C0_2, 0xf00000)
        self.u.reg_write(UC_ARM_REG_FPEXC, 0x40000000)
        self.u.mem_map(BASE, 0x100000)
        self.u.mem_map(PROFILE, 0x120000)
        self.elf = ELFFile(BytesIO(binary.read_bytes()))
        for segment in self.elf.iter_segments():
            if segment["p_type"] == "PT_LOAD":
                self.u.mem_write(BASE + segment["p_vaddr"], segment.data())
        self.imports = {}
        self.properties = dict(properties)
        self.logs = []
        self.done = set()
        for section in self.elf.iter_sections():
            if section["sh_type"] != "SHT_REL":
                continue
            symbols = self.elf.get_section(section["sh_link"])
            for rel in section.iter_relocations():
                addr = BASE + rel["r_offset"]
                kind = rel["r_info_type"]
                if kind == 23:
                    self.put(addr, "I", BASE + self.get(addr, "I")[0])
                elif kind == 2:
                    sym = symbols.get_symbol(rel["r_info_sym"])
                    assert sym["st_value"]
                    self.put(addr, "I", BASE + sym["st_value"] + self.get(addr, "I")[0])
                elif kind in (21, 22):
                    sym = symbols.get_symbol(rel["r_info_sym"])
                    if sym["st_value"]:
                        self.put(addr, "I", BASE + sym["st_value"])
                    elif sym.name == "__stack_chk_guard":
                        self.put(addr, "I", STUB + 0xf000)
                        self.put(STUB + 0xf000, "I", 0x194b846a)
                    else:
                        stub = STUB + 4 * len(self.imports)
                        self.imports[stub] = sym.name
                        self.u.mem_write(stub, b"\x70\x47")
                        self.put(addr, "I", stub | 1)
                else:
                    raise ValueError((addr, kind))
        self.u.hook_add(UC_HOOK_CODE, self.stub, begin=STUB, end=STUB + 0xefff)

    def put(self, offset, fmt, *values):
        self.u.mem_write(offset, struct.pack("<" + fmt, *values))

    def get(self, offset, fmt):
        return struct.unpack("<" + fmt, self.u.mem_read(offset, struct.calcsize("<" + fmt)))

    def string(self, addr):
        value = bytearray()
        while byte := self.u.mem_read(addr + len(value), 1)[0]:
            assert len(value) < 4096
            value.append(byte)
        return value.decode()

    def stub(self, u, address, *_):
        name = self.imports[address]
        a, b, c = [u.reg_read(i) for i in (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2)]
        value = 0
        if name.startswith(("__aeabi_memcpy", "__aeabi_memmove")) or name == "memcpy":
            u.mem_write(a, bytes(u.mem_read(b, c)))
            value = a
        elif name.startswith("__aeabi_memclr"):
            u.mem_write(a, b"\0" * b)
        elif name in ("floor", "ceil", "round"):
            import math
            x = struct.unpack("<d", struct.pack("<II", a, b))[0]
            rounded = (math.copysign(math.floor(abs(x) + .5), x) if name == "round"
                       else getattr(math, name)(x))
            value, upper = struct.unpack("<II", struct.pack("<d", rounded))
            u.reg_write(UC_ARM_REG_R1, upper)
        elif name in ("floorf", "ceilf", "roundf"):
            import math
            x = struct.unpack("<f", struct.pack("<I", a))[0]
            rounded = (math.copysign(math.floor(abs(x) + .5), x) if name == "roundf"
                       else getattr(math, name[:-1])(x))
            value, = struct.unpack("<I", struct.pack("<f", rounded))
        elif name == "__android_log_print":
            self.logs.append((self.string(b), self.string(c)))
        elif name == "__system_property_get":
            result = self.properties.get(self.string(a), "").encode()
            u.mem_write(b, result + b"\0")
            value = len(result)
        elif name == "strcmp":
            value = int(self.string(a) != self.string(b))
        elif name == "getenv":
            value = 0
        elif name == "pthread_once":
            if a not in self.done:
                self.done.add(a)
                u.reg_write(UC_ARM_REG_PC, b)
                return
        else:
            raise RuntimeError(f"Unbound import {name}, LR={u.reg_read(UC_ARM_REG_LR):#x}")
        u.reg_write(UC_ARM_REG_R0, value)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))

    def call(self, va, *args):
        for reg, arg in zip((UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3), args):
            self.u.reg_write(reg, arg)
        self.u.reg_write(UC_ARM_REG_SP, STACK)
        self.u.reg_write(UC_ARM_REG_LR, STOP | 1)
        self.u.emu_start(BASE + (va | 1), STOP, count=100000)
        assert self.u.reg_read(UC_ARM_REG_PC) == STOP
        return self.u.reg_read(UC_ARM_REG_R0)

    def symbol(self, name):
        return self.elf.get_section_by_name(".dynsym").get_symbol_by_name(name)[0]["st_value"]


def evaluate(arm, data, gain, name, lux=100., scale=1.):
    arm.u.mem_write(PROFILE, data)
    arm.u.mem_write(HW, b"\0" * 0x4000)
    arm.put(SET, "III", 0, 0, PROFILE)
    arm.put(AEC, "ff", lux, gain)
    arm.put(HW + 0x20, "d", 1.)
    arm.put(HW + 0x31f0, "ff", scale, 1.)
    # Normal ASF (effect enum 1). WNR ratios are above.
    arm.put(HW + 0x2c, "I", 1)
    args = (HW, SET, AEC) if name == "asf" else (SET, HW, AEC)
    addr = 0x157f0 if name == "asf" else 0x17f34
    rc = arm.call(addr, *args)
    assert rc == 0, (name, hex(rc), arm.logs)
    return bytes(arm.u.mem_read(HW, 0x4000))


def load_profile(path, asf=False, wnr=False):
    flags = {"persist.camera.talkman.winasf": "1" if asf else "",
             "persist.camera.talkman.winwnr": "1" if wnr else ""}
    provider = Arm(path, flags.items())
    loader = provider.symbol("load_chromatix")
    ptr = provider.call(loader)
    data = bytes(provider.u.mem_read(ptr, 0x884c))
    assert provider.call(loader) == ptr
    assert bytes(provider.u.mem_read(ptr, len(data))) == data
    assert len(provider.logs) == int(asf or wnr)
    return data


def permitted(rows, stride, ranges):
    return {rows + i * stride + b for i in range(6)
            for start, end in ranges for b in range(start, end)}


def describe_asf(data, result, index, video):
    row = 0x13f4 + index * 0x9b0
    kernel = data[row+0x54:row+0x54+200]
    windows = (0x2b0, 0x2e4, 0x34c, 0x380)
    kernel_applied = b"".join(result[src:src+50] for src in windows)
    selected = [i for i in range(6) if kernel_applied ==
                data[0x13f4+i*0x9b0+0x54:0x13f4+i*0x9b0+0x54+200]]
    assert selected, index
    gain_sample = struct.unpack_from("<f", data, row+0x470)[0]
    assert abs(result[0x64c] - gain_sample*32) <= .51
    if not video:
        limit, = struct.unpack_from("<i", data, row+0x98c)
        assert struct.unpack_from("<2H", result, 0x29e) == (512-limit, limit)
    return dict(gain_lut_first=gain_sample, gain_q5=result[0x64c],
                requested_kernel_sha256=hashlib.sha256(kernel).hexdigest(),
                selected_kernel_rows=selected,
                packed_soft_lut_sha256=hashlib.sha256(result[0x54c:0x64c]).hexdigest(),
                packed_clamp=struct.unpack_from("<2H", result, 0x29e))


def check(profile, d):
    name = profile.name.replace("libchromatix_mot_imx230_cpp_", "").removesuffix(".so")
    donor = profile.name if name != "fullres_vf" else "libchromatix_mot_imx230_cpp_snapshot.so"
    donor = LIB / donor
    original = Arm(donor)
    old = original.call(original.symbol("load_chromatix"))
    raw = donor.read_bytes()[0x3004:0xb850]
    assert bytes(original.u.mem_read(old, len(raw))) == raw
    stock, asf, wnr, both = [load_profile(profile, a, w)
                              for a, w in ((0, 0), (1, 0), (0, 1), (1, 1))]
    assert stock == raw
    video = name.startswith("video") or name in ("fullres_vf", "hfr_120")
    allowed_asf = permitted(0x13f4, 0x9b0, [(0, 8), (0x54, 0x11c), (0x470, 0x670)] +
                            ([] if video else [(0x98c, 0x994)]))
    allowed_wnr = permitted(0x6fc0, 0xe0, [(0, 8), (0x20, 0x30), (0x40, 0x50), (0x60, 0x70)])
    for current, allowed in ((asf, allowed_asf), (wnr, allowed_wnr)):
        changed = {i for i, (a, b) in enumerate(zip(stock, current)) if a != b}
        assert changed and changed <= allowed
    assert both == bytes(asf[i] if i in allowed_asf else wnr[i] for i in range(len(raw)))

    gains = (1, 2, 4, 8, 32, 64)
    rows = []
    for i, gain in enumerate(gains):
        params = {}
        for mode, one in (("asf", asf), ("wnr", wnr)):
            a = evaluate(d, stock, gain, mode)
            b = evaluate(d, raw, gain, mode)
            c = evaluate(d, one, gain, mode)
            t = evaluate(d, both, gain, mode)
            assert a == b and c == t
            # Lux differs across the two runs and must leave gain-based outputs intact.
            assert t == evaluate(d, both, gain, mode, lux=399.)
            params[mode] = t
        row = 0x6fc0 + i * 0xe0
        assert struct.unpack_from("<2f", both, row) == (gain, gains[min(i+1, 5)])
        assert struct.unpack_from("<2f", both, 0x13f4 + i * 0x9b0) == (gain, gains[min(i+1, 5)])
        bands = [struct.unpack_from("<4f", both, row+off) for off in (0x20, 0x40, 0x60)]
        for channel, noise in enumerate(bands):
            result = [struct.unpack_from("<d", params["wnr"], 0x1280 + channel*480 + b*96)[0]
                      for b in range(4)]
            assert result == list(noise)
        rows.append(dict(gain=gain, asf=describe_asf(both, params["asf"], i, video), wnr=bands))
    for gain in (.5, 1.5, 3., 6., 20., 48., 80.):
        for mode in ("asf", "wnr"):
            t = evaluate(d, both, gain, mode)
            if mode == "asf":
                values = [r["asf"]["gain_q5"] for r in rows]
                value = t[0x64c]
            else:
                values = [r["wnr"][0][0] for r in rows]
                value, = struct.unpack_from("<d", t, 0x1280)
            if gain < 1 or gain > 64:
                assert value == values[0 if gain < 1 else -1]
            else:
                lo = next(i for i in range(5) if gains[i] < gain < gains[i+1])
                a, b = values[lo:lo+2]
                expected = a + (b-a)*(gain-gains[lo])/(gains[lo+1]-gains[lo])
                assert abs(value - expected) <= (1 if mode == "asf" else 1e-5)
    return dict(donor=donor.name, off_bytes_equal=len(raw), off_sha256=hashlib.sha256(raw).hexdigest(),
                knobs_independent=True, gain_rows=rows)


def sensor_gain():
    path = LIB / "libmmcamera_mot_imx230.so"
    arm = Arm(path)
    obj = arm.call(arm.symbol("sensor_open_lib"))
    func, = arm.get(obj+0x1630, "I")
    va = (func & ~1) - BASE
    foff, = arm.elf.address_offsets(va, 2)
    rows = []
    for gain in (1., 2., 4., 8., 32., 64.):
        bits, = struct.unpack("<I", struct.pack("<f", gain))
        assert arm.call(va, bits, 1000, HW) == 0
        analog_reg, line, sensor_reg, analog, sensor, isp = arm.get(HW, "IIIfff")
        assert line == 1000 and abs(analog*sensor*isp - gain) < .0001
        rows.append(dict(request=gain, analog_reg=analog_reg, sensor_dg_reg=sensor_reg,
                         analog=analog, sensor_dg=sensor, isp_dg=isp))
    return dict(file=path.name, offset=hex(foff), va=hex(va), rows=rows)


def main():
    d = Arm(CPP)
    profiles = sorted((OUT / "build").glob("libchromatix_mot_imx230_cpp_*.so"))
    assert len(profiles) == 12
    results = {p.name: check(p, d) for p in profiles}
    print(json.dumps(dict(cpp_module_sha256=hashlib.sha256(CPP.read_bytes()).hexdigest(),
                          profiles=results, sensor_gain=sensor_gain(), consumer_logs=d.logs), indent=2))


if __name__ == "__main__":
    main()
