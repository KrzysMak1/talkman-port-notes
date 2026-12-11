#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
mkdir -p "$D/build"
export TMPDIR="$D/build"
SENSOR=android-19/device/msft/talkman/camera/sensors/imx230_long_exposure
V=android-19/device/msft/talkman/camera/sensors/hill_flash
K=android-19/kernel/mmo/msm8994
F=$K/drivers/media/platform/msm/camera_v2/sensor/flash
CLANG=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
SYS="$PWD/android-19/out/soong/ndk/sysroot"
common=(--target=armv7a-linux-androideabi29 --sysroot="$SYS" -fPIC -Os -Wall -Wextra -Werror)
"$CLANG" "${common[@]}" -mthumb -fvisibility=hidden -nostdlib -shared -fuse-ld=lld \
    -Wl,-soname,libflash_hill.so,--pack-dyn-relocs=none \
    "$D/src/$V/hill_flash.c" -o "$D/build/libflash_hill.so"
"$CLANG" "${common[@]}" -I"$SENSOR" -Iandroid-19/system/core/libcutils/include \
    -c "$D/src/$SENSOR/imx230_longexp_wrapper.c" -o "$D/build/imx230_longexp_wrapper.o"
"$CLANG" "${common[@]}" -mthumb -fvisibility=hidden -nostdlib -shared -fuse-ld=lld \
    -Wl,--pack-dyn-relocs=none -I"$SENSOR" -Iandroid-19/system/core/libcutils/include \
    "$D/src/$SENSOR/imx230_longexp_wrapper.c" "$SENSOR/windows_geometry.c" "$D/src/$SENSOR/winmodes.c" \
    -o "$D/build/imx230-wrapper-test.so"
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$D/src/$V" -I"$D/src/$F" \
    "$D/tests/test_sequences.c" -o "$D/build/test_sequences"
"$D/build/test_sequences"
file "$D/build/libflash_hill.so" "$D/build/imx230_longexp_wrapper.o"
python3 -B "$D/tests/compile_torch.py"
"$CLANG" "${common[@]}" -mthumb -nostdlib -shared -fuse-ld=lld \
    -Wl,--pack-dyn-relocs=none \
    camera-community-refs-20261204/hraj9258_android_device_msft_talkman/camera/sensors/imx230/flash_lib_hill.c \
    -o "$D/build/libflash-hill-community.so"
T=android-19/device/msft/talkman/camera/QCamera2/util
mkdir -p "$D/build/torch-include/"{utils,cutils}
cat > "$D/build/torch-include/utils/Log.h" <<'STUB'
#define ALOGV(...) ((void)0)
#define ALOGE(...) ((void)0)
#define ALOGI(...) ((void)0)
STUB
printf '#define PROPERTY_VALUE_MAX 92\n' > "$D/build/torch-include/cutils/properties.h"
c++ -std=c++17 -Wall -Wextra -Werror -I"$D/build/torch-include" -I"$D/src/$T" -I"$T" \
    "$D/tests/test_torch.cpp" -o "$D/build/test_torch"
"$D/build/test_torch"
