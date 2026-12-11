#!/usr/bin/env bash
set -euo pipefail
ulimit -c 0

D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../.."
mkdir -p "$D/build"
export TMPDIR="$D/build"
G=android-19/device/msft/talkman/camera/windows_gamma
B=android-19/bionic/libc
clang_bin=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
arm=(--target=armv7a-linux-androideabi29 -nostdinc
     -isystem "$("$clang_bin" -print-resource-dir)/include"
     -isystem "$B/include" -isystem "$B/kernel/uapi" -isystem "$B/kernel/uapi/asm-arm"
     -isystem "$B/kernel/android/uapi" -Iandroid-19/system/logging/liblog/include
     -Wall -Wextra -Werror -Os -fPIC -fvisibility=hidden)
"$clang_bin" "${arm[@]}" -I"$G" -c "$D/src/$G/isp_ioctl_observer.c" -o "$D/build/isp_ioctl_observer.o"

python3 -B - "$D/build/descriptors.bin" <<'PY'
from pathlib import Path
import sys
bpc = Path("android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_bpc44.so")
linear = Path("camera-lsc-20261105/original/libmmcamera_isp_linearization40.so")
Path(sys.argv[1]).write_bytes(bpc.read_bytes()[0x1f10:0x1f20] +
                             linear.read_bytes()[0x1cc0:0x1d20])
PY
cc -std=c11 -O2 -Wall -Wextra -Werror -Wno-unused-function -Wno-misleading-indentation -no-pie \
   -I"$D/src/$G" -I"$G" "$D/tests/test_observer.c" -o "$D/build/test_observer"
"$D/build/test_observer" "$D/build/descriptors.bin"
readelf -h "$D/build/isp_ioctl_observer.o" | awk '/Class:|Machine:/'
python3 -B "$D/tests/kernel.py"
