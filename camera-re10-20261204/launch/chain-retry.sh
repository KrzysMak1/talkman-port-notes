#!/bin/bash
# Wznowienie re10 po limicie (reset 23:55 4.12): hill + blacklevel (praca częściowa jest wykorzystywana), potem hill2.
W=$WORK; Q=$W/camera-re9-20261204/launch/queue.sh
bash $Q $W/camera-re10-20261204 hill:high blacklevel:medium || { echo "$(date +%H:%M) hill2 NIE URUCHOMIONE (limit w hill/blacklevel)"; exit 1; }
bash $Q $W/camera-re10-20261204 hill2:high
