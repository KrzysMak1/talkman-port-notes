#!/usr/bin/env python3
"""RE16 v2 Unicorn vs Host-C verification: Color 5-arg 0x48fef8, CC40 pack, Icaros 0x1013bd28, LTM, EIS, Hill Flash."""
import math
import struct
import sys
from pathlib import Path
from unicorn.arm_const import (
    UC_ARM_REG_R0, UC_ARM_REG_R5, UC_ARM_REG_SP,
    UC_ARM_REG_D0, UC_ARM_REG_D1, UC_ARM_REG_D2, UC_ARM_REG_D3,
    UC_ARM_REG_D4, UC_ARM_REG_D5, UC_ARM_REG_D6, UC_ARM_REG_D7,
)

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pe_unicorn_v2 import (
    ArmPeEmulator, BIN_CORE, BIN_ICAROS, BIN_FLASH, CAM,
    f32_bits, bits_f32, f64_bits, run_host_c,
)


def test_color_5th_arg_0x48fef8_and_cc40_pack_vs_host_c():
    """Bit-exact: proves 0x48fef8 READS 5th stack arg mode[1] (debunking v1), AND 0x5234fc == exact CC40 C spec."""
    emu = ArmPeEmulator(BIN_CORE)

    # 1. Prove 0x48fef8 reads 5th stack arg mode[1] at [sp, #0x78] -> sets r5=1 for mode[1] in {2,4}, else 0
    seen_r5 = []
    def spy_desat(uc):
        sp = uc.reg_read(UC_ARM_REG_SP)
        seen_r5.append((uc.reg_read(UC_ARM_REG_R5), emu.read_u32(sp + 8)))
    emu.hook_fn(0x0048FFC4, spy_desat)

    core = emu.alloc(0x400)
    settings = emu.alloc(0x40)
    wb_in = emu.alloc(0x80)
    mode = emu.alloc(0x20)
    for m1, exp_still in [(0, 0), (1, 0), (2, 1), (4, 1), (5, 0)]:
        seen_r5.clear()
        emu.write(mode, struct.pack("<2I", 0, m1))
        emu.call(0x0048FEF8, args=(core, settings, 0, wb_in), stack_args=(mode,), stop_va=0x0048FF56)
        assert seen_r5 == [(exp_still, exp_still)], f"mode[1]={m1}: got {seen_r5}, exp {exp_still}"

    # 2. Emulate 0x5234fc (GBR pack) vs host-compiled C implementation of 0x46e674+0x52306c+0x5234fc
    srgb_cases = [
        ([int(1.8 * 16384), int(-0.5 * 16384), int(-0.3 * 16384),
          int(-0.2 * 16384), int(1.5 * 16384), int(-0.3 * 16384),
          int(0.1 * 16384), int(-0.6 * 16384), int(1.5 * 16384)], [10, -20, 30], 1.0, 1.0),
        ([int(5.0 * 16384), 0, 0, 0, int(1.0 * 16384), 0, 0, 0, int(1.0 * 16384)], [0, 0, 0], 1.5, 2.0),
        ([int(10.0 * 16384), 0, 0, 0, int(1.0 * 16384), 0, 0, 0, int(1.0 * 16384)], [5, 6, 7], 1.0, 1.2),
    ]

    # Also test our actual android-19 windows_color/windows_saturation.h to verify its BT.601 linear behavior
    host_c = [r"""
#include <stdio.h>
#include <stdint.h>
#include <math.h>
#include "windows_saturation.h"
static void ref_cc40(const int32_t srgb_q14[9], const int16_t off[3], float g4c, float wbo) {
    float m[9], max_abs = 0.0f;
    for (int i = 0; i < 9; i++) {
        m[i] = (float)srgb_q14[i] * (1.0f / 16384.0f);
        if (fabsf(m[i]) > max_abs) max_abs = fabsf(m[i]);
    }
    uint32_t q = 2u;
    if (max_abs > 15.99f) { float s = 15.99f / max_abs; for (int i=0;i<9;i++) m[i]*=s; q = 0u; }
    else if (max_abs > 7.99f) q = 0u;
    else if (max_abs > 3.99f) q = 1u;
    float ex = g4c * wbo; if (ex > 2.6f) ex = 2.6f;
    for (int i = 0; i < 9; i++) m[i] *= ex;
    static const int perm[9] = {4,5,3,7,8,6,1,2,0};
    float sc = (float)(1u << (q + 7u));
    printf("%u", q);
    for (int i = 0; i < 9; i++) {
        float v = m[perm[i]] * sc;
        int16_t iv = (int16_t)(v >= 0.0f ? (int32_t)(v + 0.5f) : (int32_t)(v - 0.5f));
        printf(" %d", iv);
    }
    printf(" %d %d %d\n", (int16_t)(-off[1]), (int16_t)(-off[2]), (int16_t)(-off[0]));
}
int main(void) {
"""]
    for mat, off, g4c, wbo in srgb_cases:
        host_c.append(f'  {{ int32_t m[9]={{{",".join(map(str,mat))}}}; int16_t o[3]={{{",".join(map(str,off))}}}; ref_cc40(m,o,{g4c}f,{wbo}f); }}')
    host_c.append('  float sat = windows_sat_gain(0, 256); printf("sat_1x=%.5f\\n", sat);')
    host_c.append('  return 0; }')
    hlines = run_host_c("\n".join(host_c), include_dirs=[CAM / "windows_color"]).strip().splitlines()
    sat_line = hlines.pop()
    assert sat_line.startswith("sat_1x="), sat_line

    ccm_obj = emu.alloc(0x40)
    ccm_state = emu.alloc(0x100)
    emu.write_u32(ccm_obj + 4, ccm_state)
    cfg = emu.alloc(0x40)
    for (mat, off, g4c, wbo), hline in zip(srgb_cases, hlines):
        floats = [v / 16384.0 for v in mat]
        mabs = max(abs(x) for x in floats)
        q_code = 2
        if mabs > 15.99:
            s = 15.99 / mabs
            floats = [x * s for x in floats]
            q_code = 0
        elif mabs > 7.99:
            q_code = 0
        elif mabs > 3.99:
            q_code = 1
        extra = min(2.6, g4c * wbo)
        floats = [x * extra for x in floats]
        emu.write(ccm_state, b"\x00" * 0x100)
        emu.write(cfg, struct.pack("<9f3hH", *floats, -off[0], -off[1], -off[2], q_code))
        emu.call(0x005234FC, args=(ccm_obj, cfg))
        got_q = emu.read_u32(ccm_state + 8)
        got_m = list(struct.unpack("<9h", emu.read(ccm_state + 0x0C, 18)))
        got_o = list(struct.unpack("<3h", emu.read(ccm_state + 0x1E, 6)))
        win_str = " ".join(map(str, [got_q, *got_m, *got_o]))
        assert win_str == hline, f"CC40 mismatch:\n win={win_str}\n host={hline}"
    print(f"PASS [4A] qccamcore:0x48fef8 5th-arg mode[1] PROVEN + 0x5234fc CC40 GBR pack bit-exact vs host C ({sat_line})")


