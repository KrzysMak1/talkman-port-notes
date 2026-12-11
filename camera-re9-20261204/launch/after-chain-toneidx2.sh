#!/bin/bash
# 4.12: po zakończeniu chain-1217 (PID w $1) uruchamia toneidx2, jeśli re9 skończyło bez limitu.
W=$WORK; L=$W/camera-re9-20261204/launch/queue.log
while kill -0 "$1" 2>/dev/null; do sleep 30; done
if grep -q "KOLEJKA KONIEC camera-re9-20261204 limit=0" "$L"; then
  bash $W/camera-re9-20261204/launch/queue.sh $W/camera-re9-20261204 toneidx2:high
else
  echo "$(date +%H:%M) toneidx2 NIE URUCHOMIONE (re8/re9 bez czystego końca lub limit)"
fi
