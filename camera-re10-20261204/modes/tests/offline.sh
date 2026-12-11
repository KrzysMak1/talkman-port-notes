#!/usr/bin/env bash
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../.."
mkdir -p "$D/build" "$D/evidence" "$D/patches"
export TMPDIR="$D/build"
export PYTHONPATH="$PWD/windows-rear-camera-20261030/pythonlib:$PWD/camera-parity-20261113/full-plan/hdr-research-20261115/venv/lib/python3.14/site-packages${PYTHONPATH:+:$PYTHONPATH}"
S=android-19/device/msft/talkman/camera/sensors/imx230_long_exposure
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$D/src/$S" "$D/tests/test_policy.c" -o "$D/build/test_policy"
"$D/build/test_policy"
python3 -B "$D/tests/replay_picker.py"
python3 -B "$D/tests/evidence.py" > "$D/evidence/tables.json"
echo 'PASS own Windows DCC scan, DNG embedded comparison and six PE FLL replays'
python3 -B "$D/tests/verify_patches.py"
