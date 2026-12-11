#!/bin/bash
set -euo pipefail
d="$(cd "$(dirname "$0")/.." && pwd)"
cd "$d/.."
s=android-19/device/msft/talkman/camera/sensors/ducati
mkdir -p "$d/build" "$d/evidence"
export TMPDIR="$d/build"
export PYTHONDONTWRITEBYTECODE=1
host=(-std=c11 -O2 -Wall -Wextra -Werror -I"$d/tests/front-include")
clang "${host[@]}" -I"$s" "$d/tests/test_front_gain.c" -pthread -o "$d/build/test-front-baseline"
clang "${host[@]}" -I"$d/src/$s" -I"$s" "$d/tests/test_front_gain.c" -pthread -o "$d/build/test-front-candidate"
python3 -B "$d/tools/front_gain_replay.py" "$d/build/test-front-baseline" "$d/build/test-front-candidate" \
    > "$d/evidence/front-gain-replay.json"
python3 -B "$d/tools/front_iq.py" > "$d/evidence/front-dcc-replay.json"
android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang \
    --target=armv7a-linux-androideabi29 --sysroot="$PWD/android-19/out/soong/ndk/sysroot" \
    -fPIC -Os -Wall -Wextra -Werror -std=c11 -I"$s" -Iandroid-19/system/core/libcutils/include \
    -Iandroid-19/system/logging/liblog/include -c "$d/src/$s/ducati_lib.c" -o "$d/build/front-ducati.o"
readelf -h "$d/build/front-ducati.o" | rg 'Class|Machine'
patch -p1 --dry-run --fuzz=0 < "$d/patches/05-front-smia-gain.patch"
printf 'PASS frontend sensor replays, baseline comparison and ARM32 offline compile\n'
