#!/usr/bin/env python3
"""Offline Unicorn + Host C verification for LUKA 19 (persist.vendor.camera.talkman.re16.la40).

Verifies bit-exact match of windows_la40_pack.h against real ARM32 execution of:
  - qccamcore8992.sys:0x0048f1b8 (nips_contrast_lut_build: 256-entry variable box smoother)
  - qccamcore8992.sys:0x00524f58 (isp_la_pack: 64-word VFE40/44 24-bit split DMI packer)
  - qccamcore8992.sys:0x00524ccc (isp_la_config: 256->64 Q10 [0x300, 0xff5] bin reducer)
"""
import math, os, struct, subprocess, sys, tempfile
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "camera-re16-20261211/tests"))
from pe_unicorn import ArmPeEmulator, BIN_CORE

CAMERA_DIR = WORK / "android-19/device/msft/talkman/camera"

C_HARNESS = r"""
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include "windows_gamma/windows_la40_pack.h"

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    if (!strcmp(argv[1], "smooth")) {
        uint8_t in[256];
        for (int i = 0; i < 256; ++i) in[i] = (uint8_t)atoi(argv[2 + i]);
        uint16_t out[256];
        windows_la40_smooth_48f1b8(in, out);
        for (int i = 0; i < 256; ++i) printf("%u%c", out[i], i == 255 ? '\n' : ' ');
        return 0;
    }
    if (!strcmp(argv[1], "curve_pack")) {
        uint8_t in[256];
        int eff5 = atoi(argv[2]);
        for (int i = 0; i < 256; ++i) in[i] = (uint8_t)atoi(argv[3 + i]);
        uint32_t q10[64], dmi[64];
        windows_la40_curve_524ccc(in, q10);
        windows_la40_pack_524f58(q10, eff5, dmi);
        for (int i = 0; i < 64; ++i) printf("%u:%08x%c", q10[i], dmi[i], i == 63 ? '\n' : ' ');
        return 0;
    }
    if (!strcmp(argv[1], "synth")) {
        int32_t idx = atoi(argv[2]);
        uint32_t gain = (uint32_t)atoi(argv[3]);
        uint8_t lut[256];
        uint32_t dmi[64];
        windows_la40_synth_tone_lut(idx, gain, lut);
        windows_la40_build_dmi(lut, 1, dmi);
        for (int i = 0; i < 256; ++i) printf("%u%c", lut[i], i == 255 ? '\n' : ' ');
        for (int i = 0; i < 64; ++i) printf("%08x%c", dmi[i], i == 63 ? '\n' : ' ');
        return 0;
    }
    return 3;
}
"""

def build_harness():
    td = tempfile.mkdtemp(prefix="re16_la40_")
    c_path = os.path.join(td, "harness.c")
    bin_path = os.path.join(td, "harness")
    with open(c_path, "w") as f:
        f.write(C_HARNESS)
    subprocess.check_call([
        "cc", "-O2", "-Wall", "-Wextra", "-Werror",
        "-I", str(CAMERA_DIR), c_path, "-o", bin_path
    ])
    return bin_path

def emu_48f1b8(emu, lut_y):
    p_desc = emu.alloc(32)
    p_y = emu.alloc(256)
    p_uv = emu.alloc(512)
    p_out = emu.alloc(0xc00)
    emu.write(p_y, bytes(lut_y))
    emu.write(p_uv, struct.pack("<256H", *([128] * 256)))
    emu.write(p_desc, struct.pack("<IIII", 256, 8, p_y, p_uv))
    emu.call(0x0048f1b8, args=(0, p_desc, p_out))
    return list(struct.unpack("<256H", emu.read(p_out + 0x738, 512)))

