#!/bin/bash
# 5.12: czeka na zakończenie srgb i hill2 (odpytywanie statusu Codexa), loguje wynik,
# potem uruchamia speed i quality (maks. 2 naraz). Log: camera-re11-20261205/launch/queue.log
W=$WORK
C=$HOME/.claude/plugins/cache/openai-codex/codex/1.0.6/scripts/codex-companion.mjs
declare -A J=([task-mxa8l5q0-1ym3w5]=srgb [task-mxa8l5q1-9ua0ej]=hill2)
LIM=0
while [ ${#J[@]} -gt 0 ]; do
  sleep 60
  for id in "${!J[@]}"; do
    s=$(node $C status "$id" 2>&1 || true)
    if echo "$s" | grep -qiE "usage limit|try again at"; then
      echo "$(date +%H:%M) ${J[$id]}: LIMIT $(echo "$s" | grep -m1 -oiE 'try again at [^.]*')"
      unset "J[$id]"; LIM=1; continue
    fi
    st=$(echo "$s" | grep -m1 -oE "^- $id \| [a-z_]+" | awk '{print $4}')
    case "$st" in
      completed|failed|cancelled) echo "$(date +%H:%M) ${J[$id]}: $st"; unset "J[$id]";;
    esac
  done
done
if [ $LIM -ne 0 ]; then
  echo "$(date +%H:%M) speed quality NIE URUCHOMIONE (limit)"
  exit 1
fi
bash $W/camera-re9-20261204/launch/queue.sh $W/camera-re11-20261205 speed:high quality:high
