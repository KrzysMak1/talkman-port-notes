#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/.."
mkdir -p "$D/build"
export TMPDIR="$D/build"
AF=android-19/device/msft/talkman/camera/windows_af
SENSOR=android-19/device/msft/talkman/camera/sensors/imx230_long_exposure
HAL=android-19/device/msft/talkman/camera/QCamera2/HAL3
CLANG=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
SYS="$PWD/android-19/out/soong/ndk/sysroot"
common=(--target=armv7a-linux-androideabi29 --sysroot="$SYS" -fPIC -Os -Wall -Wextra -Werror -ffp-contract=off)
for name in af_live_bridge original_af_worker; do
    "$CLANG" "${common[@]}" -I"$AF" -c "$D/src/$AF/$name.c" -o "$D/build/$name.o"
    printf 'PASS %s.o ARM32\n' "$name"
done
for name in imx230_longexp_wrapper windows_geometry; do
    path="$D/src/$SENSOR/$name.c"
    if [[ ! -f "$path" ]]; then path="$SENSOR/$name.c"; fi
    "$CLANG" "${common[@]}" -I"$SENSOR" -Iandroid-19/system/core/libcutils/include \
        -c "$path" -o "$D/build/$name.o"
    printf 'PASS %s.o ARM32\n' "$name"
done
python3 -B "$D/tools/compile_hal.py"
for name in pdaf quality; do
    cc -std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$D/src/$AF" -I"$D/src/$HAL" \
        -I"$D/tests/include" "$D/tests/test_$name.c" -o "$D/build/test_$name"
    "$D/build/test_$name"
done
python3 -B "$D/tools/replay_pdaf.py" "$D/build/test_pdaf" > "$D/evidence/pdaf-replay.json"
python3 -B "$D/tools/replay_nips.py" > "$D/evidence/nips-replay.json"
