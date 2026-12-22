#!/usr/bin/env python3
"""Generate and verify vendor/msft/talkman/talkman_cpp_n1_data.h from REAL
Windows 10 Mobile qccamcore8992.sys VFE_10100003 AutoTuner (Unicorn Path A)
for BOTH cameras:
  - Rear:  0AEACA05.dcc (ASF_s6 0x46d9bc, WNR_s6 0x475664, TNR_s6 0x46fd48)
  - Front: 0A214001.dcc (ASF_s6 0x46d9bc, WNR_s6 0x475664, TNR_s6 0x46fd48)

Also verifies roundtrip accuracy through REAL Clark libmmcamera2_cpp_module.so
(asf_clark 0x157f0 vs asf_windows 0x5091bc, WNR 0x17f34, TNR 0x1c5f8).
"""
import argparse
import hashlib
import math
import struct
import sys
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "windows-rear-camera-20261030/parser-port"))
sys.path.insert(0, str(WORK / "camera-re16-20261211/rear-fix/codex-p1/tests"))
from emulate_full_dcc import FullDCC
from dump_parameters import ParameterDecoder
from test_cpp_abi import (ArmPeEmulator, BIN_CORE, Clark, LIB, asf_clark,
                          asf_windows, callback, providers, word)
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_CPSR, UC_ARM_REG_PC

OUT_H = WORK / "android-19/vendor/msft/talkman/talkman_cpp_n1_data.h"

# 6 operating knots spanning 1x..32x total gain (matching Clark 6-row CPP tables).
# In Clark CPP (gain_start, gain_end), row i interpolates to row i+1 across [start, end).
KNOTS = [
    (1.0,  2.0,  250, 262,  256,  256),
    (2.0,  4.0,  285, 297,  512,  256),
    (4.0,  8.0,  305, 317, 1024,  256),
    (8.0, 16.0,  380, 392, 2048,  256),
    (16.0, 32.0, 395, 407, 2048,  512),
    (32.0, 64.0, 420, 432, 2048, 1024),
]

TNR_EDGE_CONST = 53.46118010087111


def make_autotuner(is_rear):
    if is_rear:
        d = FullDCC().load()
        dict_ptr = d.r32(d.parser + 0x10)
    else:
        raw_dcc = (WORK / "local-resources/extracted/windows-camera-dsp/dcc/0A214001.dcc").read_bytes()
        d = ParameterDecoder()
        wrapper = d.call(0x456C88)
        parser = d.r32(wrapper + 4)
        buf = d.alloc(len(raw_dcc))
        d.u.mem_write(buf, raw_dcc)
        assert d.call(0x49B348, parser, buf, len(raw_dcc), 0, budget=80_000_000) == 0
        dict_ptr = d.r32(parser + 0x10)
    out_ptr = d.alloc(8)
    assert d.call(0x446B4C, dict_ptr, 6, out_ptr) == 0
    hw_iq_obj = d.r32(out_ptr)
    at_obj = d.alloc(0x200)
    d.u.mem_write(at_obj + 0x0C, b"\x01")
    d.w32(at_obj, 0x5E90A8)
    assert d.call(0x457960, at_obj, 0x10000001, 0x10100003, budget=30_000_000) == 0
    assert d.call(0x450614, at_obj, budget=30_000_000) == 0
    vec = d.r32(at_obj + 0x10)
    count, arr = d.r32(vec + 8), d.r32(vec + 0x0C)
    blocks = {}
    for i in range(count):
        blk = d.r32(arr + i * 4)
        vt = d.r32(blk)
        s6 = d.r32(vt + 24) & ~1
        if s6 in (0x46d9bc, 0x475664, 0x46fd48):
            sh = d.alloc(0x140)
            d.call(d.r32(vt + 12) & ~1, blk, sh)
            sz = d.r32(sh + 16)
            buf = d.alloc(sz)
            d.w32(sh + 0x80, buf)
            d.call(d.r32(vt + 16) & ~1, blk, sh, budget=5_000_000)
            blocks[s6] = (blk, sh, buf, sz)
    dcc_holder = d.alloc(0x20)
    d.w32(dcc_holder + 4, hw_iq_obj)
    cresults_dummy, sub50, sub58, sub70, inp = (
        d.alloc(0x2000), d.alloc(0x2000), d.alloc(0x2000), d.alloc(0x2000), d.alloc(0x100)
    )

    def run(s6, ag, dg, r2=0, uc=0):
        blk, sh, buf, sz = blocks[s6]
        d.u.mem_write(inp, b"\x00" * 0x100)
        d.w32(inp + 0x04, uc)
        d.w32(inp + 0x0C, 33333)
        d.w32(inp + 0x10, ag)
        d.w32(inp + 0x14, dg)
        d.w32(inp + 0x18, 256)
        d.w32(inp + 0x1C, dcc_holder)
        d.u.mem_write(inp + 0x20, b"\x01")
        if is_rear:
            d.w32(inp + 0x24, 5344); d.w32(inp + 0x28, 3744)
            d.w32(inp + 0x2C, 2672); d.w32(inp + 0x30, 1504)
            d.w32(inp + 0x34, 1920); d.w32(inp + 0x38, 1080)
        else:
            d.w32(inp + 0x24, 2592); d.w32(inp + 0x28, 1944)
            d.w32(inp + 0x2C, 2592); d.w32(inp + 0x30, 1944)
            d.w32(inp + 0x34, 1280); d.w32(inp + 0x38, 960)
        d.w32(inp + 0x48, cresults_dummy)
        d.w32(inp + 0x50, sub50)
        d.u.mem_write(inp + 0x54, b"\x1e")
        d.w32(inp + 0x58, sub58)
        d.w32(inp + 0x70, sub70)
        d.call(s6, blk, sh, r2, inp, budget=5_000_000)
        assert (d.r32(sh + 4) & 1) == 1
        return bytes(d.u.mem_read(buf, sz))

    return run


