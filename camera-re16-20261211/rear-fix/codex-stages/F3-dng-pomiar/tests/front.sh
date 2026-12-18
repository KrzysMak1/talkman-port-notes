#!/bin/bash
set -eu
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../../.."
a=$PWD/android-19/device/msft/talkman/camera/windows_arc
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Redirect the two device-only files at compile time. Leave the encoder unchanged.
sed "s@/data/vendor/camera/@$tmp/@g" "$a/talkman_dng_meta.h" >"$tmp/talkman_dng_meta.h"
sed "s@/data/vendor/camera/@$tmp/@g" "$a/talkman_front_dng.h" >"$tmp/talkman_front_dng.h"
cp "$a/talkman_icaros_dng.c" "$tmp/"
gcc -std=gnu11 -O1 -g -fsanitize=address,undefined -Wall -Wextra -Werror -I"$tmp" -I"$a" -I"$s/../../E5-la40-color/tests/dng-stub" "$s/front.c" -o "$tmp/encoder"
ack="$a/../sensor_ack"
sed "/^#include \"sensor_temperature.inc\"/,$ d" "$ack/sensor_ack.c" > "$tmp/ack.inc"
sed "s@/data/vendor/camera/@$tmp/@g" "$ack/dng_frame.h" >"$tmp/dng_frame.h"
gcc -std=gnu11 -O1 -Wall -Wno-unused-function -Wno-misleading-indentation -I"$tmp" -I"$ack" "$s/ack.c" -pthread -o "$tmp/ack"
ASAN_OPTIONS=detect_leaks=0 PYTHONPATH="$s/../../F1b-front-turkus/tests:$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib" python3 -B "$s/front.py" "$tmp"
