#!/usr/bin/env python3
"""Rank log traffic by PID/TID in the stable pre-shutter preview window."""
from collections import Counter, defaultdict
from pathlib import Path
import re
import sys

scene = Path(__file__).resolve().parents[3] / "phone/scene-1213"
record = re.compile(r"^\d\d-\d\d (\d\d):(\d\d):(\d\d\.\d+) +([0-9]+) +([0-9]+) [VDIWEF] ([^:]+): (.*)")
path = scene / (sys.argv[1] if len(sys.argv) > 1 else "R00-base.logcat.txt")
rows = []
for number, line in enumerate(path.open(errors="replace"), 1):
    if match := record.match(line):
        h, m, sec, pid, tid, tag, body = match.groups()
        rows.append((int(h)*3600 + int(m)*60 + float(sec), pid, tid, tag.strip(), body, number, len(line.encode())))
session = next(r for r in rows if r[4].startswith("WINMODES_SESSION role=preview"))
press = next(r for r in rows if r[3] == "RE16SHUTTER" and r[4] == "press")
begin = session[0] + 3
end = press[0]
daemon = next(r[1] for r in rows if begin <= r[0] < end and r[3] == "mm-camera")
count, size = Counter(), Counter()
tags, bounds = defaultdict(Counter), {}
for time, pid, tid, tag, body, line, length in rows:
    if not begin <= time < end:
        continue
    known_port = tag.startswith(("Talkman", "Lumia"))
    if pid != daemon and not known_port and not body.startswith("TALKMAN_FLASH_URGENT"):
        continue
    key = pid, tid
    count[key] += 1
    size[key] += length
    event = body.split(" ", 1)[0].rstrip(":")
    tags[key][event if "_" in event else tag] += 1
    bounds[key] = (bounds.get(key, (line,))[0], line)
print(f"{path.name} · {end-begin:.3f}s · mm-qcamera-daemon PID {daemon}")
print("PID/TID\tlines\tbytes\tlines/s\tlog lines\tmost common events")
for key, n in count.most_common():
    p, t = key
    first, last = bounds[key]
    events = ", ".join(f"{tag} ({n})" for tag,n in tags[key].most_common(4))
    print(f"{p}/{t}\t{n}\t{size[key]}\t{n/(end-begin):.1f}\t{first}–{last}\t{events}")
