#!/usr/bin/env python3
"""Emulate ALL 25 blocks of the REAL Windows 10 Mobile MSM8992 VFE44 Autotuner
(0x10100003 @ 0x450614) in qccamcore8992.sys using Unicorn Path A on 0AEACA05.dcc.

Calls each block's real vtable s3 (GetBlockDesc), s4 (Init), and s6 (Update)
across multiple gain/temperature/use-case scenarios and saves exact decoded outputs.
"""
import json
import struct
import sys
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "windows-rear-camera-20261030/parser-port"))
from emulate_full_dcc import FullDCC

OUT = WORK / "camera-re16-20261211/rear-fix/neon-tuning/dcc-decoded/windows-vfe-autotuner-rear.json"

ID_NAMES = {
    0x10300001: "ABF",
    0x10300002: "ASF",
    0x10300003: "BCC",
    0x10300004: "BPC",
    0x10300005: "BF_Stats",
    0x10300006: "BG_Stats",
    0x10300007: "BHIST_Stats",
    0x10300008: "Unknown_08",
    0x10300009: "ChannelGain",
    0x1030000A: "ChromaSuppress",
    0x1030000C: "ColorConversion",
    0x1030000D: "ColorCorrection",
    0x1030000E: "Demosaic",
    0x1030000F: "Gamma",
    0x10300011: "Linearization",
    0x10300012: "LTM",
    0x10300013: "LSC",
    0x10300014: "LumaAdaptation",
    0x10300015: "MCE",
    0x10300016: "RowColSum",
    0x10300017: "SCE",
    0x10300018: "SkinToneDetect",
    0x1030001A: "TNR",
    0x1030001B: "WNR",
    0x1030001C: "WB",
}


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
        # 24 floats = 4 bands (noise_profile_y/cb/cr, denoise_weight_y/cb/cr, edge_softness_y/cb/cr?)
        return {
            "f32": [round(x, 4) for x in struct.unpack("<24f", raw)],
            "i32": list(struct.unpack("<24i", raw)),
        }
    if bname == "TNR" and n == 0x78:
        return {
            "f32": [round(x, 4) for x in struct.unpack("<30f", raw)],
            "i32": list(struct.unpack("<30i", raw)),
        }
    if bname == "ASF" and n == 0x9A4:
        # ASF 9x9 struct (matches chromatix_asf_9x9_type!)
        return {
            "u32_0_8": list(struct.unpack_from("<8I", raw, 0)),
            "f32_0_24": [round(x, 4) for x in struct.unpack_from("<24f", raw, 0)],
            "f32_24_48": [round(x, 4) for x in struct.unpack_from("<24f", raw, 96)],
            "f32_tail_12": [round(x, 4) for x in struct.unpack_from("<12f", raw, n - 48)],
            "raw_head_hex": raw[:64].hex(),
        }
    if bname == "Linearization" and n == 0x120:
        # 16 knee points (u16) + 4x16? Let's dump as u16
        u16s = list(struct.unpack(f"<{n//2}H", raw))
        return {"u16_0_32": u16s[:32], "u16_32_64": u16s[32:64], "u16_tail": u16s[-16:]}
    if bname == "MCE" and n == 0x30:
        return {"bytes_hex": raw.hex(), "u32": [hex(x) for x in struct.unpack("<12I", raw)]}
    if bname == "LTM" and n == 0xA18:
        return {"header_u16": list(struct.unpack_from("<8H", raw, 0)), "nonzero_bytes": sum(1 for x in raw if x != 0)}
    return {"len": n, "head_hex": raw[:32].hex()}


