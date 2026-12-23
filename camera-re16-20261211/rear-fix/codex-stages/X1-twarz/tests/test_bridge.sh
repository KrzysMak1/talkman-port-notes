#!/bin/bash
# Host test of the real bridge sources: new (with the face) against deployed (orig/) with the switch off.
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
c=android-19/device/msft/talkman/camera
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
flags=(-fno-pie -no-pie -std=gnu11 -O1 -Wall -Wextra -Werror -Wno-misleading-indentation
       -Wno-unused-function -Wno-unused-parameter -ffunction-sections -fdata-sections
       '-D_Static_assert(...)=' -Icamera-re16-20261211/rear-fix/af/tests/stubs -I"$c/windows_af" -I"$c/windows_aec")
cc "${flags[@]}" -c "$s/tests/face_aec.c" -o "$t/aec.o"
cc "${flags[@]}" -DBRIDGE="\"$PWD/$c/windows_af/af_live_bridge.c\"" "$s/tests/face_bridge.c" "$t/aec.o" \
   -Wl,--gc-sections -ldl -lpthread -lm -o "$t/new"
cc "${flags[@]}" -DOLD -DBRIDGE="\"$s/orig/windows_af/af_live_bridge.c\"" "$s/tests/face_bridge.c" "$t/aec.o" \
   -Wl,--gc-sections -ldl -lpthread -lm -o "$t/old"
"$t/new" > "$t/new.txt" || { cat "$t/new.txt"; exit 1; }
"$t/old" > "$t/old.txt" || { cat "$t/old.txt"; exit 1; }
cat "$t/new.txt"
diff <(grep '^off' "$t/old.txt") <(grep '^off' "$t/new.txt")
echo "PASS switch off: requests identical to the deployed bridge source"
