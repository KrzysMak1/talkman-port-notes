#!/bin/bash
set -u
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
b=$PWD/camera-re16-20261211/rear-fix
export PYTHONDONTWRITEBYTECODE=1 LSAN_OPTIONS=detect_leaks=0
ulimit -c 0
: > "$s/logs/regress.log"
failed=0
run_suite() {
  flock $WORK/.android-build.lock bash "$2" > "$s/logs/$1.log" 2>&1
  rc=$?
  printf '%s rc=%s\n' "$1" "$rc" | tee -a "$s/logs/regress.log"
  if ((rc)); then failed=1; fi
}
for name in codex-p2 neon-p3 front-colour-start; do run_suite "$name" "$b/$name/run-checks.sh"; done
for name in F1-scena1217 F1b-front-turkus F2-poziom1 F3-dng-pomiar F4-isp-bpc-clarity F5-cpp-role F6-lampa-awb F7-kolor-heurystyki F8-arc-wejscia F9-ois-redeye; do
  run_suite "$name" "$s/../$name/run-checks.sh"
done
for name in N1 N2 N3; do run_suite "$name" "$b/neon-tuning/$name/run-checks.sh"; done
run_suite N4 "$s/tests/n4.sh"
run_suite F10 "$s/tests/run-checks.sh"
run_suite N5 "$b/neon-tuning/N5-worker-zsl/run-checks.sh"
exit "$failed"
