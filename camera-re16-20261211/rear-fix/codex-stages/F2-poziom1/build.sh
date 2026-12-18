#!/bin/bash
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
case "${1:-m}" in
m) cmd='m -j12 libtalkman_windows_af libtalkman_windows_awb libtalkman_windows_lsc talkman-stock-awbd init.talkman.camera.rc vendor_property_contexts vendor_sepolicy.cil precompiled_sepolicy sepolicy_neverallows' ;;
ninja) cmd='export PATH=$PWD/prebuilts/build-tools/path/linux-x86:$PATH OUT_DIR=out TMPDIR=$PWD/out/soong/.temp ANDROID_JAVA_HOME=prebuilts/jdk/jdk11/linux-x86 ANDROID_JAVA_TOOLCHAIN=prebuilts/jdk/jdk11/linux-x86/bin BUILD_DATETIME_FILE=out/build_date.txt BUILD_USERNAME=builder BUILD_HOSTNAME=talkman
exec 9>out/.lock && flock 9 && prebuilts/build-tools/linux-x86/bin/ninja -j12 -f out/combined-lineage_talkman.ninja out/target/product/talkman/vendor/{lib/libtalkman_windows_{af,awb,lsc}.so,bin/talkman-stock-awbd,etc/init/hw/init.talkman.camera.rc,etc/selinux/{vendor_property_contexts,vendor_sepolicy.cil,precompiled_sepolicy}} sepolicy_neverallows' ;;
*) exit 2 ;;
esac
exec build-host/run-ubuntu -C android-19 /bin/bash -lc "source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && { $cmd; }"
