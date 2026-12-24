# film.sh ETYKIETA [trace]: film tylny 6 s, tylko gdy aplikacja jest w trybie wideo (bez lampy)
SC=${SC:?}; umask 077; a(){ adb -s ${LUMIA:?} shell -n "$@"; }; mkdir -p $SC/ab
P=/data/data/org.lineageos.lumiacamera/shared_prefs/org.lineageos.lumiacamera_preferences.xml
a 'am force-stop org.lineageos.lumiacamera; input keyevent 224; wm dismiss-keyguard; am start -W -a android.media.action.STILL_IMAGE_CAMERA -n org.lineageos.lumiacamera/net.sourceforge.opencamera.MainActivity >/dev/null; sleep 4'
a "grep -q 'is_video\" value=\"true' $P || input tap 960 2360; sleep 4"
a "grep -q 'is_video\" value=\"true' $P" || { echo "nie tryb wideo, stop"; exit 1; }
a "logcat -c; touch /data/local/tmp/.k19; sleep 1; input tap 720 2300; sleep 2"
[ "$2" = trace ] && a 'atrace -b 32768 -t 3 sched freq camera hal video irq binder_driver > /data/local/tmp/t.txt' || sleep 4
a "input tap 720 2300; sleep 3; logcat -d" > $SC/ab/$1.log
f=$(a 'find /data/media/0/DCIM -name "*.mp4" -newer /data/local/tmp/.k19' | tr -d '\r' | head -1); [ -n "$f" ] || { echo "brak filmu"; exit 1; }
adb -s ${LUMIA:?} pull $f $SC/ab/$1.mp4 >/dev/null; a "rm $f"
[ "$2" = trace ] && adb -s ${LUMIA:?} pull /data/local/tmp/t.txt $SC/ab/$1.trace >/dev/null && a 'rm /data/local/tmp/t.txt'
ffprobe -v error -select_streams v -show_entries packet=pts_time -of csv=p=0 $SC/ab/$1.mp4 | python3 -c "
import sys; t=sorted(float(x.strip().strip(',')) for x in sys.stdin if x.strip()); d=[(b-a)*1000 for a,b in zip(t,t[1:])]
print('$1 klatek %d czas %.1f s fps %.1f luki>50ms %d max %.0f'%(len(t),t[-1]-t[0],(len(t)-1)/(t[-1]-t[0]),sum(x>50 for x in d),max(d)))"
a "input tap 480 2415; sleep 2; grep is_video $P; am force-stop org.lineageos.lumiacamera"
