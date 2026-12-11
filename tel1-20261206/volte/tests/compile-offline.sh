#!/usr/bin/env bash
# Run from the workspace. Writes only under tel1-20261206/volte/tests.
set -euo pipefail

output=$PWD/tel1-20261206/volte
tree=$PWD/android-19
intermediates=$tree/out/soong/.intermediates
product=$tree/out/target/product/talkman
build=$output/tests
mkdir -p "$build/java"

classpath=$intermediates/frameworks/base/framework/android_common/turbine-combined/framework.jar
classpath+=:$intermediates/frameworks/opt/net/ims/ims-common/android_common/turbine-combined/ims-common.jar
java_source=$output/src/android-19/device/msft/talkman/ims/TalkmanImsBridge/src
"$tree/prebuilts/jdk/jdk11/linux-x86/bin/javac" \
    -J-Djava.io.tmpdir="$build" -source 11 -target 11 -proc:none \
    -classpath "$classpath" -d "$build/java" \
    "$java_source/org/lineageos/talkman/ims/TalkmanImsService.java"

bionic=$tree/bionic/libc
core=$tree/device/msft/talkman/telephony
clang=$tree/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
target=android_arm64_armv8-a_cortex-a53
"$clang" --target=aarch64-linux-android30 -nostdlib -fPIE -pie -std=c11 \
    -fuse-ld=lld -Wall -Wextra -Werror -Wl,--allow-shlib-undefined \
    -isystem "$bionic/include" -isystem "$bionic/kernel/uapi" \
    -isystem "$bionic/kernel/android/uapi" -isystem "$bionic/kernel/uapi/asm-arm64" -I "$core/include" \
    "$intermediates/bionic/libc/crtbegin_dynamic/$target/crtbegin_dynamic.o" \
    "$output/src/diagnostyka/talkman-qmi-ims-list.c" \
    "$product/vendor/lib64/libqmi_cci.so" "$product/vendor/lib64/libqmiservices.so" \
    "$intermediates/bionic/libc/libc/${target}_shared/libc.so" \
    "$intermediates/bionic/libc/crtend_android/$target/obj/bionic/libc/arch-common/bionic/crtend.o" \
    -o "$build/talkman-qmi-ims-list"
