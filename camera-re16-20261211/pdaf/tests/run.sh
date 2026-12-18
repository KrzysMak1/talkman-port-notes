#!/usr/bin/env bash
set -euo pipefail
W=$WORK
cd "$W"
export PYTHONPATH="$W/camera-re16-20261211/.pylib${PYTHONPATH:+:$PYTHONPATH}"
python3 -B camera-re16-20261211/pdaf/tests/test_pdaf_unicorn.py
