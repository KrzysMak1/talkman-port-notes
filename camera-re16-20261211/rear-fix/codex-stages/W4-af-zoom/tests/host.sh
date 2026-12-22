#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
a=android-19/device/msft/talkman/camera/windows_af
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
ulimit -c 0
export ASAN_OPTIONS=detect_leaks=0 # LSan cannot enumerate threads under sandbox ptrace.
cc -fno-pie -no-pie -std=gnu11 -O1 -Wall -Wextra -Werror \
   -Wno-misleading-indentation -Wno-unused-function -Wno-unused-parameter \
   -fsanitize=address,undefined -fno-sanitize-recover=all '-D_Static_assert(...)=' \
   -I"$s/../../af/tests/stubs" -I"$a" "$s/tests/replay.c" -ldl -lpthread -lm -o "$t/replay"
"$t/replay" < "$s/../../../phone/AFZOOM-20261219.logcat.txt"
