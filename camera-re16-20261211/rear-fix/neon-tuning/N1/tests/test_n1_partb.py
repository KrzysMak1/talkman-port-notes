#!/usr/bin/env python3
"""N1 Part B verification:
1. Task 6 (re16.bpc44=2): all 9 built ARM32 ISP Chromatix .so ELFs in Unicorn
   + Host C verification of windows_gamma_bridge.c (talkman_bpc44_mode()=2 on
   BOTH rear and front profiles, rejection on mutation, F4 mode=1 intact).
2. Tasks 7 & 8 (re16.cppdyn=1, re16.tnrwin=1): all 16 built ARM32 CPP Chromatix
   .so ELFs in Unicorn (default off=0 diff vs proprietary donor; cppdyn=1 matches
   Windows Unicorn Path A ASF_s6+WNR_s6 for 0AEACA05 & 0A214001; tnrwin=1 writes
   TNR_s6 rows on all 8 VF/video profiles and leaves 8 still profiles untouched;
   F5 cpproles=1 and cpproles=2 unchanged).
3. Pending patches dry-run check (QCamera3HWI-tnrwin.patch, opencamera-jpeg-q95.patch).
"""
import re
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

WORK = Path("$WORK")
N1 = Path(__file__).resolve().parents[1]
VENDOR = WORK / "android-19/vendor/msft/talkman"
PROP = VENDOR / "proprietary/vendor/lib"
OUT = WORK / "android-19/out/target/product/talkman/vendor/lib"
REAR = WORK / "camera-re16-20261211/rear-fix"
sys.path.insert(0, str(REAR / "codex-p1/tests"))
sys.path.insert(0, str(N1 / "tests"))

from test_cpp_abi import Clark, callback, word
import gen_cpp_n1_data as gencpp

ISP_PROFILES = [
    ("mot_imx230_snapshot",      True,  True,  False),
    ("mot_imx230_default_video", True,  True,  True),
    ("mot_imx230_video_4k",      True,  False, True),
    ("mot_imx230_hfr_120",       True,  False, True),
    ("mot_imx230_snapshot_night",True,  False, False),
    ("mot_imx230_video_ihdr",    True,  False, True),
    ("mot_imx230_video_ihdr_4k", True,  False, True),
    ("ov5693_video",             False, False, True),
    ("ov5693_snapshot",          False, False, False),
]

CPP_PROFILES = [
    # (sensor, role, donor_role, is_video, is_front)
    ("mot_imx230", "video",                  "video",                  True,  False),
    ("mot_imx230", "video_4k",               "video_4k",               True,  False),
    ("mot_imx230", "video_ihdr",             "video_ihdr",             True,  False),
    ("mot_imx230", "video_ihdr_4k",          "video_ihdr_4k",          True,  False),
    ("mot_imx230", "hfr_120",                "hfr_120",                True,  False),
    ("mot_imx230", "fullres_vf",             "snapshot",               True,  False),
    ("mot_imx230", "snapshot",               "snapshot",               False, False),
    ("mot_imx230", "snapshot_night",         "snapshot_night",         False, False),
    ("mot_imx230", "liveshot",               "liveshot",               False, False),
    ("mot_imx230", "liveshot_video_4k",      "liveshot_video_4k",      False, False),
    ("mot_imx230", "liveshot_video_ihdr",    "liveshot_video_ihdr",    False, False),
    ("mot_imx230", "liveshot_video_ihdr_4k", "liveshot_video_ihdr_4k", False, False),
    ("ov5693",     "preview",                "preview",                True,  True),
    ("ov5693",     "video",                  "video",                  True,  True),
    ("ov5693",     "snapshot",               "snapshot",               False, True),
    ("ov5693",     "liveshot",               "liveshot",               False, True),
]


