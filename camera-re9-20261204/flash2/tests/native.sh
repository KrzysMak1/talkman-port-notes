#!/usr/bin/env bash
set -euo pipefail
out=$(cd "$(dirname "$0")/.." && pwd)
cd "$out/../.."
src=${FLASH2_SRC:-$out/src}
mkdir -p "$out/build"
export TMPDIR="$out/build"
FLASH2_SRC="$src" python3 -B "$out/tests/compile_hal.py"
aec=android-19/device/msft/talkman/camera/windows_aec
ndk=${ANDROID_NDK_HOME:-$HOME/Documents/Codex/2026-10-16/s/work/integrity-injector/android-ndk-r29}
"$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin/clang" \
    --target=armv7a-linux-androideabi29 -mthumb -fPIC -Os -Wall -Wextra -Werror -fvisibility=hidden \
    -I"$src/$aec" -I"$aec" -c "$src/$aec/aec_live.c" -o "$out/build/aec_live.o"
readelf -h "$out/build/aec_live.o" | awk '/Class:|Machine:/'
