#!/usr/bin/env bash
# Build the packaged ARM32 worker with SDK prebuilts and archived temp2 source.
set -euo pipefail
tests=$(cd "$(dirname "$0")" && pwd)
cd "$tests/../../.."
tree=$1
output=$2
[[ $tree = /* ]] || tree=$PWD/$tree
[[ $output = /* ]] || output=$PWD/$output
source "$tests/arm-env.sh"
stage=$(mktemp -d /tmp/known-hdr.XXXXXX)
trap 'rm -rf "$stage"' EXIT
camera=device/msft/talkman/camera
live="$android/$camera"
archived=camera-re9-20261204/temp2/build/temperature-worker
temp2=camera-re9-20261204/temp2/src/android-19/$camera/windows_arc
harness=camera-parity-20261113/full-plan/hdr-framework
cp "$archived/talkman_icaros_gpu.c" "$stage/"
python -B "$tests/prepare-hdr-worker.py" "$archived/test_hdr_framework.c" "$stage/test_hdr_framework.c"
"$clang" "${arm[@]}" -I"$tree/$camera/windows_arc" -I"$harness" \
    -Icamera-parity-20261113/gamma -I"$temp2" -I"$live/windows_arc" \
    -I"$live/windows_lsc" -I"$live/QCamera2/HAL3" -I"$live/sensors/ducati" \
    -c "$stage/talkman_icaros_gpu.c" -o "$stage/hdr.o"
arm_link "$stage/hdr.o" -o "$output"
readelf -h "$output" | awk '/Class:.*ELF32/ { bits=1 } /Machine:.*ARM/ { arm=1 } END { exit !(bits && arm) }'
printf 'PASS worker HDR ELF32 ARM %s\n' "$output"
