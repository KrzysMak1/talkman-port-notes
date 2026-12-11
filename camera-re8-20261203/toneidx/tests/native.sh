#!/usr/bin/env bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
mkdir -p "$D/build" "$D/evidence"
export TMPDIR="$D/build"
A=android-19/device/msft/talkman/camera/windows_gamma
G="$D/src/$A"
B=android-19/bionic/libc
clang_bin=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
arm=(--target=armv7a-linux-androideabi29 -nostdinc
     -isystem "$("$clang_bin" -print-resource-dir)/include"
     -isystem "$B/include" -isystem "$B/kernel/uapi" -isystem "$B/kernel/uapi/asm-arm"
     -isystem "$B/kernel/android/uapi" -Iandroid-19/system/logging/liblog/include
     -I"$A" -Wall -Wextra -Werror -Os -fPIC -fvisibility=hidden)
host=(-std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$G" -I"$A")
for unit in windows_tone_index windows_gamma_bridge windows_ltm_hook; do
    "$clang_bin" "${arm[@]}" -c "$G/$unit.c" -o "$D/build/$unit.o"
    printf 'PASS ARM32 %s\n' "$unit"
done
cc "${host[@]}" "$D/tests/test_tone_index.c" -o "$D/build/test_tone_index"
"$D/build/test_tone_index"
printf 'PASS provider sample validation\n'
cc "${host[@]}" -I"$D/tests/include" "$D/tests/test_tone_provider.c" \
    "$G/windows_tone_index.c" -Wl,--wrap=dlopen,--wrap=dlsym,--wrap=dlclose \
    -o "$D/build/test_tone_provider"
"$D/build/test_tone_provider"
printf 'PASS property gate and optional provider lookup\n'
cc "${host[@]}" -shared -fPIC "$D/tests/port_adapter.c" -o "$D/build/port_adapter.so"
cc "${host[@]}" camera-re2-20261129/driver/tests/test_gamma_base.c -o "$D/build/test_gamma_base"
python3 -B "$D/tools/replay.py" > "$D/build/replay.json"
mv "$D/build/replay.json" "$D/evidence/replay.json"
printf 'PASS Unicorn index, gamma, LTM, NIPS audit\n'