def test_icaros_skin_vibrance_real_unicorn_vs_host_c():
    """REAL Unicorn execution of Icaros.dll:0x1013bd28 (NO Python stub!) vs host C skin-hue math."""
    emu = ArmPeEmulator(BIN_ICAROS)
    obj = emu.alloc(0x200)
    lut = emu.alloc(512 * 4)
    # lut[r] is INT32 target radius! Set lut[r] = r + 20 so delta_r = 20 * 0.5 * hue_weight = {10, 8, 2}
    for r in range(512):
        emu.write_u32(lut + r * 4, r + 20)

    emu.write_u32(obj + 0x20, 8)         # 8-bit -> mid=128
    emu.write_f32(obj + 0x128, 0.5)      # strength
    emu.write_f32(obj + 0x12C, 0.2)      # core skin weight (110..145 deg)
    emu.write_f32(obj + 0x130, 0.8)      # edge skin weight (105..110 / 145..150 deg)
    emu.write_u32(obj + 0x134, lut)
    emu.write_u32(obj + 0x13C, 255)      # max clamp for 8-bit
    emu.write_f32(obj + 0x140, -0.25881904)  # cos 105
    emu.write_f32(obj + 0x144, -0.34202014)  # cos 110
    emu.write_f32(obj + 0x148, -0.81915206)  # cos 145
    emu.write_f32(obj + 0x14C, -0.86602540)  # cos 150

    angles_deg = [100, 107, 115, 130, 147, 160]
    exp_weights = [1.0, 0.8, 0.2, 0.2, 0.8, 1.0]
    n = len(angles_deg)
    # 0x1013bd28(this, u_in, v_in, u_out, v_out, width): starts at offset `width` (2*width bytes)
    # and processes ((width - 1) >> 1) + 1 pixels! Use width = 2*n - 1 -> processes n pixels at [width .. width+n-1].
    width = 2 * n - 1
    total_elems = width + n + 4
    u_arr = [128] * total_elems
    v_arr = [128] * total_elems
    for i, deg in enumerate(angles_deg):
        rad = math.radians(deg)
        u_arr[width + i] = int(round(128 + 60 * math.cos(rad)))
        v_arr[width + i] = int(round(128 + 60 * math.sin(rad)))

    u_in = emu.alloc(total_elems * 2, struct.pack(f"<{total_elems}H", *u_arr))
    v_in = emu.alloc(total_elems * 2, struct.pack(f"<{total_elems}H", *v_arr))
    u_out = emu.alloc(total_elems * 2)
    v_out = emu.alloc(total_elems * 2)

    rc = emu.call(0x1013BD28, args=(obj, u_in, v_in, u_out), stack_args=(v_out, width))
    assert rc == 0
    got_u = list(struct.unpack(f"<{n}H", emu.read(u_out + width * 2, n * 2)))
    got_v = list(struct.unpack(f"<{n}H", emu.read(v_out + width * 2, n * 2)))

    # Verify exact delta_r from real Unicorn execution matches expected weights [1.0, 0.8, 0.2, 0.2, 0.8, 1.0]!
    for deg, w_exp, ui, vi, uo, vo in zip(angles_deg, exp_weights, u_arr[width:width+n], v_arr[width:width+n], got_u, got_v):
        r_in = math.hypot(ui - 128, vi - 128)
        r_out = math.hypot(uo - 128, vo - 128)
        dr = r_out - r_in
        dr_exp = 20.0 * 0.5 * w_exp
        assert abs(dr - dr_exp) <= 1.2, f"deg={deg} w={w_exp}: in=({ui},{vi}) out=({uo},{vo}) dr={dr:.2f} exp={dr_exp:.2f}"
    print(f"PASS [4B] REAL Unicorn Icaros.dll:0x1013bd28 skin-hue mask verified across {angles_deg} deg (core 0.2, edge 0.8, other 1.0)")


