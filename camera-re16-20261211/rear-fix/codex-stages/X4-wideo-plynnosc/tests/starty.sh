P=/data/data/org.lineageos.lumiacamera/shared_prefs/org.lineageos.lumiacamera_preferences.xml
D=/data/media/0/DCIM/LumiaCamera; L=/data/local/tmp/starty.log; : > $L; touch /data/local/tmp/.k19; bad=0; ok=0
otworz() { am force-stop org.lineageos.lumiacamera; sleep 1; am start -W -a android.media.action.STILL_IMAGE_CAMERA -n org.lineageos.lumiacamera/net.sourceforge.opencamera.MainActivity >/dev/null 2>&1; sleep 3
  grep -q 'is_video" value="true' $P || { input tap 960 2360; sleep 3; }; grep -q 'is_video" value="true' $P || { echo "nie tryb wideo"; exit 1; }; }
input keyevent 224; wm dismiss-keyguard; otworz
for i in $(seq $1); do
  logcat -c; input tap 720 2300; sleep 2.5; logcat -d | grep -q WINEIS_SYNC || sleep 2.5; logcat -d | grep RE16_RESCUE | cut -c1-140
  if ! logcat -d | grep -q WINEIS_SYNC; then
    debuggerd -b $(pidof cameraserver) > /data/local/tmp/stos_$i.txt 2>&1; debuggerd -b $(pidof mm-qcamera-daemon) > /data/local/tmp/stosd_$i.txt 2>&1
    sleep 4; logcat -d > /data/local/tmp/zawis_$i.log; bad=$((bad+1)); echo "zawieszenie w probie $i"
  else input tap 720 2300; sleep 1.5; fi
  otworz
done
ok=$(find $D -name "*.mp4" -newer /data/local/tmp/.k19 -size +100k | wc -l)
echo "nagrane $ok zawieszenia $bad z $1"
find $D -name "*.mp4" -newer /data/local/tmp/.k19 -exec rm {} \;
input tap 480 2415; sleep 2; am force-stop org.lineageos.lumiacamera
