#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
mkdir -p "$D/build" "$D/evidence"
export TMPDIR="$D/build"
ulimit -c 0
export PYTHONPATH="$PWD/windows-rear-camera-20261030/pythonlib"
A=android-19/device/msft/talkman/camera
G="$D/src/$A/windows_gamma"
CLANG=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
SYS="$PWD/android-19/out/soong/ndk/sysroot"

"$CLANG" --target=armv7a-linux-androideabi29 --sysroot="$SYS" \
    -fPIC -Os -Wall -Wextra -Werror -I"$A/windows_gamma" \
    -c "$G/isp_ioctl_observer.c" -o "$D/build/isp_ioctl_observer.o"
printf '%s\n' 'PASS isp_ioctl_observer.o ARM32'

cc -std=c11 -O2 -Wall -Wextra -Werror -Wno-misleading-indentation -Wno-unused-function \
    -I"$G" -I"$A/windows_gamma" "$D/tests/test_observer.c" -o "$D/build/test_observer"
"$D/build/test_observer"
python3 -B "$D/tools/probe_factory.py" > "$D/evidence/windows-factory.txt"
python3 -B "$D/tools/replay_colour.py" > "$D/evidence/replay-colour.json"
printf '%s\n' 'PASS WinCore and Icaros Unicorn replays'
python3 -B "$D/tools/replay_clark_la.py" > "$D/evidence/clark-la-replay.json"
printf '%s\n' 'PASS Clark LA DMI writer in both banks'
