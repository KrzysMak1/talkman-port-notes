#!/usr/bin/env bash
cd "$(dirname "$0")"; A=(adb -s <SERIAL>)
run(){ echo "== $1 [$2]"; bash shoot.sh "$1" "$2" 2>&1 | grep -E "^$1: [0-9]|NO JPEG"; echo "$1 arc=$(grep -c -E 'ARC_APPLIED' $1.logcat.txt) crash=$(grep -c -E 'F DEBUG|SIGSEGV' $1.logcat.txt)"; }
front(){ # $1 name $2 pad
  "${A[@]}" shell -n "echo $2 > /sys/module/msm_isp44/parameters/camif_front_line_pad; dmesg -C; am force-stop org.lineageos.lumiacamera; am start -W -n org.lineageos.lumiacamera/net.sourceforge.opencamera.MainActivity >/dev/null"
  sleep 6; "${A[@]}" shell -n 'input tap 1343 110'; sleep 8
  b=$("${A[@]}" shell -n 'ls -t /sdcard/DCIM/LumiaCamera | head -1'|tr -d '\r'); "${A[@]}" shell -n 'input tap 720 2280'
  for k in $(seq 1 40); do sleep 0.5; n=$("${A[@]}" shell -n 'ls -t /sdcard/DCIM/LumiaCamera | head -1'|tr -d '\r'); [ "$n" != "$b" ] && break; done; sleep 1.5
  "${A[@]}" pull /sdcard/DCIM/LumiaCamera/$n $1.jpg >/dev/null
  echo "$1 pad=$2 file=$n camif=$("${A[@]}" shell -n 'dmesg | grep -c "camif error"') $(identify -format '%wx%h %[EXIF:ExposureTime] ISO%[EXIF:PhotographicSensitivity]' $1.jpg) mean=$(magick $1.jpg -colorspace gray -format '%[fx:mean*255]' info: | cut -c1-5)"
  "${A[@]}" shell -n 'input tap 1343 110'; sleep 3; "${A[@]}" shell -n 'am force-stop org.lineageos.lumiacamera'; }
for i in 1 2 3; do run G$i-guard0 "halarcrawguard=0"; run G$i-guard1 "halarcrawguard=1"; done
for i in 1 2; do front F$i-pad0 0; front F$i-pad8 8; done
"${A[@]}" shell -n 'echo 0 > /sys/module/msm_isp44/parameters/camif_front_line_pad'
for i in 1 2 3; do run S$i-sweep0 "cafsweep=0"; run S$i-sweep1 "cafsweep=1"; done
for i in 1 2; do run P$i-pdafconf "pdaf=1 pdafrdi=1 nativepdaf=1 pdafmotor=1 pdafconf=1"; done
echo BATCH2_DONE