def main():
    d = FullDCC().load()
    dict_ptr = d.r32(d.parser + 0x10)
    out_ptr = d.alloc(8)
    rc = d.call(0x446B4C, dict_ptr, 6, out_ptr)
    assert rc == 0
    hw_iq_obj = d.r32(out_ptr)

    # Construct VFE_10100003 (MSM8992)
    at_obj = d.alloc(0x200)
    d.u.mem_write(at_obj + 0x0C, b"\x01")
    d.w32(at_obj, 0x5E90A8)
    rc = d.call(0x457960, at_obj, 0x10000001, 0x10100003, budget=30_000_000)
    assert rc == 0
    rc2 = d.call(0x450614, at_obj, budget=30_000_000)
    assert rc2 == 0, f"0x450614 failed: {hex(rc2)}"

    vec = d.r32(at_obj + 0x10)
    count = d.r32(vec + 8)
    arr = d.r32(vec + 0x0C)
    print(f"VFE_10100003 registered {count} blocks at 0x{arr:x}")

    # Collect block objects & build state_holders via s3 (GetBlockDesc) and run s4 (Init)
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

        # Build state_holder: 0x100 bytes (supports up to 10 configs: +8+i*12 desc, +0x80+i*4 buf ptr)
        sh = d.alloc(0x140)
        rc3 = d.call(s3, blk, sh)
        n_cfg = d.r32(sh)
        cfgs = []
        for k in range(n_cfg):
            pid = d.r32(sh + 8 + k * 12)
            tid = d.r32(sh + 12 + k * 12)
            sz = d.r32(sh + 16 + k * 12)
            buf = d.alloc(max(sz, 16))
            d.w32(sh + 0x80 + k * 4, buf)
            cfgs.append((pid, tid, sz, buf))

        # Call s4 (Init)
        rc4 = d.call(s4, blk, sh, budget=5_000_000)
        flags4 = d.r32(sh + 4)
        decoded_init = {}
        for pid, tid, sz, buf in cfgs:
            raw = bytes(d.u.mem_read(buf, sz))
            decoded_init[f"0x{pid:08x}"] = decode_buf(bname, pid, raw)

        blocks_info.append((bid, bname, blk, s4, s6, sh, cfgs))
        init_summary[bname] = {
            "block_id": f"0x{bid:08x}",
            "s4": f"0x{s4:06x}",
            "s6": f"0x{s6:06x}",
            "s6_is_noop": (s6 == 0x412440),
            "rc_init": rc4,
            "flags_after_init": flags4,
            "enabled_after_init": bool(flags4 & 1),
            "configs": decoded_init,
        }
        print(f"  [{i:2d}] {bname:16s} en={flags4&1} s6=0x{s6:06x}{'(NOOP)' if s6==0x412440 else '      '} n_cfg={n_cfg} sizes={[c[2] for c in cfgs]}")

    # Now run s6 (Update) across scenarios for the key non-NOOP blocks!
    dcc_holder = d.alloc(0x20)
    d.w32(dcc_holder + 4, hw_iq_obj)
    cresults_dummy = d.alloc(0x2000)
    sub50 = d.alloc(0x2000)
    sub58 = d.alloc(0x2000)
    sub70 = d.alloc(0x2000)
    inp = d.alloc(0x100)

    scenarios = [
        ("vf_ag1x_dg1x_t30_bt601", 0, 0, 10000, 256, 256, 256, 30, 0),
        ("vf_ag2x_dg1x_t30_bt601", 0, 0, 20000, 512, 256, 256, 30, 0),
        ("vf_ag4x_dg1x_t30_bt601", 0, 0, 33333, 1024, 256, 256, 30, 0),
        ("vf_ag8x_dg1x_t30_bt601", 0, 0, 33333, 2048, 256, 256, 30, 0),
        ("vf_ag8x_dg2x_t30_bt601", 0, 0, 33333, 2048, 512, 256, 30, 0),
        ("vf_ag8x_dg4x_t55_bt601", 0, 0, 66000, 2048, 1024, 256, 55, 0),
        ("video_ag1x_dg1x_t30_bt709", 1, 1, 16667, 256, 256, 256, 30, 2),
        ("video_ag4x_dg1x_t35_bt709", 1, 1, 33333, 1024, 256, 256, 35, 2),
        ("video_ag8x_dg2x_t45_bt601lim", 1, 1, 33333, 2048, 512, 256, 45, 1),
        ("still_bypass_mode3", 3, 1, 33333, 1024, 256, 256, 30, 0),
    ]

    focus_blocks = {"ABF", "ASF", "BCC", "BPC", "ChromaSuppress", "ColorConversion", "Demosaic", "Linearization", "LTM", "LumaAdaptation", "MCE", "SCE", "TNR", "WNR"}
    updates_out = {}
    for sc_name, r2_mode, uc_field, exp_us, ag, dg, isp_dg, temp, cspace in scenarios:
        d.u.mem_write(inp, b"\x00" * 0x100)
        d.w32(inp + 0x04, uc_field)
        d.w32(inp + 0x0C, exp_us)
        d.w32(inp + 0x10, ag)
        d.w32(inp + 0x14, dg)
        d.w32(inp + 0x18, isp_dg)
        d.w32(inp + 0x1C, dcc_holder)
        d.u.mem_write(inp + 0x20, bytes([1]))  # temp_valid
        # resolution/crop at +0x24..+0x3b (5344x3744 -> 1920x1080 or 2672x1504)
        d.w32(inp + 0x24, 5344)
        d.w32(inp + 0x28, 3744)
        d.w32(inp + 0x2C, 2672)
        d.w32(inp + 0x30, 1504)
        d.w32(inp + 0x34, 1920)
        d.w32(inp + 0x38, 1080)
        d.w32(inp + 0x48, cresults_dummy)
        d.w32(inp + 0x50, sub50)
        d.u.mem_write(inp + 0x54, bytes([temp & 0xFF]))
        d.w32(inp + 0x58, sub58)
        d.w32(inp + 0x70, sub70)
        d.w32(inp + 0x94, cspace)

        sc_res = {}
        for bid, bname, blk, s4, s6, sh, cfgs in blocks_info:
            if bname not in focus_blocks:
                continue
            if s6 == 0x412440:
                flags = d.r32(sh + 4)
                sc_res[bname] = {"enabled": bool(flags & 1), "s6": "NOOP"}
                continue
            try:
                rc6 = d.call(s6, blk, sh, r2_mode, inp, budget=5_000_000)
                flags = d.r32(sh + 4)
                dec = {}
                for pid, tid, sz, buf in cfgs:
                    raw = bytes(d.u.mem_read(buf, sz))
                    dec[f"0x{pid:08x}"] = decode_buf(bname, pid, raw)
                sc_res[bname] = {"rc": rc6, "enabled": bool(flags & 1), "flags": flags, "configs": dec}
            except Exception as e:
                sc_res[bname] = {"error": str(e)}
        updates_out[sc_name] = sc_res

    out_doc = {
        "source_dcc": "0AEACA05.dcc (block 0x0006)",
        "target_id": "0x10100003 (MSM8992)",
        "init_summary": init_summary,
        "scenarios": updates_out,
    }
    OUT.write_text(json.dumps(out_doc, indent=2) + "\n")
    print(f"\nWrote {OUT} successfully!")

    # Print crisp highlight table for key scenarios
    print("\n=== KEY SCENARIO HIGHLIGHTS (Windows MSM8992 AutoTuner Path A Unicorn) ===")
    for sc_name in ["vf_ag1x_dg1x_t30_bt601", "vf_ag4x_dg1x_t30_bt601", "vf_ag8x_dg2x_t30_bt601", "vf_ag8x_dg4x_t55_bt601", "video_ag4x_dg1x_t35_bt709", "still_bypass_mode3"]:
        print(f"\n--- {sc_name} ---")
        for bn in ["ABF", "BPC", "BCC", "ChromaSuppress", "ColorConversion", "Demosaic", "Linearization", "LTM", "LumaAdaptation", "MCE", "SCE", "ASF", "WNR", "TNR"]:
            v = updates_out[sc_name].get(bn, {})
            if "error" in v:
                print(f"  {bn:16s}: ERROR {v['error']}")
            elif v.get("s6") == "NOOP":
                print(f"  {bn:16s}: enabled={v.get('enabled')} (static from Init)")
            else:
                en = v.get("enabled")
                cfgs = v.get("configs", {})
                brief = str(cfgs)[:115]
                print(f"  {bn:16s}: enabled={en} rc={v.get('rc')} {brief}")


if __name__ == "__main__":
    main()
