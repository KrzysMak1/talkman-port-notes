#!/bin/bash
# Host test of the ARC DNG metadata path (E5 / LUKA 28). One command, exit code 0 = pass:
#   bash camera-re16-20261211/rear-fix/codex-stages/E5-la40-color/tests/dng-run.sh
# Needs gcc, g++ (clang optional). Does not touch the phone or the Android tree.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
stage=$(dirname "$here")
work_root=$(cd "$stage/../../../.." && pwd)            # .../work
camera="$work_root/android-19/device/msft/talkman/camera"
orig="$stage/orig/android-19/device/msft/talkman/camera/windows_arc/talkman_icaros_dng.c"
[ -f "$orig" ] || { echo "missing orig copy $orig" >&2; exit 2; }
tmp=$(mktemp -d "${TMPDIR:-/tmp}/dng-test.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
cflags=(-std=gnu11 -O1 -g -Wall -Wextra -Werror -I "$here/dng-stub" -I "$camera/windows_arc" -I "$camera/QCamera2/HAL3")
cxxflags=(-std=c++17 -O1 -g -Wall -Wextra -Werror -I "$camera/windows_arc" -I "$camera/QCamera2/HAL3")

echo "== reference header from orig/ (previous talkman_icaros_dng.c)"
gcc "${cflags[@]}" -DORIG_DNG_C="\"$orig\"" "$here/dng-ref.c" -o "$tmp/dng-ref"
"$tmp/dng-ref" "$tmp"
if [ ! -f "$here/dng-fixtures/ref-header-3744.bin" ]; then      # first run: record the fixtures
    cp "$tmp"/ref-header-*.bin "$here/dng-fixtures/"
fi

echo "== compile (real talkman_icaros_dng.c, flags as in Android.mk) and run"
g++ "${cxxflags[@]}" -c "$here/dng-cxx.cpp" -o "$tmp/dng-cxx.o"
gcc "${cflags[@]}" -I "$camera/windows_arc" "$here/dng-test.c" "$tmp/dng-cxx.o" -lstdc++ -lm -o "$tmp/dng-test"
"$tmp/dng-test" "$tmp" "$here/dng-fixtures"

if command -v clang >/dev/null 2>&1; then
    echo "== clang -Wall -Wextra -Werror of the worker and the shared header"
    clang "${cflags[@]}" -fsyntax-only -Wno-unused-function "$here/dng-test.c"
    clang++ "${cxxflags[@]}" -fsyntax-only "$here/dng-cxx.cpp"
fi

echo "== AddressSanitizer + UBSan run"
gcc "${cflags[@]}" -fsanitize=address,undefined -fno-sanitize-recover=undefined \
    "$here/dng-test.c" "$tmp/dng-cxx.o" -lstdc++ -lm -o "$tmp/dng-test-asan" 2>/dev/null || {
    echo "sanitizers unavailable, skipped"; exit 0; }
mkdir "$tmp/asan"
cp "$tmp"/ref-header-*.bin "$tmp/asan/"
ASAN_OPTIONS=detect_leaks=0 "$tmp/dng-test-asan" "$tmp/asan" "$here/dng-fixtures"
