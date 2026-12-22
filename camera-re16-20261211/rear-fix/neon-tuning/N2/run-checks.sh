#!/usr/bin/env bash
set -euo pipefail

STAGE="$(cd "$(dirname "$0")" && pwd)"
WORK="$WORK"
CAM="$WORK/android-19/device/msft/talkman/camera"
TAPAF="$WORK/camera-re16-20261211/tapaf/tests"
OUT="$WORK/android-19/out/target/product/talkman"

echo "=== [1/5] SHA-256 verification of built N2 modules ==="
(cd "$OUT" && sha256sum -c "$STAGE/modules.sha256")

echo "=== [2/5] Path A Unicorn emulation of Windows qccamrearsensor on 0AEACA05.dcc ==="
python3 "$STAGE/tests/emulate_windows_modes.py"

echo "=== [3/5] N2 host C++ unit tests (parser, 10-slot tables, policy, ROI/crop mapper, FLL) ==="
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
c++ -std=c++17 -Wall -Wextra -Werror \
    -include "$TAPAF/stubs/android.h" -I"$TAPAF/stubs" \
    -I"$CAM" -I"$CAM/QCamera2/HAL3" \
    "$CAM/QCamera2/HAL3/QCamera3CropRegionMapper.cpp" \
    "$STAGE/tests/test_n2_host.cpp" \
    -o "$TMP/test_n2_host"
"$TMP/test_n2_host"

echo "=== [4/5] Existing tapaf ROI map + ROI observer host tests ==="
bash "$TAPAF/run.sh"

echo "=== [5/5] Real ARM32 ELF Unicorn test (libmmcamera_mot_imx230_longexp.so + clark.so) ==="
python3 "$STAGE/tests/test_n2_arm32_elf.py"

echo "=== N2 run-checks.sh: ALL PASS ==="
