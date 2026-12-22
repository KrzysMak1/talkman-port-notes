#!/bin/bash
set -u
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
r=camera-re16-20261211/rear-fix
export LC_ALL=C.UTF-8 PYTHONDONTWRITEBYTECODE=1
ulimit -c 0
failed=0
run() {
  local name=$1 script=$2 rc=0
  bash "$script" >"$s/logs/$name.log" 2>&1 || rc=$?
  echo "$name rc=$rc"
  if ((rc)); then failed=1; fi
  grep '^FAIL' "$s/logs/$name.log" | head -15
}
for t in codex-p2 neon-p3 front-colour-start; do run "$t" "$r/$t/run-checks.sh"; done
for t in F1-scena1217 F1b-front-turkus F2-poziom1 E5-la40-color; do run "$t" "$s/../$t/run-checks.sh"; done
run E5-host "$s/../F1b-front-turkus/tests/e5-host.sh"
run E3 "$s/../E3-af-awb-lsc/run-checks.sh"
BASH_ENV="$s/../F1b-front-turkus/tests/exclude-archives.sh" F1B_DENIED="$s/logs/archives-excluded-E7.log" LSAN_OPTIONS=detect_leaks=0 run E7 "$s/../E7-full-flash/run-checks.sh"
run E8 "$s/test-e8.sh"
exit "$failed"
