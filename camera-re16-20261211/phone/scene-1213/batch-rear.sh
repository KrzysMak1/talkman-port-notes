#!/usr/bin/env bash
# Rear prop A/B in owner's scene 13.12 (Wi-Fi adb). Run from phone/.
cd "$(dirname "$0")/.."; export LUMIA=${LUMIA:-10.4.18.135:5555}
V=persist.vendor.camera.talkman.re16
run(){ adb -s $LUMIA shell -n 'input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard' >/dev/null 2>&1; bash shoot.sh "scene-1213/$1" "$2" 2>&1 | tail -1; for f in jpg logcat.txt png props.txt dmesg.txt; do [ -f "scene-1213/$1.$f" ] || true; done; }
run R00-base ""
run R01-base ""
run R02-toneidx "$V.toneidx=1"
run R03-aecawb "$V.aecawb=1"
run R04-bpc44 "$V.bpc44=1"
run R05-vibr-srgb "$V.vibrance=1 $V.srgb=1"
run R06-la40 "$V.la40=1"
run R07-ltm "$V.ltm=1"
run R08-ltm-ltmhw "$V.ltm=1 $V.ltmhw=1"
run R09-gammaev "$V.gammaev=1"
run R10-lsclux "$V.lsclux=1"
run R11-awb "$V.awb=1"
run R12-base ""
