#!/usr/bin/env bash
cd $PROJECT; D=work/camera-re16-20261211/graph-update
for m in claude-sonnet-5-5-high; do
  echo "$(date +%H:%M) start $m" >> $D/runner.log
  timeout 4000 agy -p "$(cat $D/BRIEF.md)" --output-format json --dangerously-skip-permissions --add-dir $PROJECT --model $m --print-timeout 3600s > $D/$m.out 2>&1
  echo "$(date +%H:%M) exit=$? $m" >> $D/runner.log
  grep -q -i -E "RESOURCE_EXHAUSTED|quota|429|rate limit" $D/$m.out || break
  echo "limit $m -> następny model" >> $D/runner.log
done
echo DONE >> $D/runner.log
