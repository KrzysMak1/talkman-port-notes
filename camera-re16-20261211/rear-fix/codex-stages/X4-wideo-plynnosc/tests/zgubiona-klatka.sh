SC=${SC:?}; X=${WORK:?}/camera-re16-20261211/rear-fix/codex-stages/X4-wideo-plynnosc
export LUMIA=${LUMIA:?}; a(){ adb -s ${LUMIA:?} shell -n "$@"; }
V=/vendor/lib/hw/camera.msm8992.so; Q=persist.vendor.camera.talkman.re16.rescue
for i in $(seq 200); do pgrep -f "$SC/v5.sh" >/dev/null || break; sleep 5; done
pgrep -f "$SC/v5.sh" >/dev/null && { echo "seria trwa"; exit 1; }
echo "# plynnosc, wersja ostateczna"; for i in 1 2; do bash $SC/film.sh final_$i </dev/null; done
sprzatnij(){ a "umount $V; setprop $Q \"\"; setprop ctl.restart cameraserver; sleep 3; rm -f /data/local/tmp/drop.so; sha256sum $V; mount | grep -c camera.msm8992; echo rescue=[\$(getprop $Q)]"; }
trap sprzatnij EXIT
adb -s ${LUMIA:?} push $SC/drop/camera.msm8992.so /data/local/tmp/drop.so </dev/null >/dev/null
a "chmod 644 /data/local/tmp/drop.so; chown root:root /data/local/tmp/drop.so; chcon \$(ls -Z $V | cut -d' ' -f1) /data/local/tmp/drop.so; mount -o bind /data/local/tmp/drop.so $V && sha256sum $V; setprop ctl.restart cameraserver; sleep 4"
proba(){ # etykieta rescue
 a "setprop $Q $2; am force-stop org.lineageos.lumiacamera; sleep 1; logcat -c; input keyevent 224; wm dismiss-keyguard; am start -W -a android.media.action.STILL_IMAGE_CAMERA -n org.lineageos.lumiacamera/net.sourceforge.opencamera.MainActivity >/dev/null; sleep 4; grep -q 'is_video\" value=\"true' /data/data/org.lineageos.lumiacamera/shared_prefs/org.lineageos.lumiacamera_preferences.xml || { input tap 960 2360; sleep 4; }; touch /data/local/tmp/.k19; input tap 720 2300; sleep 9; logcat -d" > $SC/ab/drop_$1.log
 echo "$1 rescue=$2 zgubione=$(grep -c RE16_TEST_DROP $SC/ab/drop_$1.log) ratunek=$(grep -c 'RE16_RESCUE camera' $SC/ab/drop_$1.log) timeout=$(grep -c 'HAL to drain' $SC/ab/drop_$1.log) blad=$(grep -c 'camera error' $SC/ab/drop_$1.log) nagrywa=$(grep -c WINEIS_SYNC $SC/ab/drop_$1.log)"
 a 'input tap 720 2300; sleep 2; find /data/media/0/DCIM/LumiaCamera -name "*.mp4" -newer /data/local/tmp/.k19 -exec rm {} \;'
}
for i in 1 2 3 4; do proba r$i 1; done
for i in 1 2; do proba k$i 0; done
a 'input tap 480 2415; sleep 2; am force-stop org.lineageos.lumiacamera; ls /data/tombstones | wc -l'