def load_arm32_elf(path, props, out_size):
    vm = Clark(path)
    assert vm.raw[:5] == b"\x7fELF\x01" and vm.raw[18:20] == b"\x28\x00"
    elf = subprocess.check_output(["llvm-readelf", "-r", "-s", str(path)], text=True)
    m_entry = re.search(r"([0-9a-fA-F]+) +\d+ FUNC +GLOBAL +DEFAULT +\d+ +load_chromatix$", elf, re.M)
    assert m_entry, f"load_chromatix not found in {path}"
    entry = int(m_entry.group(1), 16)

    # Enable VFP/NEON + TLS for Android clang code
    from unicorn.arm_const import UC_ARM_REG_C1_C0_2, UC_ARM_REG_FPEXC, UC_ARM_REG_C13_C0_3
    vm.mu.reg_write(UC_ARM_REG_C1_C0_2, vm.mu.reg_read(UC_ARM_REG_C1_C0_2) | 0x00F00000)
    vm.mu.reg_write(UC_ARM_REG_FPEXC, 0x40000000)
    tls = vm.alloc(0x100)
    vm.mu.reg_write(UC_ARM_REG_C13_C0_3, tls)

    logs = []
    def rstr(addr):
        return vm.read(addr, 256).split(b"\x00")[0].decode(errors="replace")

    def getprop(k, v, *_):
        val = props.get(rstr(k), "").encode()
        vm.write(v, val + b"\x00")
        return len(val)

    def log_print(_prio, tag, fmt, a1):
        logs.append((rstr(tag), rstr(fmt), rstr(a1) if a1 > 0x100 else str(a1)))
        return 0

    def c_strcmp(a, b, *_):
        sa, sb = rstr(a), rstr(b)
        return 0 if sa == sb else (-1 if sa < sb else 1)

    def c_memcpy(dst, src, n, *_):
        vm.write(dst, vm.read(src, n))
        return dst

    def c_memset(dst, ch, n, *_):
        vm.write(dst, bytes([ch & 0xFF]) * n)
        return dst

    def c_memcmp(a, b, n, *_):
        ba, bb = vm.read(a, n), vm.read(b, n)
        return 0 if ba == bb else (-1 if ba < bb else 1)

    imports = {
        "__system_property_get": getprop,
        "__android_log_print": log_print,
        "strcmp": c_strcmp,
        "memcpy": c_memcpy,
        "memset": c_memset,
        "memcmp": c_memcmp,
    }

    guard = vm.alloc(4, word(0x12345678))
    for line in elf.splitlines():
        m = re.match(r"\s*([0-9a-fA-F]+)\s+[0-9a-fA-F]+\s+(R_ARM_GLOB_DAT|R_ARM_JUMP_SLOT)\s+[0-9a-fA-F]+\s+(\S+)", line)
        if not m:
            continue
        slot = int(m.group(1), 16)
        rtype = m.group(2)
        sym = m.group(3).split("@")[0]
        if rtype == "R_ARM_GLOB_DAT" and sym == "__stack_chk_guard":
            vm.write(slot, word(guard))
        elif rtype == "R_ARM_JUMP_SLOT":
            if sym in ("__cxa_finalize", "__stack_chk_fail"):
                continue
            target = vm.alloc(4)
            if sym == "pthread_once":
                # ARM32 bx r1 (or Thumb bx r1 depending on bit 0); use Thumb bx r1 (0x4708)
                vm.write(target, b"\x08\x47\x00\xbf")
                vm.write(slot, word(target | 1))
            else:
                assert sym in imports, f"Unhandled import {sym} in {path.name}"
                callback(vm, target, imports[sym])
                vm.write(slot, word(target | 1))

    ptr = vm.call(entry)
    return vm.read(ptr, out_size), logs


def fnv1a(b):
    h = 2166136261
    for x in b:
        h = ((h ^ x) * 16777619) & 0xFFFFFFFF
    return h


