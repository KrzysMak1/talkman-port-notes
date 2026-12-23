#!/bin/bash
# L2 → W13 Codexem; kod 75 = limit Codexa, etap przejmuje Sonnet (decyzja właściciela 22.12.2026).
S=$WORK/camera-re16-20261211/rear-fix/codex-stages
run(){ $S/codex-stage-loop-sonnet.sh "$S/$1" $2 "$3" 2>&1 | tee -a "$S/$1/codex-loop.log"; r=${PIPESTATUS[0]}; [ $r = 0 ] || { echo "PRZEJMUJE_SONNET etap=$2 rc=$r"; exit $r; }; }
run L2-lampa-sensor L2 "kernel/** tylko sterowniki sensora/CCI/lampy, osobny boot.img."
unset ATTACH
run W13-diagnostyka-domkniecie W13 "Bez kernel/** poza minimalnym logowaniem (patrz BRIEF)."
echo L2_W13_DONE
