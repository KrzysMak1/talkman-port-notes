#!/usr/bin/env python3
"""Decode front Ducati/OV5693-slot DCC (0A214001.dcc vs 0A214000.dcc) using the REAL
ARM parser (0x49b348 / 0x4d0814 + field serializers) AND execute ALL 25 blocks of the
REAL Windows MSM8992 VFE44 Autotuner (0x10100003 @ 0x450614) in Unicorn Path A!
"""
import hashlib
import json
import struct
import sys
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "windows-rear-camera-20261030/parser-port"))
from dump_parameters import ParameterDecoder

OUT_DCC = WORK / "camera-re16-20261211/rear-fix/neon-tuning/dcc-decoded/0A214001-hw-vs-sw.json"
OUT_AT = WORK / "camera-re16-20261211/rear-fix/neon-tuning/dcc-decoded/windows-vfe-autotuner-front.json"

DCC_DIR = WORK / "local-resources/extracted/windows-camera-dsp/dcc"
DCC_BLOCKS = json.loads((WORK / "local-resources/dcc-blocks.json").read_text())

ID_NAMES = {
    0x10300001: "ABF", 0x10300002: "ASF", 0x10300003: "BCC", 0x10300004: "BPC",
    0x10300005: "BF_Stats", 0x10300006: "BG_Stats", 0x10300007: "BHIST_Stats",
    0x10300008: "Unknown_08", 0x10300009: "ChannelGain", 0x1030000A: "ChromaSuppress",
    0x1030000C: "ColorConversion", 0x1030000D: "ColorCorrection", 0x1030000E: "Demosaic",
    0x1030000F: "Gamma", 0x10300011: "Linearization", 0x10300012: "LTM",
    0x10300013: "LSC", 0x10300014: "LumaAdaptation", 0x10300015: "MCE",
    0x10300016: "RowColSum", 0x10300017: "SCE", 0x10300018: "SkinToneDetect",
    0x1030001A: "TNR", 0x1030001B: "WNR", 0x1030001C: "WB",
}


def get_block_bytes(dcc_name, block_id):
    raw = (DCC_DIR / dcc_name).read_bytes()
    entry = next(x for x in DCC_BLOCKS if x["path"] == dcc_name)
    blk = next(b for b in entry["blocks"] if b["id"] == block_id)
    return raw[blk["offset"]: blk["offset"] + blk["size"]]


def summarize_field(f):
    if "value" in f:
        return f["value"]
    if "values" in f:
        v = f["values"]
        if len(v) <= 40:
            return v
        return {"len": len(v), "min": min(v), "max": max(v), "head": v[:10], "tail": v[-4:]}
    return {"opaque_rem": f.get("allocation_remaining_bytes")}


def decode_iq_profile(raw_bytes):
    d = ParameterDecoder()
    buf = d.alloc(len(raw_bytes))
    d.u.mem_write(buf, raw_bytes)
    obj = d.alloc(0x75C)
    res = d.call(0x465EB4, obj, 6)
    assert res == obj
    st = d.call(0x4D0814, obj, buf, len(raw_bytes), obj, budget=60_000_000)
    assert st == 0, f"0x4d0814 failed: {hex(st)}"
    schema = json.loads(Path("$PROJECT/archiwum/aparat/wyniki/windows-rear-driver-20261030/schemas/function-groups.json").read_text())
    lookup = {int(x["function_start_va"], 16): x for x in schema}
    comps = {}
    for offset in range(0, 0x75C, 4):
        vt = d.r32(obj + offset)
        if not 0x5A0000 < vt < 0x600000:
            continue
        fn = d.r32(vt + 0x1C) & ~1
        if fn not in lookup:
            continue
        if "iVersion" in lookup[fn]["names"] and d.u.mem_read(obj + offset + 0x10, 1)[0] == 255:
            continue
        old = d.r32(obj + offset + 4)
        d.w32(obj + offset + 4, d.writer)
        d.records = []
        try:
            d.call(fn, obj + offset, obj, 0, 0, budget=30_000_000)
        finally:
            d.w32(obj + offset + 4, old)
        comps[hex(offset)] = {
            "serializer_va": hex(fn),
            "fields": {f["name"]: summarize_field(f) for f in d.records},
        }
    return comps