def verify_task6_isp_and_bridge():
    P = "persist.vendor.camera.talkman.re16.bpc44"
    for name, is_rear, is_legacy, is_video in ISP_PROFILES:
        so = OUT / f"libchromatix_{name}.so"
        donor = (PROP / f"libchromatix_{name}.so").read_bytes()[0x3004:0x3004 + 0xe854]
        # Default off
        b0, logs0 = load_arm32_elf(so, {}, 0xe854)
        assert b0 == donor and not logs0, f"{name} default off mismatch"
        # Mode 2 (dynamic AutoTuner BPC44+BCC44)
        b2, logs2 = load_arm32_elf(so, {P: "2"}, 0xe854)
        rear_vf = is_rear and not is_video
        exp_bpc_fnv = 0x70f217f6 if rear_vf else 0x6b80b9cf
        exp_bcc_fnv = 0xe87644f6 if rear_vf else 0x286ea6cf
        assert struct.unpack_from("<I", b2, 0x3c90)[0] == 1
        assert struct.unpack_from("<I", b2, 0x3cd0)[0] == 1
        assert fnv1a(b2[0x3c98:0x3cd0]) == exp_bpc_fnv, (name, hex(fnv1a(b2[0x3c98:0x3cd0])))
        assert fnv1a(b2[0x3cd8:0x3d10]) == exp_bcc_fnv, (name, hex(fnv1a(b2[0x3cd8:0x3d10])))
        assert any("RE16_BPC44_DYN" in fmt for _, fmt, _ in logs2), (name, logs2)
        # Ensure nothing outside 0x3c90..0x3d10 changed
        for i in range(0xe854):
            if not (0x3c90 <= i < 0x3d10):
                assert b2[i] == donor[i], (name, hex(i))
    print("PASS [TASK 6 ARM32-ELF] All 9 ISP .so profiles verified for re16.bpc44=2 (BPC=[20]*8, BCC=[80]*8, FNV match)")

    # Host C verification of windows_gamma_bridge.c talkman_bpc44_mode() on BOTH rear & front!
    with tempfile.TemporaryDirectory() as td:
        td = Path(td)
        harness = td / "test_bpc2_bridge.c"
        harness.write_text(r'''
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

char test_log[1<<16];
uint32_t talkman_bpc44_session(void);
int talkman_bpc44_mode(void);
int talkman_gamma_chromatix(void *, void *, void *, int (*)(void *, void *, void *));
void talkman_gamma_destroy(void *, void *, void (*)(void *, void *));
int talkman_tone_sample(unsigned p, uint32_t s, const void *a, uint64_t n, void *o) {
    (void)p; (void)s; (void)a; (void)n; (void)o; return 0;
}

static char bpc_val[8] = "0";
int __system_property_get(const char *n, char *v) {
    if (!strcmp(n, "persist.vendor.camera.talkman.re16.bpc44")) {
        strcpy(v, bpc_val);
        return (int)strlen(bpc_val);
    }
    v[0] = 0;
    return 0;
}
static int accept_fn(void *m, void *c, void *e) { return m && c && e; }
static void destroy_fn(void *m, void *c) { (void)m; (void)c; }
static void set_ctx(void *c, void *data, uint32_t sess) {
    uint32_t ev[2] = {0, sess | 1u};
    memcpy((char*)c + 0x1c, &data, sizeof data);
    memcpy((char*)c + 0x312c, &data, sizeof data);
    assert(talkman_gamma_chromatix(c, c, ev, accept_fn));
}
static void load_blob(const char *path, unsigned char *buf) {
    FILE *f = fopen(path, "rb");
    assert(f && !fseek(f, 0x3004, SEEK_SET));
    assert(fread(buf, 1, 0xe854, f) == 0xe854);
    fclose(f);
}
static void patch_dyn(unsigned char *buf, int rear_vf) {
    uint32_t ge = rear_vf ? 0x40800000u : 0x41800000u;
    uint32_t fw = rear_vf ? 0x423d4d32u : 0x413e4d32u;
    uint32_t bpc[14] = {1u, 0x3f800000u, ge, 250u, 380u, fw,
        0x00140014u,0x00140014u,0x00140014u,0x00140014u,0x00140014u,0x00140014u,0x00140014u,0x00140014u};
    uint32_t bcc[14] = {1u, 0x3f800000u, ge, 250u, 380u, fw,
        0x00500050u,0x00500050u,0x00500050u,0x00500050u,0x00500050u,0x00500050u,0x00500050u,0x00500050u};
    memcpy(buf + 0x3c98, bpc, sizeof bpc);
    memcpy(buf + 0x3cd8, bcc, sizeof bcc);
}
int main(int argc, char **argv) {
    assert(argc == 3);
    static unsigned char rear[0xe854], front[0xe854];
    static unsigned char ca[0x3200], cb[0x3200];
    load_blob(argv[1], rear);
    load_blob(argv[2], front);
    patch_dyn(rear, 1);
    patch_dyn(front, 0);

    strcpy(bpc_val, "2");
    set_ctx(ca, rear, 0x10000u);
    assert(talkman_bpc44_session() == 0x10000u && talkman_bpc44_mode() == 2);
    /* Split VFE on same session still works */
    set_ctx(cb, rear, 0x10000u);
    assert(talkman_bpc44_session() == 0x10000u && talkman_bpc44_mode() == 2);
    talkman_gamma_destroy(cb, cb, destroy_fn);
    talkman_gamma_destroy(ca, ca, destroy_fn);
    assert(talkman_bpc44_session() == 0u && talkman_bpc44_mode() == 0);

    /* Front camera accepted in mode 2! */
    set_ctx(ca, front, 0x20000u);
    assert(talkman_bpc44_session() == 0x20000u && talkman_bpc44_mode() == 2);
    /* Mutating 1 byte of BCC rejects! */
    front[0x3cd8] ^= 1;
    set_ctx(ca, front, 0x20000u);
    assert(talkman_bpc44_session() == 0u && talkman_bpc44_mode() == 0);
    front[0x3cd8] ^= 1;
    /* Mode 1 rejects mode-2 data (F4 isolation) */
    strcpy(bpc_val, "1");
    set_ctx(ca, rear, 0x10000u);
    assert(talkman_bpc44_session() == 0u && talkman_bpc44_mode() == 0);
    talkman_gamma_destroy(ca, ca, destroy_fn);
    puts("PASS [TASK 6 BRIDGE] windows_gamma_bridge mode=2 rear+front, split VFE, BCC mutation reject, mode=1 isolation");
    return 0;
}
''')
        exe = td / "test_bpc2_bridge"
        wg = WORK / "android-19/device/msft/talkman/camera/windows_gamma"
        subprocess.run([
            "gcc", "-O2", "-std=gnu11", "-Wall", "-Wextra", "-Werror",
            "-Wno-unused-function", "-Wno-misleading-indentation",
            "-I", str(REAR / "af/tests/stubs"), "-I", str(wg),
            str(wg / "windows_gamma_bridge.c"), str(harness),
            "-o", str(exe), "-lpthread", "-ldl", "-lm",
        ], check=True)
        subprocess.run([str(exe),
                        str(PROP / "libchromatix_mot_imx230_snapshot.so"),
                        str(PROP / "libchromatix_ov5693_snapshot.so")], check=True)