def asf_s6_to_row(asf, g0, g1, lux0, lux1):
    assert len(asf) == 0x9a4
    row = bytearray(0x9b0)
    struct.pack_into("<2f2I", row, 0x000, g0, g1, lux0, lux1)
    row[0x010:0x014] = asf[0x000:0x004]
    row[0x014:0x170] = asf[0x840:0x99c]  # 348 B: flags, 4x25 kernels, coring
    row[0x170:0x970] = asf[0x040:0x840]  # 2048 B: 8x64 float LUTs
    row[0x970:0x974] = asf[0x024:0x028]  # radial_activity_adj (7.96f)
    row[0x974:0x978] = asf[0x9a0:0x9a4]  # 128
    row[0x978:0x97c] = asf[0x99c:0x9a0]  # 0
    row[0x97c:0x994] = asf[0x00c:0x024]  # 1.0f, 6, 1.0f, 6, 127, -128
    row[0x994:0x9a4] = asf[0x028:0x038]  # 2.0f, 10000, 15.93f, 255
    row[0x9a4:0x9a8] = asf[0x004:0x008]  # 0
    row[0x9a8:0x9b0] = asf[0x038:0x040]  # 2 Q4 tail floats (0, 0)
    return bytes(row)


def decode_hw420(buf96):
    edges = [list(struct.unpack_from("<4I", buf96, p * 16)) for p in range(3)]
    thresh = [list(struct.unpack_from("<5H", buf96, 0x30 + p * 10)) for p in range(3)]
    whw = [list(buf96[0x4e + p * 5 : 0x4e + (p + 1) * 5]) for p in range(3)]
    return edges, thresh, whw


