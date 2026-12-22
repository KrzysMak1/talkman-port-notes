#!/bin/bash
set -euo pipefail
w=$(cd "$(dirname "$0")/.." && pwd)
s=$(dirname "$w")
r=$(dirname "$s")
cd "$w/../../../.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib
export PYTHONDONTWRITEBYTECODE=1 LSAN_OPTIONS=detect_leaks=0
bash "$r/zoom/test-zoom.sh"
python3 -B "$r/neon-p3/tests/test_re16_eis.py"
for d in "$r/neon-tuning/N2" "$s"/F5-*; do
    awk 'NR==FNR{want[$2]=1} $2 in want{sha[$2]=$1} END{for(f in want)print sha[f]"  "f}' \
      "$d/modules.sha256" "$s"/W{1-*,3-*,4-*}/deploy/new.sha256 "$w/modules.sha256" >"$t/current"
    (cd android-19/out/target/product/talkman; sha256sum -c "$t/current")
    sed '/sha256sum -c/d' "$d/run-checks.sh" >"$t/run"
    bash -c 'source "$1"' "$d/run-checks.sh" "$t/run"
done
bash "$s"/F3-*/tests/front.sh
python3 -B "$s"/F9-*/tests/test_redeye_unicorn.py
python3 -B "$s"/F9-*/tests/test_ois_verify.py
# F6 user-space tests through the phone-log replay. No flash hardware.
f6=$(echo "$s"/F6-*/run-checks.sh)
sed -n '1,/^python3 .*tests\/auto.py/p' "$f6" >"$t/f6"
bash -c 'source "$1"' "$f6" "$t/f6"
