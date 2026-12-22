#!/bin/bash
S=$WORK/camera-re16-20261211/rear-fix/codex-stages
until grep -q "STAN ETAPU W12" $S/W12-czas-zdjecia/RAPORT.md 2>/dev/null && ! pgrep -f run-w12.sh >/dev/null; do sleep 120; done
D=$S/L1-lampa-blysk
$S/codex-stage-loop.sh $D L1 "kernel/** dozwolony tylko dla sterownika lampy (hill*, msm_flash*), osobny boot.img." >> $D/codex-loop.log 2>&1
