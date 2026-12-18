#!/bin/bash
# Host-side behavioural test of the REAL hill_nvm.c against a simulated chip (no kernel, no phone).
set -euo pipefail
T=$(cd "$(dirname "$0")" && pwd)
SRC=$WORK/android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash/hill_nvm.c
B=$T/build; rm -rf "$B"; mkdir -p "$B"
cp "$SRC" "$B/hill_nvm.c"; cp "$T/stubs/"*.h "$B/"; cp -r "$T/stubs/linux" "$B/linux"; cp "$T/hill_nvm_test.c" "$B/"
gcc -Wall -Wextra -Werror=implicit-function-declaration -g -fsanitize=address,undefined -fno-sanitize-recover=undefined \
    -I"$B" "$B/hill_nvm_test.c" -o "$B/hill_nvm_test"
"$B/hill_nvm_test"
