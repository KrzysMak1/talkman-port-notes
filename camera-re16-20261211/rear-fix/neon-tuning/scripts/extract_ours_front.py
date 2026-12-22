#!/usr/bin/env python3
"""Extract & compare front libchromatix_ov5693_*.so against Windows
qccamfrontsensor_secondarySMIApp8992.sys embedded Chromatix 0x0304 blobs."""
import json
import struct
from pathlib import Path

WORK = Path("$WORK")
FRONT_SYS = WORK / "local-resources/extracted/windows-camera-dsp/qccamfrontsensor_secondarySMIApp8992.sys"
LIB_DIR = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib"
OUT = WORK / "camera-re16-20261211/rear-fix/neon-tuning/ours/front-chromatix-comparison.json"

DATA_OFF = 0x3004  # ELF .data start in Clark libchromatix_*.so


def load_so_blob(name, expected_len):
    raw = (LIB_DIR / name).read_bytes()
    # Confirm chromatix_version == 0x0304 at DATA_OFF
    ver = struct.unpack_from("<H", raw, DATA_OFF)[0]
    assert ver == 0x0304, f"{name}: unexpected version {hex(ver)} at {hex(DATA_OFF)}"
    return raw[DATA_OFF: DATA_OFF + expected_len]


def parse_isp(blob):
    return {
        "demosaic": {
            "control_00c": struct.unpack_from("<I", blob, 0x000C)[0],
            "gain_start": round(struct.unpack_from("<f", blob, 0x0010)[0], 4),
            "gain_end": round(struct.unpack_from("<f", blob, 0x0014)[0], 4),
            "lux_start": struct.unpack_from("<I", blob, 0x0018)[0],
            "lux_end": struct.unpack_from("<I", blob, 0x001C)[0],
            "bytes_020_02c": list(blob[0x0020:0x002C]),
            "control2_034": struct.unpack_from("<I", blob, 0x0034)[0],
            "gain2_start": round(struct.unpack_from("<f", blob, 0x0038)[0], 4),
            "gain2_end": round(struct.unpack_from("<f", blob, 0x003C)[0], 4),
            "abcc_f_048": [round(x, 4) for x in struct.unpack_from("<4f", blob, 0x0048)],
        },
        "bpc44": {
            "control": struct.unpack_from("<I", blob, 0x3C98)[0],
            "gain_start": round(struct.unpack_from("<f", blob, 0x3C9C)[0], 4),
            "gain_end": round(struct.unpack_from("<f", blob, 0x3CA0)[0], 4),
            "lux_start": struct.unpack_from("<I", blob, 0x3CA4)[0],
            "lux_end": struct.unpack_from("<I", blob, 0x3CA8)[0],
            "fmin_norm": blob[0x3CAC],
            "fmax_norm": blob[0x3CAD],
            "fmin_low": blob[0x3CAE],
            "fmax_low": blob[0x3CAF],
            "offsets_norm_u16": list(struct.unpack_from("<8H", blob, 0x3CB0)),
            "offsets_low_u16": list(struct.unpack_from("<8H", blob, 0x3CC0)),
        },
        "bcc44": {
            "control": struct.unpack_from("<I", blob, 0x3CD8)[0],
            "gain_start": round(struct.unpack_from("<f", blob, 0x3CDC)[0], 4),
            "gain_end": round(struct.unpack_from("<f", blob, 0x3CE0)[0], 4),
            "fmin_norm": blob[0x3CEC],
            "fmax_norm": blob[0x3CED],
            "fmin_low": blob[0x3CEE],
            "fmax_low": blob[0x3CEF],
            "offsets_norm_u16": list(struct.unpack_from("<8H", blob, 0x3CF0)),
            "offsets_low_u16": list(struct.unpack_from("<8H", blob, 0x3D00)),
        },
        "color_conversion": {
            "set0_67d4": {
                "chroma_f": [round(x, 6) for x in struct.unpack_from("<8f", blob, 0x67D4)],
                "cbcr_off": list(struct.unpack_from("<2H", blob, 0x67F4)),
                "y_f": [round(x, 6) for x in struct.unpack_from("<3f", blob, 0x67F8)],
                "y_off": struct.unpack_from("<H", blob, 0x6804)[0],
            },
            "set1_6808": {
                "chroma_f": [round(x, 6) for x in struct.unpack_from("<8f", blob, 0x6808)],
                "cbcr_off": list(struct.unpack_from("<2H", blob, 0x6828)),
                "y_f": [round(x, 6) for x in struct.unpack_from("<3f", blob, 0x682C)],
                "y_off": struct.unpack_from("<H", blob, 0x6838)[0],
            },
        },
        "chroma_suppress": {
            "enable_6a2c": struct.unpack_from("<I", blob, 0x6A2C)[0],
            "control_6a30": struct.unpack_from("<I", blob, 0x6A30)[0],
            "gain_start": round(struct.unpack_from("<f", blob, 0x6A34)[0], 4),
            "gain_end": round(struct.unpack_from("<f", blob, 0x6A38)[0], 4),
            "y_c_thresholds_6a44": list(blob[0x6A44:0x6A54]),
        },
        "mce40": {
            "green_boost": round(struct.unpack_from("<f", blob, 0x6A58)[0], 4),
            "blue_boost": round(struct.unpack_from("<f", blob, 0x6A68)[0], 4),
            "red_boost": round(struct.unpack_from("<f", blob, 0x6A78)[0], 4),
            "lux_range_6a60": list(struct.unpack_from("<2H", blob, 0x6A60)),
            "enable_6a84": struct.unpack_from("<I", blob, 0x6A84)[0],
        },
        "sce40": {
            "enable_6a88": struct.unpack_from("<I", blob, 0x6A88)[0],
            "control_6a8c": struct.unpack_from("<I", blob, 0x6A8C)[0],
            "gain_start": round(struct.unpack_from("<f", blob, 0x6A90)[0], 4),
            "gain_end": round(struct.unpack_from("<f", blob, 0x6A94)[0], 4),
            "cct_a": list(struct.unpack_from("<2I", blob, 0x6AA0)),
            "cct_d65": list(struct.unpack_from("<2I", blob, 0x6AA8)),
            "tri0_6ab0_i32": list(struct.unpack_from("<6i", blob, 0x6AB0)),
        },
        "ltm44": {
            "enabled_b_e49c": struct.unpack_from("<I", blob, 0xE49C)[0],
            "weight_a_e4c8": round(struct.unpack_from("<f", blob, 0xE4C8)[0], 4),
            "set_b_head": list(struct.unpack_from("<6I", blob, 0xE4D0)),
            "set_a_head": list(struct.unpack_from("<6I", blob, 0xE7AC)),
        },
    }


