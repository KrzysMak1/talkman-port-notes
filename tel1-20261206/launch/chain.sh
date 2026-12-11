#!/bin/bash
# 6.12: runda telefonii (rilcalls, volte) równolegle; log: tel1-20261206/launch/queue.log
W=$WORK
bash $W/camera-re9-20261204/launch/queue.sh $W/tel1-20261206 rilcalls:high volte:high
