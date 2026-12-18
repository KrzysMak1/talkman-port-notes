#!/bin/bash
set -e
source build/envsetup.sh >/dev/null
lunch lineage_talkman-userdebug >/dev/null
export OUT_DIR=out TMPDIR="$PWD/out/soong/.temp"
export BUILD_DATETIME_FILE=out/build_date.txt BUILD_USERNAME=builder BUILD_HOSTNAME=talkman
export ANDROID_JAVA_HOME=prebuilts/jdk/jdk11/linux-x86
export ANDROID_JAVA_TOOLCHAIN=prebuilts/jdk/jdk11/linux-x86/bin
exec 9>out/.lock
flock 9
prebuilts/build-tools/linux-x86/bin/ckati \
  --ninja --ninja_dir=out --ninja_suffix=-lineage_talkman --no_ninja_prelude \
  --use_ninja_phony_output --use_ninja_symlink_outputs --regen \
  --ignore_optional_include=out/%.P --detect_android_echo --gen_all_targets \
  --use_find_emulator --no_builtin_rules --top_level_phony \
  --writable out/ -f build/make/core/main.mk \
  SOONG_MAKEVARS_MK=out/soong/make_vars-lineage_talkman.mk \
  SOONG_ANDROID_MK=out/soong/Android-lineage_talkman.mk \
  TARGET_DEVICE_DIR=device/msft/talkman \
  KATI_PACKAGE_MK_DIR=out/target/product/talkman/obj/CONFIG/kati_packaging
prebuilts/build-tools/linux-x86/bin/ninja -f out/combined-lineage_talkman.ninja -j12 \
  libmmcamera_ducati libmmcamera_mot_imx230_longexp libtalkman_windows_af libtalkman_windows_awb libtalkman_windows_lsc camera.msm8992
