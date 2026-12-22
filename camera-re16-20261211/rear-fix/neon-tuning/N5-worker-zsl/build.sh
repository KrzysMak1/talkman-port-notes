#!/bin/bash
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
cmd='m -j12 camera.msm8992 talkman-icarosd talkman-icaros-worker init.talkman.camera.rc vendor_property_contexts vendor_sepolicy.cil precompiled_sepolicy sepolicy_neverallows'
exec flock $WORK/.android-build.lock \
    build-host/run-ubuntu -C android-19 /bin/bash -lc \
    "source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && $cmd"
