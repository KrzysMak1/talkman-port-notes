#!/bin/bash
# Codex (W9). No external transport. --core omits only the long ARM matrix.
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
export PYTHONDONTWRITEBYTECODE=1 LSAN_OPTIONS=detect_leaks=0
unset PYTHONOPTIMIZE QUICK
ulimit -c 0
for f in "$s"/{*.sh,tests/*.sh,scripts/*.sh,deploy/*.sh}; do bash -n "$f"; done
check(){
 local name=$1
 shift
 if "$@" >"$s/logs/$name.log" 2>&1; then echo "PASS $name"
 else tail -18 "$s/logs/$name.log"; echo "FAIL $name"; return 1; fi
}
lock=$PWD/.android-build.lock
for test in payload policy manager hal lowres transport; do
 check "$test" flock "$lock" bash "$s/tests/$test.sh"
done
for mode in 10daemon 00daemon; do check "$mode" bash "$s/tests/arc.sh" "$mode"; done
check w6hal flock "$lock" bash "$s/../W6-reszta-luk/tests/hal.sh"
check w8pending flock "$lock" python3 -B "$s/../W8-zgodnosc-windows/tests/pending.py"
check w8limits flock "$lock" python3 -B "$s/../W8-zgodnosc-windows/tests/limits.py"
check w8scaler python3 -B "$s/../W8-zgodnosc-windows/tests/scaler.py"
check w5dark python3 -B "$s/../W5-af-ae-ciemno/tests/windows.py"
check w5motion python3 -B "$s/../W5-af-ae-ciemno/tests/motion.py"
check regress flock "$lock" bash "$s/tests/regress.sh"
if [[ ${1:-} != --core ]]; then
 check matrix bash "$s/tests/matrix.sh"
 check costs python3 -B "$s/tests/costs.py"
 check series bash "$s/tests/series.sh"
fi
echo "PASS W9 ${1:-full}"
