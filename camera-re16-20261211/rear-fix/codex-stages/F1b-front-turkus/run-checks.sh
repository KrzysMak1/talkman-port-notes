#!/bin/bash
# Real ARM32 worker + surfaceless Mesa. --full also regenerates all controls.
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
arc=$PWD/android-19/device/msft/talkman/camera/windows_arc
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib
export PYTHONDONTWRITEBYTECODE=1
unset NO_DUMP ANALYZER
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
old=$stage/orig/windows_arc/rom/talkman-icaros-direct-analyzer
gcc -std=gnu11 -Wall -Wextra -Wno-unused-function -I"$arc" "$stage/tests/route.c" -o "$tmp/route"
"$tmp/route"
cmp "$arc/rom/talkman-icaros-direct-analyzer" android-19/out/target/product/talkman/vendor/bin/talkman-icaros-direct-analyzer
render() {
  local name=$1
  shift
  echo "Rendering $name"
  bash "$stage/replay.sh" "$tmp/$name" "$@" > "$tmp/$name.log" 2>&1 || { tail -30 "$tmp/$name.log"; return 1; }
  tail -1 "$tmp/$name.log"
  cmp "$tmp/$name/frame0-output0.bin" "$stage/$name/frame0-output0.bin"
}
ANALYZER=$old render FA
python3 "$stage/tests/check_replay.py" "$tmp/FA"
render FA-fixed --win --grid
python3 "$stage/tests/check_mesh.py" "$tmp/FA-fixed"
NO_DUMP=1 bash "$stage/replay.sh" "$tmp/off" --grid > "$tmp/off.log" 2>&1 || { tail -30 "$tmp/off.log"; exit 1; }
cmp "$tmp/FA/frame0-output0.bin" "$tmp/off/frame0-output0.bin"
echo "PASS prop off with map"
NO_DUMP=1 render F1 --win
cmp "$tmp/FA/frame0-output0.bin" "$tmp/F1/frame0-output0.bin"
echo "PASS missing grid fallback"
if [[ ${1:-} == --full ]]; then
  ANALYZER=$old render FB --fb
  render FB-fixed --fb --win --grid
  NO_DUMP=1 ANALYZER=$old render A --rear
  NO_DUMP=1 render A-check --rear
fi
python3 "$stage/tests/check_mesh.py" "$stage/FB-fixed" --fb
cmp "$stage/A/frame0-output0.bin" "$stage/A-check/frame0-output0.bin"
echo "PASS rear unchanged"
python3 "$stage/tests/verify_sampling.py" "$tmp"
python3 "$stage/tests/measure.py" "$tmp" "$tmp" --fa-only
python3 "$stage/tests/measure.py" "$stage" "$tmp"
echo "ALL F1b CHECKS PASSED"
