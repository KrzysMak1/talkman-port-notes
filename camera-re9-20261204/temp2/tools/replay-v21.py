#!/usr/bin/env python3
"""Compare ARC selections with the successful temperature reads in smoke-v21."""
from collections import Counter
from datetime import datetime
from pathlib import Path
import re

root = Path(__file__).resolve().parents[3]
smoke = root / "camera-12l-20261129/smoke-v21"
reads = []
counts = Counter()
for number, line in enumerate((smoke / "logcat.txt").open(), 1):
    if match := re.search(r"SENSOR_TEMP_READ .*generation=(\d+).*c=(-?\d+) status=(\w+) time_us=(\d+)", line):
        gen, celsius, status, stamp = match.groups()
        counts[status] += 1
        if status == "ok":
            reads.append((int(stamp), number, gen, celsius, line[:18]))
    if "ARC_SENSOR_TEMP" not in line or "first_us=" not in line:
        continue
    first = int(re.search(r"first_us=(\d+)", line)[1])
    eligible = [sample for sample in reads if sample[0] <= first]
    stamp, sample_line, gen, celsius, wall = eligible[-1]
    age_ms = (datetime.fromisoformat("2026-" + line[:18]) -
              datetime.fromisoformat("2026-" + wall)).total_seconds() * 1000
    history = [sample[1] for sample in reads[-3:]]
    print(f"ARC={number} sample={sample_line} generation={gen} c={celsius} "
          f"raw_age_us={first-stamp} arc_age_ms={age_ms:.0f} last3={history} "
          f"retained={sample_line in history}")
print(f"userspace reads: {dict(counts)}")
print("kernel reads:", sum("TALKMAN_SENSOR_TEMP sample=" in line
                          for line in (smoke / "dmesg.txt").open()))
