#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../../.."
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib
export LSAN_OPTIONS=detect_leaks=0
ulimit -c 0
arc=$PWD/android-19/device/msft/talkman/camera/windows_arc
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
cc -std=gnu11 -I"$arc" -DARC_WORKER_THERMAL_DIR='"thermal"' -DARC_WORKER_HWMON_DIR='"hwmon"' \
    -DARC_WORKER_MEMINFO_PATH='"meminfo"' -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all \
    -Wall -Wextra -Werror -Wno-unused-function -rdynamic -no-pie "$s/manager.c" -ldl -o "$tmp/manager"
(cd "$tmp" && ./manager)
python3 -Bu "$s/zsl_replay.py"
