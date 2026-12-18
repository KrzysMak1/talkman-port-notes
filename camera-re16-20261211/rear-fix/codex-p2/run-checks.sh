#!/bin/bash
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
p=$(cd "$(dirname "$0")" && pwd)
re16=$(cd "$p/../.." && pwd)
cd "$re16/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/include/sys" "$work/include/android"
printf '#define PROP_VALUE_MAX 92\nint __system_property_get(const char *, char *);\n' > "$work/include/sys/system_properties.h"
printf '#define ANDROID_LOG_INFO 4\nint __android_log_print(int, const char *, const char *, ...);\n' > "$work/include/android/log.h"
cc_args=(-std=c11 -Wall -Wextra -Werror -I"$work/include")
c=android-19/device/msft/talkman/camera
v=android-19/vendor/msft/talkman
p1="$re16/rear-fix/codex-p1/tests"
export PYTHONPATH="$re16/.pylib:$PWD/camera-re4-20261130/tone/tools:$PWD/windows-rear-camera-20261030/pythonlib:$PWD/image-tuning-port-20261031/pythonlib"
python3 "$re16/v2/tests/test_v2_awb_lsc_tone.py"
PYTHONPATH="$PWD/camera-lsc-20261105:$PYTHONPATH" python3 - <<'PYLSC'
from contextlib import redirect_stdout
from io import StringIO
from frame_oracle import FrameLSC
with redirect_stdout(StringIO()):
    base = FrameLSC().prepare_frame().frame(6672, 2048, -1.)
    lux = FrameLSC().prepare_frame().frame(6672, 2048, 55.41)
assert abs(base["scale"] - .70) < 1e-6 and abs(lux["scale"] - .69) < 1e-6
a, b = [m["channels"]["Gr"]["values"] for m in (base, lux)]
assert a[110] == b[110] and all(a[i] > b[i] for i in (0, 16, 204, 220))
print("PASS Q3 Windows 0x4d5420: strength 0.70 -> 0.69, four lower Gr corner gains, identical center")
PYLSC
python3 "$re16/p1/tests/test_gamma_tone_evidence.py"
PYTHONPATH="$p1:$PYTHONPATH" python3 - "$p/orig" <<'PYBANK'
from pathlib import Path
import sys
import test_ltm_banks as test
test.LIB = Path(sys.argv[1]) / test.LIB.relative_to(test.WORK)
test.run()
PYBANK
python3 "$p/test_front_still_pe.py"
python3 "$p/test_front_cpp_pe.py"
for spec in lsc_pair:windows_lsc gamma_aec:windows_gamma front_still:windows_aec; do
    cc "${cc_args[@]}" -I"$c/${spec#*:}" "$p/test_${spec%:*}.c" -o "$work/test"
    "$work/test"
done
cc "${cc_args[@]}" -I"$c/windows_gamma" "$p1/test_gamma_engine.c" -o "$work/test"
"$work/test"
cc "${cc_args[@]}" -D_POSIX_C_SOURCE=200809L -fno-pie -no-pie -I"$c/windows_gamma"     "$p/test_ltm_gate.c" -pthread -ldl -o "$work/test"
"$work/test"
for profile in preview video snapshot liveshot; do
    video=0
    case "$profile" in preview|video) video=1 ;; esac
    cc "${cc_args[@]}" -I"$v" "-DTALKMAN_CPP_VIDEO=$video" "-DTALKMAN_CPP_NAME=\"$profile\""         -DTALKMAN_CPP_FRONT=1 "$p/test_front_cpp.c" -pthread -o "$work/test"
    donor="$v/proprietary/vendor/lib/libchromatix_ov5693_cpp_${profile}.so"
    sensor=local-resources/extracted/windows-camera-dsp/qccamfrontsensor_secondarySMIApp8992.sys
    "$work/test" '' "$donor" "$sensor" 0 0 0
    "$work/test" 1 "$donor" "$sensor" 0 1 0
    "$work/test" 2 "$donor" "$sensor" 0 0 0
done
bash "$p1/run-cpp.sh"
python3 "$p/test_ltm_overlay.py"
