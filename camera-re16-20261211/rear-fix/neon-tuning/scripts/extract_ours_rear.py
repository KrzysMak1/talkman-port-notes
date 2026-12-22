#!/usr/bin/env python3
"""Extract exact numerical tuning parameters from our LineageOS 19.1 port for REAR IMX230:
- Motorola Chromatix (common, default_video, snapshot, video_4k, hfr_120, snapshot_night, video_ihdr, video_ihdr_4k, cpp_video, cpp_snapshot)
- Windows SMIApp embedded Chromatix (qccamrearsensor_primarySMIApp8992.sys @ 0x3ce38, 0x47aa8, 0x502f8)
- Comparison of Demosaic, ABF3, BPC44, BCC44, Linearization, ColorConv, ChromaSup, MCE, SCE, LTM, CLF, CPP ASF/WNR
Saves to ours/rear-chromatix-comparison.json.
"""
import json
import struct
from pathlib import Path

WORK = Path("$WORK")
REAR_SYS = (WORK / "local-resources/extracted/windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys").read_bytes()
LIBDIR = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib"
OUT = WORK / "camera-re16-20261211/rear-fix/neon-tuning/ours/rear-chromatix-comparison.json"

win_common = REAR_SYS[0x3CE38 : 0x3CE38 + 0xAC6C]
win_cpp = REAR_SYS[0x47AA8 : 0x47AA8 + 0x884C]
win_main = REAR_SYS[0x502F8 : 0x502F8 + 0xE854]


def load_mot(name, sz):
    return (LIBDIR / f"libchromatix_mot_imx230_{name}.so").read_bytes()[0x3004 : 0x3004 + sz]


mot_common = load_mot("common", 0xAC6C)
mot_vid = load_mot("default_video", 0xE854)
mot_snap = load_mot("snapshot", 0xE854)
mot_4k = load_mot("video_4k", 0xE854)
mot_hfr = load_mot("hfr_120", 0xE854)
mot_night = load_mot("snapshot_night", 0xE854)
mot_cpp_vid = load_mot("cpp_video", 0x884C)
mot_cpp_snap = load_mot("cpp_snapshot", 0x884C)


def parse_demosaic(b):
    return {
        "control_00c": struct.unpack_from("<I", b, 0x00C)[0],
        "gain_start": round(struct.unpack_from("<f", b, 0x010)[0], 3),
        "gain_end": round(struct.unpack_from("<f", b, 0x014)[0], 3),
        "lux_start": struct.unpack_from("<I", b, 0x018)[0],
        "lux_end": struct.unpack_from("<I", b, 0x01C)[0],
        "bytes_020_02c": list(b[0x020:0x02C]),
        "control2_034": struct.unpack_from("<I", b, 0x034)[0],
        "gain2_start": round(struct.unpack_from("<f", b, 0x038)[0], 3),
        "gain2_end": round(struct.unpack_from("<f", b, 0x03C)[0], 3),
        "lux2_start": struct.unpack_from("<I", b, 0x040)[0],
        "lux2_end": struct.unpack_from("<I", b, 0x044)[0],
        "abcc_f_048": [round(x, 4) for x in struct.unpack_from("<4f", b, 0x048)],
    }


def parse_bpc_bcc(b, off):
    return {
        "control": struct.unpack_from("<I", b, off)[0],
        "gain_start": round(struct.unpack_from("<f", b, off + 4)[0], 3),
        "gain_end": round(struct.unpack_from("<f", b, off + 8)[0], 3),
        "lux_start": struct.unpack_from("<I", b, off + 12)[0],
        "lux_end": struct.unpack_from("<I", b, off + 16)[0],
        "fmin_norm": b[off + 20],
        "fmax_norm": b[off + 21],
        "fmin_low": b[off + 22],
        "fmax_low": b[off + 23],
        "offsets_norm_u16": list(struct.unpack_from("<8H", b, off + 24)),
        "offsets_low_u16": list(struct.unpack_from("<8H", b, off + 40)),
    }


def parse_color_conv(b):
    # Indoor/lowlight @ 0x67d4 (52 B), outdoor @ 0x6808 (52 B)
    def one(o):
        return {
            "chroma_f": [round(x, 4) for x in struct.unpack_from("<8f", b, o)],
            "cbcr_off": list(struct.unpack_from("<2H", b, o + 0x20)),
            "y_f": [round(x, 4) for x in struct.unpack_from("<3f", b, o + 0x24)],
            "y_off": struct.unpack_from("<H", b, o + 0x30)[0],
        }
    return {"set0_67d4": one(0x67D4), "set1_6808": one(0x6808)}


