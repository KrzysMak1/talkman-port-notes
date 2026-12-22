#!/bin/bash
# W2: run the earlier suites (under the build flock) and report rc per suite.
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
b=$PWD/camera-re16-20261211/rear-fix
export PYTHONDONTWRITEBYTECODE=1 LSAN_OPTIONS=detect_leaks=0
ulimit -c 0
: > "$s/logs/regress.log"
for pair in codex-p2:$b/codex-p2/run-checks.sh neon-p3:$b/neon-p3/run-checks.sh front-colour-start:$b/front-colour-start/run-checks.sh \
            N3:$b/neon-tuning/N3/run-checks.sh N5:$b/neon-tuning/N5-worker-zsl/run-checks.sh N6:$b/neon-tuning/N6-wejscia-arc/run-checks.sh \
            F11:$b/codex-stages/F11-n5-poprawki/run-checks.sh; do
  n=${pair%%:*}; f=${pair#*:}
  flock $WORK/.android-build.lock bash "$f" > "$s/logs/reg-$n.log" 2>&1
  printf '%s rc=%s\n' "$n" "$?" | tee -a "$s/logs/regress.log"
done
