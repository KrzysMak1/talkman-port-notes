#!/usr/bin/env bash
# Offline test suite for RE16 PDAF fixes (P0-1, P0-5, P0-6) + regression check
# on existing RE16 AF tests and RE16 PDAF Unicorn tests.
set -euo pipefail
D="$(cd "$(dirname "$0")" && pwd)"
WORK="$(cd "$D/../../../.." && pwd)"
B="$D/build"
mkdir -p "$B"

AF="$WORK/android-19/device/msft/talkman/camera/windows_af"
STUBS="$WORK/camera-re16-20261211/rear-fix/af/tests/stubs"
NVM="$WORK/camera-resume-20261104/nvm/original-parsed-nvm.bin"
GPY="$WORK/camera-re15-20261210/tests/grids_from_log.py"
PHONE="$WORK/camera-re16-20261211/phone"

echo "=== [1/5] Extract real S6/S7/V0 grids & run host C tests (P0-1, P0-5) ==="
python3 "$GPY" "$PHONE/S6-vaf-pdaf.logcat.txt" > "$B/s6.grids"
python3 "$GPY" "$PHONE/S7-vaf-dt.logcat.txt"   > "$B/s7.grids"
python3 "$GPY" "$PHONE/V0-base.logcat.txt"     > "$B/v0.grids"
cc -std=gnu11 -O1 -Wall -Wextra -Werror \
   -I"$AF" -I"$AF/.." -o "$B/test_pdaf_fixes" "$D/test_pdaf_fixes.c" -lm
"$B/test_pdaf_fixes" "$NVM" "$B/s6.grids" "$B/s7.grids" "$B/v0.grids"

echo "=== [2/5] Run 32-bit bridge/event PDAF logging tests (P0-1, P0-5, P0-6) ==="
cc -m32 -std=gnu11 -O1 -Wall -Wextra -Werror -Wno-misleading-indentation -Wno-unused-function -Wno-unused-parameter \
   -I"$STUBS" -I"$AF" -I"$AF/.." -o "$B/test_pdaf_bridge" "$D/test_pdaf_bridge.c" -ldl -lpthread -lm
"$B/test_pdaf_bridge"

echo "=== [3/5] Run Unicorn real-grid NIPS 0x4f1dd4 end-to-end tests (P0-1) ==="
PYTHONPATH="$WORK/camera-re16-20261211/.pylib" python3 "$D/test_pdaf_nips_unicorn.py"

echo "=== [4/5] Clark PD ROI registers (real libmmcamera_mot_imx230.so) vs af_pdaf.h window origins (P0-5) ==="
PYTHONPATH="$WORK/camera-re16-20261211/.pylib" python3 "$D/test_pdaf_clark_y0.py"

echo "=== [5/5] Regression check: existing RE16 AF & PDAF Unicorn suites ==="
bash "$WORK/camera-re16-20261211/rear-fix/af/tests/run.sh"
PYTHONPATH="$WORK/camera-re16-20261211/.pylib" python3 "$WORK/camera-re16-20261211/pdaf/tests/test_pdaf_unicorn.py"
