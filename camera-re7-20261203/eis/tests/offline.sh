#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
mkdir -p "$D/build" "$D/evidence"
export TMPDIR="$D/build"
EIS=android-19/device/msft/talkman/camera/eis
CLANG=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
SYS="$PWD/android-19/out/soong/ndk/sysroot"
common=(-std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -fPIC)
cc "${common[@]}" -shared "$D/src/$EIS/talkman_wineis.c" -lm -o "$D/build/libtalkman_wineis.so"
"$CLANG" --target=armv7a-linux-androideabi29 --sysroot="$SYS" "${common[@]}" \
    -fvisibility=hidden -c "$D/src/$EIS/talkman_wineis.c" -o "$D/build/talkman_wineis.o"
echo "PASS C11 host shared library and ARM32 object"
python3 -B "$D/tests/compare.py" > "$D/evidence/core-replay.json"
python3 -B "$D/tests/timing.py" > "$D/evidence/timing-replay.json"
echo "PASS WinCore matrices and timing provider"
python3 -B "$D/tests/compile_android.py"
OBJ=out/target/product/talkman/obj_arm/SHARED_LIBRARIES
libs=()
for lib in android.frameworks.sensorservice@1.0 android.hardware.sensors@1.0 libhidlbase \
        libutils liblog libc++ libm libdl libc; do
    libs+=("$OBJ/${lib}_intermediates/$lib.so")
done
(
    cd android-19
    resource=$("../$CLANG" -print-resource-dir)
    "../$CLANG" --target=armv7a-linux-androideabi29 -shared -nostdlib -fuse-ld=lld -Wl,--no-undefined \
        -Wl,-soname,libtalkman_wineis_observer.so \
        "$D/build/talkman_wineis.o" "$D/build/talkman_wineis_observer.o" "${libs[@]}" \
        "$resource/lib/linux/libclang_rt.builtins-arm-android.a" \
        -o "$D/build/libtalkman_wineis_observer.so"
)
readelf -h "$D/build/libtalkman_wineis_observer.so" | awk '/Class:|Machine:/'
echo "PASS linked libtalkman_wineis_observer.so ARM32"
