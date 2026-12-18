#!/bin/bash
# F3 offline. Fresh FA and A plus checks of the archived ten-run series.
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
cam=android-19/device/msft/talkman/camera
out=android-19/out/target/product/talkman
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export PYTHONDONTWRITEBYTECODE=1
ulimit -c 0
bash "$s/tests/probe.sh"
cmp "$cam/windows_arc/rom/talkman-icaros-direct-analyzer" "$out/vendor/bin/talkman-icaros-direct-analyzer"
(cd "$out" && sha256sum -c "$s/modules.sha256")
for scene in FA A; do
    args=(--win --grid)
    if [[ $scene == A ]]; then args=(--rear); fi
    bash "$s/replay.sh" "$tmp/$scene" "${args[@]}" > "$tmp/$scene.log" 2>&1 || { tail -25 "$tmp/$scene.log"; exit 1; }
    grep -E '^RE16_ARC_TIME .*compiles=30 links=22 .*direct=1' "$tmp/$scene.log"
    grep '^NV12 ' "$tmp/$scene.log"
    grep '^HOST jpeg_us=' "$tmp/$scene.log"
done
python3 -B "$s/tests/stats.py" > "$tmp/stats.md"
cmp "$tmp/stats.md" "$s/logs/stats.md"
echo 'PASS E9a'
gcc -std=gnu11 -Wall -Wextra -Werror -I"$cam/sensor_ack" "$s/tests/gains.c" -o "$tmp/gains"
"$tmp/gains"
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib
python3 -B "$s/../../luka28/tests/test_dngwin.py"
bash "$s/tests/front.sh"
bash "$s/../E5-la40-color/tests/dng-run.sh"
echo 'ALL F3 CHECKS PASSED'
