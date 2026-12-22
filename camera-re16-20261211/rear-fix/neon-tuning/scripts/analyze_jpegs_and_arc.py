#!/usr/bin/env python3
"""Deep analysis of JPEG parameters (SOF0, DQT, IJG quality match, DRI, DHT, subsampling,
EXIF/MakerNote) AND ARC/Icaros Analyzer/Renderer configuration for BOTH cameras."""
import glob
import json
import os
import re
import struct
from pathlib import Path

WORK = Path("$WORK")
OUT_JPG = WORK / "camera-re16-20261211/rear-fix/neon-tuning/ours/jpeg-comparison-both.json"
OUT_ARC = WORK / "camera-re16-20261211/rear-fix/neon-tuning/dcc-decoded/arc-icaros-both.json"

# Standard IJG Annex K base tables (in zigzag order as stored in JPEG DQT!)
ZIGZAG = [
     0,  1,  5,  6, 14, 15, 27, 28,
     2,  4,  7, 13, 16, 26, 29, 42,
     3,  8, 12, 17, 25, 30, 41, 43,
     9, 11, 18, 24, 31, 40, 44, 53,
    10, 19, 23, 32, 39, 45, 52, 54,
    20, 22, 33, 38, 46, 51, 55, 60,
    21, 34, 37, 47, 50, 56, 59, 61,
    35, 36, 48, 49, 57, 58, 62, 63,
]
INV_ZIGZAG = [0] * 64
for i, z in enumerate(ZIGZAG):
    INV_ZIGZAG[z] = i

STD_LUMA_NAT = [
    16, 11, 10, 16, 24, 40, 51, 61,
    12, 12, 14, 19, 26, 58, 60, 55,
    14, 13, 16, 24, 40, 57, 69, 56,
    14, 17, 22, 29, 51, 87, 80, 62,
    18, 22, 37, 56, 68, 109, 103, 77,
    24, 35, 55, 64, 81, 104, 113, 92,
    49, 64, 78, 87, 103, 121, 120, 101,
    72, 92, 95, 98, 112, 100, 103, 99,
]
STD_CHROMA_NAT = [
    17, 18, 24, 47, 99, 99, 99, 99,
    18, 21, 26, 66, 99, 99, 99, 99,
    24, 26, 56, 99, 99, 99, 99, 99,
    47, 66, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99,
]


