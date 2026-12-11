#!/usr/bin/env bash
set -euo pipefail

D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../.."
mkdir -p "$D/build"
export TMPDIR="$D/build"
A=android-19/device/msft/talkman/camera
C="$D/src/$A"
B=android-19/bionic/libc
clang=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
arm=(--target=armv7a-linux-androideabi29 -nostdinc
     -isystem "$("$clang" -print-resource-dir)/include"
     -isystem "$B/include" -isystem "$B/kernel/uapi" -isystem "$B/kernel/uapi/asm-arm"
     -isystem "$B/kernel/android/uapi" -Iandroid-19/system/logging/liblog/include
     -Wall -Wextra -Werror -Os -fPIC -fvisibility=hidden)
for src in windows_color/windows_color_bridge.c windows_lsc/full_wb_worker.c windows_lsc/linear_isp_bridge.c; do
    obj="$D/build/${src##*/}.o"
    "$clang" "${arm[@]}" -I"$A/${src%/*}" -I"$C/windows_lsc" -I"$A/windows_lsc" \
        -c "$C/$src" -o "$obj"
    printf 'PASS %s ARM32\n' "$src"
    readelf -h "$obj" | awk '/Class:|Machine:/'
done
