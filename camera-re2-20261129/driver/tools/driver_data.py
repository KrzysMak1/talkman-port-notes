"""Dekoduje JPEG, progi CPP oraz zapisane pola strojenia DCC."""
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import struct

DRIVER = Path(__file__).resolve().parents[1]
WORK = DRIVER.parents[1]
BE16 = struct.Struct(">H")
SOF = (0xc0, 0xc1, 0xc2, 0xc3, 0xc5, 0xc6, 0xc7, 0xc9, 0xca, 0xcb, 0xcd, 0xce, 0xcf)


def jpeg_header(data):
    if data[:2] != b"\xff\xd8":
        raise ValueError("Brak SOI JPEG")
    result = {"quantization": []}
    pos = 2
    while pos + 1 < len(data):
        start = pos
        if data[pos] != 255:
            raise ValueError("Brak markera JPEG")
        while pos < len(data) and data[pos] == 255:
            pos += 1
        if pos >= len(data):
            break
        marker = data[pos]
        pos += 1
        if marker in (0xda, 0xd9):
            break
        if pos + 2 > len(data):
            raise ValueError("Ucięty nagłówek JPEG")
        length, = BE16.unpack_from(data, pos)
        end = pos + length
        if length < 2 or end > len(data):
            raise ValueError("Zła długość segmentu JPEG")
        payload = data[pos + 2:end]
        if marker in SOF:
            if len(payload) < 6 or len(payload) != 6 + 3 * payload[5]:
                raise ValueError("Zły format SOF")
            height, width = struct.unpack_from(">HH", payload, 1)
            channels = [tuple(payload[i:i+3]) for i in range(6, len(payload), 3)]
            result.update(sof_offset=start, sof=hex(marker), height=height, width=width, precision=payload[0],
                          components=[(c, sampling >> 4, sampling & 15, q) for c,sampling,q in channels])
        elif marker == 0xdb:
            i = 0
            while i < len(payload):
                pq, tq = payload[i] >> 4, payload[i] & 15
                if pq not in (0, 1) or len(payload) - i - 1 < 64 * (pq + 1):
                    raise ValueError("Ucięta albo nieznana tablica DQT")
                vals = struct.unpack_from(">64" + ("H" if pq else "B"), payload, i + 1)
                result["quantization"].append(dict(offset=pos + 2 + i, component=tq, zigzag=vals))
                i += 1 + 64 * (pq + 1)
        pos = end
    if "sof" not in result:
        raise ValueError("Brak SOF JPEG")
    return result


def cpp_thresholds(data):
    # load_chromatix: VA 0x4004, regular PT_LOAD offset 0x3004.
    base = 0x3004
    if data[:4] != b"\x7fELF" or len(data) < base + 0x7500:
        raise ValueError("Nieznany profil CPP")
    asf_flag, wnr_flag = data[base + 0x13f0], data[base + 0x6fbc]
    if asf_flag not in (0,1) or wnr_flag not in (0,1):
        raise ValueError("Nieznane źródło triggera CPP")
    rows = {}
    for key, ctl, start, stride in (("ASF", asf_flag, 0x13f4 if asf_flag else 0x13fc, 0x9b0),
                                    ("WNR", wnr_flag, 0x6fc0 if wnr_flag else 0x6fc8, 0xe0)):
        fmt = "<ff" if ctl else "<ii"
        rows[key] = dict(control=ctl, points=[
            dict(file_offset=base+start+i*stride, values=struct.unpack_from(fmt, data, base+start+i*stride))
            for i in range(6)])
    return rows


def dcc_fields():
    p = WORK / "windows-rear-camera-20261030/parser-port/complete-parameters-0006.json"
    src = WORK / "local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc"
    obj = json.loads(p.read_text())
    raw = src.read_bytes()
    output = {}
    select = {"0x3b0", "0x418"}
    for component in obj["components"]:
        if component["object_offset"] not in select:
            continue
        fields = {}
        for f in component["fields"]:
            value = f["values"] if "values" in f else f.get("value")
            needle = bytes.fromhex(f["raw_hex"]) if "raw_hex" in f else b""
            if len(needle) < 4:
                offsets = []
            else:
                offsets = [m.start() for m in re.finditer(re.escape(needle), raw)]
            fields[f["name"]] = dict(value=value, exact_raw_match_offset=offsets[0] if len(offsets)==1 else None)
        output[component["object_offset"]] = dict(va=component["original_serializer_va"], fields=fields)
    return output


def original_af_log(path):
    out = []
    active = None
    def time(line):
        match = re.search(r" (\d\d):(\d\d):(\d\d)\.(\d{3})\s", line)
        if not match:
            return None
        h, m, s, ms = map(int, match.groups())
        return ((h * 60 + m) * 60 + s) * 1000 + ms

    for lineno, line in enumerate(path.read_text(errors="replace").splitlines(), 1):
        if "ORIGINAL_AF_BEGIN " in line:
            active = dict(start_line=lineno, begin_ms=time(line), acks=[])
        if active is None:
            continue
        if m := re.search(r"ORIGINAL_LENS_ACK frame=(\d+) physical=(\d+) settling_ms=(\d+)", line):
            frame, dac, settle = map(int,m.groups())
            active["acks"].append(dict(line=lineno, frame=frame, dac=dac, settle_ms=settle, time_ms=time(line)))
        if m := re.search(r"ORIGINAL_AF_STATE .* frame=(\d+) state=([45]) physical=(\d+)", line):
            frame, state, dac = map(int,m.groups())
            active.update(end_line=lineno, elapsed_ms=time(line)-active["begin_ms"], frame=frame, state=state, dac=dac)
            out.append(active)
            active = None
        elif "RESTORE_NATIVE " in line:
            active = None
    return out


def main():
    wp = WORK.parent / "outputs/windows-ref-session/by-test"
    android = WORK / "camera-12l-20261129/flash-exp"
    sets = {"windows": sorted(wp.glob("R08_S1_iso*.jpg")), "android": sorted((android / "raw").glob("*.jpg"))}
    media = {}
    for side, files in sets.items():
        rows = []
        for path in files:
            data = path.read_bytes()
            rows.append(dict(path=str(path.relative_to(WORK.parent)), sha256=hashlib.sha256(data).hexdigest(),
                             **jpeg_header(data)))
        media[side] = rows
        print(side, len(rows), Counter(tuple(tuple(c) for c in r["components"]) for r in rows))
    lib = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib"
    result = dict(jpeg=media, cpp={p.name: cpp_thresholds(p.read_bytes()) for p in
                                  sorted(lib.glob("libchromatix_*_cpp*.so"))},
                  dcc=dcc_fields(), autofocus=original_af_log(android / "logcat.txt"))
    (DRIVER / "evidence/driver-data.json").write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()
