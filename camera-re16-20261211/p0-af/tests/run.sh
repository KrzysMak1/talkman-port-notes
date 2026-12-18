#!/usr/bin/env bash
# Offline tests for the P0 AF fixes (posture sign, CAF controls gate, WIDE PD geometry).
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
W=$(cd "$D/../.." && pwd)
CAM=$W/android-19/device/msft/talkman/camera
B=$(mktemp -d /tmp/talkman-p0af.XXXXXX); trap 'rm -rf "$B"' EXIT
cc -std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$CAM/windows_af" \
    "$D/tests/test_p0_af.c" -o "$B/test-p0-af" -lm
"$B/test-p0-af"
PYTHONPATH="$W/camera-re16-20261211/.pylib${PYTHONPATH:+:$PYTHONPATH}" python3 -B "$D/tests/test_posture_unicorn.py" "$B"
