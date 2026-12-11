#!/bin/bash
# 5.12 po resecie limitu: hill2 (re10) i srgb (re11) równolegle, potem speed i quality (re11).
W=$WORK; Q=$W/camera-re9-20261204/launch/queue.sh
bash $Q $W/camera-re10-20261204 hill2:high > >(sed 's/^/[re10] /') & A=$!
bash $Q $W/camera-re11-20261205 srgb:high; B=$?
wait $A; A=$?
[ $A -eq 0 ] && [ $B -eq 0 ] || { echo "$(date +%H:%M) speed quality NIE URUCHOMIONE (limit)"; exit 1; }
bash $Q $W/camera-re11-20261205 speed:high quality:high
