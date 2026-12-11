#!/usr/bin/env bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
mkdir -p "$D/build"
export TMPDIR="$D/build"
ulimit -c 0
A=android-19
AF="$A/device/msft/talkman/camera/windows_af"
CLANG="$A/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang"
SYS="$PWD/$A/out/soong/ndk/sysroot"
common=(--target=armv7a-linux-androideabi29 --sysroot="$SYS" -fPIC -Os -Wall -Wextra -Werror -ffp-contract=off)
for unit in af_live_bridge original_af_worker; do
    "$CLANG" "${common[@]}" -I"$AF" -c "$D/src/$AF/$unit.c" -o "$D/build/$unit.o"
    printf 'PASS %s.o ARM32\n' "$unit"
done
SOONG="$A/out/soong/.intermediates"
headers=(
    "$SOONG"/frameworks/hardware/interfaces/sensorservice/1.0/*_genc++_headers/gen
    "$SOONG"/hardware/interfaces/sensors/1.0/*_genc++_headers/gen
    "$SOONG"/system/libhidl/transport/base/1.0/*_genc++_headers/gen
    "$SOONG"/system/libhidl/transport/manager/1.{0,1,2}/*_genc++_headers/gen
    "$A"/system/libhidl/{base,transport}/include
    "$A"/system/libhwbinder/include
    "$A"/system/core/{libutils,libcutils,libsystem}/include
    "$A"/system/libbase/include
    "$A"/system/libfmq/base
    "$A"/system/logging/liblog/include
)
includes=()
for dir in "${headers[@]}"; do includes+=(-isystem "$dir"); done
"$CLANG++" "${common[@]}" -std=c++17 -fno-rtti -fno-exceptions -nostdinc++ -isystem "$A/external/libcxx/include" \
    "${includes[@]}" -c "$D/src/$AF/af_posture_sensor.cpp" -o "$D/build/af_posture_sensor.o"
printf 'PASS af_posture_sensor.o ARM32\n'
# Reuse v17's ARM32 shared libraries and CRT for a link-only check.
BIONIC="$SOONG/bionic"
RUNTIME="$A/out/target/product/talkman/system/lib"
ARM=android_arm_armv8-a_cortex-a53
"${CLANG%/*}/ld.lld" -m armelf_linux_eabi -pie --dynamic-linker /system/bin/linker --no-undefined \
    "$BIONIC/libc/crtbegin_dynamic/$ARM/crtbegin_dynamic.o" \
    "$D/build/original_af_worker.o" "$D/build/af_posture_sensor.o" \
    -L"$RUNTIME" -L"$BIONIC/libc/libc/${ARM}_shared" \
    -L"$BIONIC/libdl/libdl/${ARM}_shared" -L"$BIONIC/libm/libm/${ARM}_shared" \
    -l:android.frameworks.sensorservice@1.0.so -l:android.hardware.sensors@1.0.so \
    -lhidlbase -lutils -llog -lc++ -lc -ldl -lm \
    "$("${CLANG}" -print-resource-dir)/lib/linux/libclang_rt.builtins-arm-android.a" \
    "$BIONIC/libc/crtend_android/$ARM/obj/bionic/libc/arch-common/bionic/crtend.o" \
    -o "$D/build/talkman-stock-afd"
printf 'PASS talkman-stock-afd ARM32 link-only\n'
cc -std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$D/src/$AF" \
    "$D/tests/test_conversion.c" -o "$D/build/test_conversion"
"$D/build/test_conversion"
