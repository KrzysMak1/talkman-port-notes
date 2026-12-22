#!/bin/bash
# Host and ARM replay only, no Android build and no device.
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
unset PYTHONOPTIMIZE PYTHONPATH F8_DEFAULT_CAP
export PYTHONDONTWRITEBYTECODE=1
ulimit -c 0
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
out=android-19/out/target/product/talkman
d=android-19/device/msft/talkman
for script in "$s"/*.sh "$s"/tests/*.sh; do bash -n "$script"; done
bash "$s/tests/integration.sh"
bash "$s/tests/host.sh"
(cd "$out" && sha256sum -c "$s/modules.sha256")
(cd "$s/kit" && sha256sum -c "$s/modules.sha256")
cmp "$d/camera/windows_arc/rom/talkman-icaros-direct-analyzer" "$out/vendor/bin/talkman-icaros-direct-analyzer"
for file in "$out"/vendor/{lib/hw/camera.msm8992.so,lib/libtalkman_windows_af.so,bin/talkman-icarosd,bin/talkman-icaros-direct-analyzer}; do
    readelf -h "$file" > "$tmp/header"
    grep -Eq 'Machine: +ARM$' "$tmp/header"
    case "$file" in
      *camera.msm8992.so) markers=(RE16_ARC_HAL_FRAME RE16_TNRWIN_HAL3 RE16_REDEYE_START RE16_YBOOST re16.arcframe3a) ;;
      *libtalkman_windows_af.so) markers=(RE16_OIS_REQUEST WINOIS_REQUEST RE16_LA40_BIND) ;;
      *icarosd) markers=(RE16_ARC_RAW_GRID RE16_ARC_RAW_LSC RE16_ARC_FRAME re16.arcframe3a re16.arcrawlsc RE16_HWJPEG) ;;
      *analyzer) markers=(RE16_ARC_LSC RE16_ARC_WIN_3A) ;;
    esac
    for marker in "${markers[@]}"; do grep -aFq "$marker" "$file" || { echo "missing $marker in $file"; exit 1; }; done
done
if grep -E '^persist.vendor.camera.talkman.re16.(tnrwin|redeye|ois|arcrawlsc|arcframe3a)=[^0]' "$d"/{vendor,system}.prop; then exit 1; fi
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib
python3 -B -c 'import numpy, PIL'
for cam in 0 1; do
    F8_DEFAULT_CAP=1 bash "$s/replay.sh" "$tmp/default-$cam" "$cam" grid
done
bash "$s/series.sh" "$tmp" before b2 after control
python3 -B "$s/tests/compare.py" "$tmp/replay"
echo 'ALL F8 CHECKS PASSED'
