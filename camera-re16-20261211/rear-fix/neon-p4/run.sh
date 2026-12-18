#!/usr/bin/env bash
# Neon -> on quota/limit error hand over to Sonnet (Antigravity)
cd $WORK; N=camera-re16-20261211/rear-fix/neon-p4
timeout 4000 agy -p "$(cat $N/BRIEF.md)" --output-format json --dangerously-skip-permissions --add-dir $WORK --model gemini-4-neon-high --effort high --print-timeout 3600s > $N/neon.out 2>&1
echo "NEON_EXIT=$? $(date +%H:%M)" >> $N/runner.log
if grep -q -i -E "RESOURCE_EXHAUSTED|quota|429|rate limit" $N/neon.out; then
  echo "HANDOVER_SONNET $(date +%H:%M)" >> $N/runner.log
  P="$(cat $N/BRIEF.md)

KONTYNUACJA: poprzedni wykonawca (Gemini Neon) przerwał na limicie. Przeczytaj camera-re16-20261211/rear-fix/neon-p4/RAPORT.md i stan plików (orig/ vs drzewo), dokończ rozpoczęte pozycje i kontynuuj listę. Dopisuj dalej do tego samego RAPORT.md."
  timeout 4000 agy -p "$P" --output-format json --dangerously-skip-permissions --add-dir $WORK --model claude-sonnet-5-5-high --print-timeout 3600s > $N/sonnet.out 2>&1
  echo "SONNET_EXIT=$? $(date +%H:%M)" >> $N/runner.log
fi
echo RUNNER_DONE >> $N/runner.log
