#!/usr/bin/env python3
"""N1 Part A verification: Windows Unicorn Path A vs real talkman_ltm_chromatix.c
across all 9 ISP Chromatix profiles (7 rear mot_imx230 + 2 front ov5693),
plus ARM32 Unicorn execution of the built vendor/lib/libchromatix_*.so ELFs.
"""
import os
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

WORK = Path("$WORK")
VEND = WORK / "android-19/vendor/msft/talkman"
PROP_LIB = VEND / "proprietary/vendor/lib"
OUT_LIB = WORK / "android-19/out/target/product/talkman/vendor/lib"

sys.path.insert(0, str(WORK / "camera-re16-20261211/.pylib"))
sys.path.insert(0, str(WORK / "windows-rear-camera-20261030/parser-port"))
from emulate_full_dcc import FullDCC

PROFILES = [
    ("mot_imx230_snapshot", 1, 1),
    ("mot_imx230_default_video", 1, 1),
    ("mot_imx230_video_4k", 1, 0),
    ("mot_imx230_hfr_120", 1, 0),
    ("mot_imx230_snapshot_night", 1, 0),
    ("mot_imx230_video_ihdr", 1, 0),
    ("mot_imx230_video_ihdr_4k", 1, 0),
    ("ov5693_video", 0, 0),
    ("ov5693_snapshot", 0, 0),
]


def emulate_windows_truth():
    """Run real Windows qccamcore8992.sys VFE_10100003 in Unicorn Path A."""
    d = FullDCC().load()
    dict_ptr = d.r32(d.parser + 0x10)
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
        bid = d.r32(blk + 4)
        s3, s4, s6 = d.r32(vt + 12) & ~1, d.r32(vt + 16) & ~1, d.r32(vt + 24) & ~1
        sh = d.alloc(0x140)
        d.call(s3, blk, sh)
        n_cfg = d.r32(sh)
        cfgs = []
        for k in range(n_cfg):
            pid, sz = d.r32(sh + 8 + k * 12), d.r32(sh + 16 + k * 12)
            buf = d.alloc(max(sz, 16))
            d.w32(sh + 0x80 + k * 4, buf)
            cfgs.append((pid, sz, buf))
        d.call(s4, blk, sh, budget=5_000_000)
        blocks[bid] = (blk, s4, s6, sh, cfgs)

    dcc_holder = d.alloc(0x20)
    d.w32(dcc_holder + 4, hw_iq_obj)
    inp = d.alloc(0x100)
    d.w32(inp + 0x10, 256)
    d.w32(inp + 0x14, 256)
    d.w32(inp + 0x18, 256)
    d.w32(inp + 0x1C, dcc_holder)
    d.u.mem_write(inp + 0x20, b"\x01")
    d.u.mem_write(inp + 0x54, bytes([30]))

    # 1. ABF_s6 (0x47697c) -> enabled == False
    blk, _, s6, sh, _ = blocks[0x10300001]
    assert s6 == 0x47697C
    assert d.call(s6, blk, sh, 0, inp, budget=5_000_000) == 0
    assert (d.r32(sh + 4) & 1) == 0, "ABF_s6 must disable ABF"

    # 2. ColorConv_s6 (0x471788) -> exact 52 B for cspace=0
    blk, _, s6, sh, cfgs = blocks[0x1030000C]
    assert s6 == 0x471788
    d.w32(inp + 0x94, 0)
    assert d.call(s6, blk, sh, 0, inp, budget=5_000_000) == 0
    assert (d.r32(sh + 4) & 1) == 1
    win_cc0 = bytes(d.u.mem_read(cfgs[0][2], 52))

    # 3. Demosaic_s4 (0x46dd90, s6=NOOP) -> exact 376 B
    _, s4, s6, sh, cfgs = blocks[0x1030000E]
    assert s4 == 0x46DD90 and s6 == 0x412440
    assert (d.r32(sh + 4) & 1) == 1
    win_dem376 = bytes(d.u.mem_read(cfgs[0][2], 376))

    # 4. ChromaSuppress_s6 (0x477208), MCE_s4 (0x475f14), SCE_s4 (0x46e03c) -> all OFF
    blk, _, s6, sh, _ = blocks[0x1030000A]
    assert s6 == 0x477208
    assert d.call(s6, blk, sh, 0, inp, budget=5_000_000) == 0
    assert (d.r32(sh + 4) & 1) == 0, "ChromaSuppress must be OFF"
    _, s4, s6, sh, _ = blocks[0x10300015]
    assert s4 == 0x475F14 and s6 == 0x412440 and (d.r32(sh + 4) & 1) == 0
    _, s4, s6, sh, _ = blocks[0x10300017]
    assert s4 == 0x46E03C and s6 == 0x412440 and (d.r32(sh + 4) & 1) == 0

    # 5. LTM_s4 (0x4747e0, s6=NOOP) -> OFF
    _, s4, s6, sh, _ = blocks[0x10300012]
    assert s4 == 0x4747E0 and s6 == 0x412440 and (d.r32(sh + 4) & 1) == 0

    print("PASS [WIN-EMU] Unicorn Path A confirmed Tasks 1-5 (ABF=0, CC0=52B, Demosaic=376B, CS/MCE/SCE=0, LTM=0)")
    return win_cc0, win_dem376


