#!/usr/bin/env bash
set -euo pipefail

D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../.."
mkdir -p "$D/build" "$D/evidence"
export TMPDIR="$D/build"
C=android-19/device/msft/talkman/camera
S="$D/src/$C"
ARM=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
SYS="$PWD/android-19/out/soong/ndk/sysroot"
PY="$PWD/windows-ref-tools/venv/bin/python"
flags=(--target=armv7a-linux-androideabi29 --sysroot="$SYS" -mthumb -fPIC -Os -Wall -Wextra -Werror)
patchfile="$D/patches/01-wintoneidx-shadow.patch"
patch -p1 --dry-run --fuzz=0 < "$patchfile"
scratch=$(mktemp -d "$D/build/patch.XXXXXXXX")
trap 'rm -r "$scratch"' EXIT
mkdir "$scratch/v21" "$scratch/re8"
re8=(camera-re8-20261203/{detail2,eiswarp,toneidx,colour3,gainstats}/patches/*.patch)
for p in "$patchfile" "${re8[@]}"; do
    while read -r path; do
        if [ -f "$path" ]; then
            cp --parents "$path" "$scratch/re8"
        fi
    done < <(awk '/^--- a\// {print substr($2,3)}' "$p")
done
cp -a "$scratch/re8/." "$scratch/v21/"
for p in "${re8[@]}"; do
    patch -d "$scratch/re8" -p1 --fuzz=0 < "$p"
done
patch -d "$scratch/re8" -p1 --dry-run --fuzz=0 < "$patchfile"
for tree in v21 re8; do
    patch -d "$scratch/$tree" -p1 --fuzz=0 < "$patchfile"
    for unit in windows_awb/{original_awb_worker,windows_awb_bridge} windows_aec/aec_live; do
        # The staged tree provides changed files; the original tree is read-only
        # and supplies unchanged headers via the corresponding include directory.
        "$ARM" "${flags[@]}" -fvisibility=hidden -I"$scratch/$tree/$C/${unit%/*}"             -I"$C/${unit%/*}" -I"$C/windows_aec" -Iandroid-19/system/logging/liblog/include             -c "$scratch/$tree/$C/$unit.c" -o "$D/build/$tree-${unit##*/}.o"
    done
    readelf -h "$D/build/$tree-"*.o | awk '/Class:|Machine:/'
done
while read -r path; do
    cmp "$D/src/$path" "$scratch/v21/$path"
done < <(awk '/^\+\+\+ b\// {print substr($2,3)}' "$patchfile")
cmp <("$PY" -B "$D/tools/extract_axis.py") "$S/windows_aec/tone_axis.h"
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$S/windows_aec" -I"$C/windows_aec" \
    "$D/tests/test_shadow.c" -o "$D/build/test_shadow"
"$D/build/test_shadow"
"$ARM" "${flags[@]}" -fno-builtin -nostdlib -static -fuse-ld=lld \
    -Wl,-Ttext=0x8000000,-e,tone_test_frame -I"$S/windows_aec" -I"$C/windows_aec" \
    -Iandroid-19/system/logging/liblog/include "$D/tests/tone_arm.c" -o "$D/build/tone_arm.elf"
"$PY" -B "$D/tools/replay.py" > "$D/evidence/replay.json"
echo 'PASS replay PE and staging for v21 and re8'
