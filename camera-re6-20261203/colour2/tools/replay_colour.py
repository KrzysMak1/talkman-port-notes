#!/usr/bin/env python3
"""Compare original WinCore LUT routing and RGB/WB payloads in Unicorn."""
import json
import math
from hashlib import sha256
from pathlib import Path
import struct
import sys

from probe_factory import Decoder, WORK, factory
from unicorn import UC_HOOK_CODE
from unicorn import arm_const as arm

OUT = Path(__file__).resolve().parents[1]
GAMMA = WORK / "camera-parity-20261113/gamma"
R01 = WORK / "camera-re-20261129/r01"
sys.path.insert(0, str(GAMMA))
from icaros_decoder import Icaros

d = Decoder()
blocks = factory(d)
ctx, awb = d.alloc(0xb8), d.alloc(0xae0)
d.w32(ctx + 0x48, awb)
packet = d.alloc(0xc00)
allocations = []


def allocate(emu, pc, size, data):
    reg = emu.reg_read
    count, format_id, block_config = (reg(r) for r in (
        arm.UC_ARM_REG_R3, arm.UC_ARM_REG_R2, arm.UC_ARM_REG_R1))
    assert 0 < count <= 0xc00
    allocations.append((block_config, format_id, count))
    emu.mem_write(packet, bytes(count))
    emu.reg_write(arm.UC_ARM_REG_R0, packet)
    emu.reg_write(arm.UC_ARM_REG_PC, reg(arm.UC_ARM_REG_LR))


d.u.hook_add(UC_HOOK_CODE, allocate, begin=0x46bcb4, end=0x46bcb4)


def run(block, slot=0x18):
    ptr, table = blocks[block]
    descriptor = d.alloc(0x100)
    d.w32(descriptor + 4, 1)
    allocations.clear()
    d.u.mem_write(packet, bytes(0xc00))
    status = d.call(d.r32(table + slot), ptr, descriptor, 0, ctx)
    payload = bytes(d.u.mem_read(packet, allocations[0][2])) if allocations else b""
    return status, tuple(allocations), payload


