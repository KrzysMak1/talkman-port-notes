#!/usr/bin/env python3
"""Replay local WinCore instructions and compare existing port tables offline."""
import ctypes as C
from hashlib import sha256
import json
import math
from pathlib import Path
import struct
import sys

from disasm import WORK, BASE, IMAGE, PE

OUT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(WORK / p) for p in (
    "windows-rear-camera-20261030/parser-port",
    "camera-re-20261129/r01",
    "camera-parity-20261113/gamma",
    "camera-original-aec-actuation-20261108",
    "camera-re4-20261130/tone/tools",
)]
from stock_gamma_oracle import Gamma
import stock_gamma_oracle as stock
from original_aec_oracle import AEC
from decode import pack_vfe12
from unicorn import UC_HOOK_CODE, UC_HOOK_MEM_WRITE
from unicorn import arm_const as arm
import importlib.util

def load_replay(path, name):
    spec = importlib.util.spec_from_file_location(name, WORK / path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module

R01 = load_replay("camera-re-20261129/r01/replay.py", "r01_replay")
R04 = load_replay("camera-re4-20261130/tone/tools/replay.py", "r04_replay")
VTABLE = 0x5E6BC8
PROP = {slot: struct.unpack_from("<I", IMAGE, VTABLE + slot - BASE)[0] & ~1
        for slot in (0, 4, 0x3c, 0x44, 0x9c, 0xa0)}
assert PROP == {0: 0x431c7c, 4: 0x431c90, 0x3c: 0x43216c, 0x44: 0x432224,
                0x9c: 0x432528, 0xa0: 0x432538}

def f32(x):
    return struct.unpack("<f", struct.pack("<f", x))[0]

def read_f(d, address):
    return struct.unpack("<f", d.u.mem_read(address, 4))[0]

def write_f(d, address, value):
    d.u.mem_write(address, struct.pack("<f", value))

def offsets(*addresses):
    return {f"{a:#x}": f"{PE.get_offset_from_rva(a - BASE):#x}" for a in addresses}

class Sample(C.Structure):
    _fields_ = [("epoch", C.c_uint64), ("time_us", C.c_uint64)] + [
        (field, C.c_int32 if field == "index" else C.c_uint32) for field in
        ("session", "profile", "aec_frame", "source_frame", "index", "gain_q8", "count", "settled")]

def run_window(d, start, end):
    d.u.emu_start(start | 1, end, count=10000)
    assert d.u.reg_read(arm.UC_ARM_REG_PC) == end, (hex(start), hex(end))

def publisher(d, prop, blob, qc, lux, gain, count, settled):
    """Run the registered output copy and each original CAEC publication."""
    d.w32(prop, VTABLE)
    d.w32(blob + 0xc, prop)
    d.u.reg_write(arm.UC_ARM_REG_R6, qc)
    d.u.reg_write(arm.UC_ARM_REG_R7, blob + 0x7c8)
    run_window(d, 0x64710c, 0x647114)
    assert read_f(d, blob + 0x7d4) == lux
    write_f(d, blob + 0x804, gain)
    d.w32(blob + 0x117c, count)
    d.u.mem_write(blob + 0x1178, bytes([settled]))
    d.u.reg_write(arm.UC_ARM_REG_R6, blob)
    d.u.reg_write(arm.UC_ARM_REG_SP, d.stack + 0xff000)
    run_window(d, 0x544dd6, 0x544df2)
    run_window(d, 0x544e12, 0x544e4c)
    run_window(d, 0x544f6e, 0x544f82)
    assert d.r32(prop + 0xc) == int(lux)
    assert d.r32(prop + 0x2c) == int(f32(gain * 256))
    assert d.u.mem_read(prop + 0x28, 1)[0] == 8

def ignore_log(u, pc, size, arg):
    u.reg_write(arm.UC_ARM_REG_R0, 0)
    u.reg_write(arm.UC_ARM_REG_PC, u.reg_read(arm.UC_ARM_REG_LR))

def index_case(d, state, *, values, target, exp, ring=(), head=0, frame=100, lag=0):
    d.w32(state + 0x8e48, len(values))
    d.u.mem_write(state + 0x8144, struct.pack(f"<{len(values)}I", *values))
    d.u.mem_write(state + 0x745, bytes([target]))
    d.w32(state + 0x7a4, exp)
    d.u.mem_write(state + 0xb8, struct.pack("<BBHB", head, 0, len(ring), lag))
    d.w32(state + 0x8998, frame)
    for i, (stamp, index) in enumerate(ring):
        d.w32(state + 0x18 + 16 * i, stamp)
        d.w32(state + 0x1c + 16 * i, index)
    d.u.reg_write(arm.UC_ARM_REG_R4, state)
    d.u.reg_write(arm.UC_ARM_REG_R0, state)
    d.u.reg_write(arm.UC_ARM_REG_SP, d.stack + 0xff000)
    run_window(d, 0x640f70, 0x640f82)
    lux = read_f(d, state + 0x80e0)
    mean = max(1.0, f32(f32(sum(values)) / f32(len(values))))
    base_index = exp
    for i in range(len(ring)):
        stamp, index = ring[(head - 1 - i) % 10]
        if stamp <= (frame - lag) & 0xffffffff:
            base_index = index
            break
    ratio = f32(f32(target) / mean)
    divisor = struct.unpack("<f", bytes.fromhex("3953523c"))[0]
    assert divisor == f32(math.log10(1.03))
    factor = f32(f32(math.log10(ratio)) / divisor)
    expected = max(0.0, f32(base_index + factor))
    assert int(lux) == int(expected) and abs(lux - expected) < .00004, (lux, expected)
    assert d.r32(state + 0x10) == int(f32(mean + .5))
    return lux, base_index, mean

def chromatix_axis(mod, d, qc, chroma, profile, filename):
    blob = bytes(d.u.mem_read(chroma, 0xe854))
    target = blob[0xc07c]
    count = struct.unpack_from("<H", blob, 0x7e2e)[0]
    initial = struct.unpack_from("<I", blob, 0xc088)[0]
    d.w32(qc + 0x7a4, 0xffffffff)
    d.u.reg_write(arm.UC_ARM_REG_R0, qc)
    d.u.reg_write(arm.UC_ARM_REG_R1, chroma)
    run_window(d, 0x648782, 0x64882e)
    assert d.u.mem_read(qc + 0x745, 1)[0] == target
    assert d.r32(qc + 0x2a8) == count
    assert d.r32(qc + 0x7a4) == initial
    table = blob[0x7e38:0x7e38 + count * 8]
    reference = []
    for mode in (("snapshot", "default_video") if profile == 0 else ("snapshot", "video")):
        sensor = "mot_imx230" if profile == 0 else "ov5693"
        path = R01.ANDROID / f"libchromatix_{sensor}_{mode}.so"
        elf = path.read_bytes()
        offset = mod.elf_offset(elf, 0x4004, mod.CHROMATIX_SIZE)
        android = elf[offset:]
        same = sum(table[i:i+8] == android[0x7e38+i:0x7e40+i] for i in range(0, len(table), 8))
        reference.append(dict(mode=mode, target_code=android[0xc07c], identical_rows=same))
    return dict(profile=profile, file=filename, default_target=target, count=count,
                initial_index=initial, gain_units="Q8", time_units="sensor lines",
                first=struct.unpack_from("<H2xI", table),
                last=struct.unpack_from("<H2xI", table, len(table) - 8),
                table_sha256=sha256(table).hexdigest(), clark=reference)

def history_writer(d, qc):
    d.u.mem_write(qc + 0xb8, bytes(5))
    for frame in range(88, 101):
        d.w32(qc + 0x7a4, frame * 2)
        d.w32(qc + 0x8998, frame)
        d.call(0x6447f4, qc)
    head, _, count = struct.unpack("<BBH", d.u.mem_read(qc + 0xb8, 4))
    assert (head, count) == (3, 10)
    ring = tuple(struct.unpack("<II", d.u.mem_read(qc + 0x18 + 16 * i, 8))
                 for i in range(count))
    assert ring[head - 1] == (100, 200) and ring[head] == (91, 182)
    lux, base, _ = index_case(d, qc, values=(50,), target=50, exp=200, ring=ring, head=head,
                              frame=100, lag=3)
    assert lux == base == 194
    return dict(head=head, count=count, source_frame=97, published_index=int(lux))

def run_tables(mod):
    stock.source = lambda front: (mod.sensor_data(
        "front" if front else "rear", mod.SENSORS["front" if front else "rear"])[0], {})
    code = C.CDLL(str(OUT / "build/port_adapter.so"))
    code.gamma_from_sample.argtypes = [C.POINTER(Sample), C.c_uint32, C.c_uint64,
                                       C.POINTER(C.c_uint16)]
    code.ltm_from_sample.argtypes = [C.POINTER(Sample), C.c_int32, C.c_float,
                                     C.c_uint, C.POINTER(C.c_uint32)]
    code.ltm_from_sample.restype = C.c_float
    rgb, luts = (C.c_uint16 * 768)(), (C.c_uint32 * 192)()
    axes, rows = [], []
    for profile in (0, 1):
        engine = Gamma(bool(profile))
        d = engine.d
        qc, pub, prop, ltm, config, strength, common, settings = (
            d.alloc(n) for n in (0x9000, 0x1200, 0x80, 0xd00, 0x800, 4, 0x8010, 0x22000))
        d.w32(engine.state + 0xd90, prop)
        d.w32(ltm + 0xb74, common)
        d.w32(common + 0x20, settings)
        d.w32(common + 0x8000, 0x4002000a)
        d.w32(ltm + 0xb78, prop)
        for pc in (0x426700, 0x54a37c):
            d.u.hook_add(UC_HOOK_CODE, ignore_log, begin=pc, end=pc)
        chroma = d.alloc(len(engine.chroma))
        d.u.mem_write(chroma, engine.chroma)
        axis = chromatix_axis(mod, d, qc, chroma, profile, mod.SENSORS["front" if profile else "rear"])
        axes.append(axis | {"history_writer": history_writer(d, qc)})
        target = axis["default_target"]
        sequence = [dict(values=(target, target), target=target, exp=idx) for idx in stock.INDEXES]
        sequence += [
            dict(values=(1, 0, 0, 0), target=48, exp=165),
            dict(values=(40, 100, 91, 20), target=48, exp=230),
            dict(values=(200, 190, 245), target=47, exp=15),
            dict(values=(34, 45, 50, 77), target=48, exp=311,
                 ring=((97, 203), (99, 221), (70, 141)), head=2, lag=2),
            dict(values=(34, 45, 50, 77), target=48, exp=311,
                 ring=((40, 140), (99, 221)), head=2, lag=90),
            dict(values=(50, 46), target=48, exp=134,
                 ring=((99, 113), (95, 235), (94, 301), (93, 302), (92, 306),
                       (91, 307), (90, 308), (89, 309), (88, 310), (87, 311)), head=0, lag=10),
        ]
        sequence += [dict(values=(64,), target=64, exp=i)
                     for i in (0, 115, 120, 126, 145, 165, 165, 166, 166, 186, 190)]
        weights = ((1., 256), (.5, 288), (0., 320)) if profile == 0 else ((1., 256),)
        for weight, gts in weights:
            write_f(d, chroma + 0xe4c8, weight)
            d.w32(ltm + 0xc34, 0)
            d.w32(ltm + 0xc38, 0)
            last_index, last_strength = 0, 0.0
            for count, inputs in enumerate(sequence, 1):
                lux, base_index, mean = index_case(d, qc, **inputs)
                gain_q8 = (256, 460, 461, 462, 512, 2048, 4096, 5000)[(count - 1) % 8]
                settled = int(count < 17 or count % 7 == 0)
                publisher(d, prop, pub, qc, lux, gain_q8 / 256, count, settled)
                sample = Sample(1, 900000, 0x30000, profile, 100, 97, int(lux),
                                gain_q8, count, settled)
                assert d.call(0x52c4e0, engine.state, engine.raw, engine.out) == 0
                assert code.gamma_from_sample(C.byref(sample), 100, 1000000, rgb)
                original = bytes(d.u.mem_read(engine.out, 0x600))
                assert original == bytes(rgb), (count, sample.index)
                d.call(0x52c77c, engine.wrapper, engine.out)
                packed = b"".join(bytes(d.u.mem_read(engine.state + off, 1024))
                                  for off in (0x1e18, 0x1618, 0x1a18))
                assert packed == b"".join(struct.pack("<256I", *pack_vfe12(rgb[i:i+256]))
                                          for i in (0, 256, 512))
                row = dict(profile=profile, weight_A=weight, number=count, inputs=inputs,
                           base_index=base_index, mean_y=mean, float_index=lux,
                           published_index=sample.index, gain_q8=gain_q8, settled=settled,
                           gamma_sha256=sha256(original).hexdigest(),
                           packed_gamma_sha256=sha256(packed).hexdigest())
                if profile == 0:
                    assert d.call(0x526014, ltm, chroma, strength) == 0
                    actual = code.ltm_from_sample(C.byref(sample), last_index, last_strength, gts, luts)
                    assert struct.pack("<f", actual) == bytes(d.u.mem_read(strength, 4))
                    d.call(0x5265c0, ltm, config, strength)
                    banks = b"".join(bytes(d.u.mem_read(config + off, 256))
                                     for off in (0x6c, 0x26c, 0x36c))
                    assert banks == bytes(luts), (count, sample.index, actual)
                    row.update(strength=actual, mc_sc_ss_sha256=sha256(banks).hexdigest())
                    last_index, last_strength = sample.index, actual
                rows.append(row)
    return axes, rows

def nips_audit():
    rows = []
    data = WORK / "camera-original-aec-actuation-20261108"
    for profile in (0, 1):
        requests = (data / f"requests-{profile}.bin").read_bytes()
        replies = (data / f"replies-{profile}.bin").read_bytes()
        assert len(requests) % 128760 == 0 and len(requests) // 128760 * 280 == len(replies)
        key = None
        writes = []
        calls = []

        def trace(u, access, addr, size, value, field):
            writes.append(dict(pc=hex(u.reg_read(arm.UC_ARM_REG_PC)), field=field))

        def count_call(u, address, size, _):
            calls.append(hex(address))

        for i, pos in enumerate(range(0, len(requests), 128760)):
            q = requests[pos:pos + 128760]
            config = (q[24:32], q[48:96])
            if config != key:
                a = AEC(profile, struct.unpack_from("<12I", q, 48))
                d = a.d
                key = config
                for field, address in (("original_WB+0x48", a.awb + 8 + 0x48),
                                       ("original_AE+0x3c", a.aec + 0x120 + 0x3c),
                                       ("AE20+0", a.results + 0x1930)):
                    d.u.hook_add(UC_HOOK_MEM_WRITE, trace, begin=address, end=address + 3,
                                 user_data=field)
                for pc in (0x64054c, 0x647544, 0x544dd6, 0x545382, 0x432538):
                    d.u.hook_add(UC_HOOK_CODE, count_call, begin=pc, end=pc)
            calls.clear()
            writes.clear()
            r = a.frame_aec(q)
            assert r == replies[i * 280 + 32:i * 280 + 276]
            assert not calls, calls
            wb_lux = struct.unpack_from("<f", r, 116 + 0x48)[0]
            ae20_lux = d.r32(a.results + 0x1930)
            assert ae20_lux == int(f32(wb_lux + 0.5))
            rows.append(dict(profile=profile, number=i, equal_reply_bytes=len(r),
                             writes=list(writes), windows_index_calls=list(calls),
                             wb_lux_float=wb_lux, ae20_lux=ae20_lux,
                             ae_word_3c=struct.unpack_from("<I", r, 0x3c)[0]))
    return rows

def main():
    mod = R01.load_ltm()
    sensor, _ = mod.sensor_data("rear", mod.SENSORS["rear"])
    R04.OUT = OUT
    axes, tables = run_tables(mod)
    print(json.dumps(dict(
        offsets=offsets(0x432528, 0x432538, 0x544c5a, 0x544dd6, 0x544e12,
                        0x544f6e, 0x545382, 0x55d108, 0x64054c, 0x640f64,
                        0x6447f4, 0x647048, 0x64710c, 0x647544, 0x648778, 0x648e9e,
                        0x52c308, 0x52c4e0, 0x52c77c,
                        0x526014, 0x5265c0, 0x5267f0, 0x48efa4, 0x4995b4, 0x48ab12),
        exposure_axis=axes, gamma_cases=len(tables), gamma_bytes=len(tables)*1536,
        packed_gamma_bytes=len(tables)*3072,
        ltm_cases=sum("strength" in row for row in tables),
        ltm_bytes=sum("strength" in row for row in tables)*768,
        geometry=mod.verify_arm(mod.PE(mod.CORE), sensor),
        prior_gamma=R04.compare_gamma(mod),
        nips=nips_audit(), states=tables,
    ), indent=2))

if __name__ == "__main__":
    main()
