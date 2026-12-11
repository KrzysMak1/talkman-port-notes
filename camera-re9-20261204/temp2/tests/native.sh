#!/usr/bin/env bash
set -euo pipefail
out="$(cd "$(dirname "$0")/.." && pwd)"
cd "$out/../.."
mkdir -p "$out/build"
export TMPDIR="$out/build"
base=android-19/device/msft/talkman/camera
src="$out/src/$base"
toolchain=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1
clang="$toolchain/bin/clang"
sysroot="$PWD/android-19/out/soong/ndk/sysroot"
target=(--target=armv7a-linux-androideabi31 --sysroot="$sysroot")
common=(-Os -Wall -Wextra -Werror)
cc -std=c11 -O2 -Wall -Wextra -Werror -Wno-misleading-indentation -pthread \
    -I"$src/sensor_ack" -I"$base/sensor_ack" \
    "-DTALKMAN_TEMP_PATH=\"$out/build/test-temperature\"" \
    -DTALKMAN_TEMP_TEST_MANUAL "$out/tests/test_temperature.c" -o "$out/build/test_temperature"
"$out/build/test_temperature"
"$out/build/test_temperature" off
"$out/build/test_temperature" unset
cc -std=c11 -O2 -Wall -Wextra -Werror -Wno-misleading-indentation -pthread \
    -I"$src/sensor_ack" -I"$base/sensor_ack" \
    "-DTALKMAN_TEMP_PATH=\"$out/build/test-temperature-thread\"" \
    "$out/tests/test_temperature.c" -o "$out/build/test_temperature_thread"
"$out/build/test_temperature_thread"
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$src/windows_arc" \
    "$out/tests/test_stash.c" -o "$out/build/test_stash"
"$out/build/test_stash"
printf 'PASS signed NIPA.SensorTemperature setter independently of ARC_INPUTS
'

"$clang" "${target[@]}" "${common[@]}" -fPIC -fvisibility=hidden \
    -I"$base/sensor_ack" -c "$src/sensor_ack/sensor_ack.c" -o "$out/build/sensor_ack.o"
"$clang" "${target[@]}" "${common[@]}" -fPIE \
    -I"$base/windows_arc" -c "$src/windows_arc/talkman_icarosd.c" -o "$out/build/icarosd.o"

# Link the edited units against the existing local Android libraries.
arch=android_arm_armv8-a_cortex-a53
obj=android-19/out/soong/.intermediates
bionic="$obj/bionic"
log="$obj/system/logging/liblog/liblog/${arch}_shared/liblog.so"
runtime=("$toolchain"/lib64/clang/*/lib/linux/libclang_rt.builtins-arm-android.a)
crt="$obj/bionic/libc"
overlay="$out/build/rom-overlay/vendor"
mkdir -p "$overlay/bin" "$overlay/lib"
install -m 0755 "$base/windows_arc/rom/talkman-icarosd" "$overlay/bin/talkman-icaros-stock"
cmp "$base/windows_arc/rom/talkman-icarosd" "$overlay/bin/talkman-icaros-stock"
printf 'PASS property-off ARC service copied byte for byte
'

"$clang" "${target[@]}" -fuse-ld=lld -nostdlib -shared -Wl,--no-undefined \
    -Wl,-z,nodelete -Wl,-soname,libtalkman_sensor_ack.so "$out/build/sensor_ack.o" \
    "$bionic/libc/libc/${arch}_shared/libc.so" "${runtime[0]}" "$log" -o "$overlay/lib/libtalkman_sensor_ack.so"
"$clang" "${target[@]}" -fuse-ld=lld -nostdlib -pie -Wl,--no-undefined \
    -Wl,-dynamic-linker,/system/bin/linker \
    "$crt/crtbegin_dynamic/$arch/crtbegin_dynamic.o" "$out/build/icarosd.o" \
    "$bionic/libc/libc/${arch}_shared/libc.so" "$bionic/libdl/libdl/${arch}_shared/libdl.so" "$bionic/libm/libm/${arch}_shared/libm.so" "$log" "${runtime[0]}" \
    "$crt/crtend_android/$arch/obj/bionic/libc/arch-common/bionic/crtend.o" \
    -o "$overlay/bin/talkman-icarosd"
python3 -B "$out/tools/prepare-arc-worker.py"
harness=camera-parity-20261113/full-plan/hdr-framework
gamma=camera-parity-20261113/gamma
gpu_flags=(-mthumb -mcpu=cortex-a53 -mfloat-abi=softfp -mfpu=neon-fp-armv8)
"$clang" "${target[@]}" "${gpu_flags[@]}" "${common[@]}" -fPIE \
    -I"$harness" -I"$gamma" -I"$src/windows_arc" -I"$base/windows_arc" \
    -I"$base/windows_lsc" -I"$base/QCamera2/HAL3" -I"$base/sensors/ducati" \
    -c "$out/build/temperature-worker/talkman_icaros_gpu.c" -o "$out/build/temp_gpu.o"
"$clang" "${target[@]}" "${gpu_flags[@]}" -fuse-ld=lld -nostdlib -pie -Wl,--no-undefined \
    -Wl,-dynamic-linker,/system/bin/linker \
    "$crt/crtbegin_dynamic/$arch/crtbegin_dynamic.o" "$out/build/temp_gpu.o" \
    "$bionic/libc/libc/${arch}_shared/libc.so" "$bionic/libdl/libdl/${arch}_shared/libdl.so" \
    "$bionic/libm/libm/${arch}_shared/libm.so" "$log" "${runtime[0]}" \
    "$crt/crtend_android/$arch/obj/bionic/libc/arch-common/bionic/crtend.o" \
    -o "$overlay/bin/talkman-icaros-temp-gpu"
for pipe in analyzer fnf hdr; do
    ln -sfn talkman-icaros-temp-gpu "$overlay/bin/talkman-icaros-temp-$pipe"
done
for artifact in "$overlay/lib/libtalkman_sensor_ack.so" "$overlay/bin/talkman-icarosd" "$overlay/bin/talkman-icaros-temp-gpu"; do
    readelf -h "$artifact" | awk '/Class:.*ELF32/ { bits=1 } /Machine:.*ARM/ { arm=1 } END { exit !(bits && arm) }'
    printf 'PASS %s ELF32 ARM linked\n' "$(basename "$artifact")"
done
for name in tlio0 tlit0 tlcl0; do
    readelf --dyn-syms -W "$overlay/lib/libtalkman_sensor_ack.so" | awk -v sym="$name" '$8 == sym && $7 != "UND" {found=1} END {exit !found}'
done
clark=android-19/out/target/product/talkman/vendor/lib/libmmcamera2_sensor_modules.so
cmp "$clark" camera-re7-20261203/temp/build/rom-overlay/vendor/lib/libmmcamera2_sensor_modules.so
for sym in tlit0 tlcl0; do
    readelf --dyn-syms -W "$clark" | awk -v sym="$sym" '$8 == sym && $7 == "UND" {found=1} END {exit !found}'
done
printf 'PASS Clark overlay retained byte for byte with paired imports\n'
readelf -d -W "$overlay/lib/libtalkman_sensor_ack.so" | rg NODELETE
(cd "$overlay" && sha256sum bin/talkman-icarosd bin/talkman-icaros-temp-gpu lib/libtalkman_sensor_ack.so)
sha256sum "$clark"
