#!/bin/bash
# start po resecie 5h limitu Codexa (12:55)
while [ "$(date +%s)" -lt 1797854340 ]; do sleep 60; done
L=$WORK/camera-re16-20261211/rear-fix/codex-stages/codex-stage-loop.sh
D=$WORK/camera-re16-20261211/rear-fix/codex-stages/W11-luki-dalej
$L $D W11 "Bez kernel/** chyba że absolutnie konieczne (patrz BRIEF)." >> $D/codex-loop.log 2>&1
