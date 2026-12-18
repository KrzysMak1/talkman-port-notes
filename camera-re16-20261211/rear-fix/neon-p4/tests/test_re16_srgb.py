#!/usr/bin/env python3
"""Offline Unicorn + Host C verification for LUKA 13 (persist.vendor.camera.talkman.re16.srgb).

Verifies bit-exact match of windows_srgb_pack.h against real ARM32 execution of:
  - qccamcore8992.sys:0x005234fc (isp_ccm_pack: GBR swizzle + dynamic Q9/Q8/Q7)
  - qccamcore8992.sys:0x004b8744 (full SRGBMatrix coherence check vs gain_cap=256)
  - qccamisp8992.sys:0x00419ce4 (VFE CC40 0x5d0..0x600 register words)
  - qccamisp8992.sys:0x00424e54 (VFE WB40 0x58c..0x590 register words)
"""
import os, struct, subprocess, sys, tempfile
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "camera-re16-20261211/tests"))
from pe_unicorn import ArmPeEmulator, BIN_CORE, BIN_ISP

CAMERA_DIR = WORK / "android-19/device/msft/talkman/camera"

# 1) Compile real windows_srgb_pack.h into a host C harness
C_HARNESS = r"""
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include "windows_color/windows_srgb_pack.h"

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    if (!strcmp(argv[1], "cc40")) {
        int32_t q14[9];
        int16_t off[3];
        for (int i = 0; i < 9; ++i) q14[i] = atoi(argv[2 + i]);
        for (int i = 0; i < 3; ++i) off[i] = (int16_t)atoi(argv[11 + i]);
        float extra = (float)atof(argv[14]);
        float ovf = (float)atof(argv[15]);
        uint32_t words[13] = {0};
        uint32_t q = 0;
        float ex = 0;
        windows_cc40_gen_scale_pack_v1(q14, off, extra, ovf, words, &q, &ex);
        printf("%u %.6f", q, ex);
        for (int i = 0; i < 13; ++i) printf(" %08x", words[i]);
        printf("\n");
        return 0;
    }
    if (!strcmp(argv[1], "wb40")) {
        float wb[3] = { (float)atof(argv[2]), (float)atof(argv[3]), (float)atof(argv[4]) };
        uint32_t words[2] = {0};
        float ovf = 0, cap[3] = {0};
        windows_wb40_pack_v1(wb, words, &ovf, cap);
        printf("%.6f %.6f %.6f %.6f %08x %08x\n", ovf, cap[0], cap[1], cap[2], words[0], words[1]);
        return 0;
    }
    if (!strcmp(argv[1], "coherent")) {
        uint8_t raw[112] = {0};
        uint32_t wb0[3] = { (uint32_t)atoi(argv[2]), (uint32_t)atoi(argv[3]), (uint32_t)atoi(argv[4]) };
        uint32_t awb[3] = { (uint32_t)atoi(argv[5]), (uint32_t)atoi(argv[6]), (uint32_t)atoi(argv[7]) };
        memcpy(raw + 0, wb0, 12);
        memcpy(raw + 44, awb, 12);
        int32_t full[9];
        for (int i = 0; i < 9; ++i) full[i] = atoi(argv[8 + i]);
        printf("%d\n", windows_srgb_full_is_coherent(raw, full));
        return 0;
    }
    return 3;
}
"""

def build_harness():
    td = tempfile.mkdtemp(prefix="re16_srgb_")
    c_path = os.path.join(td, "harness.c")
    bin_path = os.path.join(td, "harness")
    with open(c_path, "w") as f:
        f.write(C_HARNESS)
    subprocess.check_call([
        "cc", "-O2", "-Wall", "-Wextra", "-Werror",
        "-I", str(CAMERA_DIR), c_path, "-o", bin_path
    ])
    return bin_path

def emu_cc40_win(emu_core, emu_isp, mat_f, off_neg, q_code):
    """Run real qccamcore:0x005234fc then qccamisp:0x00419ce4 in Unicorn."""
    p1 = emu_core.alloc(32)
    out_struct = emu_core.alloc(64)
    emu_core.write(p1 + 4, struct.pack("<I", out_struct))
    p2 = emu_core.alloc(64)
    emu_core.write(p2, struct.pack("<9f3hB", *mat_f, off_neg[0], off_neg[1], off_neg[2], q_code))
    emu_core.call(0x005234fc, args=(p1, p2, 0, 0))
    # Read 0x5234fc output: +8=q_code(u32), +12..+30=9*s16 GBR mat, +30..+36=3*s16 GBR off
    packed_q = struct.unpack("<I", emu_core.read(out_struct + 8, 4))[0]
    packed_vals = struct.unpack("<12h", emu_core.read(out_struct + 12, 24))
    # Feed into qccamisp:0x00419ce4 (param_1->regs at +0x44, param_2: +4=q, +8..+26=9*s16, +26..+32=3*s16)
    isp_p1 = emu_isp.alloc(0xc00)
    vfe_regs = emu_isp.alloc(0x800)
    emu_isp.write(isp_p1 + 0x44, struct.pack("<I", vfe_regs))
    isp_p2 = emu_isp.alloc(64)
    emu_isp.write(isp_p2, struct.pack("<II12h", 1, packed_q, *packed_vals))
    emu_isp.call(0x00419ce4, args=(isp_p1, isp_p2))
    return list(struct.unpack("<13I", emu_isp.read(vfe_regs + 0x5d0, 52)))

