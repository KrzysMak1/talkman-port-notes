#!/bin/bash
set -euo pipefail
w=$(cd "$(dirname "$0")/.." && pwd)
n=$w/../../neon-tuning/N6-wejscia-arc/tests
cd "$w/../../../.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir "$t/cutils"
sed -e "s/static int workerProp/static int warmProp, scalerProp, workerProp/" -e '/if (strstr(k, "arcworker"))/i    if(strstr(k,"arcjpegonce")||strstr(k,"rawfd")) return 1;\n    if (strstr(k,"arcwinscale")) return scalerProp;\n    if (strstr(k,"arcprewarm")) return warmProp;' "$n/stubs/cutils/properties.h" > "$t/cutils/properties.h"
python3 "$w/../W6-reszta-luk/tests/socketpair.py" "$n/test_hal_n6b.cpp" | python3 "$w/../W9-czas-analyzer/tests/hal.py" | python3 "$w/tests/once.py" >"$t/pair.cpp"
g++ -std=c++14 -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror \
 -pthread -no-pie -Iandroid-19/device/msft/talkman/camera/QCamera2/HAL3 -I"$t" -I"$n/stubs" "$t/pair.cpp" \
 -Wl,--wrap=open -Wl,--wrap=sendto -Wl,--wrap=connect -o "$t/hal"
ulimit -c 0
export LOWRES="$t/nv12"
head -c 460800 "$w/../F1b-front-turkus/A/frame0-output0.bin" >"$LOWRES"
ASAN_OPTIONS=detect_leaks=0 timeout 45 "$t/hal"
