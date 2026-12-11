#!/bin/bash
# Po zakończeniu kolejki re10 (PID w $1) uruchamia hill2, jeśli re10 skończyła bez limitu.
W=$WORK; L=$W/camera-re10-20261204/launch/queue.log
while kill -0 "$1" 2>/dev/null; do sleep 30; done
if grep -q "KOLEJKA KONIEC camera-re10-20261204 limit=0" "$L"; then
  bash $W/camera-re9-20261204/launch/queue.sh $W/camera-re10-20261204 hill2:high
else
  echo "$(date +%H:%M) hill2 NIE URUCHOMIONE (re10 bez czystego końca lub limit)"
fi
