#!/bin/bash
# E7: the E6d behavioural test of hill_nvm.c (exact write list, whitelist, standby on every path) must still pass with the
# E7 hook (hill_win_nvm_update) added to hill_nvm.c.  The E6d test is reused unchanged; the hook is stubbed.
set -euo pipefail
T=$(cd "$(dirname "$0")" && pwd)
S=$WORK/camera-re16-20261211/rear-fix/codex-stages/E6d-hill-nvm/test
SRC=$WORK/android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash/hill_nvm.c
B=$T/../build/nvm-regress; rm -rf "$B"; mkdir -p "$B"
cp "$SRC" "$B/hill_nvm.c"; cp "$S/stubs/"*.h "$B/"; cp -r "$S/stubs/linux" "$B/linux"; cp "$S/hill_nvm_test.c" "$B/"
cat > "$B/hill_win.h" <<'H'
#include <stddef.h>
void hill_win_nvm_update(const unsigned char *nvm, unsigned int mask, int nibble);
H
cat > "$B/nvm_stub.c" <<'H'
#include <stdio.h>
int hook_calls, hook_last_mask, hook_last_nibble;
void hill_win_nvm_update(const unsigned char *nvm, unsigned int mask, int nibble) { (void)nvm; hook_calls++; hook_last_mask = mask; hook_last_nibble = nibble; }
H
gcc -Wall -Wextra -Werror=implicit-function-declaration -g -fsanitize=address,undefined -fno-sanitize-recover=undefined -I"$B" "$B/hill_nvm_test.c" "$B/nvm_stub.c" -o "$B/hill_nvm_test"
"$B/hill_nvm_test"
