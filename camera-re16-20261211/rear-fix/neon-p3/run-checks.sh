#!/usr/bin/env bash
set -euo pipefail
WORK=$WORK
export PYTHONPATH="$WORK/camera-re16-20261211/.pylib"

echo "=== NEON P3 TESTS ==="
for t in "$WORK"/camera-re16-20261211/rear-fix/neon-p3/tests/test_re16_*.py; do
  echo "--- $(basename "$t") ---"
  python3 -B "$t"
done

echo "=== REGRESSION: CODEX P2 CHECKS ==="
bash "$WORK/camera-re16-20261211/rear-fix/codex-p2/run-checks.sh"

echo "=== REGRESSION: V2 AWB/LSC/TONE & AEC/NOISE/GAMMA ==="
python3 -B "$WORK/camera-re16-20261211/v2/tests/test_v2_awb_lsc_tone.py"
python3 -B "$WORK/camera-re16-20261211/v2/tests/test_v2_aec_noise_gamma.py"

echo "ALL NEON-P3 + REGRESSION TESTS PASSED (exit=0)"
