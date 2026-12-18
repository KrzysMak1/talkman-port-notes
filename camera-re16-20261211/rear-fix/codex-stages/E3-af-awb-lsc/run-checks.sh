#!/usr/bin/env bash
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
camera=android-19/device/msft/talkman/camera
af_tests=camera-re16-20261211/rear-fix/af/tests
for check in gain face; do
    cc -std=c11 -Wall -Wextra -Werror -I"$camera/windows_aec" \
        "$stage/test-$check.c" -o "$tmp/$check"
    "$tmp/$check"
    echo "PASS host $check"
done
# This test uses real AF entry points on synthetic events. ABI layout is
# checked by the separate ARM32 build. Use a static BF address below 4 GiB.
cc -fno-pie -no-pie -std=gnu11 -O1 -Wall -Wextra -Werror \
    -Wno-misleading-indentation -Wno-unused-function -Wno-unused-parameter \
    '-D_Static_assert(...)=' -I"$af_tests/stubs" -I"$camera/windows_af" \
    "$stage/test-af.c" -ldl -lpthread -lm -o "$tmp/af"
"$tmp/af"
echo "PASS CAF mode transition, BF echo and V02 viewfinder crop"
export PYTHONPATH="$PWD/camera-re16-20261211/.pylib:$PWD/camera-re16-20261211/v2/tests:$PWD/camera-lsc-20261105:$PWD/camera-re3-20261130/tools:$PWD/camera-re4-20261130/tone/tools"
python3 -B "$stage/test-awb.py"
python3 -B "$stage/test-video-af.py"
python3 -B "$stage/test-lsc.py"
