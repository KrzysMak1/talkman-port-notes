#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../../android-19"
export TMPDIR="$D/build"
SDK="$PWD/prebuilts/runtime/mainline/runtime/sdk"
K="$PWD/kernel/mmo/msm8994"
headers="$D/build/headers"
mkdir -p "$headers/linux/staging/android" "$headers/media"
ln -sfn "$K/drivers/staging/android/uapi" "$headers/linux/staging/android/uapi"
for header in "$K"/include/media/msmb_*.h; do ln -sfn "$header" "$headers/media/"; done
CAM=device/msft/talkman/camera
Q="$CAM/QCamera2"
includes=("$Q" "$Q/HAL3" "$Q/HAL" "$Q/stack/common" "$Q/util" 
    "$CAM/mm-image-codec/qexif" "$CAM/mm-image-codec/qomx_core"
    frameworks/native/include frameworks/native/libs/ui/include
    frameworks/native/libs/nativebase/include frameworks/native/libs/nativewindow/include
    frameworks/native/libs/arect/include frameworks/native/libs/math/include
    frameworks/native/include/media/hardware frameworks/native/include/media/openmax
    hardware/qcom/media/msm8974/libstagefrighthw
    hardware/qcom/display/msm8994/libgralloc hardware/qcom/display/msm8994/libqdutils
    hardware/libhardware/include frameworks/av/camera/include
    system/media/camera/include system/media/private/camera/include
    system/core/libutils/include system/core/libcutils/include system/core/libsystem/include
    system/logging/liblog/include
    system/libbase/include)
args=()
for dir in "${includes[@]}"; do args+=(-I "$dir"); done
prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang++ \
    --target=armv7a-linux-androideabi29 -std=gnu++17 -nostdinc++ -nostdlibinc \
    -isystem external/libcxx/include -isystem external/libcxxabi/include \
    -isystem "$SDK/android/arm/include/bionic/libc/include" \
    -isystem "$SDK/common_os/include/bionic/libc/include" \
    -isystem bionic/libc/kernel/uapi -isystem bionic/libc/kernel/uapi/asm-arm \
    -isystem bionic/libc/kernel/android/uapi \
    -DHAL3 -DDEFAULT_DENOISE_MODE_ON -DHAS_MULTIMEDIA_HINTS \
    -idirafter "$headers" -idirafter "$K/include/uapi" "${args[@]}" -c "$D/src/android-19/$Q/HAL3/QCamera3HWI.cpp" \
    -o "$D/build/QCamera3HWI.o"
readelf -h "$D/build/QCamera3HWI.o" | awk '/Class:|Machine:/'
