#!/bin/bash
# Keep original return codes and logs, including archival mismatches.
set -u
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
r=camera-re16-20261211/rear-fix
export LC_ALL=C.UTF-8 PYTHONDONTWRITEBYTECODE=1
unset PYTHONPATH
ulimit -c 0
mode=${1:-all}
failed=0
run() {
    local name=$1 rc=0
    shift
    "$@" >"$s/logs/$name.log" 2>&1 || rc=$?
    echo "$name rc=$rc"
    return "$rc"
}
case "$mode" in
  all|prior)
    jobs=()
    for t in F1-scena1217 F1b-front-turkus F2-poziom1 F3-dng-pomiar F4-isp-bpc-clarity F5-cpp-role F6-lampa-awb E5-la40-color; do
        run "$t" bash "$s/../$t/run-checks.sh" &
        jobs+=("$!")
    done
    run N1 bash "$r/neon-tuning/N1/run-checks.sh" &
    jobs+=("$!")
    run prior-current bash "$s/tests/prior.sh" &
    jobs+=("$!")
    run E5-host bash "$s/../F1b-front-turkus/tests/e5-host.sh" &
    jobs+=("$!")
    # F4 validates exactly the KGSL delta and the two replacement SHAs.
    # Route its nested log to this stage, leaving F4 intact.
    prior="$s/../F4-isp-bpc-clarity/test-prior.sh"
    run prior-f4 bash -c "$(sed 's@\$s/logs/F3-direct.log@$s/../F7-kolor-heurystyki/logs/F3-direct.log@g' "$prior")" "$prior" &
    jobs+=("$!")
    for pid in "${jobs[@]}"; do wait "$pid" || failed=1; done
    ;;
  common|e8) ;;
  *) exit 2 ;;
esac
if [[ $mode == all || $mode == common ]]; then
    for t in codex-p2 neon-p3 front-colour-start; do run "$t" bash "$r/$t/run-checks.sh" || failed=1; done
fi
if [[ $mode == all || $mode == e8 ]]; then
    BASH_ENV="$s/../F1b-front-turkus/tests/exclude-archives.sh" F1B_DENIED="$s/logs/archives-excluded.log" LSAN_OPTIONS=detect_leaks=0 run E8 bash "$s/../E8-hw-jpeg/run-checks.sh" || failed=1
fi
exit "$failed"
