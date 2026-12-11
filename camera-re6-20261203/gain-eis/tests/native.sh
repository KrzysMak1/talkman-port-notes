#!/bin/bash
set -euo pipefail

D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
mkdir -p "$D/build"
export TMPDIR="$D/build"
sensor=android-19/device/msft/talkman/camera/sensors/imx230_long_exposure
clang=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
sysroot="$PWD/android-19/out/soong/ndk/sysroot"
common=(--target=armv7a-linux-androideabi29 --sysroot="$sysroot" -mthumb -fPIC -Os
        -Wall -Wextra -Werror -fvisibility=hidden -ffp-contract=off -I"$sensor"
        -Iandroid-19/system/core/libcutils/include)
source_dir="$D/src/$sensor"
case "${1:-}" in
    --baseline) source_dir="$sensor" ;;
    --pdaf) source_dir="$D/build/coapply/$sensor" ;;
esac
"$clang" "${common[@]}" -c "$source_dir/imx230_longexp_wrapper.c" -o "$D/build/wrapper.o"
"$clang" "${common[@]}" -c "$sensor/windows_geometry.c" -o "$D/build/geometry.o"
"$clang" "${common[@]}" -fuse-ld=lld -shared -nostdlib -Wl,-soname,libmmcamera_mot_imx230_longexp.so \
    "$D/build/wrapper.o" "$D/build/geometry.o" -o "$D/build/libmmcamera_mot_imx230_longexp.so"
target="android-19/out/target/product/talkman/obj_arm/SHARED_LIBRARIES"
libraries=()
for lib in libcutils liblog libdl libc; do
    libraries+=("$target/${lib}_intermediates/$lib.so")
done
"$clang" "${common[@]}" -fuse-ld=lld -shared -nostdlib \
    -Wl,--no-undefined,-soname,libmmcamera_mot_imx230_longexp.so \
    "$D/build/wrapper.o" "$D/build/geometry.o" "${libraries[@]}" -o "$D/build/link-check.so"
echo "PASS ARM32 compilation and link against local ROM libraries" >&2
python3 -B "$D/tests/replay_gain.py"
