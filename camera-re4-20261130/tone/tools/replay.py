#!/usr/bin/env python3
"""Exercise current C LTM, Gamma44 and private original Windows code offline."""
import ctypes as c
from hashlib import sha256
import importlib.util
import json
from pathlib import Path
import struct
import subprocess
import sys

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
R01 = WORK / "camera-re-20261129/r01"
sys.path[:0] = [str(p) for p in (
    R01, WORK / "windows-rear-camera-20261030/parser-port",
    WORK / "windows-rear-camera-20261030/pythonlib",
)]
spec = importlib.util.spec_from_file_location("prior", R01 / "replay.py")
prior = importlib.util.module_from_spec(spec)
spec.loader.exec_module(prior)
from emulate_dcc import Decoder
from unicorn import UC_HOOK_CODE
from unicorn import arm_const as arm


def compare_ltm(sensor):
    d = Decoder()
    state, chroma, cfg, strength, common, settings, iface, vtable = (
        d.alloc(n) for n in (0x5000, 0xe854, 0x800, 4, 0x8010, 0x22000, 4, 0xa0)
    )
    d.u.mem_write(chroma, sensor)
    d.w32(state + 0xb74, common)
    d.w32(common + 0x20, settings)
    d.w32(common + 0x8000, 0x4002000a)
    d.w32(state + 0xb78, iface)
    d.w32(iface, vtable)
    inputs = {}

    def mock(emu, pc, size, unused):
        r0, r1, r2, r3 = [emu.reg_read(r) for r in (
            arm.UC_ARM_REG_R0, arm.UC_ARM_REG_R1, arm.UC_ARM_REG_R2, arm.UC_ARM_REG_R3)]
        if pc == 0x55ae54:
            assert r3 <= r1
            d.u.mem_write(r0, bytes(d.u.mem_read(r2, r3)))
        elif pc == d.stop + 0x100:
            d.w32(r1, 8)
            d.w32(r1 + 4, inputs["gain"])
        elif pc == d.stop + 0x110:
            d.w32(r1, inputs["index"])
        elif pc == d.stop + 0x120:
            d.w32(r1, inputs["count"])
            d.w32(r2, inputs["settled"])
        emu.reg_write(arm.UC_ARM_REG_R0, 0)
        emu.reg_write(arm.UC_ARM_REG_PC, emu.reg_read(arm.UC_ARM_REG_LR))

    for slot, stub in ((0x3c, 0x100), (0x9c, 0x110), (0, 0x120)):
        d.w32(vtable + slot, (d.stop + stub) | 1)
    for address in (0x55ae54, 0x426700, d.stop + 0x100, d.stop + 0x110, d.stop + 0x120):
        d.u.hook_add(UC_HOOK_CODE, mock, begin=address, end=address)

    code = c.CDLL(str(OUT / "build/ltm_oracle_adapter.so"))
    code.strength.argtypes = [c.c_float, c.c_int, c.c_int, c.c_uint, c.c_int, c.c_float, c.c_uint]
    code.strength.restype = c.c_float
    code.luts.argtypes = [c.c_float, c.POINTER(c.c_uint32)]
    code.luts.restype = None
    banks = (c.c_uint32 * 192)()
    checked = 0
    worst = 0
    for weight, gts in ((1, 256), (.5, 288), (0, 320)):
        d.u.mem_write(chroma + 0xe4c8, struct.pack("<f", weight))
        d.w32(state + 0xc34, 0)
        d.w32(state + 0xc38, 0)
        last, prev = 0, 0
        sequence = [(256, 0), (460, 10), (461, 15), (462, 21), (512, 40), (2048, 59),
                    (4096, 59), (5000, 59)] * 4
        sequence += [(461, 80), (461, 80), (461, 100), (461, 100)]
        for count, (gain, index) in enumerate(sequence, 1):
            settled = int(count < 17 or count % 7 == 0)
            inputs.update(gain=gain, index=index, count=count, settled=settled)
            assert d.call(0x526014, state, chroma, strength) == 0
            expected = struct.unpack("<f", d.u.mem_read(strength, 4))[0]
            actual = code.strength(gain / 256, index, last, count, settled, prev, gts)
            worst = max(worst, abs(actual - expected))
            assert struct.pack("<f", actual) == struct.pack("<f", expected), (count, expected, actual)
            d.call(0x5265c0, state, cfg, strength)
            code.luts(actual, banks)
            original = b"".join(bytes(d.u.mem_read(cfg + off, 256)) for off in (0x6c, 0x26c, 0x36c))
            assert original == bytes(banks), count
            checked += 1
            last, prev = index, actual
    return dict(cases=checked, identical_lut_bytes=checked * 768, max_strength_error=worst)


