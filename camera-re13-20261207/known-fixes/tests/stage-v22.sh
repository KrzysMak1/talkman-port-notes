#!/usr/bin/env bash
# Copy the requested snapshot and fill only its missing files from pinned
# integration inputs. Pass "integrated" to use the deployed speed2 daemon.
set -euo pipefail
tests=$(cd "$(dirname "$0")" && pwd)
cd "$tests/../../.."
target=$1
mkdir -p "$target"
target=$(cd "$target" && pwd)
archive=android-19-port/fixes-20261129-orig/v22/android-19
camera=device/msft/talkman/camera
app=lumia-camera-app/opencamera/app/src/main/java/net/sourceforge/opencamera
apps=camera-re11-20261205/speed2/build/app.oitXqM
speed2=camera-re11-20261205/speed2
install -Dm644 "$archive/device/msft/talkman/device.mk" "$target/android-19/device/msft/talkman/device.mk"
for f in sensor_ack/{sensor_temperature.h,sensor_temperature.inc} QCamera2/HAL3/{QCamera3HWI.cpp,talkman_dng_profile.h} windows_arc/{talkman_icarosd.c,sensor_temperature_worker.inc}; do
    install -Dm644 "$archive/$camera/$f" "$target/android-19/$camera/$f"
done
for f in windows_arc/{Android.mk,talkman_arc_protocol.h,talkman_3a_live.h} sensors/imx230_long_exposure/{winmodes.c,winmodes_policy.h,clark_sensor_abi.h}; do
    install -Dm644 "android-19/$camera/$f" "$target/android-19/$camera/$f"
done
for f in LumiaArcJpeg.java LumiaWindowsArc.java cameracontroller/CameraController2.java preview/Preview.java; do
    install -Dm644 "$apps/$app/$f" "$target/$app/$f"
done
if [[ ${2:-} == integrated ]]; then
    hwi=android-19/$camera/QCamera2/HAL3/QCamera3HWI.cpp
    for p in camera-re8-20261203/eiswarp/patches/01-wineiswarp-clark.patch              camera-re9-20261204/flash2/patches/02-hal-flash-trace.patch              camera-re11-20261205/quality/patches/{13-detail2-hal-modes,16-hal-owner-noise-guard}.patch; do
        awk -v file="$hwi" '/^--- / { keep=($0=="--- a/" file) } keep' "$p" |
            patch -d "$target" -p1 --fuzz=0 --forward --batch
    done
    arc="$target/android-19/$camera/windows_arc"
    install -m644 "$speed2/build/talkman_icarosd-v22-temp2.c" "$arc/talkman_icarosd.c"
    install -m644 "$speed2/build/talkman_arc_wait-v22-temp2.h" "$arc/talkman_arc_wait.h"
    install -m644 "$speed2/src/android-19/$camera/windows_arc/talkman_arc_hdr_temperature.h" "$arc/"
    install -m644 "camera-re9-20261204/temp2/src/android-19/$camera/windows_arc/sensor_temperature_worker.inc" "$arc/"
    install -m644 "camera-re9-20261204/temp2/src/android-19/$camera/sensor_ack/"sensor_temperature.{h,inc} "$target/android-19/$camera/sensor_ack/"
fi