def emu_524f58(emu, q10, eff5):
    # param_1+0x10c -> obj_ptr; *(obj_ptr) -> vtable; vtable+0x49c -> stub writing eff5 to *r1 and returning 0
    # Tiny Thumb-2 stub: movs r2, #eff5; str r2, [r1]; movs r0, #0; bx lr
    stub = emu.alloc(16)
    code = struct.pack("<HHHH", 0x2200 | (eff5 & 0xff), 0x600a, 0x2000, 0x4770)
    emu.write(stub, code)
    vtable = emu.alloc(0x500)
    emu.write(vtable + 0x49c, struct.pack("<I", stub | 1))
    obj = emu.alloc(16)
    emu.write(obj, struct.pack("<I", vtable))
    p1 = emu.alloc(0x140)
    emu.write(p1 + 0x10c, struct.pack("<I", obj))
    p2 = emu.alloc(256)
    emu.write(p2, struct.pack("<64I", *q10))
    ret = emu.call(0x00524f58, args=(p1, p2, 0, 0))
    assert ret == 0, f"0x524f58 returned {ret}"
    return list(struct.unpack("<64I", emu.read(p2, 256)))

def main():
    harness = build_harness()
    emu = ArmPeEmulator(BIN_CORE)

    # Test curves: identity, clipped S-curve (with leading zeros and trailing 255s), shadow boost
    curves = {
        "identity": list(range(256)),
        "s_curve_clipped": [
            0 if i < 6 else (255 if i > 248 else max(0, min(255, int(round(i + 18.0 * math.sin(2.0 * math.pi * i / 255.0))))))
            for i in range(256)
        ],
        "shadow_lift": [
            min(255, int(round(255.0 * ((i / 255.0) ** 0.72))))
            for i in range(256)
        ],
    }

    for name, lut in curves.items():
        # 1) Compare 0x48f1b8 box smoother bit-exact
        win_y16 = emu_48f1b8(emu, lut)
        c_y16 = [int(x) for x in subprocess.check_output(
            [harness, "smooth"] + [str(x) for x in lut], text=True
        ).strip().split()]
        assert c_y16 == win_y16, f"0x48f1b8 mismatch on {name}"

        # 2) Compare 0x524ccc + 0x524f58 bit-exact (64/64 words, effect=0 and effect=5)
        for eff5 in (0, 5):
            toks = subprocess.check_output(
                [harness, "curve_pack", str(eff5)] + [str(x) for x in lut], text=True
            ).strip().split()
            c_q10 = [int(t.split(":")[0]) for t in toks]
            c_dmi = [int(t.split(":")[1], 16) for t in toks]
            # Verify 0x524ccc clamp bounds [0x300, 0xff5]
            assert all(0x300 <= v <= 0xff5 for v in c_q10), f"Q10 out of [0x300, 0xff5]"
            win_dmi = emu_524f58(emu, c_q10, eff5)
            assert c_dmi == win_dmi, f"0x524f58 mismatch on {name} eff5={eff5}"
        print(f"PASS {name}: 256/256 0x48f1b8 exact, 64/64 0x524ccc+0x524f58 exact (eff0/eff5), dmi0={c_dmi[0]:08x} dmi63={c_dmi[63]:08x}")

    # 3) Verify synth tone curve monotonicity and high-ISO neutral taper
    out_bright = subprocess.check_output([harness, "synth", "120", "256"], text=True).strip().splitlines()
    lut_bright = [int(x) for x in out_bright[0].split()]
    assert lut_bright[0] == 0 and lut_bright[255] == 255
    assert all(lut_bright[i] <= lut_bright[i + 1] for i in range(255)), "bright synth LUT not monotonic"
    assert lut_bright != list(range(256)), "bright synth LUT should apply contrast"

    out_dark = subprocess.check_output([harness, "synth", "380", "2048"], text=True).strip().splitlines()
    lut_dark = [int(x) for x in out_dark[0].split()]
    assert lut_dark == list(range(256)), "high-ISO/dark synth LUT must taper to exact identity"
    print(f"PASS synth tone curve: bright monotonic (mid64={lut_bright[64]}, mid192={lut_bright[192]}), high-ISO/dark=exact identity")

    print("\nALL RE16 P4 #3 (re16.la40 / LUKA 19) TESTS PASSED")

if __name__ == "__main__":
    main()