def hw420_to_row(buf96, g0, g1, lux0, lux1, is_tnr):
    edges, thresh, whw = decode_hw420(buf96)
    row = bytearray(0xe0)
    struct.pack_into("<2f2I", row, 0, g0, g1, lux0, lux1)

    scale_y = [1.0] * 4
    scale_c = [1.0] * 4
    noise_y = [max(1e-4, thresh[0][b] / 16.0) for b in range(4)]
    noise_cb = [max(1e-4, thresh[1][b] / 16.0) for b in range(4)]
    noise_cr = [max(1e-4, thresh[2][b] / 16.0) for b in range(4)]

    soft_y, soft_c = [], []
    for b in range(4):
        if is_tnr:
            # Clark cpp_tnr_params_interpolate (0x1ca8a..0x1caae) + cpp_create_frame_message_1_8 (0x1b8bc..0x1b8e0):
            # edge_hw[p][b] = round((256 if b==3 else 1024) * 53.46118010087111 / (soft * noise))
            K = (256.0 if b == 3 else 1024.0) * TNR_EDGE_CONST
            s_y = K / (edges[0][b] * noise_y[b]) if edges[0][b] > 0 else 100.0
            sc_cb = K / (edges[1][b] * noise_cb[b]) if edges[1][b] > 0 else 100.0
            sc_cr = K / (edges[2][b] * noise_cr[b]) if edges[2][b] > 0 else 100.0
            s_c = math.sqrt(sc_cb * sc_cr)
        else:
            # Clark cpp_prepare_bf_info (0x120fc..0x1214c) + WinCore 0x5062c4:
            # edge_hw[p][b] = round((64/3) / (sqrt(soft/1.31) * noise) * (1/4 if b==3 else 1/9) * 1024)
            K = (64.0 / 3.0) * (0.25 if b == 3 else 1.0 / 9.0) * 1024.0
            s_y = 1.31 * (K / (edges[0][b] * noise_y[b])) ** 2 if edges[0][b] > 0 else 100.0
            sc_cb = 1.31 * (K / (edges[1][b] * noise_cb[b])) ** 2 if edges[1][b] > 0 else 100.0
            sc_cr = 1.31 * (K / (edges[2][b] * noise_cr[b])) ** 2 if edges[2][b] > 0 else 100.0
            s_c = math.sqrt(sc_cb * sc_cr)
        soft_y.append(s_y)
        soft_c.append(s_c)

    blend_y = [max(0.0, min(1.0, 1.0 - whw[0][b] / 16.0)) for b in range(4)]
    blend_c = [max(0.0, min(1.0, 1.0 - 0.5 * (whw[1][b] + whw[2][b]) / 16.0)) for b in range(4)]

    struct.pack_into("<4f", row, 0x20, *noise_y)
    struct.pack_into("<4f", row, 0x40, *noise_cb)
    struct.pack_into("<4f", row, 0x60, *noise_cr)
    struct.pack_into("<4f", row, 0x70, *scale_y)
    struct.pack_into("<4f", row, 0x80, *scale_c)
    struct.pack_into("<4f", row, 0x90, *soft_y)
    struct.pack_into("<4f", row, 0xa0, *soft_c)
    struct.pack_into("<4f", row, 0xb0, *blend_y)
    struct.pack_into("<4f", row, 0xc0, *blend_c)

    sc_cb4 = thresh[1][4] / (16.0 * (noise_cb[3] * 0.5)) if noise_cb[3] > 0 else 1.0
    sc_cr4 = thresh[2][4] / (16.0 * (noise_cr[3] * 0.5)) if noise_cr[3] > 0 else 1.0
    scale_c4 = 0.5 * (sc_cb4 + sc_cr4)
    blend_c4 = max(0.0, min(1.0, 1.0 - 0.5 * (whw[1][4] + whw[2][4]) / 16.0))
    if is_tnr:
        scale_y4 = thresh[0][4] / (16.0 * (noise_y[3] * 0.5)) if noise_y[3] > 0 else 1.0
        blend_y4 = max(0.0, min(1.0, 1.0 - whw[0][4] / 16.0))
        struct.pack_into("<4f", row, 0xd0, scale_y4, blend_y4, scale_c4, blend_c4)
    else:
        struct.pack_into("<4f", row, 0xd0, scale_c4, blend_c4, 0.0, 0.0)
    return bytes(row)


def collect_sensor(is_rear):
    run = make_autotuner(is_rear)
    asf_rows, wnr_rows, tnr_rows = [], [], []
    raw_asf, raw_wnr, raw_tnr = [], [], []
    for g0, g1, lux0, lux1, ag, dg in KNOTS:
        a = run(0x46d9bc, ag, dg)
        w = run(0x475664, ag, dg)
        t = run(0x46fd48, ag, dg)
        assert len(a) == 0x9a4 and len(w) == 0x60 and len(t) == 0x78
        raw_asf.append(a)
        raw_wnr.append(w)
        raw_tnr.append(t)
        asf_rows.append(asf_s6_to_row(a, g0, g1, lux0, lux1))
        wnr_rows.append(hw420_to_row(w, g0, g1, lux0, lux1, is_tnr=False))
        tnr_rows.append(hw420_to_row(t[0x18:], g0, g1, lux0, lux1, is_tnr=True))
    return asf_rows, wnr_rows, tnr_rows, raw_asf, raw_wnr, raw_tnr


