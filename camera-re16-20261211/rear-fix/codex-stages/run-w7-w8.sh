#!/bin/bash
L=$WORK/camera-re16-20261211/rear-fix/codex-stages/codex-stage-loop.sh
$L $WORK/camera-re16-20261211/rear-fix/codex-stages/W7-latki-pending W7 "kernel/** dozwolony (zgoda właściciela 20.12)." >> $WORK/camera-re16-20261211/rear-fix/codex-stages/W7-latki-pending/codex-loop.log 2>&1
$L $WORK/camera-re16-20261211/rear-fix/codex-stages/W8-zgodnosc-windows W8 "kernel/** tylko gdy luka wymaga (patrz BRIEF)." >> $WORK/camera-re16-20261211/rear-fix/codex-stages/W8-zgodnosc-windows/codex-loop.log 2>&1
