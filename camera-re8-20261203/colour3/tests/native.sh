#!/usr/bin/env bash
set -euo pipefail

D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../.."
mkdir -p "$D/build" "$D/evidence"
export TMPDIR="$D/build"
export PYTHONPATH="$PWD/windows-rear-camera-20261030/pythonlib"
ulimit -c 0

A=android-19/device/msft/talkman/camera
G="$D/src/$A/windows_gamma"
B=android-19/bionic/libc
clang_bin=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
arm=(--target=armv7a-linux-androideabi29 -nostdinc
     -isystem "$("$clang_bin" -print-resource-dir)/include"
     -isystem "$B/include" -isystem "$B/kernel/uapi" -isystem "$B/kernel/uapi/asm-arm"
     -isystem "$B/kernel/android/uapi" -Iandroid-19/system/logging/liblog/include
     -Wall -Wextra -Werror -Os -fPIC -fvisibility=hidden)
host=(-std=c11 -O2 -Wall -Wextra -Werror)
"$clang_bin" "${arm[@]}" -I"$A/windows_gamma" -c "$G/isp_ioctl_observer.c"     -o "$D/build/isp_ioctl_observer.o"
readelf -h "$D/build/isp_ioctl_observer.o" | awk '/Class:|Machine:/'
cc "${host[@]}" -Wno-misleading-indentation -Wno-unused-function     -I"$G" -I"$A/windows_gamma" "$D/tests/test_observer.c" -o "$D/build/test_observer"
"$D/build/test_observer"
cc "${host[@]}" -ffp-contract=off -shared -fPIC "$D/tests/colour3_adapter.c"     -o "$D/build/colour3.so"
python3 -B "$D/tools/replay.py" > "$D/build/replay.json"
mv "$D/build/replay.json" "$D/evidence/replay.json"
echo 'PASS Windows LA, CCM and WB packers and WinISP MMIO'
python3 -B "$D/tools/replay_clark.py" > "$D/build/replay-clark.json"
mv "$D/build/replay-clark.json" "$D/evidence/replay-clark.json"
python3 -B camera-re6-20261203/colour2/tools/replay_clark_la.py > "$D/build/replay-clark-la.json"
mv "$D/build/replay-clark-la.json" "$D/evidence/replay-clark-la.json"
echo 'PASS Clark WB40, Gamma44 and LA40 Unicorn replays'
