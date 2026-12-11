#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
export TMPDIR="$D/build"
export PYTHONPATH="$D/build/deps:$PWD/windows-rear-camera-20261030/pythonlib"
C=android-19/device/msft/talkman/camera
S="$D/src/$C"
ARM=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
SYS="$PWD/android-19/out/soong/ndk/sysroot"
common=(--target=armv7a-linux-androideabi29 --sysroot="$SYS" -fPIC -Os -Wall -Wextra -Werror)
"$ARM" "${common[@]}" -I"$C/windows_aec" -c "$S/windows_aec/aec_live.c" -o "$D/build/aec_live.o"
# Provide the patched engine path when compiling the unchanged worker translation unit.
sed "s|../windows_aec/original_aec_engine.h|$S/windows_aec/original_aec_engine.h|" \
    "$C/windows_awb/original_awb_worker.c" |
    "$ARM" "${common[@]}" -I"$C/windows_awb" -I"$C/windows_aec" -x c -c - -o "$D/build/original_awb_worker.o"
readelf -h "$D/build/aec_live.o" "$D/build/original_awb_worker.o" | rg 'Class|Machine'
cc -std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$S/windows_aec" -I"$C/windows_aec" \
    "$D/tests/test_face.c" -o "$D/build/test_face"
APP=lumia-camera-app/opencamera/app/src/main/java/net/sourceforge/opencamera
mkdir -p "$D/build/java"
javac -d "$D/build/java" "$APP/LumiaFaceWeights.java" "$D/tests/FaceWeights.java"
python3 -B "$D/tools/replay_front_face.py" > "$D/evidence/replay.json"
patch -p1 --dry-run --fuzz=0 < "$D/patches/01-winfrontface.patch"
scratch=$(mktemp -d "$D/build/patch.XXXXXXXX")
trap 'rm -r "$scratch"' EXIT
mkdir -p "$scratch/$C"
cp -r "$C/windows_aec" "$scratch/$C/"
patch -d "$scratch" -p1 --fuzz=0 < "$D/patches/01-winfrontface.patch"
for copy in "$S/windows_aec/"*; do
    cmp "$copy" "$scratch/$C/windows_aec/${copy##*/}"
done
printf 'PASS C regression, Java and Unicorn replay, ARM32 compilation, patch and byte comparison\n'
