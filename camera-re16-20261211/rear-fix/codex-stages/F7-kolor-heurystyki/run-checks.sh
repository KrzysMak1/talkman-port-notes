#!/bin/bash
# Host + Unicorn only. Android build and optional compiler check are separate.
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
export PYTHONDONTWRITEBYTECODE=1
unset PYTHONOPTIMIZE
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/camera-re16-20261211/v2/tests:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib:$PWD/local-resources/pythonlib
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
ulimit -c 0
d=android-19/device/msft/talkman
out=android-19/out/target/product/talkman
for script in "$s"/*.sh "$s"/tests/*.sh; do bash -n "$script"; done
bash "$s/tests/host.sh"
g++ -std=c++17 -Wall -Wextra -Werror -O2 -I"$d/camera/QCamera2/HAL3" "$s/tests/yboost.cpp" -o "$tmp/yboost"
python3 -Bu "$s/tests/yboost.py" "$tmp/yboost"
python3 -Bu "$s/tests/core.py"
python3 -Bu "$s/tests/scenes.py"
(cd "$out" && sha256sum -c "$s/modules.sha256")
while read -r hash path; do
    readelf -h "$out/$path" > "$tmp/elf"
    grep -Eq 'Machine: +ARM$' "$tmp/elf"
    case "$path" in
      *camera.msm8992.so) terms=(re16.yboost RE16_YBOOST RE16_CLARITY) ;;
      *windows_gamma.so) terms=(re16.yboost re16.la40frame re16.chromaoff re16.bpc44 RE16_LA40_ACTIVE micopt-frame talkman_windows_aec_contrast_lut_v2) ;;
      *windows_color.so) terms=(re16.yboost re16.vibrance) ;;
      *windows_awb.so) terms=(re16.wbcap re16.flashawb ro.board.platform) ;;
      *windows_af.so) terms=(re16.wbcap re16.la40frame RE16_LA40_BIND talkman_windows_aec_contrast_lut_v2) ;;
      *stock-awbd) terms=(re16.wbcap re16.la40frame RE16_WB_CAP RE16_MICOPT re16.flashawb) ;;
      *) exit 1 ;;
    esac
    for term in "${terms[@]}"; do grep -aFq "$term" "$out/$path" || { echo "missing $term in $path"; exit 1; }; done
done < "$s/modules.sha256"
grep -Fxq 'ro.board.platform=msm8992' "$out/vendor/build.prop"
if grep -E '^persist.vendor.camera.talkman.re16.(yboost|la40frame|wbcap)=' "$d"/{system,vendor}.prop; then exit 1; fi
echo 'ALL F7 CHECKS PASSED'
