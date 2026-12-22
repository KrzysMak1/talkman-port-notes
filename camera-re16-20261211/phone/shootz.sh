#!/usr/bin/env bash
# shoot.sh NAME "props" [TAP_XY] - launch camera, optional tap, press shutter, pull newest JPEG.
N=$1; P=$2; TAP=${3:-}
export TAPXY="$TAP" OUTN="$N" ZOOMN="${ZOOMN:-}"
export ACT_DELAY=7 ACTIONS='
 before=$("${A[@]}" shell -n "ls -t /sdcard/DCIM/LumiaCamera | head -1" | tr -d "\r")
 if [ -n "${ZOOMN:-}" ]; then "${A[@]}" shell -n "for i in \$(seq 1 $ZOOMN); do input keyevent 168; done"; sleep 2; fi
 if [ -n "$TAPXY" ]; then "${A[@]}" shell -n "log -t RE16TAP tap=$TAPXY; input tap $TAPXY"; sleep 3; fi
 "${A[@]}" shell -n "log -t RE16SHUTTER press; input tap 720 2280"
 for i in $(seq 1 60); do sleep 0.5; now=$("${A[@]}" shell -n "ls -t /sdcard/DCIM/LumiaCamera | head -1" | tr -d "\r"); [ "$now" != "$before" ] && break; done
 sleep 1.5; "${A[@]}" shell -n "log -t RE16SHUTTER saved=$now"
 [ "$now" != "$before" ] && "${A[@]}" pull "/sdcard/DCIM/LumiaCamera/$now" "$OUTN.jpg" >/dev/null && echo "saved $now"'
bash ./run-test.sh "$N" 2 "$P" | grep -E "saved|logcat"
J=$N.jpg; [ -f "$J" ] || { echo "NO JPEG"; exit 1; }
t0=$(grep -m1 "RE16SHUTTER: press" $N.logcat.txt | cut -c7-18); t1=$(grep -m1 "RE16SHUTTER: saved" $N.logcat.txt | cut -c7-18)
sh=$(magick "$J" -colorspace gray -gravity center -crop 40%x40%+0+0 +repage -resize 50% -define convolve:scale='!' -morphology Convolve Laplacian:0 -format "%[fx:standard_deviation*100]" info:)
echo "$N: $(identify -format '%wx%h %[EXIF:ExposureTime] ISO%[EXIF:PhotographicSensitivity] f%[EXIF:FNumber]' "$J") mean=$(magick "$J" -colorspace gray -format '%[fx:mean*255]' info: | cut -c1-5) rgb=$(magick "$J" -resize 1x1! -format '%[fx:int(r*255)]/%[fx:int(g*255)]/%[fx:int(b*255)]' info:) sharp=$sh shutter=$t0 saved=$t1 crash=$(grep -c 'Fatal signal' $N.logcat.txt)"
