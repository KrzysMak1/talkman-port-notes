#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
re16=$(cd "$here/../../.." && pwd)
root=$(dirname "$re16")
cd "$root"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export PYTHONPATH="$re16/.pylib${PYTHONPATH:+:$PYTHONPATH}"
python3 -B "$re16/p1/tests/test_gamma_tone_evidence.py"
"${CC:-cc}" -std=c11 -Wall -Wextra -Werror \
    -Iandroid-19/device/msft/talkman/camera/windows_gamma \
    "$here/test_gamma_engine.c" -o "$work/test_gamma"
"$work/test_gamma"
bash "$here/run-ltm.sh"
python3 -B "$here/test_ltm_banks.py"
python3 -B "$here/build_ltm_overlay.py" "$work"
python3 -B "$here/test_cpp_abi.py"
python3 -B "$here/render_cpp_tables.py" --check
bash "$here/run-cpp.sh"
PYTHONPATH="$re16/v2/tests:$PYTHONPATH" python3 -B - <<'PY'
from test_v2_aec_noise_gamma import (test_aec_gain_split_and_cresults_flags,
                                     test_cmcd_noise_model_0x449cdc)
test_aec_gain_split_and_cresults_flags()
test_cmcd_noise_model_0x449cdc()
PY
