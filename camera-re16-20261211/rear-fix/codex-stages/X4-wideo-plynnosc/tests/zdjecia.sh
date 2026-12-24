# zdjecia tyl/przod + film przod, lampa wylaczona na czas proby, preferencje przywracane
SC=${SC:?}; umask 077; a(){ adb -s ${LUMIA:?} shell -n "$@"; }
PK=org.lineageos.lumiacamera; P=/data/data/$PK/shared_prefs/${PK}_preferences.xml; B=/data/local/tmp/prefs.k19; D=/data/media/0/DCIM/LumiaCamera
a "am force-stop $PK; sleep 1; cp -p $P $B; sed 's/\(flash_value_0\">\)[a-z_]*/\1flash_off/' $B > /data/local/tmp/p2 && cat /data/local/tmp/p2 > $P; rm /data/local/tmp/p2; grep flash_value_0 $P"
trap 'a "am force-stop $PK; sleep 1; cat $B > $P; rm $B; grep -E \"flash_value_0|is_video\" $P"' EXIT
a "grep -q 'flash_value_0\">flash_off' $P" || { echo "lampa nie wylaczona, stop"; exit 1; }
otw="input keyevent 224; wm dismiss-keyguard; am start -W -a android.media.action.STILL_IMAGE_CAMERA -n $PK/net.sourceforge.opencamera.MainActivity >/dev/null; sleep 4"
a "touch /data/local/tmp/.k19; logcat -c; $otw; input tap 720 2300; sleep 9; input tap 1344 115; sleep 4; input tap 720 2300; sleep 9; ls -la \$(find $D -name '*.jpg' -newer /data/local/tmp/.k19)"
a "input tap 960 2360; sleep 4; grep is_video $P; input tap 720 2300; sleep 6; input tap 720 2300; sleep 3; input tap 480 2415; sleep 2; logcat -d" > $SC/ab/przod.log
grep -E "camera error|HAL to drain|RE16_RESCUE|Fatal signal" $SC/ab/przod.log | head
for f in $(a "find $D -newer /data/local/tmp/.k19 -type f" | tr -d '\r'); do adb -s ${LUMIA:?} pull $f $SC/ab/ >/dev/null; a "rm $f"; echo "$(basename $f)"; done
v=$(ls -t $SC/ab/VID_*.mp4 | head -1); ffprobe -v error -show_entries stream=codec_name,width,height,avg_frame_rate,nb_frames,duration -of csv=p=0 $v
ffprobe -v error -select_streams v -show_entries packet=pts_time -of csv=p=0 $v | python3 -c "
import sys; t=sorted(float(x.strip().strip(',')) for x in sys.stdin if x.strip()); d=[(b-a)*1000 for a,b in zip(t,t[1:])]; print('przod fps %.1f luki>50 %d max %.0f'%((len(t)-1)/(t[-1]-t[0]),sum(x>50 for x in d),max(d)))"
