#!/usr/bin/env python3
"""Offline test for RE16 P3 #3: re16.bpc44 (Unicorn 0x52b4dc + Host C on real talkman_ltm_chromatix.c)."""
import struct
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, "$WORK/camera-re16-20261211/v2/tests")
from pe_unicorn_v2 import ArmPeEmulator, BIN_CORE, BIN_REAR, WORK, run_host_c

VEND = WORK / "android-19/vendor/msft/talkman"
VLIB = VEND / "proprietary/vendor/lib"


def load_windows_isp_chromatix() -> bytes:
    rear_sys = BIN_REAR.read_bytes()
    sig = struct.pack("<6I", 1, 256, 461, 4096, 5, 20)
    base = rear_sys.find(sig) - (0x117B0 - 0x3004)
    assert base > 0
    return rear_sys[base : base + 0xE854]


def test_unicorn_0x52b4dc():
    """Emulate qccamcore:0x0052b4dc (isp_bpc44_config) on Windows vs Clark lowlight params."""
    emu = ArmPeEmulator(BIN_CORE)
    obj = emu.alloc(0x40)
    hw = emu.alloc(0x40)
    emu.write_u32(obj + 4, hw)
    th_buf = emu.alloc(0x20)
    fmax_p = emu.alloc(0x10)
    fmin_p = emu.alloc(0x10)

    # 1. Windows lowlight: fmax=64, fmin=32, thresholds=(20,2)x4
    emu.write(th_buf, struct.pack("<8H", 20, 2, 20, 2, 20, 2, 20, 2))
    emu.write(fmax_p, struct.pack("<H", 64))
    emu.write(fmin_p, struct.pack("<H", 32))
    emu.call(0x0052B4DC, args=(obj, th_buf, fmax_p, fmin_p))
    out_win = struct.unpack("<10H", emu.read(hw + 6, 20))
    assert out_win == (64, 32, 20, 2, 20, 2, 20, 2, 20, 2), f"Win BPC44 mismatch: {out_win}"

    # 2. Clark snapshot lowlight: fmax=64, fmin=64, thresholds=(0,0)x4 -> fmin clamped to fmax-1=63
    emu.write(th_buf, struct.pack("<8H", 0, 0, 0, 0, 0, 0, 0, 0))
    emu.write(fmax_p, struct.pack("<H", 64))
    emu.write(fmin_p, struct.pack("<H", 64))
    emu.call(0x0052B4DC, args=(obj, th_buf, fmax_p, fmin_p))
    out_clark = struct.unpack("<10H", emu.read(hw + 6, 20))
    assert out_clark == (64, 63, 0, 0, 0, 0, 0, 0, 0, 0), f"Clark BPC44 mismatch: {out_clark}"

    # 3. Clamp edge case: fmax=0 -> 1, fmin=0 -> 1
    emu.write(fmax_p, struct.pack("<H", 0))
    emu.write(fmin_p, struct.pack("<H", 0))
    emu.call(0x0052B4DC, args=(obj, th_buf, fmax_p, fmin_p))
    assert struct.unpack("<2H", emu.read(hw + 6, 4)) == (1, 1)
    print("PASS [3A] Unicorn qccamcore:0x52b4dc: Win=(64,32,(20,2)x4) vs Clark snap=(64,63,(0,0)x4)")


def test_host_c_real_wrapper():
    """Compile real vendor/msft/talkman/talkman_ltm_chromatix.c against real snapshot & video donors."""
    win = load_windows_isp_chromatix()
    win_bpc = win[0x3C98:0x3CD0]
    win_bcc = win[0x3CD8:0x3D10]

    with tempfile.TemporaryDirectory(prefix="re16_inc_") as inc_dir:
        sys_dir = Path(inc_dir) / "sys"
        sys_dir.mkdir()
        (sys_dir / "system_properties.h").write_text(
            "#ifndef MOCK_SYS_PROPS_H\n#define MOCK_SYS_PROPS_H\n"
            "#define PROP_VALUE_MAX 92\n"
            "int __system_property_get(const char *name, char *value);\n#endif\n"
        )
        for donor_name in ("libchromatix_mot_imx230_snapshot.so", "libchromatix_mot_imx230_default_video.so"):
            donor = (VLIB / donor_name).read_bytes()[0x3004 : 0x3004 + 0xE854]
            assert len(donor) == 0xE854

            for bpc_prop, ltm_prop in (("0", "0"), ("1", "0"), ("1", "1")):
                src = f"""
#include <assert.h>
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <sys/system_properties.h>

int __system_property_get(const char *name, char *value) {{
    const char *s = "0";
    if (!strcmp(name, "persist.vendor.camera.talkman.re16.bpc44")) s = "{bpc_prop}";
    else if (!strcmp(name, "persist.camera.talkman.winltm")) s = "{ltm_prop}";
    strncpy(value, s, PROP_VALUE_MAX - 1);
    value[PROP_VALUE_MAX - 1] = 0;
    return (int)strlen(value);
}}

unsigned char talkman_chromatix_data[0xe854];
#include "{VEND}/talkman_ltm_chromatix.c"

int main(void) {{
    FILE *f = fopen("{VLIB / donor_name}", "rb");
    assert(f && fseek(f, 0x3004, SEEK_SET) == 0);
    assert(fread(talkman_chromatix_data, 1, 0xe854, f) == 0xe854);
    fclose(f);
    unsigned char orig[0xe854];
    memcpy(orig, talkman_chromatix_data, 0xe854);

    void *p = load_chromatix();
    assert(p == talkman_chromatix_data);

    const uint8_t win_bpc[56] = {{ {",".join(str(b) for b in win_bpc)} }};
    const uint8_t win_bcc[56] = {{ {",".join(str(b) for b in win_bcc)} }};

    if ("{bpc_prop}"[0] == '0') {{
        assert(memcmp(talkman_chromatix_data, orig, 0xe854) == 0);
    }} else {{
        assert(memcmp(talkman_chromatix_data + 0x3c98, win_bpc, 56) == 0);
        assert(memcmp(talkman_chromatix_data + 0x3cd8, win_bcc, 56) == 0);
        /* Verify Clark bpc44_get_min_max cross-check invariant */
        assert(talkman_chromatix_data[0x3cec] <= talkman_chromatix_data[0x3cad]);
        assert(talkman_chromatix_data[0x3cee] <= talkman_chromatix_data[0x3caf]);
        /* Verify zero unintended byte diffs outside BPC44/BCC44 when winltm=0 */
        if ("{ltm_prop}"[0] == '0') {{
            unsigned diff = 0;
            for (size_t i = 0; i < 0xe854; ++i) {{
                if ((i >= 0x3c98 && i < 0x3cd0) || (i >= 0x3cd8 && i < 0x3d10)) continue;
                if (talkman_chromatix_data[i] != orig[i]) ++diff;
            }}
            assert(diff == 0);
        }}
    }}
    printf("OK {donor_name} re16.bpc44={bpc_prop} winltm={ltm_prop}\\n");
    return 0;
}}
"""
                out = run_host_c(src, include_dirs=(inc_dir,), ldflags=("-lpthread",))
                print(" ", out.strip())
    print("PASS [3B] Host C: real talkman_ltm_chromatix.c matches Windows @ 0x502f8 byte-for-byte on snapshot & video")


if __name__ == "__main__":
    test_unicorn_0x52b4dc()
    test_host_c_real_wrapper()
    print("ALL RE16 P3 #3 (re16.bpc44) TESTS PASSED")
