#!/bin/bash
set -euo pipefail
w=$(cd "$(dirname "$0")" && pwd)
cd "$w/../../../.."
r=camera-re16-20261211
f=$r/rear-fix
d=$f/codex-stages
export PYTHONDONTWRITEBYTECODE=1
unset PYTHONOPTIMIZE QUICK
ulimit -c 0
mkdir -p "$w/logs"
check(){
 local name=$1
 shift
 if "$@" >"$w/logs/$name.log" 2>&1; then echo "PASS $name"
 else tail -20 "$w/logs/$name.log"; echo "FAIL $name"; return 1; fi
}
check af bash "$w/tests/af.sh"
check vibrance bash "$w/tests/vibrance.sh"
check scaler python3 -B "$w/tests/scaler.py"
check hal bash "$w/tests/hal.sh"
check arc bash "$w/tests/arc.sh"
check analyzer python3 -B "$w/tests/analyzer.py"
check timing python3 -B "$d"/W6-*/tests/timing.py
check dark python3 -B "$d"/W5-*/tests/windows.py
check motion python3 -B "$d"/W5-*/tests/motion.py
check pending python3 -B "$w/tests/pending.py"
check limits python3 -B "$w/tests/limits.py"
check cpp python3 -B "$f"/codex-p1/tests/test_cpp_abi.py
check n1 env PYTHONPATH=$r/.pylib:$r/tests:windows-rear-camera-20261030/pythonlib python3 -B "$f"/neon-tuning/N1/tests/gen_cpp_n1_data.py --check
check w4 bash "$d"/W4-*/tests/host.sh
check w6 bash "$d"/W6-*/tests/hal.sh
check regress bash "$w/tests/regress.sh"
check transport bash "$w/tests/transport.sh"
cmp "$w/modules.sha256" "$w/deploy/new.sha256"
(cd "$w/deploy/new"; sha256sum -c ../new.sha256)
(cd android-19/out/target/product/talkman; sha256sum -c "$w/modules.sha256")