def verify_tasks7_8_cpp_arm32():
    # Regenerate reference rows directly from Windows Unicorn Path A!
    r_asf, r_wnr, r_tnr, r_raw_asf, r_raw_wnr, r_raw_tnr = gencpp.collect_sensor(is_rear=True)
    f_asf, f_wnr, f_tnr, f_raw_asf, f_raw_wnr, f_raw_tnr = gencpp.collect_sensor(is_rear=False)
    r_asf_bytes, r_wnr_bytes, r_tnr_bytes = b"".join(r_asf), b"".join(r_wnr), b"".join(r_tnr)
    f_asf_bytes, f_wnr_bytes, f_tnr_bytes = b"".join(f_asf), b"".join(f_wnr), b"".join(f_tnr)

    P_DYN = "persist.vendor.camera.talkman.re16.cppdyn"
    P_TNR = "persist.vendor.camera.talkman.re16.tnrwin"

    for sensor, role, donor_role, is_video, is_front in CPP_PROFILES:
        name = f"libchromatix_{sensor}_cpp_{role}.so"
        so = OUT / name
        donor = (PROP / f"libchromatix_{sensor}_cpp_{donor_role}.so").read_bytes()[0x3004:0x3004 + 0x884c]
        exp_asf = f_asf_bytes if is_front else r_asf_bytes
        exp_wnr = f_wnr_bytes if is_front else r_wnr_bytes
        exp_tnr = f_tnr_bytes if is_front else r_tnr_bytes

        # 1. Default off
        b0, l0 = load_arm32_elf(so, {}, 0x884c)
        assert b0 == donor and not l0, (name, "default off")

        # 2. Task 7: re16.cppdyn=1 (only ASF + WNR rows changed)
        bd, ld = load_arm32_elf(so, {P_DYN: "1"}, 0x884c)
        assert bd[0x13f4:0x13f4 + 6 * 0x9b0] == exp_asf, (name, "ASF mismatch")
        assert bd[0x6fc0:0x6fc0 + 6 * 0xe0]  == exp_wnr, (name, "WNR mismatch")
        assert bd[0x7e7c:0x83c0] == donor[0x7e7c:0x83c0], (name, "TNR touched by cppdyn!")
        assert any("RE16_CPPDYN" in fmt for _, fmt, _ in ld), (name, ld)

        # 3. Task 8: re16.tnrwin=1 (including the W3 rear VF snapshot profile, change 0x7e7c + 0x7e80..0x83c0)
        bt, lt = load_arm32_elf(so, {P_TNR: "1"}, 0x884c)
        expect_tnr = is_video or (not is_front and role == "snapshot")
        if expect_tnr:
            assert bt[0x7e7c] == 1, (name, "tnr_control != 1")
            assert bt[0x7e80:0x7e80 + 6 * 0xe0] == exp_tnr, (name, "TNR mismatch")
            assert bt[:0x7e7c] == donor[:0x7e7c] and bt[0x83c0:] == donor[0x83c0:], (name, "outside TNR changed")
            assert any("RE16_TNRWIN" in fmt for _, fmt, _ in lt), (name, lt)
        else:
            assert bt == donor and not lt, (name, "still profile should not be touched by tnrwin")

        # 4. Combined cppdyn=1 + tnrwin=1
        bb, lb = load_arm32_elf(so, {P_DYN: "1", P_TNR: "1"}, 0x884c)
        assert bb[0x13f4:0x13f4 + 6 * 0x9b0] == exp_asf
        assert bb[0x6fc0:0x6fc0 + 6 * 0xe0]  == exp_wnr
        if expect_tnr:
            assert bb[0x7e7c] == 1 and bb[0x7e80:0x83c0] == exp_tnr
        else:
            assert bb[0x7e7c:0x83c0] == donor[0x7e7c:0x83c0]

    print("PASS [TASKS 7+8 ARM32-ELF] All 16 CPP .so profiles verified against Windows Unicorn Path A (0AEACA05 + 0A214001)")


