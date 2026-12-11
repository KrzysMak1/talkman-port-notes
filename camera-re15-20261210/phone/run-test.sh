#!/usr/bin/env bash
# Usage: run-test.sh NAME [seconds]
set -u
N=$1; T=${2:-25}
A="adb -s <SERIAL>"; P=org.lineageos.lumiacamera
$A shell "am force-stop $P; am force-stop $P; sleep 1; stop cameraserver; stop qcamerasvr; rm -f /data/vendor/camera/talkman-native-preview.failed /data/vendor/camera/talkman-native-preview.pending; setprop persist.camera.talkman.nativepdaf 1; setprop persist.camera.talkman.pdaf 1; setprop persist.camera.talkman.pdafrdi 1; setprop persist.camera.talkman.pdafdiag 1; stop cameraserver; stop qcamerasvr; stop talkman-stock-af; start talkman-stock-af; start qcamerasvr; sleep 2; start cameraserver; sleep 2; logcat -c; dmesg -C"
$A logcat -b main -b system -b crash -v threadtime > phone/$N.logcat.txt & LP=$!
$A shell "input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; am start -W -n $P/net.sourceforge.opencamera.MainActivity"
sleep $T
$A shell screencap -p /data/local/tmp/r15.png; $A pull /data/local/tmp/r15.png phone/$N.png >/dev/null
sleep 3; kill $LP
$A shell dmesg > phone/$N.dmesg.txt
$A shell getprop | grep -E "talkman\.(native|pdaf)" > phone/$N.props.txt
