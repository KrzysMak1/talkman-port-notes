#!/usr/bin/env bash
# Claude only. Run after installing the patched ROM and enabling adb root.
set -euo pipefail
out=$(cd "$(dirname "$0")/.." && pwd)
cd "$out/../.."
a=(adb -s "${SERIAL:-<SERIAL>}")
id=$(date +%Y%m%d-%H%M%S)
remote="/data/local/tmp/lumia-known-hdr-$id"
logs="$out/phone/hdr-$id"
mkdir -p "$logs"
prop=persist.camera.talkman.hdr_pair
old=$("${a[@]}" shell getprop "$prop" | tr -d '\r')
collect_log() {
    "${a[@]}" logcat -d -b all -v threadtime -s TalkmanHdrPair TalkmanWindowsARC KNOWN_HDR > "$logs/logcat.txt"
}
finish() {
    "${a[@]}" shell setprop "$prop" "${old:-0}" || true
    collect_log || true
}
trap finish EXIT
"${a[@]}" shell 'test "$(id -u)" -eq 0 && test -x /vendor/bin/talkman-icaros-hdr-pair'
# Archived input timestamps overlap the T20 sample eligibility window at
# this particular uptime. Use T20 in both arms of the exact comparison.
"${a[@]}" shell "awk '{exit !(\$1 < 1900 || \$1 > 2340)}' /proc/uptime"
"${a[@]}" shell am force-stop org.lineageos.lumiacamera
"${a[@]}" shell "mkdir -m 700 '$remote'"
"${a[@]}" push "$out/arm32/arc_replay" "$remote/arc_replay"
"${a[@]}" shell "chmod 755 '$remote/arc_replay'"
src=camera-parity-20261113/full-plan/raw-captures
for us in 12000 6000 24000; do
    "${a[@]}" push "$src/real-HDR-rear-20261115-$us/input.arc-raw16" "$remote/$us.packet"
done
for arm in 0 1 0 1 0 1; do
    "${a[@]}" shell setprop "$prop" "$arm"
    name="$arm-$(date +%H%M%S)"
    "${a[@]}" shell log -t KNOWN_HDR "replay-$id-$name"
    "${a[@]}" shell "'$remote/arc_replay' artistic '$remote/$name.nv12'         '$remote/12000.packet' '$remote/6000.packet' '$remote/24000.packet'" |
        tee "$logs/$name.reply"
    "${a[@]}" pull "$remote/$name.nv12" "$logs/"
done
collect_log
python3 - "$logs" <<'PY'
from pathlib import Path
import hashlib
import re
import statistics
import sys
root = Path(sys.argv[1])
hashes, times = {}, {}
one = 5344 * 3744 * 3 // 2
if len(next(root.glob("0-*.nv12")).read_bytes()) == 5344 * 3008 * 3:
    one = 5344 * 3008 * 3 // 2
for arm in (0, 1):
    hashes[arm], times[arm] = set(), []
    for path in sorted(root.glob(f"{arm}-*.nv12")):
        data = path.read_bytes()
        assert len(data) == one * 2, (path, len(data))
        pair = tuple(hashlib.sha256(part).hexdigest() for part in (data[:one], data[one:]))
        hashes[arm].add(pair)
        t = re.search(r"elapsed_ms=(\d+)", path.with_suffix(".reply").read_text())
        times[arm].append(int(t[1]))
        print(path.name, "Natural", pair[0], "Artistic", pair[1], "ms", t[1])
    assert len(times[arm]) == 3
assert len(hashes[0]) == 1 and hashes[0] == hashes[1], hashes
print("mediana ms", {arm: statistics.median(values) for arm, values in times.items()})
log = (root / "logcat.txt").read_text()
for path in root.glob("1-*.reply"):
    seq = re.search(r"seq=(\d+)", path.read_text())[1]
    assert re.search(rf"ARC_HDR_PAIR seq={seq} status=0 .*fallback=0", log), seq
print("PASS: obie połówki identyczne i trzy sukcesy wspólnego przebiegu")
PY
