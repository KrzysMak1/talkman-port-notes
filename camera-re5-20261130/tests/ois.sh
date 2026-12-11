#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$D/build/ois-kernel"
export TMPDIR="$D/build"
AF=android-19/device/msft/talkman/camera/windows_af
ACT=android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/actuator
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$D/src/$AF" "$D/tests/ois_routes.c" -o "$D/build/ois_routes"
"$D/build/ois_routes"
python3 -B "$D/tools/ois_replay.py" > "$D/evidence/ois-replay.json"
python3 -B "$D/tools/eis_replay.py" > "$D/evidence/eis-replay.json"
python3 -B - "$D/src/$ACT/talkman_eaca_actuator.inc" "$D/build/ois-kernel/ois_configure.inc" <<'PY'
import sys
from pathlib import Path
start = 'static int talkman_eaca_configure_ois(struct msm_actuator_ctrl_t *a)\n{'
end = 'static int32_t talkman_eaca_init_step_table'
s = Path(sys.argv[1]).read_text()
Path(sys.argv[2]).write_text(s[s.index(start):s.index(end)])
PY
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$D/build/ois-kernel" "$D/tests/ois_kernel.c" -o "$D/build/ois-kernel/test"
"$D/build/ois-kernel/test" > "$D/evidence/ois-kernel-bus.txt"
python3 -B - "$D/evidence/ois-replay.json" "$D/evidence/ois-kernel-bus.txt" <<'PY'
import json
from pathlib import Path
import sys
win = json.loads(Path(sys.argv[1]).read_text())
android = {}
for line in Path(sys.argv[2]).read_text().splitlines():
    mode, *events = line.split()
    android[int(mode)] = [['write' if op == 'w' else 'poll-read', addr, val]
                          for op, addr, val in (x.split(':') for x in events)]
assert android[0] == win['cases']['standby']['events']
for mode, role in ((1, 'wizjer'), (2, 'wideo')):
    assert android[mode][:-3] == win['cases'][role]['events'][1:]
for mode, requested in ((4, 0), (5, 2), (6, 1)):
    trace = next(row['events'] for row in win['transitions'] if row['requested'] == requested)
    assert android[mode][:-3] == trace
    assert [op[1] for op in android[mode][-3:]] == ['0520', '0521', '0525']
print('PASS BU24210 legacy and proposed I2C sequences vs original Windows replay, including standby on I2C error')
PY
python3 -B "$D/tools/compile_ois.py"
python3 -B "$D/tools/compile_hal.py"
