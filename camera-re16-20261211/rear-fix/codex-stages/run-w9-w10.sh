#!/bin/bash
L=$WORK/camera-re16-20261211/rear-fix/codex-stages/codex-stage-loop.sh
$L $WORK/camera-re16-20261211/rear-fix/codex-stages/W9-czas-analyzer W9 "kernel/** tylko gdy absolutnie konieczne (patrz BRIEF)." >> $WORK/camera-re16-20261211/rear-fix/codex-stages/W9-czas-analyzer/codex-loop.log 2>&1
$L $WORK/camera-re16-20261211/rear-fix/codex-stages/W10-zsl-aplikacja W10 "Bez kernel/**." >> $WORK/camera-re16-20261211/rear-fix/codex-stages/W10-zsl-aplikacja/codex-loop.log 2>&1
