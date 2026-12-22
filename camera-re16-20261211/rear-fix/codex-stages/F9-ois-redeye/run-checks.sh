#!/usr/bin/env bash
set -euo pipefail

WORK="$WORK"
A19="$WORK/android-19"
STAGE="$WORK/camera-re16-20261211/rear-fix/codex-stages/F9-ois-redeye"

echo "=== F9-ois-redeye run-checks.sh ==="

# 1. Unicorn ARM32 verification of Windows qccamcore8992.sys red-eye (0x41e2dc + 0x43b1bc)
python3 "$STAGE/tests/test_redeye_unicorn.py"

# 2. OIS (H2) binary facts: 0AEACA05.dcc, phone logs scene-1213/1217, talkman-ois.rc
python3 "$STAGE/tests/test_ois_verify.py"

# 3. Verify pending patches apply cleanly (dry-run, without mutating tree)
for p in "$STAGE"/pending/*.patch; do
    echo "Checking patch dry-run: $(basename "$p")"
    patch --dry-run -s -p1 -d "$A19" < "$p"
done

# 4. Build & run host C/C++ unit tests against patched copies in tmpdir
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# 4a. Red-eye C++ host test on patched talkman_flash_logic.h
mkdir -p "$TMP/redeye/device/msft/talkman/camera/QCamera2/util" \
         "$TMP/redeye/device/msft/talkman/camera/QCamera2/HAL"
cp "$A19/device/msft/talkman/camera/QCamera2/util/talkman_flash_logic.h" \
   "$TMP/redeye/device/msft/talkman/camera/QCamera2/util/"
cp "$A19/device/msft/talkman/camera/QCamera2/HAL/QCameraParameters.h" \
   "$A19/device/msft/talkman/camera/QCamera2/HAL/QCameraParameters.cpp" \
   "$A19/device/msft/talkman/camera/QCamera2/HAL/QCamera2HWI.cpp" \
   "$TMP/redeye/device/msft/talkman/camera/QCamera2/HAL/"
patch -s -p1 -d "$TMP/redeye" < "$STAGE/pending/QCamera2-re16-redeye.patch"
g++ -std=c++11 -Wall -Wextra -Werror \
    -I"$TMP/redeye/device/msft/talkman/camera/QCamera2/util" \
    "$STAGE/tests/test_redeye_host.cpp" -o "$TMP/test_redeye_host" -lm
"$TMP/test_redeye_host"

# 4b. OIS C host test on patched talkman_eaca_actuator.inc + talkman_ois_mode.h
mkdir -p "$TMP/ois/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/actuator"
cp "$A19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/actuator/talkman_eaca_actuator.inc" \
   "$A19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/actuator/talkman_eaca_nvm.h" \
   "$TMP/ois/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/actuator/"
patch -s -p1 -d "$TMP/ois" < "$STAGE/pending/kernel-ois-powerdown-standby.patch"
gcc -Wall -Wextra -Wno-unused-parameter -Werror \
    -I"$TMP/ois/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/actuator" \
    -I"$A19/device/msft/talkman/camera/windows_af" \
    "$STAGE/tests/test_ois_host.c" -o "$TMP/test_ois_host"
"$TMP/test_ois_host"

# 5. Verify built module & pending patch SHA-256
(cd "$WORK" && sha256sum -c "$STAGE/modules.sha256")

echo "PASS F9-ois-redeye run-checks.sh"
