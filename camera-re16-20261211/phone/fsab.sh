#!/usr/bin/env bash
# fsab.sh OUTDIR NAME : record rear->front->rear twice with current props (screenrecord 24 s) + RGB per 0.1 s
A=(adb -s ${LUMIA:-<SERIAL>}); D=$1; N=$2; mkdir -p "$D"; PKG=org.lineageos.lumiacamera
"${A[@]}" shell -n "am force-stop $PKG; sleep 1; logcat -c; input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard"
"${A[@]}" logcat -v threadtime > "$D/$N.logcat.txt" & LP=$!
"${A[@]}" shell -n "am start -W -n $PKG/net.sourceforge.opencamera.MainActivity >/dev/null"; sleep 6
"${A[@]}" shell -n "screenrecord --time-limit 24 /sdcard/fsab.mp4" & SR=$!; sleep 1
for k in 1 2; do "${A[@]}" shell -n "log -t RE16MARK front$k; input tap 1343 110"; sleep 6; "${A[@]}" shell -n "log -t RE16MARK rear$k; input tap 1343 110"; sleep 5; done
wait $SR; kill $LP; "${A[@]}" pull /sdcard/fsab.mp4 "$D/$N.mp4" >/dev/null
mkdir -p "$D/$N.fr"; ffmpeg -v error -y -i "$D/$N.mp4" -vf "fps=10,scale=180:-1" "$D/$N.fr/f%03d.png"
i=0; : > "$D/$N.rgb"; for f in "$D/$N.fr"/f*.png; do i=$((i+1)); echo "$i $(magick "$f" -crop 180x240+0+40 -resize 1x1! -format '%[fx:int(r*255)] %[fx:int(g*255)] %[fx:int(b*255)]' info:)" >> "$D/$N.rgb"; done
