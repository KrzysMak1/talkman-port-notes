#!/bin/bash
# Supplement only. No changes to prior scripts, kits, SHA files or original results.
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
unset PYTHONPATH PYTHONOPTIMIZE
export PYTHONDONTWRITEBYTECODE=1
ulimit -c 0
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
out=android-19/out/target/product/talkman
n1=$s/../../neon-tuning/N1
f6=$s/../F6-lampa-awb
f7=$s/../F7-kolor-heurystyki
# Run F4's delta test verbatim up to the archival F3 manifest comparison.
prior="$s/../F4-isp-bpc-clarity/test-prior.sh"
bash -c "$(sed '/^old=/,$d' "$prior")" "$prior"
(cd "$f6/kit" && sha256sum -c "$f6/kit.sha256")
(cd "$f7/orig/$out" && sha256sum -c "$f6/modules.sha256")
for name in vendor/lib/libtalkman_windows_awb.so vendor/bin/talkman-stock-awbd vendor/lib/hw/camera.msm8992.so; do
    cmp "$f7/orig/$out/$name" "$f6/kit/$name"
    if [[ $name != *camera.msm8992.so ]]; then grep -aFq re16.flashawb "$out/$name"; fi
done
test "$(find "$f6/kit" -type f | wc -l)" = 9
cmp "$f6/kit/data/vendor/camera/hill_btable.txt" "$s/../E7-full-flash/calib/btable-owner.txt"
sha256sum -c "$s/../F9-ois-redeye/modules.sha256"
# Only replace an archived hash with a later published value for that same path.
# Require precisely the expected number of differences per prior manifest.
cat "$n1/modules.sha256" "$f7/modules.sha256" "$s/modules.sha256" > "$tmp/pins"
for entry in F3-dng-pomiar:3 F4-isp-bpc-clarity:2 F5-cpp-role:16 F6-lampa-awb:2 F7-kolor-heurystyki:2 N1:1; do
    name=${entry%:*}
    count=${entry#*:}
    old="$s/../$name"
    if [[ $name == N1 ]]; then old=$n1; fi
    echo "$name changes=$count"
    awk -v expected="$count" 'NR==FNR{pin[$2]=$1;next} $2 in pin && pin[$2]!=$1 {n++;$1=pin[$2]} {print $1"  "$2} END{if(n!=expected)exit 1}' "$tmp/pins" "$old/modules.sha256" > "$tmp/current.sha256"
    (cd "$out" && sha256sum -c "$tmp/current.sha256")
    if [[ $name == F3-* || $name == F7-* ]]; then
        bash -c "$(sed "s@\$s/modules.sha256@$tmp/current.sha256@g" "$old/run-checks.sh")" "$old/run-checks.sh"
    fi
done
echo 'PASS compatibility supplement F2-F7, N1 and F9'
