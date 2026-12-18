#!/usr/bin/env python3
"""Host-C vs ARM32 Unicorn verification for the RE16 PDAF port:
  [P1] Synthetic 16x12 PD frame decode + defocus in BOTH orientations (pdaforient=1 HW
       0x0101=0x03 vs pdaforient=2 SW 180-deg+negate) vs Unicorn emulation of
       qccamrearsensor:0x40ec80 + LumiaDeviceMFT:0x1003d32c (full 8x6 bilinear) +
       LumiaDeviceMFT:0x10032514 (192-cell column-major Q13->DAC export).
  [P2] Full defocus->DAC consumer qccamcore:0x4f1dd4 (conf>=230, min defocus,
       target=dac-min_defocus, ring age-out when 0 confident cells) vs host af_pdaf.h
       (pdafwin=1 unclamped targets, FULL_WIN_5344/4992 crop offsets & bounds).
  [P3] Register tables (pdaf_sensor_regs.h compiled with host cc) vs real Windows
       0AEACA05.dcc, real Clark libmmcamera_mot_imx230.so, and Unicorn-emulated
       qccamrearsensor:0x411064 (0x0101=0x03 write).
"""
import json
import struct
import sys
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "camera-re16-20261211/v2/tests"))
sys.path.insert(0, str(WORK / "camera-re-20261129/r01"))

from unicorn.arm_const import UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2
from pe_unicorn_v2 import (
    ArmPeEmulator, BIN_CORE, BIN_REAR, BIN_MFT, CAM, run_host_c,
)
from decode import DCC, parse_dcc

NVM_PATH = WORK / "camera-resume-20261104/nvm/original-parsed-nvm.bin"
CLARK_SO = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_mot_imx230.so"


def load_owner_slopes():
    nvm = NVM_PATH.read_bytes()
    cnt = struct.unpack_from("<H", nvm, 0x80)[0]
    dir_off = struct.unpack_from("<H", nvm, 0xB6)[0]
    for i in range(cnt):
        e = dir_off + 8 * i
        off, typ, sz, _ = struct.unpack_from("<HHHH", nvm, e)
        if typ == 1 and sz == 96:
            return list(struct.unpack_from(">48H", nvm, e + off))
    raise RuntimeError("type-1 slopes not found in owner NVM")


def encode_cell(conf, phase):
    code = phase & 0x3FF
    p1 = (code >> 2) & 0xFF
    p2 = ((code & 3) << 6) | 0x15
    return bytes([conf & 0xFF, p1, p2, 0x55])


def make_synthetic_win_grid():
    """16x12 synthetic PD grid in Windows (0x0101=0x03) orientation, with asymmetric
    phases across quadrants, boundary values (+480, -480, 0), and invalid -512 cells."""
    cells = []
    for r in range(12):
        for c in range(16):
            idx = r * 16 + c
            if idx in (0, 17, 95, 191):
                cells.append((0, -512))
            elif idx == 1:
                cells.append((255, 480))
            elif idx == 2:
                cells.append((250, -480))
            elif idx == 3:
                cells.append((230, 0))
            else:
                # Asymmetric spatial gradient so any 180-deg mismatch is immediately exposed
                phase = ((c * 29 - r * 37 + 113) % 701) - 350
                conf = 200 + ((c * 13 + r * 7) % 56)
                cells.append((conf, phase))
    return cells


