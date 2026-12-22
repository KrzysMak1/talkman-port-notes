#!/usr/bin/env bash
# Colour bisect of the permanent prop set (19.12). Fixed framing; each run sets a group, shoots, restores base.
cd "$(dirname "$0")"; export LUMIA=${LUMIA:-<PHONE-IP>:5555}
a(){ adb -s $LUMIA "$@"; }; V=persist.vendor.camera.talkman.re16
ALL="yboost la40frame wbcap abfoff colorconv demosaic chromaoff ltmwin cppdyn tnrwin nativemodes arcwin1to1"
base(){ a shell "for k in $ALL; do setprop $V.\$k ''; done; setprop $V.bpc44 1"; }
setg(){ base; for kv in $1; do k=${kv%%=*}; v=${kv#*=}; [ "$k" = "$v" ] && v=1; a shell "setprop $V.$k $v"; done; a shell "stop talkman-icarosd; sleep 1; start talkman-icarosd"; }
meas(){ s=$(magick $1.jpg -resize 400x -colorspace HSL -channel G -separate -format '%[fx:mean*100]' info:); echo "$1 sat=${s:0:5} $(tail -c0 /dev/null)"; }
run(){ setg "$2"; bash ./shoot.sh "$1" "" >/dev/null 2>&1; meas "$1" | tee -a bisect-color.txt; }
: > bisect-color.txt
run Z0-base ""
run Z1-all "$ALL bpc44=2"
run Z2-f7 "yboost la40frame wbcap"
run Z3-n1color "abfoff colorconv demosaic chromaoff ltmwin"
run Z4-n1noise "bpc44=2 cppdyn tnrwin"
run Z5-native "nativemodes"
run Z6-win1to1 "arcwin1to1"
run Z7-base2 ""
base; a shell "stop talkman-icarosd; sleep 1; start talkman-icarosd"
echo DONE | tee -a bisect-color.txt
