#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
python3 -B -c 'import runpy,sys; runpy.run_path(sys.argv[1])["run_avs_tests"]()' "$s/../../neon-tuning/N4-pomoc-F10/tests/verify_arm_paths.py"
bash "$s/../W8-zgodnosc-windows/tests/af.sh"
python3 -B "$s/../W8-zgodnosc-windows/tests/scaler.py"