def test_p1_synthetic_orientations_vs_unicorn():
    slopes = load_owner_slopes()
    win_cells = make_synthetic_win_grid()

    # Build Windows 0x0101=0x03 compact (772B) and RAW10 (965B) buffers
    win_compact = bytearray(b"\x00\x15\x55\x55")
    for conf, ph in win_cells:
        win_compact.extend(encode_cell(conf, ph))
    win_raw10 = bytearray()
    for i in range(0, len(win_compact), 4):
        win_raw10.extend(win_compact[i:i + 4])
        win_raw10.append(0x55)

    # Build the physically identical scene captured with unflipped sensor (0x0101=0x00):
    # cell (c, r) in 0x0101=0x00 sees Windows cell (15-c, 11-r) with negated phase!
    unflipped_compact = bytearray(b"\x00\x15\x55\x55")
    for r in range(12):
        for c in range(16):
            conf, ph = win_cells[(11 - r) * 16 + (15 - c)]
            ph_unflipped = -512 if ph == -512 else -ph
            unflipped_compact.extend(encode_cell(conf, ph_unflipped))

    # 1. Emulate qccamrearsensor:0x40ec80 on RAW10 -> compact
    emu_r = ArmPeEmulator(BIN_REAR)
    emu_r.hook_fn(0x0041F458, lambda uc: None)
    chip = emu_r.alloc(0x200)
    emu_r.write(chip + 0x164, struct.pack("<H", 0xEACA))
    emu_r.write(chip + 0x16D, b"\x0a")
    emu_r.write_u32(0x83B3AC, chip)
    src = emu_r.alloc(len(win_raw10), bytes(win_raw10))
    dst = emu_r.alloc(772)
    desc = emu_r.alloc(16)
    emu_r.write_u32(0x83A8F0, 772)
    emu_r.write_u32(0x83A8F4, dst)
    emu_r.write_u32(0x831F54, 0)
    assert emu_r.call(0x0040EC80, args=(src, desc)) == 0
    assert emu_r.read(dst, 772) == bytes(win_compact)

    # 2. Emulate LumiaDeviceMFT:0x1003d32c (full Sony 8x6 bilinear interpolation)
    #    for ALL 192 cells on the full-sensor grid (x0=112, y0=88, dx=320, dy=320),
    #    using the owner's real 48 BE U16 slopes!
    emu_m = ArmPeEmulator(BIN_MFT)
    slopes_p = emu_m.alloc(48 * 4, struct.pack("<48i", *slopes))
    offsets_p = emu_m.alloc(48 * 4, b"\x00" * (48 * 4))
    kx_p = emu_m.alloc(8 * 2, struct.pack("<8H", *[432 + 640 * i for i in range(8)]))
    ky_p = emu_m.alloc(6 * 2, struct.pack("<6H", *[408 + 640 * j for j in range(6)]))
    ctx = emu_m.alloc(0x50)
    out_q13 = emu_m.alloc(4)

    unicorn_defocus_colmajor = []
    unicorn_conf_colmajor = []
    for col in range(16):
        for row in range(12):
            conf, ph = win_cells[row * 16 + col]
            unicorn_conf_colmajor.append(conf)
            if ph == -512:
                unicorn_defocus_colmajor.append(0)
                continue
            l = 112 + col * 320
            r_x = l + 320
            t = 88 + row * 320
            b_y = t + 320
            # Sony struct layout (verified from 0x10032514 & 0x1003d32c):
            # +0:phase, +4:conf, +8:img_w, +a:img_h, +c:l, +e:t, +10:r, +12:b,
            # +14:nx(8), +16:ny(6), +18:slopes*, +1c:offsets*, +20:kx*, +24:ky*, +28:scale(2304)
            emu_m.write(ctx, struct.pack(
                "<iIHHHHHH HH IIIII",
                ph, conf, 5344, 4016, l, t, r_x, b_y,
                8, 6, slopes_p, offsets_p, kx_p, ky_p, 2304
            ))
            emu_m.call(0x1003D32C, args=(ctx, out_q13))
            raw_val = emu_m.read_i32(out_q13)
            # LumiaDeviceMFT:0x100326c4: asrs r2, r4, #0xd
            unicorn_defocus_colmajor.append(raw_val >> 13)

    # 3. Compile our actual af_pdaf.h on host with cc and compare:
    #    (a) win_compact decoded with sw_flip180=0 (pdaforient=1 HW 0x0101=0x03)
    #    (b) unflipped_compact decoded with sw_flip180=1 (pdaforient=2 SW flip+negate)
    #    BOTH must match Unicorn 0x1003d32c + asrs #13 BIT-FOR-BIT across all 192 cells!
    c_src = f"""
#include <stdio.h>
#include <stdint.h>
#include "af_pdaf.h"
static const uint16_t slopes[48] = {{{",".join(str(s) for s in slopes)}}};
static const uint8_t win_buf[772] = {{{",".join(str(b) for b in win_compact)}}};
static const uint8_t unf_buf[772] = {{{",".join(str(b) for b in unflipped_compact)}}};
int main(void) {{
    struct af_pd_grid g_win, g_unf;
    struct af_pd_vectors v_hw, v_sw, v_wrong;
    if (af_pd_decode(&g_win, win_buf, sizeof(win_buf))) return 1;
    if (af_pd_decode(&g_unf, unf_buf, sizeof(unf_buf))) return 2;
    af_pd_windows_vectors_orient(&v_hw, &g_win, slopes, AF_PD_LAYOUT_FULL, 0);
    af_pd_windows_vectors_orient(&v_sw, &g_unf, slopes, AF_PD_LAYOUT_FULL, 1);
    af_pd_windows_vectors_orient(&v_wrong, &g_unf, slopes, AF_PD_LAYOUT_FULL, 0);
    int diff_sw_hw = 0, diff_wrong = 0;
    for (int i = 0; i < AF_PD_CELLS; ++i) {{
        if (v_hw.defocus[i] != v_sw.defocus[i] || v_hw.confidence[i] != v_sw.confidence[i])
            ++diff_sw_hw;
        if (v_hw.defocus[i] != v_wrong.defocus[i])
            ++diff_wrong;
        printf("%d %u\\n", v_hw.defocus[i], v_hw.confidence[i]);
    }}
    fprintf(stderr, "diff_sw_hw=%d diff_wrong=%d\\n", diff_sw_hw, diff_wrong);
    if (diff_sw_hw != 0 || diff_wrong < 150) return 3;
    return 0;
}}
"""
    out = run_host_c(c_src, include_dirs=[CAM / "windows_af", CAM / "sensors/imx230_long_exposure"])
    lines = out.strip().splitlines()
    assert len(lines) == 192
    for i, line in enumerate(lines):
        d_c, c_c = map(int, line.split())
        assert d_c == unicorn_defocus_colmajor[i], f"cell {i}: host={d_c} vs unicorn={unicorn_defocus_colmajor[i]}"
        assert c_c == unicorn_conf_colmajor[i], f"cell {i}: conf host={c_c} vs unicorn={unicorn_conf_colmajor[i]}"
    print("PASS [P1] 192/192 cells bit-exact: Unicorn 0x40ec80 + 0x1003d32c (8x6 bilinear) == host af_pdaf.h (pdaforient=1 HW & pdaforient=2 SW)")


