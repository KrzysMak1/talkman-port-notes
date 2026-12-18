#!/usr/bin/env bash
set -euo pipefail

zoom_dir=$(cd "$(dirname "$0")" && pwd)
re16=$(cd "$zoom_dir/../.." && pwd)
camera="$re16/../android-19/device/msft/talkman/camera"
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT

c++ -std=c++17 -Wall -Wextra -Werror \
    -include "$re16/tapaf/tests/stubs/android.h" -I"$re16/tapaf/tests/stubs" \
    -I"$camera" -I"$camera/QCamera2/HAL3" \
    "$camera/QCamera2/HAL3/QCamera3CropRegionMapper.cpp" "$zoom_dir/test-zoom.cpp" \
    -o "$build/test-zoom"
"$build/test-zoom"

# Both ends must agree when the persistent property is absent.
rg -q 'property_get_bool\(TALKMAN_ROI_MAP_PROP, true\)' \
    "$camera/QCamera2/HAL3/QCamera3HWI.cpp" || { echo 'HAL3 leaves the CAMIF mapper disabled by default'; exit 1; }
rg -q 'property_get_bool\(TALKMAN_ROI_MAP_PROP, 1\)' \
    "$camera/sensors/imx230_long_exposure/winmodes.c" || { echo 'Sensor wrapper leaves CAMIF profile registration disabled by default'; exit 1; }
echo 'HAL3 and sensor wrapper both enable the confirmed CAMIF mapping by default'
