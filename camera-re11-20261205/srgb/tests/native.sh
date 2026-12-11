#!/usr/bin/env bash
set -euo pipefail

D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../.."
mkdir -p "$D/build"
export TMPDIR="$D/build"
ulimit -c 0
export PYTHONPATH="$PWD/windows-rear-camera-20261030/pythonlib"
A=android-19/device/msft/talkman/camera
C="${WINSRGB_SOURCE:-$D/src}/$A"
B=android-19/bionic/libc
clang=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
arm=(--target=armv7a-linux-androideabi29 -nostdinc
     -isystem "$("$clang" -print-resource-dir)/include"
     -isystem "$B/include" -isystem "$B/kernel/uapi" -isystem "$B/kernel/uapi/asm-arm"
     -isystem "$B/kernel/android/uapi" -Iandroid-19/system/logging/liblog/include
     -Wall -Wextra -Werror -Os -fPIC -fvisibility=hidden)
cp "$A/windows_lsc/native_lsc_worker.c" "$D/build/"
for src in windows_color/windows_color_bridge.c windows_lsc/full_wb_worker.c \
           windows_lsc/lsc_client.c windows_gamma/isp_ioctl_observer.c; do
    obj="$D/build/${src##*/}.o"
    "$clang" "${arm[@]}" -I"$D/build" -I"$C/windows_lsc" -I"$A/${src%/*}" \
        -I"$A/windows_lsc" -c "$C/$src" -o "$obj"
    printf 'PASS %s ARM32\n' "$src"
    readelf -h "$obj" | awk '/Class:|Machine:/'
done

host=(-std=c11 -O2 -Wall -Wextra -Werror)
cc "${host[@]}" -Wno-misleading-indentation -Wno-unused-function \
    -I"$C/windows_gamma" -I"$A/windows_gamma" "$D/tests/test_observer.c" -o "$D/build/test_observer"
"$D/build/test_observer"

wrap=()
for symbol in socket connect setsockopt getsockopt close send recv; do
    wrap+=("-Wl,--wrap=$symbol")
done
cc "${host[@]}" -pthread -I"$C/windows_lsc" \
    -Icamera-re8-20261203/toneidx/tests/include "${wrap[@]}" \
    "$C/windows_lsc/lsc_client.c" "$D/tests/test_protocol.c" -o "$D/build/test_protocol"
"$D/build/test_protocol"

T=camera-re8-20261203/colour3/tests
cc "${host[@]}" -ffp-contract=off -shared -fPIC -I"$T" \
    "$T/colour3_adapter.c" "$D/tests/cac_adapter.c" -o "$D/build/colour3.so"
python3 -B "$D/tests/replay.py" > "$D/build/replay.json"
echo 'PASS replay Windows CCM, WB/CAC, LA, gamma and Clark WB'
