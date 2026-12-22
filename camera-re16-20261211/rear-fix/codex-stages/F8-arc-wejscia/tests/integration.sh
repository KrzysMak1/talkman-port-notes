#!/bin/bash
set -euo pipefail
f=$(cd "$(dirname "$0")/.." && pwd)
cd "$f/../../../.."
cam=android-19/device/msft/talkman/camera
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sha256sum -c "$f/orig/excluded.sha256"
g++ -std=c++11 -Wall -Wextra -Werror -I"$cam/QCamera2/util" "$f/../F9-ois-redeye/tests/test_redeye_host.cpp" -o "$tmp/redeye"
"$tmp/redeye"
python3 -B "$f/tests/gates.py" "$tmp/gates"
for p in "$f"/../../neon-tuning/N1/pending/QCamera3HWI-tnrwin.patch "$f"/../F9-ois-redeye/pending/{QCamera2-re16-redeye,af_live_bridge-re16-ois}.patch; do
    patch --dry-run -F0 -p1 --forward -d "$f/orig/android-19" < "$p"
done
