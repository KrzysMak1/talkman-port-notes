#!/bin/bash
set -eu
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib
python3 -B camera-re16-20261211/rear-fix/neon-tuning/N4-pomoc-F10/tests/verify_arm_paths.py
