#!/bin/sh
# RE15 PD-format checks. Run from this directory; writes grid_*.txt next to the scripts.
R=../../phone
python3 ../grids_from_log.py $R/R15-dcc12-grid-motor.logcat.txt > grid_motor.txt
python3 ../grids_from_log.py $R/R15-dcc12-distance.logcat.txt   > grid_dist.txt
for s in alt holes smooth corr2 fine2 map; do echo "=== $s"; python3 $s.py; done
echo "=== win (dither-window slopes + lag scan)"; python3 win.py $R/R15-dcc12-grid-motor.logcat.txt $R/R15-dcc12-distance.logcat.txt
echo "=== leg2 (legacy RAW10 frames, absolute paths inside)"; python3 leg2.py
