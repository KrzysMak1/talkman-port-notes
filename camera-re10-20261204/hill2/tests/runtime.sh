#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
F="$D/src/android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash"
export TMPDIR="$D/build"
sed '/^static ssize_t hill_torch_show(/,$d' "$F/talkman_hill.inc" > "$D/build/hill_runtime.inc"
cc -std=c11 -O2 -Wall -Wextra -Werror -Wno-unused-parameter -I"$D/build" -I"$F" \
    "$D/tests/test_hill_runtime.c" -o "$D/build/test_hill_runtime"
"$D/build/test_hill_runtime"