def test_host_c_all_profiles(win_cc0: bytes, win_dem376: bytes):
    """Compile real talkman_ltm_chromatix.c for each of the 9 profiles and verify every prop."""
    with tempfile.TemporaryDirectory(prefix="n1_chr_") as tmp:
        tmp_p = Path(tmp)
        (tmp_p / "sys").mkdir()
        (tmp_p / "sys/system_properties.h").write_text(
            "#ifndef MOCK_SYS_PROPS_H\n#define MOCK_SYS_PROPS_H\n"
            "#define PROP_VALUE_MAX 92\n"
            "int __system_property_get(const char *name, char *value);\n#endif\n"
        )
        harness = tmp_p / "harness.c"
        harness.write_text(f"""
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <sys/system_properties.h>

static int host_log_calls = 0;
#define TALKMAN_ISP_HOST_LOG(...) do {{ ++host_log_calls; }} while (0)

int __system_property_get(const char *name, char *value) {{
    const char *env = getenv(name);
    if (!env) env = "";
    strncpy(value, env, PROP_VALUE_MAX - 1);
    value[PROP_VALUE_MAX - 1] = 0;
    return (int)strlen(value);
}}

unsigned char talkman_chromatix_data[0xe854];
#include "{VEND}/talkman_ltm_chromatix.c"

int main(int argc, char **argv) {{
    assert(argc == 3);
    FILE *f = fopen(argv[1], "rb");
    assert(f && fseek(f, 0x3004, SEEK_SET) == 0);
    assert(fread(talkman_chromatix_data, 1, 0xe854, f) == 0xe854);
    fclose(f);
    void *p = load_chromatix();
    assert(p == talkman_chromatix_data);
    FILE *out = fopen(argv[2], "wb");
    assert(out && fwrite(talkman_chromatix_data, 1, 0xe854, out) == 0xe854);
    fclose(out);
    return 0;
}}
""")

        for name, is_rear, is_legacy in PROFILES:
            donor_path = PROP_LIB / f"libchromatix_{name}.so"
            orig = donor_path.read_bytes()[0x3004 : 0x3004 + 0xE854]
            bin_path = tmp_p / f"test_{name}"
            subprocess.check_call([
                "gcc", "-O2", "-std=gnu11", "-Wall", "-Wextra", "-Werror",
                f"-I{tmp_p}",
                f'-DTALKMAN_ISP_NAME="{name}"',
                f"-DTALKMAN_ISP_REAR={is_rear}",
                f"-DTALKMAN_ISP_LTM_LEGACY={is_legacy}",
                str(harness), "-o", str(bin_path), "-lpthread",
            ])

            def run_case(props: dict) -> bytes:
                out_f = tmp_p / "out.bin"
                env = {k: v for k, v in os.environ.items() if not k.startswith("persist.")}
                env.update(props)
                subprocess.check_call([str(bin_path), str(donor_path), str(out_f)], env=env)
                return out_f.read_bytes()

            # Case 0: all off -> 0 byte diffs
            res0 = run_case({})
            assert res0 == orig, f"{name}: default changed bytes!"

            # Case 0b: invalid prop values ("0", "2", "10", "true") -> 0 byte diffs
            for bad in ("0", "2", "10", "true"):
                res_bad = run_case({
                    "persist.vendor.camera.talkman.re16.abfoff": bad,
                    "persist.vendor.camera.talkman.re16.colorconv": bad,
                    "persist.vendor.camera.talkman.re16.demosaic": bad,
                    "persist.vendor.camera.talkman.re16.chromaoff": bad,
                    "persist.vendor.camera.talkman.re16.ltmwin": bad,
                })
                assert res_bad == orig, f"{name}: invalid prop '{bad}' changed bytes!"

            # Case 1: re16.abfoff=1
            res1 = run_case({"persist.vendor.camera.talkman.re16.abfoff": "1"})
            assert struct.unpack_from("<I", res1, 0x0058)[0] == 0
            assert struct.unpack_from("<I", res1, 0x05A4)[0] == 0
            for i in range(0xE854):
                if (0x0058 <= i < 0x005C) or (0x05A4 <= i < 0x05A8):
                    continue
                assert res1[i] == orig[i], f"{name} abfoff unintended diff at 0x{i:x}"

            # Case 2: re16.colorconv=1
            res2 = run_case({"persist.vendor.camera.talkman.re16.colorconv": "1"})
            if is_rear:
                for k in range(6):
                    o = 0x6704 + k * 0x34
                    assert res2[o : o + 52] == win_cc0, f"{name} colorconv set {k} mismatch"
                for i in range(0xE854):
                    if 0x6704 <= i < 0x6704 + 6 * 0x34:
                        continue
                    assert res2[i] == orig[i], f"{name} colorconv unintended diff at 0x{i:x}"
            else:
                assert res2 == orig, f"{name}: front colorconv must stay untouched"

            # Case 3: re16.demosaic=1
            res3 = run_case({"persist.vendor.camera.talkman.re16.demosaic": "1"})
            assert struct.unpack_from("<I", res3, 0x3D10)[0] == 1
            assert res3[0x3D2C : 0x3D2C + 376] == win_dem376, f"{name} demosaic3 mismatch vs Unicorn!"
            for i in range(0xE854):
                if (0x3D10 <= i < 0x3D14) or (0x3D2C <= i < 0x3D2C + 376):
                    continue
                assert res3[i] == orig[i], f"{name} demosaic unintended diff at 0x{i:x}"

            # Case 4: re16.chromaoff=1
            res4 = run_case({"persist.vendor.camera.talkman.re16.chromaoff": "1"})
            for off in (0x6A20, 0x6A28, 0x6A84):
                assert struct.unpack_from("<I", res4, off)[0] == 0
            for i in range(0xE854):
                if any(off <= i < off + 4 for off in (0x6A20, 0x6A28, 0x6A84)):
                    continue
                assert res4[i] == orig[i], f"{name} chromaoff unintended diff at 0x{i:x}"

            # Case 5: re16.ltmwin=1 (even when persist.camera.talkman.winltm=1!)
            res5 = run_case({
                "persist.camera.talkman.winltm": "1",
                "persist.vendor.camera.talkman.re16.ltmwin": "1",
            })
            assert struct.unpack_from("<I", res5, 0xE49C)[0] == 0
            assert struct.unpack_from("<I", res5, 0xE7AC)[0] == 0
            for i in range(0xE854):
                if (0xE49C <= i < 0xE4A0) or (0xE7AC <= i < 0xE7B0):
                    continue
                assert res5[i] == orig[i], f"{name} ltmwin unintended diff at 0x{i:x}"

            # Case 5b: winltm=1 with ltmwin=0 -> legacy unchanged!
            res5b = run_case({"persist.camera.talkman.winltm": "1"})
            if is_legacy:
                assert struct.unpack_from("<I", res5b, 0xE49C)[0] == 1
            else:
                assert res5b == orig, f"{name}: non-legacy must ignore winltm=1"

        print("PASS [HOST-C] All 9 ISP Chromatix profiles verified across Tasks 1-5 + legacy + invalid props")


