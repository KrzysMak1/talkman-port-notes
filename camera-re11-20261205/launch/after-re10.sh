#!/bin/bash
# Runda re11 (krok 1 planu: quality, srgb, speed) po zakończeniu kolejki re10 (PID w $1), tylko jeśli re10 skończyła bez limitu.
W=$WORK; L=$W/camera-re10-20261204/launch/queue.log
while kill -0 "$1" 2>/dev/null; do sleep 30; done
if tail -3 "$L" | grep -q "KOLEJKA KONIEC camera-re10-20261204 limit=0"; then
  bash $W/camera-re9-20261204/launch/queue.sh $W/camera-re11-20261205 srgb:high speed:high quality:high
else
  echo "$(date +%H:%M) re11 NIE URUCHOMIONE (re10 bez czystego końca lub limit)"
fi
