#!/bin/bash
# Re-run N5, N6, F11 with the SHA shim (their step 1 checks the pre-W2 SHAs of the 2 rebuilt modules).
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
b=$PWD/camera-re16-20261211/rear-fix
export PYTHONDONTWRITEBYTECODE=1 LSAN_OPTIONS=detect_leaks=0 PATH="$s/tests/shim:$PATH"
ulimit -c 0
: > "$s/logs/regress-shim.log"
for pair in N5:$b/neon-tuning/N5-worker-zsl/run-checks.sh N6:$b/neon-tuning/N6-wejscia-arc/run-checks.sh F11:$b/codex-stages/F11-n5-poprawki/run-checks.sh; do
  n=${pair%%:*}; f=${pair#*:}
  flock $WORK/.android-build.lock bash "$f" > "$s/logs/regshim-$n.log" 2>&1
  printf '%s rc=%s\n' "$n" "$?" | tee -a "$s/logs/regress-shim.log"
done