def decode_buf(bname, pid, raw):
    n = len(raw)
    if bname in ("BPC", "BCC"):
        if n == 1:
            return raw[0]
        if n == 16:
            return list(struct.unpack("<8H", raw))
    if bname == "ChromaSuppress" and n == 6:
        return list(raw)
    if bname == "ColorConversion" and n == 0x34:
        return {
            "chroma": [round(x, 6) for x in struct.unpack_from("<8f", raw, 0)],
            "cbcr_off": list(struct.unpack_from("<2H", raw, 0x20)),
            "y": [round(x, 6) for x in struct.unpack_from("<3f", raw, 0x24)],
            "y_off": struct.unpack_from("<H", raw, 0x30)[0],
        }
    if bname == "Demosaic" and n == 0x178:
        return {
            "abcc_f": [round(x, 4) for x in struct.unpack_from("<18f", raw, 0)],
            "wk": list(struct.unpack_from("<18i", raw, 0x48)),
            "bk": list(struct.unpack_from("<18i", raw, 0x90)),
            "lk": list(struct.unpack_from("<18i", raw, 0xD8)),
            "flags_120": list(struct.unpack_from("<6I", raw, 0x120)),
            "norm_138": [round(x, 4) for x in struct.unpack_from("<4f", raw, 0x138)] + list(struct.unpack_from("<4I", raw, 0x148)),
            "low_158": [round(x, 4) for x in struct.unpack_from("<4f", raw, 0x158)] + list(struct.unpack_from("<4I", raw, 0x168)),
        }
    if bname == "WNR" and n == 0x60:
        return {"i32": list(struct.unpack("<24i", raw))}
    if bname == "TNR" and n == 0x78:
        return {"i32": list(struct.unpack("<30i", raw))}
    if bname == "ASF" and n == 0x9A4:
        return {
            "u32_0_8": list(struct.unpack_from("<8I", raw, 0)),
            "lut1_head": [round(x, 4) for x in struct.unpack_from("<12f", raw, 96)],
        }
    if bname == "Linearization" and n == 0x120:
        u16s = list(struct.unpack(f"<{n//2}H", raw))
        return {"u16_0_16": u16s[:16], "u16_tail": u16s[-8:]}
    return {"len": n, "head_hex": raw[:32].hex()}


