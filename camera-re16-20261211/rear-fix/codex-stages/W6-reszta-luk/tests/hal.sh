#!/bin/bash
set -euo pipefail
w=$(cd "$(dirname "$0")/.." && pwd)
n=$w/../../neon-tuning/N6-wejscia-arc/tests
cd "$w/../../../.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
python3 "$w/tests/socketpair.py" "$n/test_hal_n6b.cpp" >"$t/pair.cpp"
g++ -std=c++14 -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror \
 -pthread -no-pie -Iandroid-19/device/msft/talkman/camera/QCamera2/HAL3 -I"$n/stubs" "$t/pair.cpp" \
 -Wl,--wrap=open -Wl,--wrap=sendto -Wl,--wrap=connect -o "$t/hal"
ASAN_OPTIONS=detect_leaks=0 "$t/hal"
