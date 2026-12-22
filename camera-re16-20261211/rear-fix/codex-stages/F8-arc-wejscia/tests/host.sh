#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
cam=android-19/device/msft/talkman/camera
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
flags=(-Wall -Wextra -Werror -O2 -I"$cam/windows_arc" -I"$cam/sensor_ack")
for test in "$s/tests/grid.c" "$s/tests/frame.c" "$s/../F1b-front-turkus/tests/route.c" "$s/../F3-dng-pomiar/tests/gains.c"; do
    gcc -std=gnu11 "${flags[@]}" -Wno-unused-function "$test" -lm -o "$tmp/test"
    "$tmp/test"
done
h="$cam/QCamera2/HAL3"
sed -n '/^void talkmanArcPublishFrame(/,/^}/p' "$h/talkman_arc_hal.cpp" > "$tmp/publish.inc"
g++ -std=c++17 "${flags[@]}" -I"$h" -I"$tmp" "$s/tests/publish.cpp" -o "$tmp/publish"
"$tmp/publish"
patch -F0 -p1 --dry-run --forward -d publish-prep/repos/talkman_camera_app < "$s/pending/opencamera-arc-strict.patch"
