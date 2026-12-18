#!/usr/bin/env bash
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd)
cd "$dir/../../.."
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir -p "$scratch/cutils" "$scratch/log"
cat >"$scratch/cutils/properties.h" <<'STUB'
#include <stdbool.h>
#define PROPERTY_VALUE_MAX 92
static inline int property_get(const char *key, char *out, const char *fallback) {
    (void)key; (void)fallback; *out = 0; return 0;
}
static inline bool property_get_bool(const char *key, bool fallback) {
    (void)key; return fallback;
}
STUB
cat >"$scratch/log/log.h" <<'STUB'
#include <stdio.h>
#define ALOGI(...) ((void)sizeof(printf(__VA_ARGS__)))
#define ALOGW(...) ((void)sizeof(printf(__VA_ARGS__)))
STUB
c=android-19/device/msft/talkman/camera
# Exercise C logic on the host. Android's ARM32 build checks the layout.
flags=(-std=c11 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pthread
       '-D_Static_assert(...)=' -Wno-sign-compare -Wno-unused-variable)
inputs=("$dir/test-frontstart.c" "$c/sensors/ducati/ducati_lib.c")
cc "${flags[@]}" -I"$scratch" -I"$c/windows_aec" "${inputs[@]}" -o "$scratch/test-frontstart"
"$scratch/test-frontstart"
cc "${flags[@]}" -I"$c/windows_aec" -I"$c/windows_awb" -I"$c/windows_lsc" \
    "$dir/test-startup-round3.c" -o "$scratch/test-startup-round3"
"$scratch/test-startup-round3"
python3 -B "$dir/test-windows-start.py"
# Round 4: hand-over gate on the recorded starts, closed-loop simulation, AWB controls.
cc "${flags[@]}" -I"$c/windows_aec" "$dir/test-frontstart-replay.c" -o "$scratch/test-frontstart-replay" -lm
"$scratch/test-frontstart-replay" "$dir"
cc "${flags[@]}" -I"$c/windows_aec" "$dir/test-frontstart-sim.c" -o "$scratch/test-frontstart-sim" -lm
"$scratch/test-frontstart-sim"
cc "${flags[@]}" -I"$c/windows_awb" "$dir/test-awb-controls.c" -o "$scratch/test-awb-controls"
"$scratch/test-awb-controls"
python3 -B "$dir/test-awb-wiring.py"
python3 -B "$dir/test-rear-start-evidence.py"