def test_p2_nips_consumer_and_pdafwin_vs_unicorn():
    """Emulate qccamcore:0x4f1dd4 (nips_pdaf_consumer) vs host af_pdaf.h pdafwin=1."""
    emu = ArmPeEmulator(BIN_CORE)

    # Mock vtable for NIPS ring/vector containers: [0]=count, [8]=at(this, idx)
    def cb_count(uc):
        r0 = uc.reg_read(UC_ARM_REG_R0)
        uc.reg_write(UC_ARM_REG_R0, emu.read_u32(r0 + 8))

    def cb_at(uc):
        r0 = uc.reg_read(UC_ARM_REG_R0)
        idx = uc.reg_read(UC_ARM_REG_R1)
        base = emu.read_u32(r0 + 0x10)
        uc.reg_write(UC_ARM_REG_R0, base + idx * 4)

    vtable = emu.alloc(0x10)
    emu.write_u32(vtable + 0, emu.make_thumb_stub(cb_count))
    emu.write_u32(vtable + 8, emu.make_thumb_stub(cb_at))
    emu.hook_fn(0x004B4EB0, lambda uc: None)
    emu.hook_fn(0x004B4F1C, lambda uc: None)

    def make_vec(values):
        buf = emu.alloc(max(len(values), 16) * 4, struct.pack(f"<{len(values)}i", *values))
        obj = emu.alloc(0x18, struct.pack("<IIIII", vtable, len(values), len(values), 0, buf))
        return obj, buf

    # Case A: physical=700, one confident cell has defocus=+150 -> target=550 (< lens_min 621).
    # Windows 0x4f1dd4 keeps it and writes target=550 (later clamped by 0x4e5f48).
    defocus_vals = [0] * 192
    conf_vals = [0] * 192
    defocus_vals[10] = 150
    conf_vals[10] = 240
    defocus_vals[20] = -40
    conf_vals[20] = 229  # below 230 threshold!

    def_vec, _ = make_vec(defocus_vals)
    conf_vec, _ = make_vec(conf_vals)
    target_ring_buf = emu.alloc(8 * 4)
    target_ring = emu.alloc(0x18, struct.pack("<IIIII", vtable, 4, 0, 0, target_ring_buf))
    def_ring_buf = emu.alloc(8 * 4)
    def_ring = emu.alloc(0x18, struct.pack("<IIIII", vtable, 4, 0, 0, def_ring_buf))

    consumer = emu.alloc(0x24)
    emu.write(consumer, struct.pack("<IIBB2xIB3xII", 0, 0, 1, 1, 0, 0, target_ring, def_ring))
    pkt = emu.alloc(0x10, struct.pack("<IIII", 16, 12, def_vec, conf_vec))

    emu.call(0x004F1DD4, args=(consumer, pkt, 700))
    assert emu.read(consumer + 0x10, 1) == b"\x01"
    assert emu.read_i32(consumer + 0x0C) == 150
    assert emu.read_u32(target_ring + 8) == 1
    head = emu.read_u32(target_ring + 0x0C)
    assert emu.read_i32(target_ring_buf + head * 4) == 550  # 700 - 150 (unclamped!)

    # Case B: next frame has 0 cells >= 230 -> Windows 0x4f1dd4 ages out ring (count 1 -> 0)!
    conf_zero_vec, _ = make_vec([100] * 192)
    pkt_empty = emu.alloc(0x10, struct.pack("<IIII", 16, 12, def_vec, conf_zero_vec))
    emu.call(0x004F1DD4, args=(consumer, pkt_empty, 700))
    assert emu.read(consumer + 0x10, 1) == b"\x00"
    assert emu.read_u32(target_ring + 8) == 0, "Windows 0x4f1dd4 must decrement ring count on empty frame"

    # Verify host af_pdaf.h matches:
    # - pdafwin=0 drops cell 10 (target 550 < 621) -> usable=0
    # - pdafwin=1 keeps cell 10 -> usable=1, minDefocus=150, target=550
    # - FULL_WIN_5344 adds (0, +136) and rejects row 11 (only 11 rows fit in 3744)
    # - FULL_WIN_4992 adds (+176, +136) and rejects col 15 and row 11 (15x11 fit in 4992x3744)
    slopes = load_owner_slopes()
    c_src = f"""
#include <assert.h>
#include <stdio.h>
#include "af_pdaf.h"
static const uint16_t slopes[48] = {{{",".join(str(s) for s in slopes)}}};
int main(void) {{
    struct af_pd_grid g = {{0}};
    for (int i = 0; i < AF_PD_CELLS; ++i) g.cells[i].phase = -512;
    /* Place cell at col=0, row=10 (column-major index 10): phase=+135 -> defocus~+150 */
    g.cells[10 * 16 + 0] = (struct af_pd_cell){{.phase = 135, .confidence = 240}};
    g.cells[8 * 16 + 1]  = (struct af_pd_cell){{.phase = -36, .confidence = 229}};
    struct af_pd_vectors v0, v1;
    af_pd_windows_vectors_orient(&v0, &g, slopes, AF_PD_LAYOUT_FULL, 0);
    v1 = v0;
    unsigned u_legacy = af_pd_limit_vectors_ex(&v0, &g, 700, AF_PD_LAYOUT_FULL, 0, 0);
    unsigned u_win    = af_pd_limit_vectors_ex(&v1, &g, 700, AF_PD_LAYOUT_FULL, 0, 1);
    assert(v1.defocus[10] > 100);
    assert(700 - v1.defocus[10] < (int)talkman_af_lens_min());
    assert(u_legacy == 0);
    assert(u_win == 1 && v1.confidence[10] == 240 && v1.confidence[12 + 8] == 229);

    /* FULL_WIN_5344 & FULL_WIN_4992 geometry checks */
    assert(af_pd_rdi_layout_win(5344, 4016) == AF_PD_LAYOUT_FULL);
    assert(af_pd_rdi_layout_win(5344, 3744) == AF_PD_LAYOUT_FULL_WIN_5344);
    assert(af_pd_rdi_layout_win(4992, 3744) == AF_PD_LAYOUT_FULL_WIN_4992);
    assert(af_pd_window_valid(15, 10, AF_PD_LAYOUT_FULL_WIN_5344) == 1);
    assert(af_pd_window_valid(0,  11, AF_PD_LAYOUT_FULL_WIN_5344) == 0);
    assert(af_pd_window_valid(14, 10, AF_PD_LAYOUT_FULL_WIN_4992) == 1);
    assert(af_pd_window_valid(15, 10, AF_PD_LAYOUT_FULL_WIN_4992) == 0);
    assert(af_pd_window_valid(0,  11, AF_PD_LAYOUT_FULL_WIN_4992) == 0);
    int x, y;
    af_pd_window_center(0, 0, AF_PD_LAYOUT_FULL_WIN_5344, &x, &y);
    assert(x == 272 && y == 136 + 88 + 160);
    af_pd_window_center(0, 0, AF_PD_LAYOUT_FULL_WIN_4992, &x, &y);
    assert(x == 176 + 112 + 160 && y == 136 + 88 + 160);
    puts("HOST_P2_OK");
    return 0;
}}
"""
    out = run_host_c(c_src, include_dirs=[CAM / "windows_af", CAM / "sensors/imx230_long_exposure"])
    assert "HOST_P2_OK" in out
    print("PASS [P2] qccamcore:0x4f1dd4 (unclamped target + ring age-out) & FULL_WIN_5344/4992 crop offsets verified")