def parse_chroma_sup(b):
    return {
        "enable_6a2c": struct.unpack_from("<I", b, 0x6A2C)[0],
        "control_6a30": struct.unpack_from("<I", b, 0x6A30)[0],
        "gain_start": round(struct.unpack_from("<f", b, 0x6A34)[0], 3),
        "gain_end": round(struct.unpack_from("<f", b, 0x6A38)[0], 3),
        "lux_start": struct.unpack_from("<I", b, 0x6A3C)[0],
        "lux_end": struct.unpack_from("<I", b, 0x6A40)[0],
        "y_c_thresholds_6a44": list(b[0x6A44:0x6A54]),
    }


def parse_mce(b):
    return {
        "green_boost": round(struct.unpack_from("<f", b, 0x6A58)[0], 4),
        "blue_boost": round(struct.unpack_from("<f", b, 0x6A68)[0], 4),
        "red_boost": round(struct.unpack_from("<f", b, 0x6A78)[0], 4),
        "lux_range_6a60": list(struct.unpack_from("<2H", b, 0x6A60)),
        "enable_6a84": struct.unpack_from("<I", b, 0x6A84)[0],
    }


def parse_sce(b):
    return {
        "enable_6a88": struct.unpack_from("<I", b, 0x6A88)[0],
        "control_6a8c": struct.unpack_from("<I", b, 0x6A8C)[0],
        "gain_start": round(struct.unpack_from("<f", b, 0x6A90)[0], 3),
        "gain_end": round(struct.unpack_from("<f", b, 0x6A94)[0], 3),
        "lux_start": struct.unpack_from("<I", b, 0x6A98)[0],
        "lux_end": struct.unpack_from("<I", b, 0x6A9C)[0],
        "cct_a": list(struct.unpack_from("<2I", b, 0x6AA0)),
        "cct_d65": list(struct.unpack_from("<2I", b, 0x6AA8)),
        "tri0_6ab0_i32": list(struct.unpack_from("<6i", b, 0x6AB0)),
    }


def parse_ltm(b):
    return {
        "enabled_b_e49c": struct.unpack_from("<I", b, 0xE49C)[0],
        "weight_a_e4c8": round(struct.unpack_from("<f", b, 0xE4C8)[0], 4),
        "set_b_head": list(struct.unpack_from("<6I", b, 0xE4D0)),
        "set_a_head": list(struct.unpack_from("<6I", b, 0xE7AC)),
    }


def parse_abf_summary(b):
    # ABF3 starts around 0x0600, 6 regions; check gain triggers and first noise_std floats
    # Scan for plausible gain trigger floats (1.0..64.0) in 0x0580..0x0700
    f32 = [round(struct.unpack_from("<f", b, o)[0], 3) for o in range(0x05E0, 0x0660, 4)]
    u32 = list(struct.unpack_from("<16I", b, 0x05E0))
    return {"u32_05e0": u32[:12], "f32_05e0": f32[:16]}


def parse_cpp(b):
    # ASF_CONTROL = 0x13f0, ASF_ROWS = 0x13f4 stride 0x9b0 (6 rows)
    # WNR_CONTROL = 0x6fbc, WNR_ROWS = 0x6fc0 stride 0xe0 (6 rows)
    asf_rows = []
    for r in range(6):
        ro = 0x13F4 + r * 0x9B0
        g0, g1 = struct.unpack_from("<2f", b, ro)
        l0, l1 = struct.unpack_from("<2I", b, ro + 8)
        # First 8 floats of lut1 (inside asf_9x9 payload after 16B trigger header -> ro+0x10 + 0x40 = ro+0x50)
        lut1_head = [round(x, 4) for x in struct.unpack_from("<8f", b, ro + 0x50)]
        asf_rows.append({"gain": [round(g0, 3), round(g1, 3)], "lux": [l0, l1], "lut1_head": lut1_head})
    wnr_rows = []
    for r in range(6):
        ro = 0x6FC0 + r * 0xE0
        g0, g1 = struct.unpack_from("<2f", b, ro)
        l0, l1 = struct.unpack_from("<2I", b, ro + 8)
        # WNR floats/params after 16B header
        np_y = [round(x, 4) for x in struct.unpack_from("<4f", b, ro + 0x10)]
        np_cb = [round(x, 4) for x in struct.unpack_from("<4f", b, ro + 0x20)]
        np_cr = [round(x, 4) for x in struct.unpack_from("<4f", b, ro + 0x30)]
        wnr_rows.append({"gain": [round(g0, 3), round(g1, 3)], "lux": [l0, l1], "np_y": np_y, "np_cb": np_cb, "np_cr": np_cr})
    # Also check non-ASF/non-WNR byte diffs in cpp (0x0000..0x13f0, 0x4e14..0x6fbc, 0x7500..0x884c)
    return {
        "asf_control": struct.unpack_from("<I", b, 0x13F0)[0],
        "asf_rows": asf_rows,
        "wnr_control": struct.unpack_from("<I", b, 0x6FBC)[0],
        "wnr_rows": wnr_rows,
    }