def test_built_arm32_elfs(win_cc0: bytes, win_dem376: bytes):
    """Execute load_chromatix() inside ALL 9 built ARM32 ELF .so files in Unicorn."""
    import unicorn
    from unicorn.arm_const import (
        UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
        UC_ARM_REG_SP, UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_CPSR,
        UC_ARM_REG_C13_C0_3, UC_ARM_REG_C1_C0_2, UC_ARM_REG_FPEXC,
    )

    for name, is_rear, is_legacy in PROFILES:
        elf_path = OUT_LIB / f"libchromatix_{name}.so"
        assert elf_path.exists(), f"Missing built ELF: {elf_path}"
        elf = elf_path.read_bytes()
        donor = (PROP_LIB / f"libchromatix_{name}.so").read_bytes()[0x3004 : 0x3004 + 0xE854]

        # Parse ELF32 PT_LOAD, dynamic symbols, and R_ARM_JUMP_SLOT / R_ARM_GLOB_DAT
        e_phoff = struct.unpack_from("<I", elf, 28)[0]
        e_phentsize, e_phnum = struct.unpack_from("<HH", elf, 42)
        e_shoff = struct.unpack_from("<I", elf, 32)[0]
        e_shentsize, e_shnum, e_shstrndx = struct.unpack_from("<HHH", elf, 46)

        # Find load_chromatix VA via nm -D
        nm_out = subprocess.check_output(["nm", "-D", str(elf_path)], text=True)
        load_va = None
        for line in nm_out.splitlines():
            if line.endswith(" load_chromatix"):
                load_va = int(line.split()[0], 16)
        assert load_va is not None, f"No load_chromatix in {elf_path}"

        # Parse .rel.dyn, .relr.dyn and .rel.plt via llvm-readelf -r
        rel_out = subprocess.check_output(["llvm-readelf", "-r", str(elf_path)], text=True)
        got_imports = {}
        rel_relatives = []
        in_relr = False
        for line in rel_out.splitlines():
            if "Relocation section '.relr.dyn'" in line:
                in_relr = True
                continue
            if line.startswith("Relocation section "):
                in_relr = False
                continue
            parts = line.split()
            if in_relr:
                if len(parts) >= 3 and parts[0].endswith(":") and parts[0][:-1].isdigit():
                    rel_relatives.append(int(parts[2], 16))
                elif len(parts) == 1 and all(c in "0123456789abcdefABCDEF" for c in parts[0]):
                    rel_relatives.append(int(parts[0], 16))
            elif len(parts) >= 5 and parts[2] in ("R_ARM_JUMP_SLOT", "R_ARM_GLOB_DAT", "R_ARM_ABS32"):
                got_imports[int(parts[0], 16)] = parts[4].split("@")[0]

        for mode_label, active_props in [
            ("all_off", {}),
            ("all_on", {
                "persist.vendor.camera.talkman.re16.abfoff": "1",
                "persist.vendor.camera.talkman.re16.colorconv": "1",
                "persist.vendor.camera.talkman.re16.demosaic": "1",
                "persist.vendor.camera.talkman.re16.chromaoff": "1",
                "persist.vendor.camera.talkman.re16.ltmwin": "1",
                "persist.camera.talkman.winltm": "1",
            }),
        ]:
            BASE = 0x10000000
            STUB_BASE = 0x20000000
            STACK = 0x30000000
            TLS = 0x40000000
            mu = unicorn.Uc(unicorn.UC_ARCH_ARM, unicorn.UC_MODE_ARM)
            mu.mem_map(BASE, 0x200000)
            mu.mem_map(STUB_BASE, 0x10000)
            mu.mem_map(STACK, 0x10000)
            mu.mem_map(TLS, 0x1000)
            mu.mem_write(TLS + 0x14, struct.pack("<I", 0xCAFEBABE))
            mu.reg_write(UC_ARM_REG_C13_C0_3, TLS)
            mu.reg_write(UC_ARM_REG_C1_C0_2, 0x00F00000)
            mu.reg_write(UC_ARM_REG_FPEXC, 0x40000000)

            for i in range(e_phnum):
                po = e_phoff + i * e_phentsize
                p_type, p_off, p_va, _, p_filesz, p_memsz, _, _ = struct.unpack_from("<8I", elf, po)
                if p_type == 1:  # PT_LOAD
                    mu.mem_write(BASE + p_va, elf[p_off : p_off + p_filesz])

            for rva in rel_relatives:
                cur = struct.unpack("<I", mu.mem_read(BASE + rva, 4))[0]
                mu.mem_write(BASE + rva, struct.pack("<I", BASE + cur))

            stub_map = {}
            next_stub = STUB_BASE + 0x100
            for gva, sym in got_imports.items():
                if sym == "__stack_chk_guard":
                    mu.mem_write(BASE + gva, struct.pack("<I", TLS + 0x14))
                    continue
                if sym not in stub_map:
                    stub_map[sym] = next_stub
                    # ARM bx r1 (0xe12fff11) for pthread_once, else bx lr (0xe12fff1e)
                    op = 0xE12FFF11 if sym == "pthread_once" else 0xE12FFF1E
                    mu.mem_write(next_stub, struct.pack("<I", op))
                    next_stub += 16
                mu.mem_write(BASE + gva, struct.pack("<I", stub_map[sym]))

            addr_to_sym = {v: k for k, v in stub_map.items()}
            once_ran = set()
            logs = []

            def read_cstr(addr):
                out = bytearray()
                while len(out) < 256:
                    c = mu.mem_read(addr + len(out), 1)[0]
                    if c == 0:
                        break
                    out.append(c)
                return out.decode("ascii", "replace")

            def hook_code(uc, address, size, user_data):
                sym = addr_to_sym.get(address)
                if not sym:
                    return
                r0 = uc.reg_read(UC_ARM_REG_R0)
                r1 = uc.reg_read(UC_ARM_REG_R1)
                r2 = uc.reg_read(UC_ARM_REG_R2)
                if sym == "pthread_once":
                    once_ran.add(r0)
                    return
                elif sym == "__system_property_get":
                    key = read_cstr(r0)
                    val = active_props.get(key, "")
                    uc.mem_write(r1, val.encode("ascii") + b"\x00")
                    uc.reg_write(UC_ARM_REG_R0, len(val))
                elif sym == "memcpy" or sym == "__aeabi_memcpy" or sym == "__aeabi_memcpy4":
                    buf = bytes(uc.mem_read(r1, r2))
                    uc.mem_write(r0, buf)
                    uc.reg_write(UC_ARM_REG_R0, r0)
                elif sym == "memcmp":
                    a = bytes(uc.mem_read(r0, r2))
                    b = bytes(uc.mem_read(r1, r2))
                    uc.reg_write(UC_ARM_REG_R0, 0 if a == b else (-1 if a < b else 1))
                elif sym == "strcmp":
                    a, b = read_cstr(r0), read_cstr(r1)
                    uc.reg_write(UC_ARM_REG_R0, 0 if a == b else (-1 if a < b else 1))
                elif sym == "memset" or sym == "__aeabi_memset":
                    uc.mem_write(r0, bytes([r1 & 0xFF]) * r2)
                    uc.reg_write(UC_ARM_REG_R0, r0)
                elif sym == "__android_log_print":
                    logs.append(read_cstr(r2))
                    uc.reg_write(UC_ARM_REG_R0, 0)
                elif sym == "__stack_chk_fail":
                    raise AssertionError("stack_chk_fail hit!")
                else:
                    uc.reg_write(UC_ARM_REG_R0, 0)

            mu.hook_add(unicorn.UC_HOOK_CODE, hook_code, begin=STUB_BASE, end=STUB_BASE + 0x10000)
            STOP = STUB_BASE + 0xF000
            # For pthread_once, use ARM `bx r1` (0xe12fff11) on first call vs `bx lr` (0xe12fff1e)
            mu.reg_write(UC_ARM_REG_SP, STACK + 0xF000)
            mu.reg_write(UC_ARM_REG_LR, STOP)
            mu.emu_start(BASE + load_va, STOP, count=200000)
            ret_ptr = mu.reg_read(UC_ARM_REG_R0)
            payload = bytes(mu.mem_read(ret_ptr, 0xE854))

            if mode_label == "all_off":
                assert payload == donor, f"ARM32 ELF {name} all_off mismatch!"
                assert len(logs) == 0
            else:
                assert struct.unpack_from("<I", payload, 0x0058)[0] == 0
                assert struct.unpack_from("<I", payload, 0x05A4)[0] == 0
                if is_rear:
                    for k in range(6):
                        assert payload[0x6704 + k * 0x34 : 0x6704 + (k + 1) * 0x34] == win_cc0
                assert struct.unpack_from("<I", payload, 0x3D10)[0] == 1
                assert payload[0x3D2C : 0x3D2C + 376] == win_dem376
                assert struct.unpack_from("<I", payload, 0x6A20)[0] == 0
                assert struct.unpack_from("<I", payload, 0x6A28)[0] == 0
                assert struct.unpack_from("<I", payload, 0x6A84)[0] == 0
                assert struct.unpack_from("<I", payload, 0xE49C)[0] == 0
                assert struct.unpack_from("<I", payload, 0xE7AC)[0] == 0
                expected_logs = 5 if is_rear else 4
                assert len(logs) == expected_logs, f"{name}: expected {expected_logs} RE16 logs, got {logs}"

    print("PASS [ARM32-ELF] All 9 built vendor/lib/libchromatix_*.so executed in Unicorn ARM32 (all_off=0 diffs, all_on=1:1)")


if __name__ == "__main__":
    cc0, dem376 = emulate_windows_truth()
    test_host_c_all_profiles(cc0, dem376)
    test_built_arm32_elfs(cc0, dem376)
    print("ALL N1 CHROMATIX CHECKS PASSED")