def run_autotuner_front(raw_dcc):
    d = ParameterDecoder()
    wrapper = d.call(0x456C88)
    parser = d.r32(wrapper + 4)
    buf = d.alloc(len(raw_dcc))
    d.u.mem_write(buf, raw_dcc)
    st = d.call(0x49B348, parser, buf, len(raw_dcc), 0, budget=80_000_000)
    assert st == 0, f"0x49b348 failed: {hex(st)}"
    dict_ptr = d.r32(parser + 0x10)
    out_ptr = d.alloc(8)
    rc = d.call(0x446B4C, dict_ptr, 6, out_ptr)
    assert rc == 0
    hw_iq_obj = d.r32(out_ptr)

    at_obj = d.alloc(0x200)
    d.u.mem_write(at_obj + 0x0C, b"\x01")
    d.w32(at_obj, 0x5E90A8)
    assert d.call(0x457960, at_obj, 0x10000001, 0x10100003, budget=30_000_000) == 0
    assert d.call(0x450614, at_obj, budget=30_000_000) == 0

    vec = d.r32(at_obj + 0x10)
    count = d.r32(vec + 8)
    arr = d.r32(vec + 0x0C)
    blocks_info = []
    init_summary = {}
    for i in range(count):
        blk = d.r32(arr + i * 4)
        vt = d.r32(blk)
        bid = d.r32(blk + 4)
        bname = ID_NAMES.get(bid, f"0x{bid:08x}")
        s3 = d.r32(vt + 12) & ~1
        s4 = d.r32(vt + 16) & ~1
        s6 = d.r32(vt + 24) & ~1
        sh = d.alloc(0x140)
        d.call(s3, blk, sh)
        n_cfg = d.r32(sh)
        cfgs = []
        for k in range(n_cfg):
            pid = d.r32(sh + 8 + k * 12)
            tid = d.r32(sh + 12 + k * 12)
            sz = d.r32(sh + 16 + k * 12)
            cbuf = d.alloc(max(sz, 16))
            d.w32(sh + 0x80 + k * 4, cbuf)
            cfgs.append((pid, tid, sz, cbuf))
        rc4 = d.call(s4, blk, sh, budget=5_000_000)
        flags4 = d.r32(sh + 4)
        dec_init = {f"0x{pid:08x}": decode_buf(bname, pid, bytes(d.u.mem_read(cbuf, sz))) for pid, tid, sz, cbuf in cfgs}
        blocks_info.append((bid, bname, blk, s4, s6, sh, cfgs))
        init_summary[bname] = {"block_id": f"0x{bid:08x}", "s4": f"0x{s4:06x}", "s6": f"0x{s6:06x}", "enabled": bool(flags4 & 1), "configs": dec_init}

    dcc_holder = d.alloc(0x20)
    d.w32(dcc_holder + 4, hw_iq_obj)
    cresults_dummy = d.alloc(0x2000)
    sub50, sub58, sub70 = d.alloc(0x2000), d.alloc(0x2000), d.alloc(0x2000)
    inp = d.alloc(0x100)
    scenarios = [
        ("vf_ag1x_dg1x_t30_bt601", 0, 0, 10000, 256, 256, 256, 30, 0),
        ("vf_ag2x_dg1x_t30_bt601", 0, 0, 20000, 512, 256, 256, 30, 0),
        ("vf_ag4x_dg1x_t30_bt601", 0, 0, 33333, 1024, 256, 256, 30, 0),
        ("vf_ag8x_dg1x_t30_bt601", 0, 0, 33333, 2048, 256, 256, 30, 0),
        ("vf_ag8x_dg2x_t30_bt601", 0, 0, 33333, 2048, 512, 256, 30, 0),
        ("video_ag1x_dg1x_t30_bt709", 1, 1, 16667, 256, 256, 256, 30, 2),
        ("video_ag4x_dg1x_t35_bt709", 1, 1, 33333, 1024, 256, 256, 35, 2),
        ("video_ag8x_dg2x_t45_bt601lim", 1, 1, 33333, 2048, 512, 256, 45, 1),
        ("still_bypass_mode3", 3, 1, 33333, 1024, 256, 256, 30, 0),
    ]
    focus = {"ABF", "ASF", "BCC", "BPC", "ChromaSuppress", "ColorConversion", "Demosaic", "Linearization", "LTM", "LumaAdaptation", "MCE", "SCE", "TNR", "WNR"}
    out_sc = {}
    for sc_name, r2_mode, uc_field, exp_us, ag, dg, isp_dg, temp, cspace in scenarios:
        d.u.mem_write(inp, b"\x00" * 0x100)
        d.w32(inp + 0x04, uc_field)
        d.w32(inp + 0x0C, exp_us)
        d.w32(inp + 0x10, ag)
        d.w32(inp + 0x14, dg)
        d.w32(inp + 0x18, isp_dg)
        d.w32(inp + 0x1C, dcc_holder)
        d.u.mem_write(inp + 0x20, bytes([1]))
        d.w32(inp + 0x24, 2592)
        d.w32(inp + 0x28, 1944)
        d.w32(inp + 0x2C, 1296)
        d.w32(inp + 0x30, 972)
        d.w32(inp + 0x34, 1280)
        d.w32(inp + 0x38, 720)
        d.w32(inp + 0x48, cresults_dummy)
        d.w32(inp + 0x50, sub50)
        d.u.mem_write(inp + 0x54, bytes([temp & 0xFF]))
        d.w32(inp + 0x58, sub58)
        d.w32(inp + 0x70, sub70)
        d.w32(inp + 0x94, cspace)
        sc_res = {}
        for bid, bname, blk, s4, s6, sh, cfgs in blocks_info:
            if bname not in focus:
                continue
            if s6 == 0x412440:
                sc_res[bname] = {"enabled": bool(d.r32(sh + 4) & 1), "s6": "NOOP"}
                continue
            try:
                rc6 = d.call(s6, blk, sh, r2_mode, inp, budget=5_000_000)
                dec = {f"0x{pid:08x}": decode_buf(bname, pid, bytes(d.u.mem_read(cbuf, sz))) for pid, tid, sz, cbuf in cfgs}
                sc_res[bname] = {"rc": rc6, "enabled": bool(d.r32(sh + 4) & 1), "configs": dec}
            except Exception as e:
                sc_res[bname] = {"error": str(e)}
        out_sc[sc_name] = sc_res
    return {"source_dcc": "0A214001.dcc (block 0x0006)", "target_id": "0x10100003 (MSM8992)", "init_summary": init_summary, "scenarios": out_sc}


