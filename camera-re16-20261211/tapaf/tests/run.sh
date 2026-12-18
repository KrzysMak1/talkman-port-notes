#!/usr/bin/env bash
set -euo pipefail
tests=$(cd "$(dirname "$0")" && pwd)
cam=$(cd "$tests/../../.." && pwd)/android-19/device/msft/talkman/camera
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
cc -std=c11 -Wall -Wextra -Werror -I"$cam"     -c "$tests/af_region_check.c" -o "$build/af_region_check.o"
c++ -std=c++17 -Wall -Wextra -Werror \
    -include "$tests/stubs/android.h" -I"$tests/stubs" \
    -I"$cam" -I"$cam/QCamera2/HAL3" \
    "$cam/QCamera2/HAL3/QCamera3CropRegionMapper.cpp" "$tests/test_roimap.cpp" \
    "$build/af_region_check.o" -o "$build/test_roimap"
"$build/test_roimap"
cc -std=c11 -O2 -Wall -Wextra -Werror -Wno-misleading-indentation -pthread -I"$cam" \
    "$tests/test_roi_observer.c" -o "$build/test_roi_observer"
(cd "$build" && ./test_roi_observer)
