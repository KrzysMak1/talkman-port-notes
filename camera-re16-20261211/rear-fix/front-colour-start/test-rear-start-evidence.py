"""Rear start: rearstart=1 vs 0 in daylight (rear-start4, 4 runs each).

Evidence for the round 4 diagnosis: rearstart=1 latched the RE16 AWB controls
{0,1} (no frame skipping) for the whole session, so the AWB result changed on
about every second frame instead of every fourth, and the preview left its
settled colour on 2x more frames. The first frames are the same in both."""
import re
import statistics
from pathlib import Path

d = Path(__file__).resolve().parent / "rear-start4"
runs = {0: ["v0r1", "v0r1b", "v0r2", "v0r2b"], 1: ["v1r1", "v1r1b", "v1r2", "v1r2b"]}


def rgb(name):
    return [tuple(int(x) for x in line.split()[1:4]) for line in (d / f"{name}.rgb").read_text().splitlines()]


def deviating(name):
    frames = rgb(name)
    first = next(i for i, p in enumerate(frames) if i > 15 and p[0] >= 80)
    seg = frames[first + 4:]
    med = [statistics.median(p[k] for p in seg) for k in range(3)]
    return sum(1 for p in seg if abs(p[0] - med[0]) > 3 or abs(p[2] - med[2]) > 4), first


def hash_change_ratio(name):
    seen = []
    for line in (d / f"{name}.logcat.txt").read_text(errors="replace").splitlines():
        m = re.search(r"WIN_SRGB_SOURCE sensor=0 .*srcFrame=(\d+) .*awbHash=([0-9a-f]+)", line)
        if m and 20 <= int(m.group(1)) <= 80:
            seen.append(m.group(2))
    changes = sum(1 for a, b in zip(seen, seen[1:]) if a != b)
    return changes / max(1, len(seen) - 1)


def early(name):
    frames = rgb(name)
    first = next(i for i, p in enumerate(frames) if i > 15 and p[0] >= 15)
    return [frames[first + k] for k in range(4)]


def controls(name):
    text = (d / f"{name}.logcat.txt").read_text(errors="replace")
    m = re.search(r"RE16_AWB_CONTROLS profile=0 enabled=(\d) control0=(\d) control1=(\d)", text)
    steady = re.search(r"RE16_REAR_START_WB phase=steady frame=\d+ control0=(\d) control1=(\d)", text)
    return m.groups(), steady.groups() if steady else None


dev = {k: [deviating(n)[0] for n in v] for k, v in runs.items()}
ratio = {k: [hash_change_ratio(n) for n in v] for k, v in runs.items()}
m0, m1 = statistics.mean(dev[0]), statistics.mean(dev[1])
r0, r1 = statistics.mean(ratio[0]), statistics.mean(ratio[1])
print(f"  deviating frames after the first 0.4 s: rearstart=0 {dev[0]} mean {m0:.1f}; rearstart=1 {dev[1]} mean {m1:.1f}")
print(f"  AWB result changes per sample (srcFrame 20-80): rearstart=0 {[round(x, 2) for x in ratio[0]]}; rearstart=1 {[round(x, 2) for x in ratio[1]]}")
assert max(dev[0]) <= 10 and min(dev[1]) >= 14 and m1 >= 1.8 * m0
assert min(ratio[1]) > 0.5 and max(ratio[0]) < 0.35 and r1 >= 2.0 * r0

for n in runs[0]:
    assert controls(n) == (("0", "1", "0"), None), (n, controls(n))
for n in runs[1]:
    start, steady = controls(n)
    assert start == ("1", "1", "1"), (n, start)
    if steady:
        assert steady == ("0", "1"), (n, steady)   # the session-long {0,1} latch of rounds 1-3

# No start benefit: the first four visible frames are as dark and warm in both variants.
e0 = [early(n) for n in runs[0]]
e1 = [early(n) for n in runs[1]]
for k in range(4):
    for ch in range(3):
        a = statistics.mean(p[k][ch] for p in e0)
        b = statistics.mean(p[k][ch] for p in e1)
        assert abs(a - b) <= 0.20 * max(a, b, 20), (k, ch, a, b)
print("PASS rear start evidence: rearstart=1 only adds AWB variability, no faster first frames")
