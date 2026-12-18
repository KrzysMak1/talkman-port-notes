#!/bin/bash
# E7: regenerates patches/*.patch (unified diffs relative to android-19, orig/ = state after E6d) and checks that they reverse-apply.
set -e
E=$(cd "$(dirname "$0")/.." && pwd); OUT=${PATCH_OUT:-$E/patches}; mkdir -p "$OUT"; A=$WORK/android-19
K=kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2
D=device/msft/talkman/camera
mk() { out=$1; shift; : > "$out"
  for f in "$@"; do
    if [ -e "$E/orig/$f" ]; then diff -u --label "a/$f" --label "b/$f" "$E/orig/$f" "$A/$f" >> "$out" || true
    else diff -u --label /dev/null --label "b/$f" /dev/null "$A/$f" >> "$out" || true; fi
  done; }
mk "$OUT/01-kernel-hill-win-flash.patch" $K/sensor/flash/Makefile $K/sensor/flash/msm_flash_hill.c $K/sensor/flash/hill_nvm.c \
   $K/sensor/flash/hill_win.c $K/sensor/flash/hill_win.h $K/sensor/flash/hill_win_core.h $K/isp/Makefile $K/isp/msm_isp_axi_util.c $K/isp/msm_isp_util.h
mk "$OUT/02-vendor-hill-win-flash.patch" $D/sensors/hill_flash/Android.mk $D/sensors/hill_flash/talkman-hill-setup.sh $D/sensors/hill_flash/talkman-hill-flash.rc \
   $D/sensors/imx230_long_exposure/Android.mk $D/QCamera2/util/QCameraTorch.cpp $D/QCamera2/util/QCameraTorch.h $D/QCamera2/util/talkman_flash_logic.h \
   $D/QCamera2/HAL/QCamera2HWI.cpp $D/QCamera2/HAL/QCamera2HWI.h $D/QCamera2/HAL/QCamera2HWICallbacks.cpp
for p in "$OUT"/*.patch; do (cd "$A" && patch -R --dry-run -p1 -s < "$p") && echo "reverse-applies: $(basename "$p") ($(grep -c '^+++ ' "$p") files)"; done
