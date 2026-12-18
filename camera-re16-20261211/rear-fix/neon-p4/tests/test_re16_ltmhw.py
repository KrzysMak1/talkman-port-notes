#!/usr/bin/env python3
"""Offline verification for LUKA 17 (persist.vendor.camera.talkman.re16.ltmhw).

1. Unicorn: real ARM32 execution of qccamcore8992.sys:0x005267f0 (isp_ltm_pack) with
   stubbed size getters -> compare IP cell registers/RGB2Y words with windows_ltm_hw.h.
2. Disassembly-derived field layout of qccamisp8992.sys:0x00426c74 (struct -> VFE regs).
3. Host C: windows_ltm_hw_patch_block() on synthetic Clark 18-word LTM44 payloads.
"""
import os, struct, subprocess, sys, tempfile
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "camera-re16-20261211/tests"))
sys.path.insert(0, str(WORK / "camera-re16-20261211/.pylib"))
from pe_unicorn import ArmPeEmulator, BIN_CORE
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_R0, UC_ARM_REG_LR, UC_ARM_REG_PC

CAM = WORK / "android-19/device/msft/talkman/camera/windows_gamma"

C_HARNESS = r"""
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include "windows_ltm_hw.h"
int main(int argc, char **argv) {
    if (!strcmp(argv[1], "cells")) {
        uint32_t a,b,c,d;
        windows_ltm_ip_cells_5267f0(atoi(argv[2]), atoi(argv[3]), atoi(argv[4]), &a,&b,&c,&d);
        printf("%u %u %u %u\n", a,b,c,d); return 0;
    }
    uint32_t w[18]; int split = atoi(argv[2]);
    for (int i = 0; i < 18; ++i) w[i] = strtoul(argv[3+i], 0, 0);
    struct windows_ltm_hw_diff d; int r = windows_ltm_hw_patch_block(w, split, &d);
    printf("%d %u", r, d.patched_mask);
    for (int i = 0; i < 18; ++i) printf(" %u", w[i]);
    printf("\n"); return 0;
}
"""
import re
def build_harness(tmp):
    src = Path(tmp) / "h.c"
    src.write_text(C_HARNESS.replace("#include <stdlib.h>", "#include <stdlib.h>\n#include <string.h>"))
    exe = Path(tmp) / "h"
    subprocess.check_call(["gcc", "-O1", "-Wall", "-Werror", "-I", str(CAM), str(src), "-o", str(exe)])
    return str(exe)

def run_5267f0(w, h, split, rgb, k, thr, ver=0x60000000):
    emu = ArmPeEmulator(BIN_CORE)
    mu = emu.mu
    state = {"w": w, "h": h}
    def hook(uc, addr, size, ud):
        if addr in (0x501934, 0x501934 | 1):
            uc.reg_write(UC_ARM_REG_R0, state["w"]); uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR))
        elif addr in (0x5019dc, 0x5019dc | 1):
            uc.reg_write(UC_ARM_REG_R0, state["h"]); uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR))
    mu.hook_add(UC_HOOK_CODE, hook, begin=0x501934, end=0x501934)
    mu.hook_add(UC_HOOK_CODE, hook, begin=0x5019dc, end=0x5019dc)
    obj = emu.alloc(0x1000); X = emu.alloc(0x9000); Y = emu.alloc(0x22000)
    emu.write(obj + 0xb74, struct.pack("<I", X))
    emu.write(X + 0x20, struct.pack("<I", Y))
    emu.write(X + 0x8000, struct.pack("<I", ver))
    emu.write(Y + 0x21104, bytes([1 if split else 0]))
    p2 = emu.alloc(0x100)
    emu.write(p2 + 0x18, struct.pack("<6f", rgb[0], rgb[1], rgb[2], rgb[3], k, thr))
    emu.write(p2 + 0x30, struct.pack("<I", 0))
    p3 = emu.alloc(0x700)
    emu.call(0x5267f0, args=(obj, p2, p3), max_insn=200000)
    o = emu.read(p3, 0x6a)
    u16 = lambda off: struct.unpack_from("<H", o, off)[0]
    return dict(cw0=u16(0x54), cw1=u16(0x56), ch0=u16(0x58), ch1=u16(0x5a),
                icw0=u16(0x4c), icw1=u16(0x4e), ich0=u16(0x50), ich1=u16(0x52),
                c1=u16(0x5c), c2=u16(0x5e), c3=u16(0x60), c4=u16(0x62), k=u16(0x64), thr=u16(0x66))

def pack_words(r):
    a9a0 = (r["icw0"] & 0x7ff) | ((r["icw1"] & 0x7ff) << 16)   # qccamisp 0x426da4..db0
    a9a4 = (r["ich0"] & 0x7ff) | ((r["ich1"] & 0x7ff) << 16)   # 0x426dbe..dca
    a9a8 = (r["cw0"] & 0x3ff) | ((r["cw1"] & 0x3ff) << 16)     # 0x426dd8..de6
    a9ac = (r["ch0"] & 0x3ff) | ((r["ch1"] & 0x3ff) << 16)     # 0x426df2..e00
    a9b0 = (r["c1"] & 0x3ff) | ((r["c2"] & 0x3ff) << 10) | ((r["c3"] & 0x3ff) << 20)  # 0x426e04..e26
    a9b4 = (r["k"] & 0x3ff) | ((r["thr"] & 0x3ff) << 16)       # 0x426e2a..e40 (c4 NOT written)
    return a9a0, a9a4, a9a8, a9ac, a9b0, a9b4

