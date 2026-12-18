#!/usr/bin/env bash
# RE16 phone test. Usage: run-test.sh NAME SECONDS "short=val short=val ..."
# Short names get the prefix persist.camera.talkman. ; names starting with "persist." are used as is.
# The given props are set for the run and then restored to props-before.txt values (or cleared).
set -u
P=$(cd "$(dirname "$0")" && pwd)
N=$1; T=${2:-25}; PROPS=${3:-}
A=(adb -s ${LUMIA:-<SERIAL>}); PKG=org.lineageos.lumiacamera
full() { case "$1" in persist.*) echo "$1";; *) echo "persist.camera.talkman.$1";; esac; }
SET=""; RESTORE=""
for kv in $PROPS; do k=$(full "${kv%%=*}"); v=${kv#*=}; SET+="setprop $k $v; "
  old=$(grep -F "[$k]:" "$P/props-before.txt" | sed 's/.*\]: \[\(.*\)\]/\1/'); RESTORE+="setprop $k '${old}'; "; done
RESTART="am force-stop $PKG; sleep 1; stop cameraserver; stop qcamerasvr; stop talkman-stock-af; stop talkman-stock-awb-rear; stop talkman-stock-awb-front; stop talkman-stock-lsc; stop talkman-stock-front-lsc; rm -f /data/vendor/camera/talkman-native-preview.failed /data/vendor/camera/talkman-native-preview.pending; "
START="start talkman-stock-lsc; start talkman-stock-front-lsc; start talkman-stock-awb-rear; start talkman-stock-awb-front; start talkman-stock-af; start qcamerasvr; sleep 2; start cameraserver; sleep 2"
"${A[@]}" shell -n "$RESTART $SET $START; logcat -c; dmesg -C"
"${A[@]}" shell -n "getprop" | grep -E 'camera\.talkman|vendor\.camera' > "$P/$N.props.txt"
"${A[@]}" logcat -b main -b system -b crash -v threadtime > "$P/$N.logcat.txt" & LP=$!
"${A[@]}" shell -n "input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; am start -W -n $PKG/net.sourceforge.opencamera.MainActivity >/dev/null"
if [ -n "${ACTIONS:-}" ]; then sleep "${ACT_DELAY:-8}"; eval "$ACTIONS"; fi
if [ -n "${SHOTS:-}" ]; then sleep 6; for i in $(seq 1 "$SHOTS"); do "${A[@]}" shell -n "log -t RE16SHOT shot=$i; screencap -p /data/local/tmp/s$i.png"; done
  for i in $(seq 1 "$SHOTS"); do "${A[@]}" pull /data/local/tmp/s$i.png "$P/$N.shot$i.png" >/dev/null; done; fi
sleep "$T"
"${A[@]}" shell -n "screencap -p /data/local/tmp/re16.png"; "${A[@]}" pull /data/local/tmp/re16.png "$P/$N.png" >/dev/null
sleep 2; kill $LP 2>/dev/null
"${A[@]}" shell -n dmesg > "$P/$N.dmesg.txt"
[ -n "$RESTORE" ] && "${A[@]}" shell -n "$RESTORE"
echo "$N: logcat $(wc -l < "$P/$N.logcat.txt") lines"
