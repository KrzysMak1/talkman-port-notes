#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
cam=android-19/device/msft/talkman/camera
r=camera-re16-20261211/rear-fix
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
ulimit -c 0
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib PYTHONDONTWRITEBYTECODE=1
gcc -O1 -std=gnu11 -no-pie -Wall -Wextra -Werror -Wno-unused-function -Wno-misleading-indentation \
    -I"$r/af/tests/stubs" -I"$cam/windows_gamma" "$s/tests/bpc.c" \
    "$s/../F1-scena1217/tests/host-readv.c" -o "$tmp/bpc"
python3 "$s/tests/bpc.py" "$tmp/bpc"
source "$s/tests/session.sh"
source "$s/tests/mesa.sh"
source "$s/tests/hal.sh"
g++ -std=c++17 -Wall -Wextra -Werror -O2 -I"$cam/QCamera2/HAL3" "$s/tests/preview.cpp" -ldl -o "$tmp/preview"
for scene in A FA; do
    args=(--rear)
    if [[ $scene == FA ]]; then args=(--win --grid); fi
    python3 -Bu "$s/tests/pass15.py" "$tmp/$scene" "${args[@]}" >"$tmp/$scene.log" 2>&1 ||
        { tail -25 "$tmp/$scene.log"; exit 1; }
    grep -E 'REAL_TIMESTAMP_RAW_SOURCE|pass 15 |VS gain' "$tmp/$scene.log"
done
python3 -B "$s/tests/clarity.py" "$tmp" "$tmp/preview"
python3 -B "$s/tests/verify.py"
(cd android-19/out/target/product/talkman && sha256sum -c "$s/modules.sha256")
echo 'ALL F4 CHECKS PASSED'
