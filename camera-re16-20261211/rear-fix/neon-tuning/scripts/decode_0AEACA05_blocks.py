#!/usr/bin/env python3
"""Decode non-0006/FE9B blocks of 0AEACA05.dcc: metadata (32,12,14,17), I2C init (0,5), OIS (20-25), 18 sensor modes (0xff00..0xff11), RichCaptureTuning (0xfe9d), and header of 0xfe9c."""
import json
import struct
from pathlib import Path

WORK = Path("$WORK")
DCC = (WORK / "local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc").read_bytes()
BLOCKS = {
    b["id"]: b
    for e in json.load(open(WORK / "local-resources/dcc-blocks.json"))
    if e["path"] == "0AEACA05.dcc"
    for b in e["blocks"]
}
OUT = WORK / "camera-re16-20261211/rear-fix/neon-tuning/dcc-decoded"


def get_block(bid):
    b = BLOCKS[bid]
    return DCC[b["offset"] : b["offset"] + b["size"]]


def parse_i2c_triples(raw):
    regs = []
    for i in range(0, len(raw) - 2, 3):
        addr = (raw[i] << 8) | raw[i + 1]
        val = raw[i + 2]
        regs.append((addr, val))
    return regs


def decode_imx230_mode(regs):
    m = {}
    for a, v in regs:
        m[a] = v

    def u16(hi):
        if hi in m and (hi + 1) in m:
            return (m[hi] << 8) | m[hi + 1]
        return None

    return {
        "reg_count": len(regs),
        "csi_lane_mode_0114": m.get(0x0114),
        "csi_data_fmt_0112_0113": [m.get(0x0112), m.get(0x0113)],
        "x_addr_start": u16(0x0344),
        "y_addr_start": u16(0x0346),
        "x_addr_end": u16(0x0348),
        "y_addr_end": u16(0x034A),
        "x_output_size": u16(0x034C),
        "y_output_size": u16(0x034E),
        "x_odd_inc": m.get(0x0383),
        "y_odd_inc": m.get(0x0387),
        "binning_mode_0900": m.get(0x0900),
        "binning_type_0901": m.get(0x0901),
        "binning_weight_0902": m.get(0x0902),
        "scale_mode_0401": m.get(0x0401),
        "scale_m_0404": u16(0x0404),
        "fll_0340": u16(0x0340),
        "llp_0342": u16(0x0342),
        "vt_pix_clk_div_0301": m.get(0x0301),
        "vt_sys_clk_div_0303": m.get(0x0303),
        "pre_pll_clk_div_0305": m.get(0x0305),
        "pll_mult_0306": u16(0x0306),
        "op_pix_clk_div_0309": m.get(0x0309),
        "op_sys_clk_div_030b": m.get(0x030B),
        "pll_ivtst_mult_030e": u16(0x030E),
        "link_freq_0820": ((u16(0x0820) << 16) | u16(0x0822)) if u16(0x0820) is not None and u16(0x0822) is not None else None,
        "hdr_mode_0220": m.get(0x0220),
        "hdr_reso_0221": m.get(0x0221),
        "pdaf_regs": {f"0x{a:04x}": f"0x{v:02x}" for a, v in regs if (0x3100 <= a <= 0x31FF or 0x3800 <= a <= 0x38FF or 0x3030 <= a <= 0x304F or 0x0b00 <= a <= 0x0bff)},
        "pedestal_regs": {f"0x{a:04x}": f"0x{v:02x}" for a, v in regs if (0x0400 <= a <= 0x040f or 0x3000 <= a <= 0x30ff or 0x3200 <= a <= 0x33ff)},
    }


out = {}
# Text/header blocks
for bid, label in [(32, "release_0020"), (12, "resolutions_000c"), (14, "nvm_000e"), (17, "block_0011")]:
    raw = get_block(bid)
    out[label] = {
        "id": bid,
        "offset": BLOCKS[bid]["offset"],
        "size": len(raw),
        "hex": raw.hex(),
        "ascii": "".join(chr(c) if 32 <= c < 127 else "." for c in raw),
    }

# Init & common regs
init_regs = parse_i2c_triples(get_block(0))
out["init_0000"] = {
    "id": 0,
    "offset": BLOCKS[0]["offset"],
    "size": len(get_block(0)),
    "reg_count": len(init_regs),
    "regs": [[f"0x{a:04x}", f"0x{v:02x}"] for a, v in init_regs],
}
blk5_regs = parse_i2c_triples(get_block(5))
out["block_0005"] = {
    "id": 5,
    "offset": BLOCKS[5]["offset"],
    "regs": [[f"0x{a:04x}", f"0x{v:02x}"] for a, v in blk5_regs],
}

# OIS blocks 20..25
out["ois_blocks"] = {}
for bid in [20, 21, 22, 23, 24, 25]:
    r = parse_i2c_triples(get_block(bid))
    out["ois_blocks"][str(bid)] = [[f"0x{a:04x}", f"0x{v:02x}"] for a, v in r]

# 18 sensor modes 0xff00..0xff11
modes = {}
for bid in range(0xFF00, 0xFF12):
    if bid in BLOCKS:
        regs = parse_i2c_triples(get_block(bid))
        modes[f"0x{bid:04x}"] = decode_imx230_mode(regs)
out["sensor_modes"] = modes

# RichCaptureTuning 0xfe9d
rc_raw = get_block(0xFE9D)
out["rich_capture_fe9d"] = {
    "id": 0xFE9D,
    "offset": BLOCKS[0xFE9D]["offset"],
    "size": len(rc_raw),
    "header_hex": rc_raw[:32].hex(),
    "utf16_preview": rc_raw[12:].decode("utf-16le", errors="replace"),
}

# ARC 0xfe9c header + ascii strings
arc_raw = get_block(0xFE9C)
out["arc_fe9c_header"] = {
    "id": 0xFE9C,
    "offset": BLOCKS[0xFE9C]["offset"],
    "size": len(arc_raw),
    "header_hex": arc_raw[:128].hex(),
    "header_ascii": "".join(chr(c) if 32 <= c < 127 else "." for c in arc_raw[:256]),
}

(OUT / "0AEACA05-other-blocks.json").write_text(json.dumps(out, indent=2, ensure_ascii=False) + "\n")
print("Wrote 0AEACA05-other-blocks.json")
print("\n=== 18 IMX230 Sensor Modes in 0AEACA05.dcc ===")
for k, m in modes.items():
    print(f"  {k}: {m['x_output_size']}x{m['y_output_size']} crop=({m['x_addr_start']},{m['y_addr_start']})..({m['x_addr_end']},{m['y_addr_end']}) fmt={m['csi_data_fmt_0112_0113']} bin={m['binning_mode_0900']}/{m['binning_type_0901']} fll={m['fll_0340']} llp={m['llp_0342']} hdr={m['hdr_mode_0220']} link={m['link_freq_0820']}")

print("\n=== RichCaptureTuning 0xfe9d ===")
print(out["rich_capture_fe9d"]["utf16_preview"][:2000])
