#!/usr/bin/env bash
set -euo pipefail
out="$(cd "$(dirname "$0")/.." && pwd)"
cd "$out/../.."
mkdir -p "$out/build"
export TMPDIR="$out/build"
base="$PWD/android-19/device/msft/talkman/camera"
src="${1:-$out/src/android-19/device/msft/talkman/camera}"
cc -std=c11 -O2 -Wall -Wextra -Werror \
    -Wno-misleading-indentation -Wno-sign-compare \
    -I"$out/tests/include" -I"$src/windows_arc" -I"$base/windows_arc" \
    "$out/tests/test_arc_wait.c" -o "$out/build/test_arc_wait"
"$out/build/test_arc_wait"
clang=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
sysroot="$PWD/android-19/out/soong/ndk/sysroot"
"$clang" --target=armv7a-linux-androideabi31 --sysroot="$sysroot" \
    -Os -Wall -Wextra -Werror -fPIE -I"$base/windows_arc" \
    -c "$src/windows_arc/talkman_icarosd.c" -o "$out/build/icarosd.o"
printf 'PASS daemon ARM32 compiled (%s)\n' "$src"

if [[ ${ARC_BENCH:-0} == 1 ]]; then
    cc -std=c11 -O2 -Wall -Wextra -Werror -Wno-misleading-indentation \
        -I"$out/tests/include" -I"$src/windows_arc" -I"$base/windows_arc" \
        "$out/tests/bench_transport.c" -ldl -lm -o "$out/build/bench_transport"
    h=camera-parity-20261113/full-plan/hdr-framework
    dng=camera-12l-20261129/smoke-v21/raw/smoke_rear_jpeg_dng/IMG_20261204_081121.dng
    "$out/build/bench_transport" "$h/real-single-analyzer-rear-20261115/output.nv12" "$dng" ARC
    "$out/build/bench_transport" "$h/real-rear-whole-HDR-long-20261115/output.nv12" "$dng" HDR | sed '1d'
fi
