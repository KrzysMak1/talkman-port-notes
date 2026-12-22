#!/usr/bin/env python3
"""Extract complete numerical tables from 0AEACA05.dcc decoded blocks 0x0006 (HW/VF/Video), 0xFE9B (SW/Still ARC), and 0x0021 (AF/OIS) into topic JSON files."""
import json
from pathlib import Path

WORK = Path("$WORK")
SRC = WORK / "windows-rear-camera-20261030/parser-port"
OUT = WORK / "camera-re16-20261211/rear-fix/neon-tuning/dcc-decoded"

hw = json.load(open(SRC / "complete-parameters-0006.json"))
sw = json.load(open(SRC / "complete-parameters-fe9b.json"))
af = json.load(open(SRC / "parameters-0021.json"))


def comp_dict(doc, idx):
    c = doc["components"][idx]
    d = {}
    for f in c["fields"]:
        d[f["name"]] = f.get("value", f.get("values", f.get("preview")))
    return d


def summarize_val(v):
    if isinstance(v, list) and len(v) > 32:
        nums = [x for x in v if isinstance(x, (int, float))]
        return {
            "len": len(v),
            "min": min(nums) if nums else None,
            "max": max(nums) if nums else None,
            "head": v[:10],
            "tail": v[-4:],
        }
    return v


COMP_NAMES = {
    0: "00_header",
    1: "01_comments",
    2: "02_sensor_info",
    3: "03_ccm_color",
    4: "04_lsc",
    5: "05_awb",
    6: "06_aec_flash",
    7: "07_pedestal_blc",
    8: "08_saturation_points",
    9: "09_linearization",
    10: "10_dpc_bpc",
    11: "11_chroma_nr",
    12: "12_sharpening",
    13: "13_focus_actuator",
    14: "14_cns",
    15: "15_spectral_flash_cal",
    16: "16_tone_vibrance_clarity",
    17: "17_cmcd_noise_model",
    18: "18_color_maps_3dlut",
    19: "19_bayer_spatial_tnr",
    20: "20_bayer_spatial_nr2",
}

diff_report = {}
for idx, cname in COMP_NAMES.items():
    hd = comp_dict(hw, idx)
    sd = comp_dict(sw, idx)
    # Write compact full values (truncating only huge >200-element arrays to stats+head)
    out_obj = {"hw_0006": {}, "sw_fe9b": {}, "hw_vs_sw_diffs": {}}
    all_keys = list(dict.fromkeys(list(hd.keys()) + list(sd.keys())))
    for k in all_keys:
        hv = hd.get(k)
        sv = sd.get(k)
        out_obj["hw_0006"][k] = summarize_val(hv) if isinstance(hv, list) and len(hv) > 64 else hv
        out_obj["sw_fe9b"][k] = summarize_val(sv) if isinstance(sv, list) and len(sv) > 64 else sv
        if hv != sv:
            out_obj["hw_vs_sw_diffs"][k] = {
                "hw": summarize_val(hv),
                "sw": summarize_val(sv),
            }
    (OUT / f"dcc_{cname}.json").write_text(json.dumps(out_obj, indent=2) + "\n")
    diff_report[cname] = {
        "hw_fields": len(hd),
        "sw_fields": len(sd),
        "diff_fields": len(out_obj["hw_vs_sw_diffs"]),
        "diff_names": list(out_obj["hw_vs_sw_diffs"].keys())[:10],
    }

# AF 0x0021
af_d = {f["name"]: f["value"] for f in af["components"][0]["fields"]}
(OUT / "dcc_21_af_ois.json").write_text(json.dumps(af_d, indent=2) + "\n")

print("Extracted all 21 HW/SW components + 0x0021 AF:")
for k, v in diff_report.items():
    print(f"  {k:26s}: hw={v['hw_fields']:2d} sw={v['sw_fields']:2d} diffs={v['diff_fields']:2d} {v['diff_names'][:5]}")
