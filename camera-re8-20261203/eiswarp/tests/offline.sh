#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
mkdir -p "$D/build" "$D/evidence"
export TMPDIR="$D/build"
EIS=android-19/device/msft/talkman/camera/eis
SRC="$D/src/$EIS"
SDK="$PWD/android-19/prebuilts/runtime/mainline/runtime/sdk"
CLANG=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
common=(-std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -fPIC -I "$EIS")
cc "${common[@]}" -I "$SRC" "$D/tests/warp_test.c" "$SRC/talkman_wineis_warp.c" \
    -lm -o "$D/build/warp_test"
"$D/build/warp_test"
cc "${common[@]}" -shared "$SRC/talkman_wineis_warp.c" -lm -o "$D/build/libwarp_host.so"
arm=(--target=armv7a-linux-androideabi29 -nostdlibinc
    -isystem "$SDK/android/arm/include/bionic/libc/include"
    -isystem "$SDK/common_os/include/bionic/libc/include"
    -isystem "$SDK/common_os/include/bionic/libc/kernel/uapi"
    -isystem "$SDK/android/arm/include/bionic/libc/kernel/uapi/asm-arm"
    -isystem "$PWD/android-19/bionic/libc/kernel/uapi"
    -isystem "$PWD/android-19/bionic/libc/kernel/android/uapi"
    -I android-19/system/logging/liblog/include)
for source in "$EIS/talkman_wineis.c" "$SRC/talkman_wineis_warp.c" "$SRC/talkman_wineis_clark.c"; do
    "$CLANG" "${arm[@]}" "${common[@]}" -fvisibility=hidden -c "$source" \
        -o "$D/build/$(basename "${source%.c}").o"
done
LIB="$SDK/android/arm/lib"
RES="$("$CLANG" -print-resource-dir)"
"$CLANG" --target=armv7a-linux-androideabi29 -shared -nostdlib -fuse-ld=lld \
    -Wl,--no-undefined -Wl,-soname,libtalkman_wineis_warp.so \
    "$D/build/talkman_wineis.o" "$D/build/talkman_wineis_warp.o" "$D/build/talkman_wineis_clark.o" \
    "$LIB/libc.so" "$LIB/libdl.so" "$LIB/libm.so" \
    android-19/prebuilts/runtime/mainline/platform/impl/arm/liblog.so \
    "$RES/lib/linux/libclang_rt.builtins-arm-android.a" \
    -o "$D/build/libtalkman_wineis_warp.so"
readelf -h "$D/build/libtalkman_wineis_warp.so" | awk '/Class:|Machine:/'
readelf --dyn-syms -W "$D/build/libtalkman_wineis_warp.so" |
    awk '$4 == "FUNC" && $5 == "GLOBAL" && $7 != "UND" {print $8}'
python3 -B "$D/tests/clark_replay.py" > "$D/evidence/clark-replay.json"
echo "PASS Clark ARM32 Unicorn replay"
