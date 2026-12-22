#!/bin/bash
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../../../.."
K=android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash
E=$D/../E7-full-flash
B=$D/build/host
mkdir -p "$B"
cp "$K"/hill_win{.c,.h,_core.h} "$B/"
cp -r "$E/tests/stubs/." "$B/"
cp "$E/tests/hill_win_glue_test.c" "$B/"
gcc -no-pie -std=gnu99 -Wall -Wextra -Wno-unused-parameter -g -fsanitize=address,undefined -fno-sanitize-recover=undefined -I"$B" "$D/tests/l1.c" -o "$B/l1"
"$B/l1" "$E/calib/btable-owner.txt" "$D/../E6d-hill-nvm/nvm-dumps/hill-nvm-1.bin" <"$D/tests/vectors.txt"
