# Source from the workspace root with bash.
android="$PWD/android-19"
toolchain="$android/prebuilts/clang/host/linux-x86/clang-r416183b1"
clang="$toolchain/bin/clang"
runtime="$android/prebuilts/runtime/mainline/runtime/sdk/android/arm"
liblog="$android/prebuilts/vndk/v31/arm/arch-arm-armv7-a-neon/shared/llndk-stub/liblog.so"
builtins=("$toolchain"/lib64/clang/*/lib/linux/libclang_rt.builtins-arm-android.a)
arm=(--target=armv7a-linux-androideabi31 -mthumb -mcpu=cortex-a53 -mfloat-abi=softfp
    -mfpu=neon-fp-armv8 -fPIE -Os -Wall -Wextra -Werror
    -isystem "$android/bionic/libc/include" -isystem "$android/bionic/libc/kernel/uapi"
    -isystem "$android/bionic/libc/kernel/uapi/asm-arm"
    -isystem "$android/bionic/libc/kernel/android/uapi"
    -I"$android/system/logging/liblog/include"
    -I"$android/system/core/libcutils/include")
arm_link() {
    "$clang" "${arm[@]}" -fuse-ld=lld -nostdlib -pie -Wl,--no-undefined \
        -Wl,-dynamic-linker,/system/bin/linker "$runtime/lib/crtbegin_dynamic.o" \
        "$@" "$runtime/lib/libc.so" "$runtime/lib/libm.so" "$runtime/lib/libdl.so" \
        "$liblog" "${builtins[0]}" "$runtime/lib/crtend.o"
}