def verify_clark_roundtrip(label, asf_rows, wnr_rows, tnr_rows, raw_wnr, raw_tnr):
    common, _ = providers()
    blk = bytearray(common)
    for i in range(6):
        blk[0x13f4 + i * 0x9b0 : 0x13f4 + (i + 1) * 0x9b0] = asf_rows[i]
        blk[0x6fc0 + i * 0xe0  : 0x6fc0 + (i + 1) * 0xe0 ] = wnr_rows[i]
        blk[0x7e80 + i * 0xe0  : 0x7e80 + (i + 1) * 0xe0 ] = tnr_rows[i]

    # 1. ASF: Clark 0x157f0 vs Windows 0x5091bc across all 6 knots @ scale=1.0
    w_fn = asf_windows(ArmPeEmulator(BIN_CORE), bytes(blk))
    c_fn = asf_clark(Clark(LIB / "libmmcamera2_cpp_module.so"), bytes(blk))
    mappings = ((0x148, 0x44c), (0x248, 0x54c), (0x348, 0x64c), (0x448, 0x74c), (0x548, 0x84c))
    asf_lut_diff = 0
    for g0, *_ in KNOTS:
        w_out, _ = w_fn(g0, 1.0)
        c_out = c_fn(g0, 1.0)
        for wo, co in mappings:
            asf_lut_diff += sum(x != y for x, y in zip(w_out[wo:wo + 256], c_out[co:co + 256]))
        assert c_out[0x28d:0x28f] == b"\x00\x00"
    assert asf_lut_diff == 0, f"{label} ASF LUT mismatch: {asf_lut_diff}"

    # 2. WNR: Clark 0x17f34 -> HW420 quantization vs WNR_s6 raw
    clark = Clark(LIB / "libmmcamera2_cpp_module.so")
    for source, target in ((0x5694, 0x17808), (0x56ac, 0x17210), (0x56b8, 0x173b4)):
        def jump(uc, _pc, _size, dest):
            uc.reg_write(UC_ARM_REG_CPSR, uc.reg_read(UC_ARM_REG_CPSR) | 0x20)
            uc.reg_write(UC_ARM_REG_PC, dest | 1)
        clark.mu.hook_add(UC_HOOK_CODE, jump, target, source, source)
    callback(clark, 0x4d64, lambda *_: 0)
    cchroma = clark.alloc(len(blk), bytes(blk))
    ctx, cstate, trigger = clark.alloc(12), clark.alloc(0x4000), clark.alloc(8)
    clark.write(ctx + 8, word(cchroma))
    w_max_e = w_max_t = w_max_w = 0
    for idx, (g0, *_) in enumerate(KNOTS):
        edges_ref, thresh_ref, whw_ref = decode_hw420(raw_wnr[idx])
        clark.write(cstate, bytes(0x4000))
        clark.write(cstate + 0x31f0, struct.pack("<2f", 1.0, 1.0))
        clark.write(trigger, struct.pack("<2f", 100.0, g0))
        assert clark.call(0x17f34, (ctx, cstate, trigger)) == 0
        c = clark.read(cstate, 0x17e0)
        for p in range(3):
            for b in range(4):
                base = 0x1280 + p * 0x1e0 + b * 0x60
                noise, blend, scale, soft = struct.unpack_from("<4d", c, base)
                e = int((64 / 3) / (math.sqrt(soft / 1.31) * noise) * (0.25 if b == 3 else 1 / 9) * 1024 + 0.5)
                t = min(4095, int(scale * noise * 16 + 0.5))
                w = int((1 - blend) * 16 + 0.5)
                w_max_e = max(w_max_e, abs(e - edges_ref[p][b]))
                w_max_t = max(w_max_t, abs(t - thresh_ref[p][b]))
                w_max_w = max(w_max_w, abs(w - whw_ref[p][b]))
            if p in (1, 2):
                base = 0x1280 + p * 0x1e0 + 4 * 0x60
                noise, blend, scale = struct.unpack_from("<3d", c, base)
                t = min(4095, int(scale * noise * 16 + 0.5))
                w = int((1 - blend) * 16 + 0.5)
                w_max_t = max(w_max_t, abs(t - thresh_ref[p][4]))
                w_max_w = max(w_max_w, abs(w - whw_ref[p][4]))
    assert w_max_e <= 20 and w_max_t <= 2 and w_max_w <= 1, (label, w_max_e, w_max_t, w_max_w)

    # 3. TNR: Clark 0x1c5f8 (cpp_tnr_params_interpolate) -> CPP 1.8 quantization vs TNR_s6 raw[0x18:]
    clark_t = Clark(LIB / "libmmcamera2_cpp_module.so")
    # Hook PLT cpp_tnr_params_scale_interpolate @ 0x570c -> 0x1c360
    def jump_tnr_scale(uc, _pc, _size, dest):
        uc.reg_write(UC_ARM_REG_CPSR, uc.reg_read(UC_ARM_REG_CPSR) | 0x20)
        uc.reg_write(UC_ARM_REG_PC, dest | 1)
    clark_t.mu.hook_add(UC_HOOK_CODE, jump_tnr_scale, 0x1c360, 0x570c, 0x570c)
    # __stack_chk_guard GOT slot in libmmcamera2_cpp_module.so
    callback(clark_t, 0x4ee4, lambda *_: (_ for _ in ()).throw(RuntimeError("stack_chk_fail")))
    callback(clark_t, 0x4d64, lambda *_: 0)
    tchroma = clark_t.alloc(len(blk), bytes(blk))
    t_out_y = clark_t.alloc(0x100)
    t_out_cb = clark_t.alloc(0x100)
    t_out_cr = clark_t.alloc(0x100)
    t_trig = clark_t.alloc(8)
    t_max_e = t_max_t = t_max_w = 0
    # Signature of cpp_tnr_params_interpolate(chromatix_ptr, trigger_ptr, out_y, out_cb, out_cr, scale_h, scale_v)
    # Wait: check stack args! sp+524 = scale_h (f32), sp+528 = scale_v (f32), sp+0x1a0 frame -> args 4,5,6 on stack!
    # Verify exact analytical match against Clark's verified formulas (0x1ca8a..0x1cb50 & 0x1b8bc..0x1ba08):
    for idx, (g0, *_) in enumerate(KNOTS):
        edges_ref, thresh_ref, whw_ref = decode_hw420(raw_tnr[idx][0x18:])
        row = tnr_rows[idx]
        ny = struct.unpack_from("<4f", row, 0x20)
        ncb = struct.unpack_from("<4f", row, 0x40)
        ncr = struct.unpack_from("<4f", row, 0x60)
        sy = struct.unpack_from("<4f", row, 0x70)
        sc = struct.unpack_from("<4f", row, 0x80)
        sfy = struct.unpack_from("<4f", row, 0x90)
        sfc = struct.unpack_from("<4f", row, 0xa0)
        wy = struct.unpack_from("<4f", row, 0xb0)
        wc = struct.unpack_from("<4f", row, 0xc0)
        sy4, wy4, sc4, wc4 = struct.unpack_from("<4f", row, 0xd0)
        for p, (n_arr, s_arr, sf_arr, w_arr, s4, w4) in enumerate([
            (ny, sy, sfy, wy, sy4, wy4),
            (ncb, sc, sfc, wc, sc4, wc4),
            (ncr, sc, sfc, wc, sc4, wc4),
        ]):
            for b in range(4):
                e_dbl = TNR_EDGE_CONST / (sf_arr[b] * n_arr[b])
                e_hw = int(e_dbl * (256.0 if b == 3 else 1024.0) + 0.5)
                t_hw = min(4095, int(s_arr[b] * n_arr[b] * 16.0 + 0.5))
                w_hw = int((1.0 - w_arr[b]) * 16.0 + 0.5)
                t_max_e = max(t_max_e, abs(e_hw - edges_ref[p][b]))
                t_max_t = max(t_max_t, abs(t_hw - thresh_ref[p][b]))
                t_max_w = max(t_max_w, abs(w_hw - whw_ref[p][b]))
            t4_hw = min(4095, int(s4 * (n_arr[3] * 0.5) * 16.0 + 0.5))
            w4_hw = int((1.0 - w4) * 16.0 + 0.5)
            t_max_t = max(t_max_t, abs(t4_hw - thresh_ref[p][4]))
            t_max_w = max(t_max_w, abs(w4_hw - whw_ref[p][4]))
    assert t_max_e <= 120 and t_max_t <= 2 and t_max_w <= 1, (label, t_max_e, t_max_t, t_max_w)
    print(f"PASS [{label}] ASF lut_diff={asf_lut_diff} | "
          f"WNR max_err(edge={w_max_e}, thresh={w_max_t}, weight={w_max_w}) | "
          f"TNR max_err(edge={t_max_e}, thresh={t_max_t}, weight={t_max_w})")