def lut_conversion():
    descriptor, y_ptr, uv_ptr = (d.alloc(n) for n in (16, 256, 512))
    d.u.mem_write(descriptor, struct.pack("<4I", 256, 8, y_ptr, uv_ptr))
    rows = json.loads((R01 / "curves.json").read_text())["captured_tone"]
    references = [row["live_3a"] for row in rows.values()]
    gamma = 0x1030000f
    la = 0x10300014
    sce = 0x10300017

    ramp = tuple(i * 257 for i in range(256))
    d.u.mem_write(awb + 0x21e, struct.pack("<256H", *ramp))
    # Chroma suppression, colour conversion and LTM are separate targets.
    checked_blocks = (gamma, la, sce, 0x1030000a, 0x1030000c, 0x10300012)
    baseline = {id_: (run(id_), run(id_, 0x10)) for id_ in checked_blocks}
    assert d.r32(blocks[la][1] + 0x18) == d.r32(blocks[sce][1] + 0x18) == 0x412441
    assert baseline[la][1] == (0, ((0x1040001f, 0x10500013, 0x204),), bytes(0x204))
    assert len(baseline[gamma][0][2]) == 0xc00
    curves = sha256()
    cases = 0
    for low, high in ((0, 255), (1, 254), (16, 235), (35, 182), (126, 128), (250, 255)):
        y = bytes(max(0, min(255, (i - low) * 255 // (high-low))) for i in range(256))
        last_zero = max(i for i, v in enumerate(y) if not v)
        first_white = min(i for i, v in enumerate(y) if v == 255)
        d.u.mem_write(y_ptr, y)
        for ref in references[::9]:
            uv = ref["ContrastLUTUV"]
            d.u.mem_write(uv_ptr, struct.pack("<256H", *uv))
            d.call(0x48f1b8, 0, descriptor, awb)
            expected_y, expected_uv = [v * 257 for v in y], list(uv)
            for i in range(last_zero + 1, first_white - 1):
                radius = min(i-last_zero, first_white-i, 15) - 1
                n = 2 * radius + 1
                expected_y[i] = (sum(y[i-radius:i+radius+1]) * 257 + n//4) // n
                expected_uv[i] = (sum(uv[i-radius:i+radius+1]) + n//4) // n
            expected = struct.pack("<512H", *expected_y, *expected_uv)
            assert bytes(d.u.mem_read(awb + 0x738, 1024)) == expected, (low, high, cases)
            for id_, value in baseline.items():
                assert (run(id_), run(id_, 0x10)) == value
            curves.update(expected)
            cases += 1
    d.u.mem_write(awb + 0x21e, struct.pack("<256H", *reversed(ramp)))
    assert run(gamma) != baseline[gamma][0]
    return {"cases": cases, "compared_y_uv_bytes": cases * 1024, "sha256": curves.hexdigest(),
            "unchanged_cfg": [hex(x) for x in baseline], "gamma_positive_control": True,
            "la_defaults_bytes": 0x204, "la_defaults_all_zero": True,
            "scope": "factory slots +0x18 and +0x10; no claim about every VFE setter"}


def ccm_and_wb():
    cc_id, wb_id = 0x1030000d, 0x1030001c
    ref = (WORK / "camera-parity-20261113/full-plan/wb-components/composed-full.bin").read_bytes()
    assert len(ref) == 16 * 0xae0
    output = sha256()
    summaries = []
    for case in range(16):
        raw = ref[case*0xae0:(case+1)*0xae0]
        d.u.mem_write(awb, raw)
        ctx_args = tuple([0, 0x42000000, 0, 0, 0, 0])
        d.u.mem_write(ctx + 0x24, struct.pack("<6I", *ctx_args))
        cc, wb = run(cc_id), run(wb_id)
        assert not cc[0] and not wb[0]
        full = struct.unpack_from("<9i", raw, 0x624)
        plain = struct.unpack_from("<9i", raw, 0x64c)
        gains = struct.unpack_from("<3I", raw, 4)
        offsets = struct.unpack_from("<3i", raw, 0x10)
        peak = max(abs(v) for v in full) / 16384
        assert peak < 15.99
        q = 2 - (peak > 3.99) - (peak > 7.99)
        expected = struct.pack("<9f3hBB", *(v / 16384 for v in full), *(-x for x in offsets), q, 0)
        assert cc[2] == expected, case
        assert wb[2][:12] == struct.pack("<3f", *(x / 256 for x in gains))
        d.u.mem_write(awb + 0x64c, bytes(36))
        assert run(cc_id) == cc
        d.u.mem_write(awb + 0x624, struct.pack("<9i", *plain))
        assert run(cc_id) != cc and run(wb_id) == wb
        d.u.mem_write(awb, raw)
        d.u.mem_write(awb + 4, struct.pack("<3I", 384, 512, 640))
        assert run(cc_id) == cc and run(wb_id)[2][:12] == struct.pack("<3f", 1.5, 2, 2.5)
        output.update(cc[2] + wb[2][:12])
        summaries.append({"profile": case//8, "colour_mode": (case%2)*2,
                          "wb_q8": gains, "ccm_q": q, "peak": peak,
                          "full_row_sums_q14": [sum(full[i:i+3]) for i in (0, 3, 6)],
                          "plain_row_sums_q14": [sum(plain[i:i+3]) for i in (0, 3, 6)]})
    return {"cases": 16, "compared_bytes": 16 * 56, "sha256": output.hexdigest(),
            "records": summaries, "cc_config_id": hex(cc[1][0][0]),
            "wb_config_id": hex(wb[1][0][0])}


def skin_strength():
    i = Icaros()
    def values_named(node, name):
        if isinstance(node, dict):
            if node.get("name") == name:
                yield node["values"]
            for val in node.values():
                yield from values_named(val, name)
        elif isinstance(node, list):
            for val in node:
                yield from values_named(val, name)

    rear = WORK / "windows-rear-camera-20261030/parser-port/parameters-0006.json"
    front = WORK / "camera-resume-20261104/front-color/front-parameters-0006.json"
    keys = ("iColorVibranceGainStep", "iColorVibranceStrength", "iColorSkinVibranceStrength")
    profiles = [tuple(next(values_named(json.loads(path.read_text()), key))
                      for key in keys) for path in (rear, front)]
    knots, strength, skin = profiles[0]
    assert profiles[0] == profiles[1]
    addr_knots, addr_values, dest = (i.alloc(n) for n in (16, 16, 2))
    i.u.mem_write(addr_knots, struct.pack("<8H", *knots))
    checked = 0
    for values in (strength, skin):
        i.u.mem_write(addr_values, struct.pack("<8H", *values))
        for gain in sorted({0, 65535, *(y for x in knots for y in (x-1, x, x+1))}):
            assert not i.call(0x100ce068, dest, gain, 8, addr_knots, addr_values)
            expected = next((v for k, v in zip(knots, values) if gain <= k), values[-1])
            assert bytes(i.u.mem_read(dest, 2)) == struct.pack("<H", expected)
            checked += 1
    return {"cases": checked, "compared_bytes": checked * 2, "va": "0x100ce068"}


def windows_la_pack():
    obj, node, table, words = (d.alloc(n) for n in (0x110, 4, 0x4a0, 256))
    d.w32(obj + 0x10c, node)
    d.w32(node, table)
    d.w32(table + 0x49c, (d.stop + 0x100) | 1)
    mode = 0

    def get_mode(emu, pc, size, data):
        d.w32(emu.reg_read(arm.UC_ARM_REG_R1), mode)
        emu.reg_write(arm.UC_ARM_REG_R0, 0)
        emu.reg_write(arm.UC_ARM_REG_PC, emu.reg_read(arm.UC_ARM_REG_LR))

    hook = d.u.hook_add(UC_HOOK_CODE, get_mode, begin=d.stop+0x100, end=d.stop+0x100)
    cases = 0
    digest = sha256()
    for mode in (0, 5):
        for gain in ([1024] * 64, [i * 13 + 240 for i in range(64)],
                     [3000 * (i % 2) for i in range(64)]):
            d.u.mem_write(words, struct.pack("<64I", *gain))
            assert not d.call(0x524f58, obj, words)
            reference = []
            for cur, after in zip(gain, gain[1:] + [0 if mode == 5 else 1024]):
                delta = max(-2048, min(2047, after - cur))
                reference.append(((cur >> 4) & 255) | ((cur & 15) << 16) |
                                 ((delta & 15) << 20) | ((delta & 0xff0) << 4))
            raw = bytes(d.u.mem_read(words, 256))
            assert raw == struct.pack("<64I", *reference)
            digest.update(raw)
            cases += 1
    d.u.hook_del(hook)
    return {"cases": cases, "compared_bytes": cases * 256, "sha256": digest.hexdigest()}


def f32(x):
    return struct.unpack("<f", struct.pack("<f", x))[0]


def skin_line():
    i = Icaros()
    obj, curve, in_u, in_v, out_u, out_v = (i.alloc(n) for n in (0x200, 1024, 1536, 1536, 1536, 1536))
    assert i.call(0x1013ba5c, obj) == obj
    core, skin, near = struct.unpack("<3f", i.u.mem_read(obj + 0x128, 12))
    thresholds = struct.unpack("<4f", i.u.mem_read(obj + 0x140, 16))
    assert core == 0
    i.w32(obj + 0x20, 8)
    i.w32(obj + 0x134, curve)
    i.w32(obj + 0x13c, 255)
    assert not i.call(0x1013c0cc, obj, 8)
    lookup = struct.unpack("<256I", i.u.mem_read(curve, 1024))
    core, skin = f32(.35), f32(.15)  # DCC first interval and /100 at 0x101242b4.
    i.u.mem_write(obj + 0x128, struct.pack("<2f", core, skin))
    start, near1, near2, end = thresholds

    def transform(u, v):
        x, y = u - 128, v - 128
        radius = min(255, int(f32(math.sqrt(x*x+y*y)) + .5))
        if lookup[radius] == radius:
            return u, v
        norm = max(radius, 1)
        cosine, sine = f32(x/norm), f32(y/norm)
        change = f32((lookup[radius]-radius)*core)
        if x <= 0 <= y:
            if near1 < cosine <= start or end <= cosine < near2:
                change = f32(change*near)
            elif near2 <= cosine <= near1:
                change = f32(change*skin)
        changed = f32(radius+change)
        return tuple(max(0, min(255, int(f32(t*changed)) + 128)) for t in (cosine, sine))

    digest = sha256()
    counts = [0, 0]
    i.u.mem_write(in_u+1024, struct.pack("<256H", *range(256)))
    for v in range(256):
        i.u.mem_write(in_v+1024, struct.pack("<256H", *([v]*256)))
        i.call(0x1013bd28, obj, in_u, in_v, out_u, out_v, 512)
        pairs = [transform(u, v) for u in range(256)]
        for plane, addr in enumerate((out_u, out_v)):
            result = bytes(i.u.mem_read(addr+1024, 512))
            expected = struct.pack("<256H", *(sample[plane] for sample in pairs))
            assert result == expected, (v, plane, next((u for u in range(256)
                                                        if result[2*u:2*u+2] != expected[2*u:2*u+2]), None))
            counts[plane] += 512
            digest.update(result)
    return {"cases": 65536, "compared_bytes": sum(counts), "sha256": digest.hexdigest(),
            "weights_fixture": [core, skin, near], "cos_default": thresholds,
            "original_radial_curve_constructor": "0x1013c0cc", "radial_sha256": sha256(
                struct.pack("<256I", *lookup)).hexdigest()}


if __name__ == "__main__":
    print(json.dumps({"contrast": lut_conversion(), "windows_la_pack": windows_la_pack(),
                      "ccm_wb": ccm_and_wb(), "icaros_vibrance_lookup": skin_strength(),
                      "icaros_skin_line": skin_line()}, indent=2))
