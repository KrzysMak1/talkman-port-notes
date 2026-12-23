#!/bin/bash
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../../../.."
K=android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash
E=$D/../E7-full-flash
B=$D/build/host
mkdir -p "$B"
cp "$K"/hill_win{.c,.h,_core.h} "$K"/hill_sensor.h "$B/"
cp -r "$E/tests/stubs/." "$B/"
cp "$E/tests/hill_win_glue_test.c" "$B/"
gcc -no-pie -std=gnu99 -Wall -Wextra -Wno-unused-parameter -g -fsanitize=address,undefined -fno-sanitize-recover=undefined -I"$B" "$D/tests/l2.c" -o "$B/l1"
"$B/l1" "$E/calib/btable-owner.txt" "$D/../E6d-hill-nvm/nvm-dumps/hill-nvm-1.bin" <"$D/tests/vectors.txt"
python3 - "$K/msm_flash_hill.c" "$B/sync.inc" <<'PY'
import sys
from pathlib import Path
src=Path(sys.argv[1]).read_text()
def block(a,b):return src[src.index(a):src.index(b,src.index(a))]
Path(sys.argv[2]).write_text(block('static DECLARE_WAIT_QUEUE_HEAD(hill_sof_queue)','/* L2 suspend/reboot begin */')+
 'static void request(void){'+block('atomic_cmpxchg(&hill_phase, HILL_REQUEST','flash_last_req_frame =')+'}\n'+
 'static void sof(void){'+block('ktime_t now = ktime_get();','if (!atomic_read(&flash_sync_armed))')+'}\n')
PY
gcc -no-pie -std=gnu99 -Wall -Werror -fsanitize=address,undefined -I"$B" "$D/tests/sync.c" -o "$B/sync"
"$B/sync"
python3 - "$K/../msm_sensor.c" "$B/sensor.inc" <<'PY'
import sys
from pathlib import Path
src=Path(sys.argv[1]).read_text()
a=src.index('static struct msm_sensor_ctrl_t *hill_rear;')
Path(sys.argv[2]).write_text(src[a:src.index('#else\n#define hill_stream',a)])
PY
gcc -no-pie -std=gnu99 -Wall -Werror -fsanitize=address,undefined -I"$B" "$D/tests/sensor.c" -o "$B/sensor"
"$B/sensor"
bash "$D/tests/review.sh"
