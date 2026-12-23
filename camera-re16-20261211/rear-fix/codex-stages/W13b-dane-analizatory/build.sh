#!/bin/bash
# W13b: incremental Ninja build of the changed vendor modules from the existing graph.
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
p=out/target/product/talkman/vendor
targets="$p/bin/talkman-icarosd $p/bin/talkman-icaros-worker $p/lib/hw/camera.msm8992.so $p/lib/libtalkman_windows_af.so $p/lib/libtalkman_sensor_ack.so $p/lib/libtalkman_windows_gamma.so $p/lib/libtalkman_wineis_warp.so $p/lib/libtalkman_wineis_observer.so"
cmd='export PATH=$PWD/prebuilts/build-tools/path/linux-x86:$PATH OUT_DIR=out TMPDIR=$PWD/out/soong/.temp ANDROID_JAVA_HOME=prebuilts/jdk/jdk11/linux-x86 ANDROID_JAVA_TOOLCHAIN=prebuilts/jdk/jdk11/linux-x86/bin BUILD_DATETIME_FILE=out/build_date.txt BUILD_USERNAME=builder BUILD_HOSTNAME=talkman
exec 9>out/.lock && flock 9 && prebuilts/build-tools/linux-x86/bin/ninja -j12 -f out/combined-lineage_talkman.ninja '"$targets"
exec flock $WORK/.android-build.lock build-host/run-ubuntu -C android-19 /bin/bash -lc "source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && { $cmd; }"
