#!/bin/bash
S=$WORK/camera-re16-20261211/rear-fix/codex-stages
until grep -q "STAN ETAPU L1" $S/L1-lampa-blysk/RAPORT.md 2>/dev/null && ! pgrep -f run-l1.sh >/dev/null; do sleep 120; done
D=$S/L2-lampa-sensor; $S/codex-stage-loop.sh $D L2 "kernel/** tylko sterowniki sensora/CCI/lampy, osobny boot.img." >> $D/codex-loop.log 2>&1
D=$S/W13-diagnostyka-domkniecie; $S/codex-stage-loop.sh $D W13 "Bez kernel/** poza minimalnym logowaniem (patrz BRIEF)." >> $D/codex-loop.log 2>&1