def ijg_table(std_nat, q):
    s = (5000 // q) if q < 50 else (200 - 2 * q)
    nat = [max(1, min(255, (v * s + 50) // 100)) for v in std_nat]
    return [nat[INV_ZIGZAG[i]] for i in range(64)]


def match_ijg(dqt_zz, is_chroma=False):
    std = STD_CHROMA_NAT if is_chroma else STD_LUMA_NAT
    best_q, best_err = None, 10**9
    for q in range(1, 101):
        t = ijg_table(std, q)
        err = sum(abs(a - b) for a, b in zip(dqt_zz, t))
        if err < best_err:
            best_err, best_q = err, q
    return {"nearest_ijg_q": best_q, "l1_err": best_err, "exact_ijg": best_err == 0}


def parse_jpeg(path):
    data = Path(path).read_bytes()
    if not data.startswith(b"\xff\xd8"):
        return {"error": "not jpeg"}
    i = 2
    n = len(data)
    info = {
        "file": str(Path(path).relative_to(WORK)),
        "size_bytes": n,
        "sof": None,
        "dri": None,
        "dht_segments": 0,
        "dqt": {},
        "app_markers": [],
        "has_xmp": b"http://ns.adobe.com/xap" in data[:131072],
        "has_makernote_kurre": (b"003_Run3AAndLSCA" in data[:262144]) or (b"Arc.Task" in data[:262144]),
        "exif_strings": [],
    }
    while i + 2 <= n:
        if data[i] != 0xFF:
            i += 1
            continue
        while i < n and data[i] == 0xFF:
            i += 1
        if i >= n:
            break
        m = data[i]
        i += 1
        if m == 0xD9:
            break
        if m == 0xDA:
            break
        if m in (0xD8, 0x01) or (0xD0 <= m <= 0xD7):
            continue
        if i + 2 > n:
            break
        ln = struct.unpack_from(">H", data, i)[0]
        seg = data[i + 2: i + ln]
        i += ln
        if m in (0xC0, 0xC1, 0xC2):
            prec, h, w, nc = struct.unpack_from(">BHHB", seg, 0)
            comps = []
            for c in range(nc):
                cid, hv, tq = struct.unpack_from(">BBB", seg, 6 + c * 3)
                comps.append({"id": cid, "hv": f"0x{hv:02x}", "tq": tq})
            info["sof"] = {"marker": f"SOF{m-0xC0}", "prec": prec, "w": w, "h": h, "comps": comps}
        elif m == 0xDD and len(seg) >= 2:
            info["dri"] = struct.unpack_from(">H", seg, 0)[0]
        elif m == 0xC4:
            info["dht_segments"] += 1
        elif m == 0xDB:
            p = 0
            while p < len(seg):
                pq_tq = seg[p]
                pq, tq = pq_tq >> 4, pq_tq & 0xF
                p += 1
                if pq == 0:
                    tbl = list(seg[p: p + 64])
                    p += 64
                else:
                    tbl = list(struct.unpack_from(">64H", seg, p))
                    p += 128
                info["dqt"][str(tq)] = {
                    "head8": tbl[:8],
                    "full64": tbl,
                    "ijg": match_ijg(tbl, is_chroma=(tq != 0)),
                }
        elif 0xE0 <= m <= 0xEF:
            tag = seg[:12].split(b"\x00")[0].decode("latin1", errors="ignore")
            info["app_markers"].append(f"APP{m-0xE0}:{tag}({len(seg)}B)")
            if m == 0xE1 and seg.startswith(b"Exif\x00\x00"):
                # Extract printable ASCII runs of interest (Make, Model, Software)
                strs = re.findall(rb"[A-Za-z0-9_.\-/ :]{6,48}", seg[:2048])
                info["exif_strings"] = [s.decode("ascii", errors="ignore") for s in strs[:12]]
    if info["sof"]:
        mp = info["sof"]["w"] * info["sof"]["h"]
        info["bpp"] = round(n * 8.0 / mp, 3) if mp else 0
    return info


def main():
    samples = []
    # All 6 Windows JPEGs (rear + front!)
    for p in sorted(glob.glob(str(WORK / "android-return-20261030/windows-tree/**/*.jpg"), recursive=True)):
        samples.append(("windows", p))
    # Representative port JPEGs (rear & front, ARC & non-ARC & E8 hwjpeg)
    port_candidates = [
        "camera-parity-20261113/full-plan/r02-arc-20261118/results/after-arc-off.jpg",
        "camera-parity-20261113/full-plan/r02-arc-20261118/results/an-rear169.jpg",
        "camera-parity-20261113/full-plan/r02-arc-20261118/results/an-rear43.jpg",
        "camera-parity-20261113/full-plan/r02-arc-20261118/results/an-front.jpg",
        "camera-parity-20261113/full-plan/r02-arc-20261118/results/front-arc-169-v8.jpg",
        "camera-parity-20261113/full-plan/aparat-arc-20261119/aparat-arc-1.jpg",
        "camera-re16-20261211/phone/G2-front.jpg",
        "camera-re16-20261211/phone/H1.jpg",
        "camera-re16-20261211/phone/J1-caf.jpg",
    ]
    # Also find any recent E8 hwjpeg or scene-1217 JPEGs
    for pat in ["camera-re16-20261211/phone/scene-1217/*.jpg", "camera-re16-20261211/phone/**/*hwjpeg*.jpg", "camera-re16-20261211/phone/**/*front*.jpg"]:
        for p in sorted(glob.glob(str(WORK / pat), recursive=True))[:4]:
            rel = str(Path(p).relative_to(WORK))
            if rel not in port_candidates:
                port_candidates.append(rel)
    for rel in port_candidates:
        full = WORK / rel
        if full.exists():
            samples.append(("port", str(full)))

    out_jpg = []
    for origin, p in samples:
        r = parse_jpeg(p)
        r["origin"] = origin
        out_jpg.append(r)

    OUT_JPG.write_text(json.dumps(out_jpg, indent=2) + "\n")
    print(f"Wrote {OUT_JPG} ({len(out_jpg)} JPEGs)")
    for r in out_jpg:
        sof = r.get("sof") or {}
        dqt0 = r.get("dqt", {}).get("0", {})
        dqt1 = r.get("dqt", {}).get("1", {})
        print(f"  [{r['origin']:7s}] {sof.get('w','?')}x{sof.get('h','?')} {r['size_bytes']//1024:5d}KB bpp={r.get('bpp')} dri={r.get('dri')} dht={r.get('dht_segments')} q0={dqt0.get('ijg')} q1={dqt1.get('ijg')} kurre={r.get('has_makernote_kurre')} {Path(r['file']).name}")

    # ARC / Icaros inspection: check targeted directories only (avoid scanning all of android-19!)
    arc_info = {"factory_files": [], "port_arc_settings": {}, "lumia_mft_arc_strings": [], "icaros_pipe_strings": []}
    scan_roots = [
        WORK / "android-19/vendor/msft/talkman",
        WORK / "android-19/device/msft/talkman",
        WORK / "local-resources/extracted",
        WORK / "camera-re16-20261211/phone",
        WORK / "camera-parity-20261113",
    ]
    for sr in scan_roots:
        if not sr.exists():
            continue
        for pat in ["**/windows-factory*.bin", "**/*RichCapture*", "**/*FE9D*"]:
            for p in sorted(glob.glob(str(sr / pat), recursive=True))[:10]:
                if os.path.isfile(p):
                    b = Path(p).read_bytes()
                    strs = [s.decode("ascii", errors="ignore") for s in re.findall(rb"[A-Za-z0-9_.\-/]{5,64}", b)]
                    arc_info["factory_files"].append({
                        "path": str(Path(p).relative_to(WORK)),
                        "size": len(b),
                        "head_hex": b[:32].hex(),
                        "sample_strings": sorted(set(strs))[:40],
                    })
    # Check LumiaDeviceMFT.dll and Icaros.dll strings
    for dll_name, key in [("LumiaDeviceMFT.dll", "lumia_mft_arc_strings"), ("Icaros.dll", "icaros_pipe_strings")]:
        cands = glob.glob(str(WORK / "local-resources/**/" / dll_name), recursive=True)
        cands = [c for c in cands if os.path.isfile(c)]
        if cands:
            b = Path(cands[0]).read_bytes()
            hits = set()
            for m in re.finditer(rb"(?:Arc\.[A-Za-z0-9_.]+|Settings\.[A-Za-z0-9_.]+|R\.[A-Za-z0-9_.]+|ProcessingComplexityLevel|UseGpuAcceleration|LowLightFusion|FlashNoFlash|Analyzer|RichCapture[A-Za-z0-9_]*)", b):
                hits.add(m.group(0).decode("ascii", errors="ignore"))
            arc_info[key] = sorted(hits)[:160]

    # Check port windows_arc/*.c and *.h for all Arc. / Settings. / R. / TALKMAN_ keys
    for fn in sorted(glob.glob(str(WORK / "android-19/device/msft/talkman/camera/windows_arc/*"))):
        if os.path.isfile(fn) and fn.endswith((".c", ".h", ".inc")):
            txt = Path(fn).read_text(errors="ignore")
            hits = sorted(set(re.findall(r'"((?:Arc|Settings|R)\.[A-Za-z0-9_.]+|ProcessingComplexityLevel|UseGpuAcceleration|ThreadPriority|InitializeDevice|InitializeShaders|LowLightFusion|Analyzer|Default|FlashNoFlash|HDR[A-Za-z0-9_]*|TALKMAN_[A-Z0-9_]+)"', txt)))
            if hits:
                arc_info["port_arc_settings"][Path(fn).name] = hits

    OUT_ARC.write_text(json.dumps(arc_info, indent=2) + "\n")
    print(f"\nWrote {OUT_ARC}")
    print("Factory files found:", [(x["path"], x["size"]) for x in arc_info["factory_files"]])
    print("LumiaDeviceMFT Arc/Settings strings:", len(arc_info["lumia_mft_arc_strings"]), arc_info["lumia_mft_arc_strings"][:25])
    print("Port ARC settings files:", list(arc_info["port_arc_settings"].keys()))


if __name__ == "__main__":
    main()
