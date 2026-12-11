#!/bin/bash
# 4.12: re8 (colour3, gainstats), potem re9 (pdaf2, temp2, flash2); log: camera-re9-20261204/launch/queue.log
W=$WORK; Q=$W/camera-re9-20261204/launch/queue.sh
bash $Q $W/camera-re8-20261203 colour3:high gainstats:medium || { echo "$(date +%H:%M) re9 NIE URUCHOMIONE (limit w re8): pdaf2 temp2 flash2"; exit 1; }
bash $Q $W/camera-re9-20261204 pdaf2:high temp2:high flash2:high
