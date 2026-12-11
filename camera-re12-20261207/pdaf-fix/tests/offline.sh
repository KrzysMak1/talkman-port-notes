#!/usr/bin/env bash
set -euo pipefail

D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../.."
work=$PWD
af=android-19/device/msft/talkman/camera/windows_af
build=$(mktemp -d /tmp/talkman-pdaf-fix.XXXXXX)
trap 'rm -rf "$build"' EXIT
base=android-19-port/fixes-20261129-orig/v22

if [[ ${1:-} == --full ]]; then
    shift
    if [[ $# == 0 ]]; then
        echo 'Pass at least one full RDI capture' >&2
        exit 2
    fi
    ulimit -c 0
    cc -std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$D/src/$af" \
        "$D/tests/test_rdi.c" -o "$build/test-rdi"
    for plane in "$@"; do
        if [[ ! -f $plane ]]; then
            echo "Missing RDI capture: $plane" >&2
            exit 2
        fi
        "$build/test-rdi" --full "$plane"
    done
    exit
fi

# The named snapshot is pre-stack. Replay the already integrated patches
# against its AF files and compare with the baseline for this patch.
mkdir -p "$build/base/$af" "$build/rebuilt/$af" "$build/fixtures"
cp "$af"/*.[ch] "$build/base/$af/"
tracked=(af_measure_event.h af_pdaf_wire.h af_live_bridge.c)
for name in "${tracked[@]}"; do
    cp "$base/$af/$name" "$build/rebuilt/$af/"
done
for upstream in     camera-re9-20261204/pdaf2/patches/01-pdaf-v22-diag.patch     camera-re10-20261204/pdafall/patches/01-pdafall-v22.patch     camera-re11-20261205/quality/patches/15-pdaf-confirmed-lens.patch
do
    awk -v folder="a/$af/" '/^--- a\// { emit = index($2, folder) == 1 } emit' "$upstream" |
        patch --batch --forward --fuzz=0 -p1 -d "$build/rebuilt"
done
for name in "${tracked[@]}"; do
    cmp "$build/rebuilt/$af/$name" "$build/base/$af/$name"
done

default_files=(android-19/device/msft/talkman/system.prop rom-current-20261124/ROM-12L-v22/after-flash-props.sh)
for path in "${default_files[@]}"; do
    install -D "$path" "$build/base/$path"
done
for source_patch in "$D"/patches/*.patch; do
    patch --dry-run --batch --forward --fuzz=0 -p1 -d "$build/base" < "$source_patch"
    patch --batch --forward --fuzz=0 -p1 -d "$build/base" < "$source_patch"
done
for path in "$D/src/$af"/*; do
    cmp "$path" "$build/base/$af/${path##*/}"
done
for name in pdaf pdafrdi pdafprobe pdafbottom pdafmotor pdafdiag pdafall; do
    rg -qx "persist.camera.talkman.$name=0" "$build/base/${default_files[0]}"
    rg -qx "setprop persist.camera.talkman.$name 0" "$build/base/${default_files[1]}"
done
rg -Fxq 'persist.camera.pdaf.enable=0' "$build/base/${default_files[0]}"
rg -Fxq 'setprop persist.camera.pdaf.enable 0' "$build/base/${default_files[1]}"
echo 'PASS v22 patches and source comparison'

data=camera-12l-20261129
python3 -B "$D/tests/rdi_logs.py" --extract-prefixes "$build/fixtures" \
    "$data/measure-v22/A-pdafall0/logcat.txt" \
    "$data/measure-v22/C-pdafall1-cfg22/logcat.txt" "$data/smoke-v22-trace/logcat.txt" \
    "$data/af-diag-20261207/pdafinit.txt" "$data/af-diag-20261207/aflog2.txt"
nvm=camera-resume-20261104/nvm/original-parsed-nvm.bin
cc -std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$build/base/$af" \
   "$D/tests/test_rdi.c" -o "$build/test-rdi"
"$build/test-rdi" "$nvm" "$build/fixtures"/{A-pdafall0-logcat-line80569-frame3,af-diag-20261207-pdafinit-line58-frame1136,smoke-v22-trace-logcat-line2862-frame3,C-pdafall1-cfg22-logcat-line1760-frame3,af-diag-20261207-aflog2-line48-frame13}.bin

# The pre-existing AF unit tests also cover the original full 965 -> 772
# transform and the unchanged legacy entry points.
cc -std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$build/base/$af" \
   camera-re3-20261130/tests/test_pdaf.c -o "$build/test-legacy-pdaf"
"$build/test-legacy-pdaf"

clang="$work/android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang"
bionic="$work/android-19/bionic/libc"
flags=(-nostdinc -isystem "$("$clang" -print-resource-dir)/include"
       -isystem "$bionic/include" -isystem "$bionic/kernel/uapi"
       -isystem "$bionic/kernel/android/uapi" -I"$work/android-19/system/logging/liblog/include"
       -I"$build/base/$af" -I"$work/$af" -fPIC -Os -Wall -Wextra -Werror -ffp-contract=off)
for src in af_live_bridge original_af_worker; do
    "$clang" --target=armv7a-linux-androideabi29 -isystem "$bionic/kernel/uapi/asm-arm" \
        "${flags[@]}" -c "$build/base/$af/$src.c" -o "$build/$src.o"
done
"$clang" --target=aarch64-linux-android29 -isystem "$bionic/kernel/uapi/asm-arm64" \
    "${flags[@]}" -c "$D/tests/test_rdi.c" -o "$build/test-rdi-arm64.o"
file "$build/"*.o