def parse_cpp(blob):
    asf_rows = []
    for i in range(6):
        off = 0x13F4 + i * 0x9B0
        g0, g1 = struct.unpack_from("<2f", blob, off)
        l0, l1 = struct.unpack_from("<2I", blob, off + 8)
        lut1 = [round(x, 4) for x in struct.unpack_from("<6f", blob, off + 0x470)]
        lim_p, lim_n = struct.unpack_from("<2i", blob, off + 0x98C)
        asf_rows.append({"gain": [round(g0, 3), round(g1, 3)], "lux": [l0, l1], "lut1_head": lut1, "limits": [lim_p, lim_n]})
    wnr_rows = []
    for i in range(6):
        off = 0x6FC0 + i * 0xE0
        g0, g1 = struct.unpack_from("<2f", blob, off)
        l0, l1 = struct.unpack_from("<2I", blob, off + 8)
        y = [round(x, 4) for x in struct.unpack_from("<4f", blob, off + 0x20)]
        cb = [round(x, 4) for x in struct.unpack_from("<4f", blob, off + 0x40)]
        cr = [round(x, 4) for x in struct.unpack_from("<4f", blob, off + 0x60)]
        yb = [round(x, 4) for x in struct.unpack_from("<4f", blob, off + 0xB0)]
        wnr_rows.append({"gain": [round(g0, 3), round(g1, 3)], "lux": [l0, l1], "y": y, "cb": cb, "cr": cr, "y_blend": yb})
    return {
        "asf_control": blob[0x13F0],
        "wnr_control": blob[0x6FBC],
        "asf_rows": asf_rows,
        "wnr_rows": wnr_rows,
    }


def main():
    sys_raw = FRONT_SYS.read_bytes()
    win_common = sys_raw[0x03CE38: 0x03CE38 + 0xAC6C]
    win_cpp = sys_raw[0x047AA8: 0x047AA8 + 0x884C]
    win_isp = sys_raw[0x0502F8: 0x0502F8 + 0xE854]
    assert struct.unpack_from("<H", win_common, 0)[0] == 0x0304
    assert struct.unpack_from("<H", win_cpp, 0)[0] == 0x0304
    assert struct.unpack_from("<H", win_isp, 0)[0] == 0x0304

    ov_common = load_so_blob("libchromatix_ov5693_common.so", 0xAC6C)
    ov_video = load_so_blob("libchromatix_ov5693_video.so", 0xE854)
    ov_snap = load_so_blob("libchromatix_ov5693_snapshot.so", 0xE854)

    res = {
        "byte_diffs": {
            "common_vs_win_0x3ce38": sum(a != b for a, b in zip(ov_common, win_common)),
            "video_vs_win_0x502f8": sum(a != b for a, b in zip(ov_video, win_isp)),
            "snapshot_vs_win_0x502f8": sum(a != b for a, b in zip(ov_snap, win_isp)),
            "abf3_video_vs_win": sum(a != b for a, b in zip(ov_video[0x0600:0x2A00], win_isp[0x0600:0x2A00])),
            "abf3_snapshot_vs_win": sum(a != b for a, b in zip(ov_snap[0x0600:0x2A00], win_isp[0x0600:0x2A00])),
        },
        "isp": {
            "win_smiapp_0x502f8": parse_isp(win_isp),
            "ov5693_video": parse_isp(ov_video),
            "ov5693_snapshot": parse_isp(ov_snap),
        },
        "cpp": {
            "win_smiapp_0x47aa8": parse_cpp(win_cpp),
        },
    }
    for role in ["preview", "video", "snapshot", "liveshot"]:
        b = load_so_blob(f"libchromatix_ov5693_cpp_{role}.so", 0x884C)
        res["cpp"][f"ov5693_cpp_{role}"] = parse_cpp(b)
        res["byte_diffs"][f"cpp_{role}_vs_win_0x47aa8"] = sum(a != c for a, c in zip(b, win_cpp))

    OUT.write_text(json.dumps(res, indent=2) + "\n")
    print(f"Wrote {OUT}")
    print("Byte diffs:", json.dumps(res["byte_diffs"], indent=2))
    for k in ["demosaic", "bpc44", "bcc44", "color_conversion", "chroma_suppress", "mce40", "sce40", "ltm44"]:
        print(f"\n=== {k} ===")
        for prof in ["ov5693_video", "ov5693_snapshot"]:
            print(f"  {prof}: {res['isp'][prof][k]}")


if __name__ == "__main__":
    main()
