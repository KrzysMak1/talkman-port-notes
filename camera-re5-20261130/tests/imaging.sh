#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/.."
mkdir -p "$D/build/imaging/include/android"
export TMPDIR="$D/build/imaging"
LSC=android-19/device/msft/talkman/camera/windows_lsc
STUB=./camera-re3-20261130/tests/include
printf '%s\n' 'int __android_log_print(int priority, const char *tag, const char *format, ...);' > "$TMPDIR/include/android/log.h"
SOURCE="${1:-$D/src/$LSC}"
cc -std=c11 -O2 -Wall -Wextra -Werror -Wno-misleading-indentation -ffunction-sections \
    -I"$SOURCE" -I"$LSC" -I"$STUB" -I"$TMPDIR/include" -Wl,--gc-sections \
    "$D/tests/test_imaging_lsc_gain.c" -o "$TMPDIR/test_lsc_gain"
"$TMPDIR/test_lsc_gain"
SYS="$PWD/android-19/out/soong/ndk/sysroot"
CLANG=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
"$CLANG" --target=armv7a-linux-androideabi29 --sysroot="$SYS" \
    -fPIC -Os -Wall -Wextra -Werror -I"$LSC" -c "$SOURCE/lsc_isp_bridge.c" -o "$TMPDIR/lsc_isp_bridge.o"
printf 'PASS lsc_isp_bridge.o ARM32\n'