def compare_gamma(mod):
    gamma = WORK / "camera-parity-20261113/gamma"
    sys.path.insert(0, str(gamma))
    import stock_gamma_oracle as stock
    from gamma_oracle import Gamma

    stock.source = lambda front: (mod.sensor_data(
        "front" if front else "rear", mod.SENSORS["front" if front else "rear"])[0], {})
    static_cases = 0
    for camera in range(2):
        engine = stock.Gamma(bool(camera))
        for index in stock.INDEXES:
            expected, _ = engine.frame(index)
            actual = subprocess.check_output([OUT / "build/test_gamma_base", str(camera), str(index)])
            assert actual == expected[:1536], (camera, index)
            static_cases += 1

    temporal = json.loads((gamma / "temporal-gamma-original-oracle.json").read_text())
    temporal_cases = 0
    for camera, fixture in enumerate(temporal["sensors"]):
        engine = Gamma(bool(camera))
        d = engine.d
        inp, settings, out, raw, desc, vfe, result, ctx, ctrl = (
            d.alloc(n) for n in (12, 0x3ac, 0x30, 256, 0x100, 0xc00, 0xc10, 0xb8, 4))
        d.call(0x48c71c, settings)
        d.u.mem_write(out + 0x10, struct.pack("<4I", 0, 256, 8, raw))
        d.u.mem_write(desc, struct.pack("<5I", 1, 0, 0x1040001a, 0x1050000e, 0xc00))
        d.w32(desc + 0x80, vfe)
        d.w32(ctx + 0x48, result + 0x60)
        adapter = 0
        for row in fixture["frames"]:
            if row["frame"] == 0:
                if adapter:
                    d.call(0x48bb54, adapter, 0)
                adapter = d.call(0x48bab8, engine.tuning)
                assert adapter
            d.u.mem_write(inp, struct.pack("<3I", row["flag"], row["ag"], row["dg"]))
            d.u.mem_write(settings + 0x150, struct.pack("<f", row["ev"]))
            d.w32(ctrl, row["control"])
            d.call(0x48bba8, adapter, inp, settings+0x140, out, ctrl)
            d.call(0x48f41c, 0, out+0x10, result)
            assert d.call(0x4810f0, 0, desc, 0, ctx) == 0
            actual = bytes(d.u.mem_read(raw, 256)) + b"".join(
                bytes(d.u.mem_read(vfe + offset, 512)) for offset in (0, 0x400, 0x800))
            assert sha256(actual).hexdigest() == row["sha256"]
            temporal_cases += 1
    return dict(static_cases=static_cases, static_bytes=static_cases * 1536,
                temporal_cases=temporal_cases, temporal_bytes=temporal_cases * 1792)


def contrast_uv():
    d = Decoder()
    descriptor, luminance, chroma, wb = (d.alloc(n) for n in (16, 256, 512, 0xae0))
    d.u.mem_write(descriptor, struct.pack("<4I", 256, 8, luminance, chroma))
    d.u.mem_write(luminance, bytes(range(256)))
    values = struct.pack("<256H", *(220 + i % 77 for i in range(256)))
    d.u.mem_write(chroma, values)
    d.call(0x48f1b8, 0, descriptor, wb)
    src = struct.unpack("<256H", values)
    smoothed = list(src)
    for i in range(1, 255):
        radius = min(i, 255 - i, 15) - 1
        count = 2*radius + 1
        smoothed[i] = (sum(src[i-radius:i+radius+1]) + count // 4) // count
    expected = struct.pack("<256H", *smoothed)
    actual = bytes(d.u.mem_read(wb + 0x938, 512))
    assert actual == expected, next((i for i, (a, b) in enumerate(zip(actual, expected)) if a != b), None)
    return dict(va="0x48f1b8", identical_uv_bytes=512, wb_offset="0x938", smoothed=True)


if __name__ == "__main__":
    mod = prior.load_ltm()
    sensor, _ = mod.sensor_data("rear", mod.SENSORS["rear"])
    core = mod.PE(mod.CORE)
    result = dict(gamma=compare_gamma(mod), contrast_uv=contrast_uv(), ltm=compare_ltm(sensor), ltm_original_smoke=mod.verify_arm(core, sensor),
                  android_gamma_cases=prior.android_replay(mod),
                  windows_runtime=prior.tuning_runtime())
    print(json.dumps(result, indent=2))
