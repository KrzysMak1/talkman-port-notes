#!/usr/bin/env python3
"""Compare the private reference metadata with the prior R01 export."""
import json
from pathlib import Path
from statistics import median
import sys

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
R01 = WORK / "camera-re-20261129"
sys.path[:0] = [str(p) for p in (R01 / "evidence", WORK / "windows-rear-camera-20261030/pythonlib")]
from verify_makernotes import PREFIXES, locate_note, mn

data = json.loads((R01 / "r01/curves.json").read_text())["captured_tone"]
source = WORK.parent / "outputs/windows-ref-session/raw"
tables = mn.tables(mn.DEFAULT_ICAROS)
keys = ("RinR", "GinR", "BinR", "RinG", "GinG", "BinG", "RinB", "GinB", "BinB")
ranges = {stage: [] for stage in PREFIXES}
distinct = {stage: 0 for stage in PREFIXES}
uv_diff = total = 0
for name, expected in data.items():
    path = source / name
    if not path.is_file():
        continue
    _, note = locate_note(path.read_bytes())
    _, payload = mn.decode(note, *tables)
    flat = dict((key, value) for key, value, _ in mn.flatten(mn.parse_container(payload, *tables)))
    for stage, prefix in PREFIXES.items():
        uv = flat[prefix + "ContrastLUTUV"]
        assert uv == expected[stage]["ContrastLUTUV"] and len(uv) == 256
        ranges[stage].append((min(uv), max(uv)))
        stem = prefix[:-1]
        final = tuple(flat[stem + ".SRGBMatrix/" + k] for k in keys)
        plain = tuple(flat[stem + ".plainSRGBMatrix/" + k] for k in keys)
        distinct[stage] += final != plain
    uv_diff += expected["arc_jpeg"]["ContrastLUTUV"] != expected["live_3a"]["ContrastLUTUV"]
    total += 1
assert total
print(json.dumps(dict(pairs=total, different_uv=uv_diff, distinct_matrices=distinct,
    uv_codes={stage: dict(minimum=min(a for a, b in values), maximum=max(b for a, b in values),
                          median_min=median(a for a, b in values), median_max=median(b for a, b in values))
              for stage, values in ranges.items()}), indent=2))