def parse_linear_common(b):
    # Linearization40 in common.so: offsets 0x14c, 0x26c, ... (black levels at start of each 0x120 table)
    # Check 0x002c..0x014c
    return {
        "header_0000_002c": [hex(x) for x in struct.unpack_from("<11I", b, 0)],
        "table0_014c_u16": list(struct.unpack_from("<16H", b, 0x014C)),
        "table1_026c_u16": list(struct.unpack_from("<16H", b, 0x026C)),
    }


out = {
    "demosaic": {
        "win_smiapp_0x502f8": parse_demosaic(win_main),
        "mot_default_video": parse_demosaic(mot_vid),
        "mot_snapshot": parse_demosaic(mot_snap),
    },
    "bpc44": {
        "win_smiapp_0x502f8": parse_bpc_bcc(win_main, 0x3C98),
        "mot_default_video": parse_bpc_bcc(mot_vid, 0x3C98),
        "mot_snapshot": parse_bpc_bcc(mot_snap, 0x3C98),
        "mot_video_4k": parse_bpc_bcc(mot_4k, 0x3C98),
        "mot_hfr_120": parse_bpc_bcc(mot_hfr, 0x3C98),
        "mot_snapshot_night": parse_bpc_bcc(mot_night, 0x3C98),
    },
    "bcc44": {
        "win_smiapp_0x502f8": parse_bpc_bcc(win_main, 0x3CD8),
        "mot_default_video": parse_bpc_bcc(mot_vid, 0x3CD8),
        "mot_snapshot": parse_bpc_bcc(mot_snap, 0x3CD8),
    },
    "color_conversion": {
        "win_smiapp_0x502f8": parse_color_conv(win_main),
        "mot_default_video": parse_color_conv(mot_vid),
        "mot_snapshot": parse_color_conv(mot_snap),
    },
    "chroma_suppress": {
        "win_smiapp_0x502f8": parse_chroma_sup(win_main),
        "mot_default_video": parse_chroma_sup(mot_vid),
        "mot_snapshot": parse_chroma_sup(mot_snap),
    },
    "mce40": {
        "win_smiapp_0x502f8": parse_mce(win_main),
        "mot_default_video": parse_mce(mot_vid),
        "mot_snapshot": parse_mce(mot_snap),
    },
    "sce40": {
        "win_smiapp_0x502f8": parse_sce(win_main),
        "mot_default_video": parse_sce(mot_vid),
        "mot_snapshot": parse_sce(mot_snap),
    },
    "ltm44": {
        "win_smiapp_0x502f8": parse_ltm(win_main),
        "mot_default_video": parse_ltm(mot_vid),
        "mot_snapshot": parse_ltm(mot_snap),
        "mot_video_4k": parse_ltm(mot_4k),
    },
    "abf3_head": {
        "win_smiapp_0x502f8": parse_abf_summary(win_main),
        "mot_default_video": parse_abf_summary(mot_vid),
        "mot_snapshot": parse_abf_summary(mot_snap),
    },
    "linearization_common": {
        "win_smiapp_0x3ce38": parse_linear_common(win_common),
        "mot_common": parse_linear_common(mot_common),
    },
    "cpp": {
        "win_smiapp_0x47aa8": parse_cpp(win_cpp),
        "mot_cpp_video": parse_cpp(mot_cpp_vid),
        "mot_cpp_snapshot": parse_cpp(mot_cpp_snap),
        "non_asf_wnr_byte_diffs_cpp_video": {
            "0x0000_0x13f0": sum(1 for a, b in zip(win_cpp[:0x13F0], mot_cpp_vid[:0x13F0]) if a != b),
            "0x4e14_0x6fbc": sum(1 for a, b in zip(win_cpp[0x4E14:0x6FBC], mot_cpp_vid[0x4E14:0x6FBC]) if a != b),
            "0x7500_0x884c": sum(1 for a, b in zip(win_cpp[0x7500:], mot_cpp_vid[0x7500:]) if a != b),
        },
    },
}

OUT.write_text(json.dumps(out, indent=2) + "\n")
print(f"Wrote {OUT}")
print("\nCPP non-ASF/WNR diffs (win 0x47aa8 vs mot_cpp_video):", out["cpp"]["non_asf_wnr_byte_diffs_cpp_video"])
print("CPP ASF row 0 lut1_head:")
print("  win 0x47aa8 :", out["cpp"]["win_smiapp_0x47aa8"]["asf_rows"][0]["lut1_head"])
print("  mot cpp_vid :", out["cpp"]["mot_cpp_video"]["asf_rows"][0]["lut1_head"])
print("  mot cpp_snap:", out["cpp"]["mot_cpp_snapshot"]["asf_rows"][0]["lut1_head"])
print("CPP WNR row 0 np_y:")
print("  win 0x47aa8 :", out["cpp"]["win_smiapp_0x47aa8"]["wnr_rows"][0]["np_y"])
print("  mot cpp_vid :", out["cpp"]["mot_cpp_video"]["wnr_rows"][0]["np_y"])
print("  mot cpp_snap:", out["cpp"]["mot_cpp_snapshot"]["wnr_rows"][0]["np_y"])
