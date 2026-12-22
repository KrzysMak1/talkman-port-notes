#!/usr/bin/env bash
# Scena: biurko z drukiem i pismem, telefon leży nieruchomo (Opus 20.12). AF przy zoomie (afzoom, afwinbf) i kolor (vibstep).
set -u; cd "$(dirname "$0")"
export LUMIA=${LUMIA:-<PHONE-IP>:5555}; V=persist.vendor.camera.talkman.re16; OUT=w20-biurko.txt; : > $OUT
one(){ # NAME ZOOMN "props"
  echo "=== $1 zoomn=$2 [$3] $(date +%T)" | tee -a $OUT
  ZOOMN=$2 bash ./shootz.sh "$1" "$3" "720 1100" 2>&1 | tail -1 | tee -a $OUT
  grep -ohE "ARC_APPLIED[^ ]* capture=[0-9]+ camera=[0-9] zoom=[0-9.]+|RE16_AF[A-Z_]*(ZOOM|WIN|GEOM|BF)[^,]{0,90}|AF_LIVE[^,]{0,80}" "$1.logcat.txt" | sort | uniq -c | sort -rn | head -6 | tee -a $OUT
}
for z in 42 84; do
  one Z-z${z}-base $z "$V.afzoom=0 $V.afwinbf=0"
  one Z-z${z}-afzoom $z "$V.afzoom=1 $V.afwinbf=0"
  one Z-z${z}-afwinbf $z "$V.afzoom=1 $V.afwinbf=1"
done
one Z-col-vib0 0 "$V.vibstep=0"
one Z-col-vib1 0 "$V.vibstep=1"
