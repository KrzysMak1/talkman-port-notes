#!/bin/bash
set -u
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
r=camera-re16-20261211/rear-fix
export LC_ALL=C.UTF-8 PYTHONDONTWRITEBYTECODE=1
unset PYTHONPATH PYTHONOPTIMIZE
ulimit -c 0
run() {
    local name=$1 rc=0
    shift
    "$@" >"$s/logs/$name.log" 2>&1 || rc=$?
    echo "$name rc=$rc"
    return "$rc"
}
failed=0
pids=()
for t in F1-scena1217 F1b-front-turkus F2-poziom1 F3-dng-pomiar F4-isp-bpc-clarity F5-cpp-role F6-lampa-awb F7-kolor-heurystyki F9-ois-redeye E5-la40-color; do
    run "$t" bash "$s/../$t/run-checks.sh" &
    pids+=("$!")
done
run N1 bash "$r/neon-tuning/N1/run-checks.sh" &
pids+=("$!")
run E5-host bash "$s/../F1b-front-turkus/tests/e5-host.sh" &
pids+=("$!")
for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
for t in codex-p2 neon-p3 front-colour-start; do run "$t" bash "$r/$t/run-checks.sh" || failed=1; done
BASH_ENV="$s/../F1b-front-turkus/tests/exclude-archives.sh" F1B_DENIED="$s/logs/archives-excluded.log" LSAN_OPTIONS=detect_leaks=0 run E8 bash "$s/../E8-hw-jpeg/run-checks.sh" || failed=1
exit "$failed"
