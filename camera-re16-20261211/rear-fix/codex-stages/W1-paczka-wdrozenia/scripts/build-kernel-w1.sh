#!/bin/bash
# W1 kernel build (E7 hill base + F9 OIS standby + N6b CCI SOF ACK).
# Run INSIDE build-host/run-ubuntu under flock $WORK/.android-build.lock.
# Mirrors E7-full-flash/scripts/build-kernel.sh (gcc 4.9 aarch64, mmo_defconfig,
# TALKMAN_COMPAT_DTBS=1 TALKMAN_HILL_FLASH=1); output goes to W1/build/kernel-hill,
# leaving out/target/product/talkman and E7-full-flash/build untouched.
set -euo pipefail
P=$WORK
A=$P/android-19
OUT=$P/camera-re16-20261211/rear-fix/codex-stages/W1-paczka-wdrozenia/build/kernel-hill
export PATH=$A/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9/bin:$PATH
export KBUILD_BUILD_USER=nobody KBUILD_BUILD_HOST=android-build
flags="TALKMAN_COMPAT_DTBS=1 TALKMAN_HILL_FLASH=1"
mkdir -p "$OUT"
M="make -j12 $flags -C $A/kernel/mmo/msm8994 O=$OUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-android-"
$M mmo_defconfig
if [ $# -eq 0 ]; then set -- Image.gz-dtb; fi
$M "$@"
