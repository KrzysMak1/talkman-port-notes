#!/usr/bin/env bash
set -euo pipefail

D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../.."
mkdir -p "$D/build" "$D/evidence"
export TMPDIR="$D/build"
export PYTHONPATH="$PWD/camera-re7-20261203/front/build/deps:$PWD/windows-rear-camera-20261030/pythonlib:$PWD/windows-ref-tools/re"
NDK=${ANDROID_NDK_HOME:-$HOME/Documents/Codex/2026-10-16/s/work/integrity-injector/android-ndk-r29}
ARM="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/clang"
C=android-19/device/msft/talkman/camera
S="$D/src/$C"
common=(--target=armv7a-linux-androideabi29 -mthumb -fPIC -Os -Wall -Wextra -Werror -fvisibility=hidden)
"$ARM" "${common[@]}" -I"$C/windows_aec" -c "$S/windows_aec/aec_live.c" -o "$D/build/aec_live.o"
"$ARM" "${common[@]}" -I"$C/sensors/imx230_long_exposure" -Iandroid-19/system/core/libcutils/include \
    -c "$S/sensors/imx230_long_exposure/imx230_longexp_wrapper.c" -o "$D/build/imx230_longexp_wrapper.o"
readelf -h "$D/build/aec_live.o" "$D/build/imx230_longexp_wrapper.o" | awk '/Class:|Machine:/'
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$S/windows_aec" -I"$C/windows_aec" \
    "$D/tests/test_gain_stats.c" -o "$D/build/test_gain_stats"
"$D/build/test_gain_stats"
python3 -B "$D/tests/replay.py" > "$D/evidence/replay.json"
python3 -B camera-re6-20261203/gain-eis/tests/replay_vfe.py > "$D/evidence/clark-demux.json"
patch -p1 --dry-run --fuzz=0 < "$D/patches/01-wingainstats.patch"
scratch=$(mktemp -d "$D/build/patch.XXXXXXXX")
trap 'rm -r "$scratch"' EXIT
for item in windows_aec/aec_live.c sensors/imx230_long_exposure/imx230_longexp_wrapper.c; do
    mkdir -p "$scratch/$C/${item%/*}"
    cp "$C/$item" "$scratch/$C/$item"
done
patch -d "$scratch" -p1 --fuzz=0 < "$D/patches/01-wingainstats.patch"
for item in windows_aec/{aec_live.c,gain_stats.h} sensors/imx230_long_exposure/imx230_longexp_wrapper.c; do
    cmp "$S/$item" "$scratch/$C/$item"
done
echo 'PASS ARM32 compilation, C and Unicorn ramp, exact patch and byte comparison'
