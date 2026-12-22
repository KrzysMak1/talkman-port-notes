#!/bin/bash
# Supplement only. The unmodified suites and their return codes remain in regress.sh.
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
export PYTHONDONTWRITEBYTECODE=1
unset PYTHONPATH
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
out=android-19/out/target/product/talkman
f3="$s/../F3-dng-pomiar"
f4="$s/../F4-isp-bpc-clarity"
f6="$s/../F6-lampa-awb"
n1="$s/../../neon-tuning/N1"
(cd "$s/orig/$out" && sha256sum -c "$f6/modules.sha256")
(cd "$f6/kit" && sha256sum -c "$f6/kit.sha256")
cmp "$s/orig/$out/vendor/lib/hw/camera.msm8992.so" "$f6/kit/vendor/lib/hw/camera.msm8992.so"
for name in vendor/lib/libtalkman_windows_awb.so vendor/bin/talkman-stock-awbd; do
    cmp "$s/orig/$out/$name" "$f6/kit/$name"
    grep -aFq 'persist.vendor.camera.talkman.re16.flashawb' "$out/$name"
done
test "$(find "$f6/kit" -type f | wc -l)" = 9
cmp "$f6/kit/data/vendor/camera/hill_btable.txt" "$s/../E7-full-flash/calib/btable-owner.txt"
echo 'PASS F6 pre-F7 pins, kit, flash gates in current modules'
# Accept only known published pins from the respective stages.
grep '  vendor/lib/hw/camera.msm8992.so$' "$s/modules.sha256" > "$tmp/pins"
grep '  vendor/lib/libtalkman_windows_gamma.so$' "$n1/modules.sha256" > "$tmp/gamma-before"
(cd "$s/orig/N1-final/$out" && sha256sum -c "$tmp/gamma-before")
grep '  vendor/lib/libtalkman_windows_gamma.so$' "$s/modules.sha256" >> "$tmp/pins"
test "$(wc -l < "$tmp/pins")" = 2
for old in "$f3" "$f4"; do
    awk 'NR==FNR{pin[$2]=$1;next} $2 in pin{$1=pin[$2];n++} {print $1"  "$2} END{if(n!=2) exit 1}' "$tmp/pins" "$old/modules.sha256" > "$tmp/current.sha256"
    (cd "$out" && sha256sum -c "$tmp/current.sha256")
    if [[ $old == "$f3" ]]; then
        bash -c "$(sed "s@\$s/modules.sha256@$tmp/current.sha256@" "$old/run-checks.sh")" "$old/run-checks.sh"
    fi
done
echo 'PASS F3 replay and F4 pins with F7 HAL and merged N1/F7 gamma'