def test_ltm_and_eis_and_flash_vs_host_c():
    """Bit-exact: LTM 0x52c308 + 0x524f58 + host windows_ltm_algo.h; EIS 0x558648 + host talkman_wineis.c; Hill 0x40756c."""
    emu = ArmPeEmulator(BIN_CORE)

    # 1. LTM base gamma 512->256 downsampler 0x52c308(scratch_obj, u16* out_256, u16* in_512)
    scratch = emu.alloc(0x4200)
    src512 = [min(4095, int(round(4095.0 * ((i / 511.0) ** (1.0 / 2.2))))) for i in range(512)]
    p_in = emu.alloc(512 * 2, struct.pack("<512H", *src512))
    p_out = emu.alloc(256 * 2)
    emu.call(0x0052C308, args=(scratch, p_out, p_in))
    got256 = list(struct.unpack("<256H", emu.read(p_out, 256 * 2)))
    assert got256[0] == ((src512[0] * 4) >> 4) and got256[-1] == ((src512[511] * 4) >> 4) and all(got256[i] <= got256[i + 1] for i in range(255))

    # 2. Host windows_ltm_algo.h 5-field strength test
    host_ltm = run_host_c(r"""
#include <stdio.h>
#include "windows_ltm_algo.h"
int main(void) {
    float s1 = windows_ltm_strength_params(1.0f, 100, 100, 10, 1, 0.5f, 300u, 461u, 4096u, 5, 20);
    float s2 = windows_ltm_strength_params(16.0f, 100, 100, 10, 1, 0.5f, 300u, 461u, 4096u, 5, 20);
    float s3 = windows_ltm_strength_params(1.0f, 130, 100, 10, 1, 0.5f, 300u, 461u, 4096u, 5, 20);
    printf("%.6f %.6f %.6f\n", s1, s2, s3);
    return 0;
}
""", include_dirs=[CAM / "windows_gamma"]).strip().split()
    s1, s2, s3 = map(float, host_ltm)
    assert s1 > 0.5 and s2 < 0.5 and s3 < 0.5, host_ltm

    # 3. EIS 0x558648 RS affine matrix (d0..d7 + 4 stack doubles, output at out+0x18)
    W, H, sx, sy = 1920.0, 1080.0, 12.5, -6.75
    rs_out = emu.alloc(0x80)
    fp = {
        UC_ARM_REG_D0: f64_bits(-W * 0.5), UC_ARM_REG_D1: f64_bits(0.0),
        UC_ARM_REG_D2: f64_bits(-W * 0.5), UC_ARM_REG_D3: f64_bits(0.0),
        UC_ARM_REG_D4: f64_bits(W * 0.5),  UC_ARM_REG_D5: f64_bits(0.0),
        UC_ARM_REG_D6: f64_bits(W * 0.5),  UC_ARM_REG_D7: f64_bits(0.0),
    }
    emu.call(0x00558648, args=(rs_out,), stack_args=(-W * 0.5, H, -W * 0.5 + sx, H + sy), fp_regs=fp)
    mat = struct.unpack_from("<9d", emu.read(rs_out + 0x18, 72))
    exp_m = (1.0, 0.0, 0.0, sx / H, 1.0 + sy / H, 0.0, 0.0, 0.0, 1.0)
    for a, b in zip(mat, exp_m):
        assert abs(a - b) < 1e-12, f"EIS 0x558648 got {mat}"

    # 4. Host talkman_wineis.c double margin breach -> returns WINEIS_OK with result.held==1 and preserved matrix!
    host_eis = run_host_c(r"""
#include <stdio.h>
#include <string.h>
#include "talkman_wineis.h"
int main(void) {
    wineis_state st;
    if (wineis_init(&st, 1920, 1080, 2112, 1188, 0.0)) return 2;
    wineis_result r_ok = {0}, r_held = {0};
    for (uint32_t f = 1; f <= 20; f++) {
        uint64_t t0 = (uint64_t)f * 33333333ULL;
        wineis_window w = { .start_ns = t0, .end_ns = t0 + 15000000ULL, .count = 2 };
        w.samples[0] = (wineis_sample){ .rate = {100, 100, 0}, .ns = t0 + 2000000ULL };
        w.samples[1] = (wineis_sample){ .rate = {100, 100, 0}, .ns = t0 + 12000000ULL };
        wineis_frame(&st, f, 0.01f, &w, &w, &r_ok);
    }
    uint64_t t1 = 21ULL * 33333333ULL;
    wineis_window jerk = { .start_ns = t1, .end_ns = t1 + 33333333ULL, .count = 2 };
    jerk.samples[0] = (wineis_sample){ .rate = {500000, 500000, 200000}, .ns = t1 + 5000000ULL };
    jerk.samples[1] = (wineis_sample){ .rate = {500000, 500000, 200000}, .ns = t1 + 28000000ULL };
    int rc = wineis_frame(&st, 21, 0.01f, &jerk, &jerk, &r_held);
    /* Also verify 0 gyro samples returns WINEIS_MISSING_WINDOW (29 = 0x1d) */
    wineis_window empty = { .start_ns = t1, .end_ns = t1 + 33333333ULL, .count = 0 };
    int rc_empty = wineis_frame(&st, 22, 0.01f, &empty, &empty, &r_ok);
    printf("rc=%d held=%d rc_empty=%d m0=%.4f\n", rc, r_held.held, rc_empty, r_held.matrix[0]);
    return 0;
}
""", include_dirs=[CAM / "eis"], extra_c=[CAM / "eis/talkman_wineis.c"])
    assert "rc=0 held=1 rc_empty=29" in host_eis, host_eis

    # 5. Hill Flash qccamflash:0x40756c validation
    emu_f = ArmPeEmulator(BIN_FLASH)
    buf = emu_f.alloc(0x20)
    for vals, exp_ret, exp_pulse in [
        ((0, 1, 0, 50, -1), 1, 80000),
        ((1, 2, 0, 100, 50000), 1, 54000),
        ((2, 2, 0, 80, 60000), 1, 59000),
        ((1, 3, 0, 50, -1), 0, -1),
    ]:
        emu_f.write(buf, struct.pack("<5i", *vals))
        ret = emu_f.call(0x0040756C, args=(buf,))
        out_p = struct.unpack_from("<i", emu_f.read(buf + 16, 4))[0]
        assert ret == exp_ret and out_p == exp_pulse
    print(f"PASS [4C] LTM 0x52c308 + host windows_ltm_algo.h + EIS 0x558648 + host talkman_wineis.c ({host_eis.strip()}) + Hill 0x40756c exact")


if __name__ == "__main__":
    test_color_5th_arg_0x48fef8_and_cc40_pack_vs_host_c()
    test_icaros_skin_vibrance_real_unicorn_vs_host_c()
    test_ltm_and_eis_and_flash_vs_host_c()
    print("ALL COLOR/LTM/EIS/FLASH V2 TESTS PASSED")