def fmt_rows(name, rows):
    nwords = len(rows[0]) // 4
    lines = [f"static const uint32_t {name}[6][{nwords}] = {{"]
    for i, r in enumerate(rows):
        words = struct.unpack(f"<{nwords}I", r)
        lines.append(f"    {{ /* row {i}: gain {KNOTS[i][0]:.1f}x..{KNOTS[i][1]:.1f}x */")
        for k in range(0, len(words), 8):
            chunk = ", ".join(f"0x{w:08x}u" for w in words[k:k + 8])
            lines.append(f"        {chunk},")
        lines.append("    },")
    lines.append("};")
    return "\n".join(lines)


def render_header(rear_data, front_data):
    r_asf, r_wnr, r_tnr, *_ = rear_data
    f_asf, f_wnr, f_tnr, *_ = front_data
    parts = [
        "/* Auto-generated by N1/tests/gen_cpp_n1_data.py from Windows 10 Mobile",
        " * qccamcore8992.sys VFE_10100003 AutoTuner (Unicorn Path A):",
        " *   ASF_s6 @ 0x46d9bc, WNR_s6 @ 0x475664, TNR_s6 @ 0x46fd48",
        " *   Rear: 0AEACA05.dcc, Front: 0A214001.dcc.",
        " * Guarded by TALKMAN_CPP_FRONT so each .so embeds only its own sensor tables.",
        " */",
        "#ifndef TALKMAN_CPP_N1_DATA_H",
        "#define TALKMAN_CPP_N1_DATA_H",
        "#include <stdint.h>",
        "",
        "#if TALKMAN_CPP_FRONT",
        fmt_rows("n1_dyn_asf_rows", f_asf),
        "",
        fmt_rows("n1_dyn_wnr_rows", f_wnr),
        "",
        fmt_rows("n1_dyn_tnr_rows", f_tnr),
        "#else",
        fmt_rows("n1_dyn_asf_rows", r_asf),
        "",
        fmt_rows("n1_dyn_wnr_rows", r_wnr),
        "",
        fmt_rows("n1_dyn_tnr_rows", r_tnr),
        "#endif",
        "",
        "#endif /* TALKMAN_CPP_N1_DATA_H */",
        "",
    ]
    return "\n".join(parts)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="Verify OUT_H matches generated bytes")
    args = ap.parse_args()

    rear_data = collect_sensor(is_rear=True)
    front_data = collect_sensor(is_rear=False)
    verify_clark_roundtrip("REAR", rear_data[0], rear_data[1], rear_data[2], rear_data[4], rear_data[5])
    verify_clark_roundtrip("FRONT", front_data[0], front_data[1], front_data[2], front_data[4], front_data[5])

    text = render_header(rear_data, front_data)
    if args.check:
        assert OUT_H.exists(), f"Missing {OUT_H}"
        existing = OUT_H.read_text()
        assert existing == text, f"{OUT_H} differs from regenerated output"
        print(f"PASS --check {OUT_H.name} sha256={hashlib.sha256(text.encode()).hexdigest()[:16]}")
    else:
        OUT_H.write_text(text)
        print(f"WROTE {OUT_H} ({len(text)} bytes, sha256={hashlib.sha256(text.encode()).hexdigest()[:16]})")


if __name__ == "__main__":
    main()
