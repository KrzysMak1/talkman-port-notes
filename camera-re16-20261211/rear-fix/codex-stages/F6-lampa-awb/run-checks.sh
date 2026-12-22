#!/bin/bash
# Host only. Read installed artifacts without invoking any Android build.
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
export PYTHONPATH="$PWD/camera-re16-20261211/.pylib:$PWD/windows-rear-camera-20261030/pythonlib:$PWD/local-resources/pythonlib"
export PYTHONDONTWRITEBYTECODE=1
unset PYTHONOPTIMIZE
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
a="$PWD/android-19/device/msft/talkman/camera/windows_awb"
k=android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash
out=android-19/out/target/product/talkman
flags=(-std=c11 -Wall -Wextra -Werror)
cc "${flags[@]}" -I"$a" "$s/tests/test-flash.c" -o "$tmp/test"
"$tmp/test"
sed -n '/^static int hill_read(/,/^static int enqueue(/{ /^static int enqueue(/!p; }' "$a/windows_awb_bridge.c" > "$tmp/bridge-part.h"
cc "${flags[@]}" -I"$a" -I"$tmp" "$s/tests/test-bridge.c" -o "$tmp/bridge"
(cd "$tmp" && ./bridge)
clang -target armv7-none-eabi -fuse-ld=lld -mthumb -Os -ffreestanding -I"$a" -nostdlib -Wl,-Ttext=0x2000000,-e,capture "$s/tests/pack.c" -o "$tmp/pack"
python3 "$s/tests/replay.py" "$tmp/pack"
sh -n "$s/collect.sh"
for script in build kit regress; do bash -n "$s/$script.sh"; done
python3 "$s/tests/test_meter.py"
python3 "$s/tests/auto.py" camera-re16-20261211/phone/scene-1213/R00-base.logcat.txt
cc "${flags[@]}" -I"$k" -fPIC -shared "$s/tests/lut.c" -o "$tmp/lut.so"
python3 "$s/tests/lut.py" "$tmp/lut.so"
if grep -E '^persist.vendor.camera.talkman.re16.flashawb=[^0]' "$a"/../../{system,vendor}.prop; then exit 1; fi
(cd "$out" && sha256sum -c "$s/modules.sha256")
while read -r hash path; do
    readelf -h "$out/$path" > "$tmp/elf"
    grep -Eq 'Machine: +ARM$' "$tmp/elf"
    grep -aFq 'persist.vendor.camera.talkman.re16.flashawb' "$out/$path"
    cmp "$out/$path" "$s/kit/$path"
done < "$s/modules.sha256"
(cd "$s/kit" && sha256sum -c "$s/kit.sha256")
test "$(find "$s/kit" -type f | wc -l)" = 9
cmp "$out/vendor/lib/hw/camera.msm8992.so" "$s/kit/vendor/lib/hw/camera.msm8992.so"
cmp "$s/kit/data/vendor/camera/hill_btable.txt" "$s/../E7-full-flash/calib/btable-owner.txt"
echo 'ALL F6 CHECKS PASSED'
