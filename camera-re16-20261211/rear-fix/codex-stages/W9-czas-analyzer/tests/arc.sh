#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
export PYTHONPATH="$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib"
export EGL_PLATFORM=surfaceless LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe MESA_SHADER_CACHE_DISABLE=true
export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json NO_DUMP=1
python3 -Bu "$s/tests/profile_arc.py" "$@"
