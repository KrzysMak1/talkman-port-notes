#!/bin/bash
# N5b regression sweep (COMMON + F1..F9 + F1b + E5 + E8 + N1..N3). Logs: logs/n5b-reg-<name>.log,
# summary: logs/n5b-regress-summary.txt. rc!=0 is expected only on archival SHA / merged-patch checks
# (see RAPORT.md section D); functional PASS lines are compared against logs/reg-*.log of N5.
N5=$(cd "$(dirname "$0")" && pwd)
RF="$N5/../.."
W="$N5/../../../.."
cd "$W"
sum="$N5/logs/n5b-regress-summary.txt"
: > "$sum"
run() {
  name=$1; script=$2
  bash "$script" > "$N5/logs/n5b-reg-$name.log" 2>&1
  rc=$?
  pass=$(grep -c "PASS" "$N5/logs/n5b-reg-$name.log")
  fail=$(grep -ci "FAIL" "$N5/logs/n5b-reg-$name.log")
  printf "%-20s rc=%d PASS_lines=%s FAIL_lines=%s\n" "$name" "$rc" "$pass" "$fail" >> "$sum"
}
run codex-p2 camera-re16-20261211/rear-fix/codex-p2/run-checks.sh
run neon-p3 camera-re16-20261211/rear-fix/neon-p3/run-checks.sh
run front-colour-start camera-re16-20261211/rear-fix/front-colour-start/run-checks.sh
for s in F1-scena1217 F1b-front-turkus F2-poziom1 F3-dng-pomiar F4-isp-bpc-clarity F5-cpp-role \
         F6-lampa-awb F7-kolor-heurystyki F8-arc-wejscia F9-ois-redeye E5-la40-color E8-hw-jpeg; do
  run "$s" "camera-re16-20261211/rear-fix/codex-stages/$s/run-checks.sh"
done
for s in N1 N2 N3; do
  run "$s" "camera-re16-20261211/rear-fix/neon-tuning/$s/run-checks.sh"
done
echo DONE >> "$sum"
