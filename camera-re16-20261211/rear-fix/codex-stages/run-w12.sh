#!/bin/bash
S=$WORK/camera-re16-20261211/rear-fix/codex-stages
until grep -q "STAN ETAPU W11" $S/W11-luki-dalej/RAPORT.md 2>/dev/null && ! pgrep -f run-w11.sh >/dev/null; do sleep 120; done
D=$S/W12-czas-zdjecia
$S/codex-stage-loop.sh $D W12 "Bez kernel/**." >> $D/codex-loop.log 2>&1
