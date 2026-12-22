#!/bin/bash
set -euo pipefail
export LSAN_OPTIONS=detect_leaks=0
w=$(cd "$(dirname "$0")/.." && pwd)
cd "$w/../../../.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
arc=$PWD/android-19/device/msft/talkman/camera/windows_arc
# Only local paired descriptors. The host blocks sendto (libc send) and bind.
sed 's/send(pair\[1\],\&rep,sizeof(rep),0)/write(pair[1],\&rep,sizeof(rep))/' "$w/../F11-n5-poprawki/tests/manager.c" >"$t/manager.c"
if [[ ${LATE_TEST:-0} == 1 ]]; then python3 "$w/tests/temperature.py" >"$t/manager.c"; fi
cc -std=gnu11 -I"$arc" -DARC_WORKER_THERMAL_DIR='"thermal"' -DARC_WORKER_HWMON_DIR='"hwmon"' \
 -DARC_WORKER_MEMINFO_PATH='"meminfo"' -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all \
 -Wall -Wextra -Werror -Wno-unused-function -rdynamic -no-pie "$t/manager.c" -ldl -o "$t/manager"
(cd "$t"; ASAN_OPTIONS=detect_leaks=0 ./manager)
PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib python3 -B "$w/../F11-n5-poprawki/tests/zsl_replay.py"
