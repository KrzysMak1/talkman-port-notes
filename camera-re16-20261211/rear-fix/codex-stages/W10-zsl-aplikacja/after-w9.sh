#!/bin/bash
# Czeka na koniec pętli W9, potem uruchamia pętlę W10.
while pgrep -f "^/bin/bash $WORK/camera-re16-20261211/rear-fix/codex-stages/codex-stage-loop.sh $WORK/camera-re16-20261211/rear-fix/codex-stages/W9-czas-analyzer" >/dev/null; do sleep 120; done
echo "W9 loop ended $(date '+%F %T'); start W10"
exec $WORK/camera-re16-20261211/rear-fix/codex-stages/codex-stage-loop.sh $WORK/camera-re16-20261211/rear-fix/codex-stages/W10-zsl-aplikacja W10 "Bez kernel/**."
