#!/bin/bash
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
case "${1:-m}" in
m) cmd='m -j12 camera.msm8992 libtalkman_windows_color libtalkman_windows_awb libtalkman_windows_af libtalkman_windows_gamma talkman-stock-awbd' ;;
ninja) cmd='export PATH=$PWD/prebuilts/build-tools/path/linux-x86:$PATH OUT_DIR=out TMPDIR=$PWD/out/soong/.temp ANDROID_JAVA_HOME=prebuilts/jdk/jdk11/linux-x86 ANDROID_JAVA_TOOLCHAIN=prebuilts/jdk/jdk11/linux-x86/bin BUILD_DATETIME_FILE=out/build_date.txt BUILD_USERNAME=builder BUILD_HOSTNAME=talkman
exec 9>out/.lock && flock 9 && prebuilts/build-tools/linux-x86/bin/ninja -j12 -f out/combined-lineage_talkman.ninja out/target/product/talkman/vendor/{lib/hw/camera.msm8992.so,lib/libtalkman_windows_color.so,lib/libtalkman_windows_awb.so,lib/libtalkman_windows_af.so,lib/libtalkman_windows_gamma.so,bin/talkman-stock-awbd}' ;;
*) exit 2 ;;
esac
exec flock $WORK/.android-build.lock build-host/run-ubuntu -C android-19 /bin/bash -lc "source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && { $cmd; }"
