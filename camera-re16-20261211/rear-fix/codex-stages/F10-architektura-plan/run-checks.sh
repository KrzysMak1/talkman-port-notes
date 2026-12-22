#!/bin/bash
# Only local reads of F1b / N4 / N5b and the current HAL. No Android build.
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
unset PYTHONOPTIMIZE ANALYZER
export PYTHONDONTWRITEBYTECODE=1
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib
export EGL_PLATFORM=surfaceless LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe MESA_SHADER_CACHE_DISABLE=true NO_DUMP=1
export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json
ulimit -c 0
python3 -Bu "$s/worker_replay.py" front
python3 -Bu "$s/worker_replay.py" rear
python3 -Bu "$s/verify_windows.py"
flock $WORK/.android-build.lock python3 -Bu "$s/zsl_replay.py"
echo 'PASS F10 offline'
