#!/usr/bin/env bash
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
work=$(cd "$stage/../../../.." && pwd)
cam=$work/android-19/device/msft/talkman/camera
stubs=$work/camera-re16-20261211/rear-fix/af/tests/stubs
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
gcc -std=gnu11 -O1 -Wall -Wextra -Wno-unused-function -Wno-unused-value -Wno-misleading-indentation \
    -I"$stubs" -I"$cam/windows_gamma" "$stage/tests/srgb-offsets-test.c" "$stage/tests/host-readv.c" -o "$tmp/srgb-offsets"
"$tmp/srgb-offsets"
if rg -n 're16\.awbmode5|force_mode5' "$cam/windows_awb/windows_awb_bridge.c"; then
    echo 'AWB AUTO can still be overridden by the former laboratory prop' >&2
    exit 1
fi
printf '%s\n' 'AWB AUTO property regression PASS'
export PYTHONPATH="$work/windows-rear-camera-20261030/pythonlib:$work/local-resources/pythonlib"
python3 -B "$stage/tests/awb-mode-oracle.py"
bash "$stage/tests/frontcolor-route.sh" "$cam/windows_arc/talkman_icarosd.c"
python3 -B "$stage/tests/front-color-replay.py"
