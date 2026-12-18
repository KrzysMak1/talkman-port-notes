#!/bin/bash
# E7: host test of the pure logic (budget vs Windows emulation, thermal, registers, cap, table parser, fuzz)
set -e
H=$(cd "$(dirname "$0")" && pwd)
K=$WORK/android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash
mkdir -p "$H/../build"
gcc -std=gnu99 -Wall -Wextra -Werror -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=undefined -I"$K" -o "$H/../build/hill_win_test" "$H/hill_win_test.c"
"$H/../build/hill_win_test" "$H/budget-vectors.txt"
