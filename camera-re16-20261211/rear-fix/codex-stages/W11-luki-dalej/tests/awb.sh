#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
root=$(cd ../../../.. && pwd)
export PYTHONPATH=$root/camera-re16-20261211/.pylib:$root/rear-camera-20261030/pythonlib:$root/windows-rear-camera-20261030/pythonlib
export EGL_PLATFORM=surfaceless LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe MESA_SHADER_CACHE_DISABLE=true NO_DUMP=1
export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json
unset PYTHONOPTIMIZE F8_DEFAULT_CAP
python3 -Bu tests/awb.py
