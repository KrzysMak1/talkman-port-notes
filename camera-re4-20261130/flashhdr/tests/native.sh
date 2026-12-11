#!/bin/bash
set -euo pipefail
out="$(cd "$(dirname "$0")/.." && pwd)"
cd "$out/../.."
mkdir -p "$out/build"
export TMPDIR="$out/build"
tree="$PWD/android-19"
camera="$tree/device/msft/talkman/camera"
arc=device/msft/talkman/camera/windows_arc
clang="$tree/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang"
soong="$tree/out/soong/.intermediates"
libc="$soong/bionic/libc"
runtime=android_arm_armv8-a_cortex-a53
cc_flags=(--target=armv7a-linux-androideabi30 -mthumb -mcpu=cortex-a53 -mfloat-abi=softfp -mfpu=neon-fp-armv8)
sysroot="$tree/out/soong/ndk/sysroot"
inc=(
    --sysroot="$sysroot"
    -isystem "$sysroot/usr/include/arm-linux-androideabi"
    -I "$camera/windows_arc"
    -I "$camera/windows_lsc"
    -I "$camera/QCamera2/HAL3"
    -I "$PWD/camera-parity-20261113/gamma"
    -I "$PWD/camera-parity-20261113/full-plan/hdr-framework"
)
builtins="$(find "$(dirname "$clang")/../lib64/clang" -name libclang_rt.builtins-arm-android.a -print -quit)"
libs=(
    "$libc/libc/${runtime}_shared/libc.so"
    "$soong/bionic/libdl/libdl/${runtime}_shared/libdl.so"
    "$soong/bionic/libm/libm/${runtime}_shared/libm.so"
    "$soong/system/logging/liblog/liblog/${runtime}_shared/liblog.so"
)
build() {
    local name="$1" executable="$2"
    "$clang" "${cc_flags[@]}" "${inc[@]}" -fPIE -Os -Wall -Wextra -Werror         -c "$out/src/android-19/$arc/$name.c" -o "$out/build/$name.o"
    "$clang" "${cc_flags[@]}" -fuse-ld=lld -nostdlib -pie -Wl,--no-undefined -Wl,-dynamic-linker,/system/bin/linker         "$libc/crtbegin_dynamic/$runtime/crtbegin_dynamic.o" "$out/build/$name.o"         "${libs[@]}" "$builtins"         "$libc/crtend_android/$runtime/obj/bionic/libc/arch-common/bionic/crtend.o"         -o "$out/build/$executable"
    file "$out/build/$executable"
}
build talkman_icarosd talkman-icarosd
build talkman_icaros_llf talkman-icaros-llf