def main():
    BT601 = (0.299, 0.587, 0.114, 0.0)
    fails = 0
    with tempfile.TemporaryDirectory() as tmp:
        exe = build_harness(tmp)
        for (w, h, split) in [(2496, 1872, 0), (2496, 1872, 1), (5344, 3744, 1), (1920, 1080, 0),
                              (1440, 1080, 0), (3840, 2160, 1), (1280, 720, 0), (640, 480, 0)]:
            r = run_5267f0(w, h, split, BT601, 0.7, 32.0)
            a9a0, a9a4, a9a8, a9ac, a9b0, a9b4 = pack_words(r)
            out = subprocess.check_output([exe, "cells", str(w), str(h), str(split)]).split()
            c = tuple(int(x) for x in out)
            ok = c == (a9a0, a9a4, a9a8, a9ac)
            ok &= (a9b0 == 0x07596532)
            tag = "PASS" if ok else "FAIL"
            if not ok: fails += 1
            print(f"{tag} 0x5267f0 {w}x{h} split={split}: emu 9a0={a9a0:#x} 9a4={a9a4:#x} 9a8={a9a8:#x} 9ac={a9ac:#x} "
                  f"9b0={a9b0:#x} 9b4={a9b4:#x} (c4 in struct={r['c4']}, not written by 0x426c74) | C={tuple(hex(x) for x in c)}")
        # BT.601 check of RGB2Y word independently of emulator
        assert (306 | (601 << 10) | (117 << 20)) == 0x07596532
        # patch_block cases (Clark-like payloads): word index per enum in windows_ltm_hw.h
        def blk(win, wout, hin, hout, split_w=0):
            reso = 2
            w = [0]*18
            w[2] = win | (wout << 16)
            w[3] = (reso << 20) | ((win << (reso + 13)) // wout + 7 if win > wout else 0)  # deliberately off by float rounding
            w[5] = hin | (hout << 16)
            w[6] = (reso << 20) | ((hin << (reso + 13)) // hout + 3 if hin > hout else 0)
            w[10] = 0x100 | (0x100 << 16); w[11] = 0x200 | (0x200 << 16)
            cw = (win + 11)//12
            w[12] = cw | (split_w << 16); w[13] = ((hin+8)//9) * 0x10001
            w[14] = 0x07596532 ^ 0x1; w[15] = 0x01800358
            w[16] = win; w[17] = hin
            return w
        for split in (0, 1):
            w = blk(2496, 2496, 1872, 1872)
            args = [exe, "patch", str(split)] + [str(x) for x in w]
            res = [int(x) for x in subprocess.check_output(args).split()]
            rv, mask, nw = res[0], res[1], res[2:]
            exp_hc = 2496 - 1; exp_vc = 1872 - 1
            ok = rv == 1 and nw[16] == exp_hc and nw[17] == exp_vc and nw[14] == 0x07596532
            ok &= (nw[12] >> 16) == ((w[12] & 0x3ff) if split else 0)
            ok &= nw[15] == (w[15] & 0x03ff03ff)
            ok &= (mask & 1) and (mask & 2) and (mask & 0x20) and (bool(mask & 0x10) == bool(split))
            print(("PASS" if ok else "FAIL"), f"patch_block split={split} mask={mask:#x} hcrop={nw[16]} vcrop={nw[17]} ipcw={nw[12]:#x} rgb0={nw[14]:#x}")
            fails += (not ok)
        # downscale H/V MN exact integer division
        w = blk(2496, 1248, 1872, 936)
        args = [exe, "patch", "0"] + [str(x) for x in w]
        res = [int(x) for x in subprocess.check_output(args).split()]
        nw = res[2:]
        exp_h = (2496 << 15) // 1248; exp_v = (1872 << 15) // 936
        ok = (nw[3] & 0xfffff) == exp_h and (nw[6] & 0xfffff) == exp_v and ((nw[3] >> 20) & 3) == 2
        print(("PASS" if ok else "FAIL"), f"patch_block MN: h={nw[3]&0xfffff}=={exp_h} v={nw[6]&0xfffff}=={exp_v}")
        fails += (not ok)
        # idempotence: second pass is a no-op
        args = [exe, "patch", "1"] + [str(x) for x in nw]
        res2 = [int(x) for x in subprocess.check_output(args).split()]
        # w[16],w[17] already last=in-1 -> no further crop patch
        ok = res2[2+16] == nw[16] and res2[2+17] == nw[17] and res2[2+3] == nw[3]
        print(("PASS" if ok else "FAIL"), "patch_block idempotent (crop/MN unchanged on re-run)")
        fails += (not ok)
    if fails:
        print(f"FAILED {fails}"); sys.exit(1)
    print("ALL RE16 P4 #4 (re16.ltmhw / LUKA 17) TESTS PASSED")

main()