def test_p3_register_tables_vs_dcc_and_unicorn():
    """Verify pdaf_sensor_regs.h compiled on host against real Windows 0AEACA05.dcc,
    real Clark libmmcamera_mot_imx230.so tables, and Unicorn qccamrearsensor:0x411064."""
    # 1. Emulate qccamrearsensor:0x411064 first 0x0101 write branch to confirm 0x0101=0x03
    emu_r = ArmPeEmulator(BIN_REAR)
    written_regs = []
    emu_r.hook_fn(0x0041F458, lambda uc: None)
    def hook_write8(uc):
        reg = uc.reg_read(UC_ARM_REG_R1) & 0xFFFF
        val = uc.reg_read(UC_ARM_REG_R2) & 0xFF
        written_regs.append((reg, val))
        uc.reg_write(UC_ARM_REG_R0, 0)
    def hook_write16(uc):
        reg = uc.reg_read(UC_ARM_REG_R1) & 0xFFFF
        val = uc.reg_read(UC_ARM_REG_R2) & 0xFFFF
        written_regs.append((reg, val))
        uc.reg_write(UC_ARM_REG_R0, 0)
    emu_r.hook_fn(0x0040F0CC, hook_write8)
    emu_r.hook_fn(0x0040F138, hook_write16)

    # Set up globals for 0x411064:
    # r4 = 0x831ecc (from literal 0x4112dc), [r4+0xa0] -> cfg ptr, [cfg+0x3c] = 3 (FlipMirror=1)
    r4_base = emu_r.read_u32(0x004112DC)
    cfg = emu_r.alloc(0x100)
    emu_r.write_u32(cfg + 0x3C, 3)  # Mirror=1 | Flip=1
    emu_r.write_u32(r4_base + 0xA0, cfg)
    emu_r.write(r4_base + 0x22, b"\x00")  # previous orient = 0 -> triggers 0x0101 write!
    chip = emu_r.alloc(0x200)
    emu_r.write_u32(0x83B3AC, chip)
    emu_r.write_u32(0x831ED0, 0)
    emu_r.call(0x00411064)
    assert (0x0101, 0x03) in written_regs, f"expected (0x0101, 0x03) in {written_regs}"

    # 2. Extract real Windows block 0 & Clark init[0..1], mode[0,2,5]
    blocks = parse_dcc((DCC / "0AEACA05.dcc").read_bytes())
    _, d0 = blocks[0]
    w_init = dict(struct.unpack_from(">HB", d0, i) for i in range(0, len(d0) - 3, 3))
    raw = CLARK_SO.read_bytes()
    def clark_rows(desc):
        ptr, cnt, at, dt, dly = struct.unpack_from("<IH2xIIH", raw, desc)
        st = ptr - 0x1000
        return [struct.unpack_from("<HH", raw, st + 8 * i) for i in range(cnt)]

    c_init0 = clark_rows(0x5AC0)
    c_init1 = clark_rows(0x5AC0 + 20)
    c_mode0 = clark_rows(0x5B8C)
    c_mode2 = clark_rows(0x5B8C + 2 * 20)
    c_mode5 = clark_rows(0x5B8C + 5 * 20)

    def fmt_arr(name, rows):
        elems = ",".join(f"{{{a},{v},0}}" for a, v in rows)
        return f"static const struct ducati_reg {name}[{len(rows)}] = {{{elems}}};"

    # Compile host test (note clark_sensor_abi.h has 32-bit pointer static_asserts, so compile
    # pdaf_sensor_regs.h with a minimal host-compatible ducati_reg/ducati_setting definition!)
    c_src = f"""
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include <stdint.h>
#define DUCATI_CLARK_ABI_H
struct ducati_reg {{ uint16_t address, value; uint32_t delay; }};
struct ducati_setting {{
    struct ducati_reg *regs;
    uint16_t size, padding;
    uint32_t addr_type, data_type;
    uint16_t delay, padding2;
}};
#include "pdaf_sensor_regs.h"
{fmt_arr("c_init0", c_init0)}
{fmt_arr("c_init1", c_init1)}
{fmt_arr("c_mode0", c_mode0)}
{fmt_arr("c_mode2", c_mode2)}
{fmt_arr("c_mode5", c_mode5)}
int main(void) {{
    struct ducati_reg buf0[400], buf1[32], bufm[256];
    /* Test init[0] with pdafdccregs=1 + pdaforient=1 */
    memcpy(buf0, c_init0, sizeof(c_init0));
    struct ducati_setting s0 = {{buf0, {len(c_init0)}, 0, 2, 1, 0, 0}};
    unsigned added = 0;
    assert(talkman_pdaf_apply_init0(&s0, 400, 1, 1, &added) == 0);
    assert(added == 16);
    assert(talkman_pdaf_find_reg(&s0, 0x0101) == 0x03);
    for (unsigned i = 0; i < TALKMAN_PDAF_DCC_BLOCK0_COUNT; ++i) {{
        printf("INIT0 0x%04x 0x%02x\\n",
               talkman_pdaf_dcc_block0_regs[i].address,
               talkman_pdaf_find_reg(&s0, talkman_pdaf_dcc_block0_regs[i].address));
    }}

    /* Test init[1] with pdafnoclarkregs=1 */
    struct ducati_setting s1 = {{(struct ducati_reg *)c_init1, {len(c_init1)}, 0, 2, 1, 0, 0}};
    uint16_t new_sz = 0;
    unsigned skipped = 0;
    assert(talkman_pdaf_filter_init1(buf1, 32, &s1, &new_sz, &skipped) == 0);
    assert(skipped == 7 && new_sz == {len(c_init1)} - 7);
    struct ducati_setting s1_new = {{buf1, new_sz, 0, 2, 1, 0, 0}};
    /* All 7 Clark-only regs must be gone */
    const uint16_t gone[7] = {{0x31a4,0x31a5,0x31a6,0x31a7,0x31ac,0x31ad,0x31ae}};
    for (int i = 0; i < 7; ++i) assert(talkman_pdaf_find_reg(&s1_new, gone[i]) == -1);
    /* Windows-matching PDAF regs in init[1] must stay intact */
    assert(talkman_pdaf_find_reg(&s1_new, 0x3198) == 0x0f);
    assert(talkman_pdaf_find_reg(&s1_new, 0x31a0) == 0x04);
    assert(talkman_pdaf_find_reg(&s1_new, 0x31a3) == 0x01);
    assert(talkman_pdaf_find_reg(&s1_new, 0x31a8) == 0x18);
    assert(talkman_pdaf_find_reg(&s1_new, 0x31b0) == 0x00);

    /* Test mode[0] & mode[2] override Clark 3000=74/3001=00/3013=01 -> 64/01/00 + 6914=01 + 0101=03 */
    const struct ducati_reg *modes[2] = {{c_mode0, c_mode2}};
    const uint16_t sizes[2] = {{{len(c_mode0)}, {len(c_mode2)}}};
    for (int m = 0; m < 2; ++m) {{
        memcpy(bufm, modes[m], sizes[m] * sizeof(bufm[0]));
        struct ducati_setting sm = {{bufm, sizes[m], 0, 2, 1, 0, 0}};
        assert(talkman_pdaf_find_reg(&sm, 0x3000) == 0x74);
        assert(talkman_pdaf_find_reg(&sm, 0x3001) == 0x00);
        assert(!talkman_pdaf_mode_already_patched(&sm, 1, 1));
        assert(talkman_pdaf_apply_mode_regs(&sm, 256, 1, 1) == 0);
        assert(talkman_pdaf_mode_already_patched(&sm, 1, 1));
        assert(talkman_pdaf_find_reg(&sm, 0x3000) == 0x64);
        assert(talkman_pdaf_find_reg(&sm, 0x3001) == 0x01);
        assert(talkman_pdaf_find_reg(&sm, 0x3013) == 0x00);
        assert(talkman_pdaf_find_reg(&sm, 0x6914) == 0x01);
        assert(talkman_pdaf_find_reg(&sm, 0x0101) == 0x03);
    }}

    /* HDR mode[5] has 0x3000=0x65 and must be detected as HDR */
    struct ducati_setting sm5 = {{(struct ducati_reg *)c_mode5, {len(c_mode5)}, 0, 2, 1, 0, 0}};
    assert(talkman_pdaf_find_reg(&sm5, 0x3000) == 0x65);

    /* Property parser checks */
    assert(talkman_pdaf_parse_orient("0") == TALKMAN_PDAF_ORIENT_OFF);
    assert(talkman_pdaf_parse_orient("1") == TALKMAN_PDAF_ORIENT_HW);
    assert(talkman_pdaf_parse_orient("2") == TALKMAN_PDAF_ORIENT_SW);
    assert(talkman_pdaf_parse_orient("10") == TALKMAN_PDAF_ORIENT_OFF);
    assert(talkman_pdaf_parse_orient("") == TALKMAN_PDAF_ORIENT_OFF);
    puts("HOST_P3_OK");
    return 0;
}}
"""
    out = run_host_c(c_src, include_dirs=[CAM / "sensors/imx230_long_exposure"])
    assert "HOST_P3_OK" in out
    checked = 0
    for line in out.strip().splitlines():
        if line.startswith("INIT0 "):
            _, a_s, v_s = line.split()
            addr, val = int(a_s, 16), int(v_s, 16)
            assert w_init[addr] == val, f"0x{addr:04x}: host=0x{val:02x} vs DCC=0x{w_init[addr]:02x}"
            checked += 1
    assert checked == 16
    print(f"PASS [P3] 16/16 DCC block-0 regs + 7/7 Clark-only skips + Unicorn 0x411064 (0x0101=0x03) verified")


if __name__ == "__main__":
    test_p1_synthetic_orientations_vs_unicorn()
    test_p2_nips_consumer_and_pdafwin_vs_unicorn()
    test_p3_register_tables_vs_dcc_and_unicorn()
    print("ALL RE16 PDAF HOST+UNICORN TESTS PASSED")
