#!/bin/bash
# Standalone kernel build for the E7 (E6d + Windows flash profile) variant (run INSIDE build-host/run-ubuntu).
# usage: build-kernel.sh default|hill [extra make targets]
# Mirrors vendor/lineage/build/tasks/kernel.mk (gcc 4.9 aarch64, mmo_defconfig,
# TALKMAN_COMPAT_DTBS=1); output goes to E7-full-flash/build/kernel-<variant>,
# so out/target/product/talkman (the main build) is never touched.
set -euo pipefail
variant=${1:?default|hill}; shift || true
P=$WORK
A=$P/android-19
OUT=$P/camera-re16-20261211/rear-fix/codex-stages/E7-full-flash/build/kernel-$variant
export PATH=$A/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9/bin:$PATH
export KBUILD_BUILD_USER=nobody KBUILD_BUILD_HOST=android-build
flags="TALKMAN_COMPAT_DTBS=1"
[ "$variant" = hill ] && flags="$flags TALKMAN_HILL_FLASH=1"
mkdir -p "$OUT"
M="make -j12 $flags -C $A/kernel/mmo/msm8994 O=$OUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-android-"
$M mmo_defconfig
if [ $# -eq 0 ]; then set -- Image.gz-dtb; fi
$M "$@"
