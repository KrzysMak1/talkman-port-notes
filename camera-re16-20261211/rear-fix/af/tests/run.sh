#!/usr/bin/env bash
# Offline tests for RE16 AF fixes. Needs a 32-bit capable host cc (gcc -m32).
set -euo pipefail
D="$(cd "$(dirname "$0")" && pwd)"; B="$D/build"; mkdir -p "$B"
AF="$D/../../../../android-19/device/msft/talkman/camera/windows_af"
cc -std=gnu11 -O1 -Wall -Wextra -Werror -o "$B/test_flat_guard" "$D/test_flat_guard.c" -lm
"$B/test_flat_guard"
cc -m32 -std=gnu11 -O1 -Wall -Wextra -Werror -Wno-misleading-indentation -Wno-unused-function -Wno-unused-parameter \
   -I"$D/stubs" -I"$AF" -I"$AF/.." -o "$B/test_bridge" "$D/test_bridge.c" -ldl -lpthread -lm
"$B/test_bridge"
