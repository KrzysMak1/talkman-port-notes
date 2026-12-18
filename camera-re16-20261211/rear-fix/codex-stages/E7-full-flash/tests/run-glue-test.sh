#!/bin/bash
# E7: behavioural host test of the REAL hill_win.c against a simulated chip (ASan/UBSan)
set -e
T=$(cd "$(dirname "$0")" && pwd)
K=$WORK/android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash
B=$T/../build/glue; rm -rf "$B"; mkdir -p "$B"
cp "$K/hill_win.c" "$K/hill_win.h" "$K/hill_win_core.h" "$B/"; cp -r "$T/stubs/." "$B/"; cp "$T/hill_win_glue_test.c" "$B/"
# the stub msm_flash_hill.h replaces the kernel one (hill_win.h includes it by name)
gcc -std=gnu99 -Wall -Wextra -Wno-unused-parameter -g -fsanitize=address,undefined -fno-sanitize-recover=undefined -I"$B" "$B/hill_win_glue_test.c" -o "$B/glue_test"
"$B/glue_test"
