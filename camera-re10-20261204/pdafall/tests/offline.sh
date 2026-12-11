#!/usr/bin/env bash
set -euo pipefail

D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../.."
mkdir -p "$D/build"
export TMPDIR="$D/build"
export PYTHONPATH="$PWD/windows-rear-camera-20261030/pythonlib:$PWD/camera-parity-20261113/full-plan/hdr-research-20261115/venv/lib/python3.14/site-packages${PYTHONPATH:+:$PYTHONPATH}"
AF=android-19/device/msft/talkman/camera/windows_af
SENSOR=android-19/device/msft/talkman/camera/sensors/imx230_long_exposure
python3 -B "$D/tests/verify.py"
python3 -B "$D/tests/replay-wrapper.py" "$D/src/$SENSOR"
python3 -B "$D/tests/replay-wrapper.py" "$D/build/before/$SENSOR"
python3 -B "$D/tests/replay-csid.py"
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$AF" camera-re3-20261130/tests/test_pdaf.c -o "$D/build/test_pdaf"
"$D/build/test_pdaf"
python3 -B camera-re5-20261130/tools/sensor_registers.py > "$D/build/sensor-registers.json"
cmp "$D/build/sensor-registers.json" camera-re5-20261130/evidence/sensor-registers.json
echo 'PASS own Windows/DCC replay byte-for-byte against RE5'
python3 -B camera-re3-20261130/tools/replay_pdaf.py "$D/build/test_pdaf" > "$D/build/pdaf-replay.json"
cmp "$D/build/pdaf-replay.json" camera-re9-20261204/pdaf2/evidence/pdaf-replay.json
echo 'PASS own phase/ROI replay byte-for-byte against RE9'
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$AF" "$D/tests/decode-rdi.c" -o "$D/build/decode-rdi"

python3 -B - "$D" <<'PY'
from pathlib import Path
import re
import subprocess
import sys
out = Path(sys.argv[1])
raw = (bytes.fromhex('aabbccddff') + bytes((240, 0, 192, 0, 0)) * 192).ljust(21376, b'\x00')
logcat = out / 'build/test-rdi.log'
with logcat.open('w') as stream:
    for offset in range(0, len(raw), 965):
        print('12-04 10:00:00.001  4212  9549 I TalkmanWindowsAF: '
              f'PDAF2_RDI id=0001000f frame=3 idx=2 used=0 offset={offset} '
              f'hex={raw[offset:offset+965].hex()}', file=stream)
report = subprocess.check_output([sys.executable, '-B', out / 'tests/read-rdi.py', logcat,
                                  '--offset', '0'], text=True)
assert 'header=aa/bb/cc/dd high=192 invalid=0 varied=0' in report and '3/240' in report
print('PASS complete PDAF2_RDI -> RE3 maps with bytesused=0, synthetic pattern')
for commands in re.findall(r'```bash\n(.*?)```', (out / 'README.md').read_text(), re.S):
    subprocess.run(['bash', '-n'], input=commands, text=True, check=True)
print('PASS shell syntax in phone plan')
PY
