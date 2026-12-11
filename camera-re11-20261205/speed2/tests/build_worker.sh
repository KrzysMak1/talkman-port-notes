#!/usr/bin/env bash
set -euo pipefail
out="$(cd "$(dirname "$0")/.." && pwd)"
cd "$out/../.."
work="$out/build/worker"
export TMPDIR="$out/build"
mkdir -p "$work"
python3 -B "$out/tests/prepare_worker.py" "$work"

base=android-19/device/msft/talkman/camera
temp="$PWD/camera-re9-20261204/temp2/src/$base/windows_arc"
test -f "$temp/sensor_temperature_worker.inc"
toolchain=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1
clang="$toolchain/bin/clang"
sysroot="$PWD/android-19/out/soong/ndk/sysroot"
target=(--target=armv7a-linux-androideabi31 --sysroot="$sysroot"
        -mthumb -mcpu=cortex-a53 -mfloat-abi=softfp -mfpu=neon-fp-armv8)
harness=camera-parity-20261113/full-plan/hdr-framework
gamma=camera-parity-20261113/gamma
"$clang" "${target[@]}" -Os -Wall -Wextra -Werror -fPIE \
    -I"$out/src/$base/windows_arc" -I"$harness" -I"$gamma" -I"$temp" -I"$base/windows_arc" \
    -I"$base/windows_lsc" -I"$base/QCamera2/HAL3" -I"$base/sensors/ducati" \
    -c "$work/talkman_icaros_gpu.c" -o "$work/worker.o"

arch=android_arm_armv8-a_cortex-a53
obj=android-19/out/soong/.intermediates
bionic="$obj/bionic"
log="$obj/system/logging/liblog/liblog/${arch}_shared/liblog.so"
runtime=("$toolchain"/lib64/clang/*/lib/linux/libclang_rt.builtins-arm-android.a)
crt="$bionic/libc"
"$clang" "${target[@]}" -fuse-ld=lld -nostdlib -pie -Wl,--no-undefined \
    -Wl,-dynamic-linker,/system/bin/linker \
    "$crt/crtbegin_dynamic/$arch/crtbegin_dynamic.o" "$work/worker.o" \
    "$crt/libc/${arch}_shared/libc.so" "$bionic/libdl/libdl/${arch}_shared/libdl.so" \
    "$bionic/libm/libm/${arch}_shared/libm.so" "$log" "${runtime[0]}" \
    "$crt/crtend_android/$arch/obj/bionic/libc/arch-common/bionic/crtend.o" \
    -o "$work/talkman-icaros-bench"
for pipe in analyzer fnf hdr; do
    ln -sfn talkman-icaros-bench "$work/talkman-icaros-bench-$pipe"
done
readelf -h "$work/talkman-icaros-bench" | awk '/Class:.*ELF32/ { bits=1 } /Machine:.*ARM/ { arm=1 } END { exit !(bits && arm) }'
printf 'PASS instrumented temp2 worker ELF32 ARM linked\n'

"$clang" "${target[@]}" -Os -Wall -Wextra -Werror -fPIE -I"$base/windows_arc" \
    -c camera-re11-20261205/speed/tests/arc_replay.c -o "$work/arc_replay.o"
"$clang" "${target[@]}" -fuse-ld=lld -nostdlib -pie -Wl,--no-undefined \
    -Wl,-dynamic-linker,/system/bin/linker \
    "$crt/crtbegin_dynamic/$arch/crtbegin_dynamic.o" "$work/arc_replay.o" \
    "$crt/libc/${arch}_shared/libc.so" "${runtime[0]}" \
    "$crt/crtend_android/$arch/obj/bionic/libc/arch-common/bionic/crtend.o" -o "$work/arc_replay"
printf 'PASS replay client ELF32 ARM linked\n'