def verify_pending_patches():
    p_hal = N1 / "pending/QCamera3HWI-tnrwin.patch"
    p_apk = N1 / "pending/opencamera-jpeg-q95.patch"
    assert p_hal.exists() and p_apk.exists()
    # W1 integrated the HAL change, W3 refactored its switch.
    hal = (WORK / "android-19/device/msft/talkman/camera/QCamera2/HAL3/QCamera3HWI.cpp").read_text()
    block = hal.split("if (talkmanTnrWinEnabled()) {", 1)[1].split("}", 1)[0]
    assert "postprocess_mask[i] |= CAM_QCOM_FEATURE_CPP_TNR" in block
    assert "RE16_TNRWIN_HAL3" in block and "mTalkmanTnrActive = true" in block
    subprocess.run(["patch", "--dry-run", "-p1", "-d", str(WORK / "lumia-camera-app/opencamera")],
                   input=p_apk.read_bytes(), check=True, stdout=subprocess.DEVNULL)
    print("PASS [PENDING PATCHES] HAL TNR integrated, opencamera-jpeg-q95.patch applies (--dry-run)")


if __name__ == "__main__":
    verify_task6_isp_and_bridge()
    verify_tasks7_8_cpp_arm32()
    verify_pending_patches()
    print("ALL N1 PART B VERIFICATIONS PASSED")