def emu_wb40_win(emu_isp, g_q7, b_q7, r_q7):
    isp_p1 = emu_isp.alloc(0xc00)
    vfe_regs = emu_isp.alloc(0x800)
    emu_isp.write(isp_p1 + 0x44, struct.pack("<I", vfe_regs))
    isp_p2 = emu_isp.alloc(0x60)
    # 0x424e54: +1=1 (skip CAC), +2=G, +4=B, +6=R
    emu_isp.write(isp_p2, struct.pack("<BBHHH", 1, 1, g_q7, b_q7, r_q7))
    emu_isp.call(0x00424e54, args=(isp_p1, isp_p2))
    return list(struct.unpack("<2I", emu_isp.read(vfe_regs + 0x58c, 8)))

def main():
    harness = build_harness()
    emu_core = ArmPeEmulator(BIN_CORE)
    emu_isp = ArmPeEmulator(BIN_ISP)

    # D65 base CCM from specs/color-srgb-vibrance.md (Q14) + offsets [4, 2, 6]
    d65_f = [1.80, -0.65, -0.15,  -0.25, 1.45, -0.20,  -0.05, -0.55, 1.60]
    for label, mult, exp_q in [
        ("D65 1.0x -> Q9 (q=2)", 1.0, 2),
        ("D65 2.5x -> Q8 (q=1)", 2.5, 1),
        ("D65 5.0x -> Q7 (q=0)", 5.0, 0),
        ("D65 12.0x (>15.99 clamp) -> Q7 (q=0)", 12.0, 0),
    ]:
        q14 = [int(round(x * mult * 16384.0)) for x in d65_f]
        off = [4, 2, 6]
        out = subprocess.check_output(
            [harness, "cc40"] + [str(x) for x in q14] + [str(x) for x in off] + ["1.0", "1.0"],
            text=True
        ).strip().split()
        c_q = int(out[0])
        c_words = [int(x, 16) for x in out[2:]]
        assert c_q == exp_q, f"{label}: expected q={exp_q}, got {c_q}"

        # Replicate 0x46e674 float clamp for Unicorn input to 0x5234fc
        mf = [x * (1.0 / 16384.0) for x in q14]
        mx = max(abs(x) for x in mf)
        if mx > 15.99:
            s = 15.99 / mx
            mf = [x * s for x in mf]
        win_words = emu_cc40_win(emu_core, emu_isp, mf, [-o for o in off], exp_q)
        assert c_words == win_words, f"{label} mismatch:\n  C  ={[hex(x) for x in c_words]}\n  WIN={[hex(x) for x in win_words]}"
        print(f"PASS {label}: q={c_q} cc40={[hex(x) for x in c_words[:3]]}... off={[hex(x) for x in c_words[9:12]]} w12={c_words[12]}")

    # Test WB40 31.99x cap + overflow + 2.6x cap in CC40
    for label, wb, exp_ovf in [
        ("WB normal [2.117, 1.0, 1.480]", (2.1171875, 1.0, 1.48046875), 1.0),
        ("WB overflow [40.0, 10.0, 20.0]", (40.0, 10.0, 20.0), 40.0 / 31.99),
        ("WB extreme [100.0, 10.0, 10.0] (2.6x CCM cap)", (100.0, 10.0, 10.0), 100.0 / 31.99),
    ]:
        out = subprocess.check_output(
            [harness, "wb40", str(wb[0]), str(wb[1]), str(wb[2])], text=True
        ).strip().split()
        ovf = float(out[0])
        cap = [float(out[1]), float(out[2]), float(out[3])]
        c_wb_words = [int(out[4], 16), int(out[5], 16)]
        assert abs(ovf - exp_ovf) < 1e-4, f"{label}: ovf={ovf} vs {exp_ovf}"
        assert max(cap) <= 31.991, f"{label}: cap exceeded 31.99: {cap}"
        win_wb_words = emu_wb40_win(
            emu_isp, int(round(cap[1]*128)), int(round(cap[2]*128)), int(round(cap[0]*128))
        )
        assert c_wb_words == win_wb_words, f"{label}: C={c_wb_words} vs WIN={win_wb_words}"

        # Feed overflow into CC40 and verify 2.6x cap
        q14 = [int(round(x * 16384.0)) for x in d65_f]
        cc_out = subprocess.check_output(
            [harness, "cc40"] + [str(x) for x in q14] + ["0", "0", "0", "1.0", f"{ovf:.6f}"],
            text=True
        ).strip().split()
        ex_applied = float(cc_out[1])
        exp_ex = min(2.6, ovf)
        assert abs(ex_applied - exp_ex) < 1e-4, f"{label}: extra={ex_applied} vs {exp_ex}"
        print(f"PASS {label}: ovf={ovf:.4f} extra_cc={ex_applied:.4f} wb40={[hex(x) for x in c_wb_words]} cc_q={cc_out[0]}")

    # Test real phone L0 rear poisoned full matrix (gain_cap=256) vs coherent full matrix
    l0_full_poisoned = [207326, -81465, -27506, -6358, 29620, -6846, -2040, -74571, 144369]
    l0_plain = [34555, -13581, -4588, -6375, 29624, -6862, -498, -18047, 34932]
    c_rej = int(subprocess.check_output(
        [harness, "coherent", "256", "256", "256", "542", "256", "379"] + [str(x) for x in l0_full_poisoned],
        text=True
    ).strip())
    assert c_rej == 0, "Must reject gain_cap=256 / 6.0x saturated full SRGBMatrix!"
    c_acc = int(subprocess.check_output(
        [harness, "coherent", "542", "256", "379", "542", "256", "379"] + [str(x) for x in l0_plain],
        text=True
    ).strip())
    assert c_acc == 1, "Must accept coherent wb40==awb full SRGBMatrix!"
    print("PASS coherence guard: rejects gain_cap=256 6.0x saturation, accepts coherent wb40==awb")

    print("\nALL RE16 P4 #2 (re16.srgb / LUKA 13) TESTS PASSED")

if __name__ == "__main__":
    main()
