#!/bin/bash
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
modules=(libchromatix_mot_imx230_cpp_{video,video_4k,video_ihdr,video_ihdr_4k,hfr_120,snapshot,snapshot_night,liveshot,liveshot_video_4k,liveshot_video_ihdr,liveshot_video_ihdr_4k,fullres_vf}
         libchromatix_ov5693_cpp_{preview,video,snapshot,liveshot})
case "${1:-m}" in
m) cmd="m -j12 ${modules[*]}" ;;
ninja)
    targets=()
    for module in "${modules[@]}"; do targets+=("out/target/product/talkman/vendor/lib/$module.so"); done
    cmd='export PATH=$PWD/prebuilts/build-tools/path/linux-x86:$PATH OUT_DIR=out TMPDIR=$PWD/out/soong/.temp ANDROID_JAVA_HOME=prebuilts/jdk/jdk11/linux-x86 ANDROID_JAVA_TOOLCHAIN=prebuilts/jdk/jdk11/linux-x86/bin BUILD_DATETIME_FILE=out/build_date.txt BUILD_USERNAME=builder BUILD_HOSTNAME=talkman
exec 9>out/.lock && flock 9 && prebuilts/build-tools/linux-x86/bin/ninja -j12 -f out/combined-lineage_talkman.ninja '"${targets[*]}" ;;
*) exit 2 ;;
esac
exec build-host/run-ubuntu -C android-19 /bin/bash -lc "source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && { $cmd; }"
