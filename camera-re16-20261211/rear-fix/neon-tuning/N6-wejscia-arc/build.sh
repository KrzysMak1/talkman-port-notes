#!/bin/bash
set -euo pipefail
N6=$(cd "$(dirname "$0")" && pwd)
WORK=$(cd "$N6/../../../.." && pwd)
cd "$WORK"
bash camera-re16-20261211/rear-fix/neon-tuning/N5-worker-zsl/build-persistent-worker.sh
exec flock $WORK/.android-build.lock \
  build-host/run-ubuntu -C android-19 /bin/bash -lc \
  'source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && m -j12 camera.msm8992 talkman-icarosd talkman-icaros-worker libtalkman_windows_lsc libtalkman_sensor_ack libtalkman_windows_gamma'
