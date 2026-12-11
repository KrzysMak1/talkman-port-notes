#!/usr/bin/env bash
set -euo pipefail
out=$(cd "$(dirname "$0")/.." && pwd)
cd "$out/../.."
work=$PWD
mkdir -p "$out/build"
export TMPDIR="$out/build"
w=android-19/device/msft/talkman/camera/windows_arc
first="$work/camera-re11-20261205/speed"
temp="$work/camera-re9-20261204/temp2"
staged=$(mktemp -d "$out/build/daemon.XXXXXX")
mkdir -p "$staged/$w"
cp -a "${w%/*}/sensor_ack" "$staged/${w%/*}/"
cp "$w/"{talkman_icarosd.c,sensor_temperature_worker.inc} "$staged/$w/"
patch -d "$staged" -p1 --fuzz=0 <"$temp/patches/01-temp-periodic-arc.patch"
cmp "$staged/$w/sensor_temperature_worker.inc" "$temp/src/$w/sensor_temperature_worker.inc"
patch -d "$staged" -p1 --fuzz=0 <"$first/patches/01-arcfast-wait-timing.patch"
python3 -B "$out/tests/prepare_daemon.py" "$staged/$w/talkman_icarosd.c"
cp "$out/src/$w/talkman_arc_hdr_temperature.h" "$staged/$w/"
cp "$staged/$w/talkman_icarosd.c" "$out/build/talkman_icarosd-v22-temp2.c"
cp "$staged/$w/talkman_arc_wait.h" "$out/build/talkman_arc_wait-v22-temp2.h"
clang=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
for src in "$out/src/$w" "$staged/$w"; do
    "$clang" --target=armv7a-linux-androideabi31 --sysroot="$work/android-19/out/soong/ndk/sysroot" \
        -Os -Wall -Wextra -Werror -fPIE -I"$w" -c "$src/talkman_icarosd.c" -o "$staged/daemon.o"
    readelf -h "$staged/daemon.o" | awk '/Class:.*ELF32/ { bits=1 } /Machine:.*ARM/ { arm=1 } END { exit !(bits && arm) }'
    printf 'PASS daemon ARM32 compiled (%s)\n' "$src"
done
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$out/src/$w" \
    "$out/tests/test_temperature_snapshot.c" -o "$staged/test_temperature_snapshot"
env -u TALKMAN_SENSOR_TEMP -u TALKMAN_SENSOR_TEMP_FRAMES "$staged/test_temperature_snapshot"
cc -std=c11 -O2 -Wall -Wextra -Werror -Wno-misleading-indentation -Wno-sign-compare \
    -I"$first/tests/include" -I"$out/src/$w" -I"$w" "$first/tests/test_arc_wait.c" -o "$staged/test_arc_wait"
"$staged/test_arc_wait"
