#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
a=android-19/device/msft/talkman/camera/windows_af
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$a" "$s/tests/replay.c" -lm -o "$t/replay"
sed -nE 's/.*ORIGINAL_AF_AEC frame=([0-9]+).*exposureUs=([0-9]+).*converged=([01]) nativeTotalQ8=([0-9]+).*/\1 \2 \4 \3/p' "$s/../../../phone/AEDARK-20261219.logcat.txt" | "$t/replay" "$s/../../../phone/AEDARK-20261219.logcat.txt"
flags=(-fno-pie -no-pie -std=gnu11 -O1 -Wall -Wextra -Werror
       -Wno-misleading-indentation -Wno-unused-function -Wno-unused-parameter
       '-D_Static_assert(...)=' -I"$s/../../af/tests/stubs" -I"$a")
cc "${flags[@]}" "$s/tests/bridge.c" -ldl -lpthread -lm -o "$t/bridge"
"$t/bridge"
cc "${flags[@]}" -ffunction-sections -fdata-sections -I"$a/../windows_aec" "$s/tests/aec.c" -Wl,--gc-sections -lpthread -lm -o "$t/aec"
"$t/aec"