def main():
    # Compare 0A214000 vs 0A214001 blocks
    diffs_00_01 = {}
    for bid in [6, 65179, 0, 32, 33, 12, 14, 5, 65280, 65281, 65284]:
        b0 = get_block_bytes("0A214000.dcc", bid)
        b1 = get_block_bytes("0A214001.dcc", bid)
        diffs_00_01[hex(bid)] = {"equal": b0 == b1, "len0": len(b0), "len1": len(b1)}
    print("0A214000 vs 0A214001 block equality:", diffs_00_01)

    hw_bytes = get_block_bytes("0A214001.dcc", 6)
    sw_bytes = get_block_bytes("0A214001.dcc", 65179)
    print("Decoding 0A214001 HW (0x0006)...")
    hw = decode_iq_profile(hw_bytes)
    print("Decoding 0A214001 SW (0xFE9B)...")
    sw = decode_iq_profile(sw_bytes)

    hw_vs_sw = {}
    for off in sorted(set(hw.keys()) | set(sw.keys())):
        hf = hw.get(off, {}).get("fields", {})
        sf = sw.get(off, {}).get("fields", {})
        d = {}
        for k in sorted(set(hf.keys()) | set(sf.keys())):
            if hf.get(k) != sf.get(k):
                d[k] = {"hw": hf.get(k), "sw": sf.get(k)}
        if d:
            hw_vs_sw[off] = d

    OUT_DCC.write_text(json.dumps({
        "dcc_00_vs_01": diffs_00_01,
        "hw_0006": hw,
        "sw_fe9b": sw,
        "hw_vs_sw_diffs": hw_vs_sw,
    }, indent=2) + "\n")
    print(f"Wrote {OUT_DCC} ({len(hw)} HW comps, {len(sw)} SW comps, {sum(len(v) for v in hw_vs_sw.values())} HW/SW diffs)")

    print("Running VFE_10100003 AutoTuner on 0A214001.dcc...")
    at = run_autotuner_front((DCC_DIR / "0A214001.dcc").read_bytes())
    OUT_AT.write_text(json.dumps(at, indent=2) + "\n")
    print(f"Wrote {OUT_AT}")

    for sc in ["vf_ag1x_dg1x_t30_bt601", "vf_ag4x_dg1x_t30_bt601", "vf_ag8x_dg1x_t30_bt601", "vf_ag8x_dg2x_t30_bt601", "video_ag4x_dg1x_t35_bt709", "still_bypass_mode3"]:
        b = at["scenarios"][sc]
        print(f"\n--- FRONT {sc} ---")
        for k in ["ABF", "BPC", "BCC", "ChromaSuppress", "ColorConversion", "Linearization", "LTM", "LumaAdaptation", "MCE", "SCE", "ASF", "WNR", "TNR"]:
            v = b[k]
            if k in ("BPC", "BCC"):
                c = v["configs"]
                ks = sorted(c.keys())
                print(f"  {k:15s}: en={v['enabled']} off={c[ks[0]][0]} Fmax={c[ks[1]]} Fmin={c[ks[2]]}")
            elif k == "Linearization":
                print(f"  {k:15s}: en={v['enabled']} head={v['configs']['0x1040001c']['u16_0_16'][:4]}")
            elif k == "ColorConversion":
                c = v["configs"]["0x10400014"]
                print(f"  {k:15s}: en={v['enabled']} y={c['y']} y_off={c['y_off']} ch={c['chroma'][:4]}")
            elif k == "ASF":
                print(f"  {k:15s}: en={v['enabled']} rc={v.get('rc')} lut1={v['configs']['0x10400002']['lut1_head'][:5]}")
            elif k == "WNR":
                print(f"  {k:15s}: en={v['enabled']} i32[:12]={v['configs']['0x10400029']['i32'][:12]}")
            elif k == "TNR":
                print(f"  {k:15s}: en={v['enabled']} i32[6:12]={v['configs']['0x10400028']['i32'][6:12]}")
            else:
                print(f"  {k:15s}: en={v['enabled']}")


if __name__ == "__main__":
    main()
