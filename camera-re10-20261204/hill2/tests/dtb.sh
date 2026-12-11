#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
K=android-19/kernel/mmo/msm8994
C=$K/arch/arm64/boot/dts/mmo/compat
mkdir -p "$D/build"
test "$(sha256sum "$C/talkman-camera-duke.dtb" | cut -d' ' -f1)" = \
    bb6122e18049da843e2209ef6dfd2794bf6db4009e056d8638b5f55a4cdb9b4f
sh "$D/src/$C/make-talkman-hill-dtb.sh" "$C/talkman-camera-duke.dtb" "$D/build/hill.dtb"
flash=/soc/qcom,camera-flash
rear=/soc/qcom,cci@fda0c000/qcom,camera@0
test "$(fdtget "$D/build/hill.dtb" "$flash" compatible)" = mmo,talkman-hill-flash
test "$(fdtget -t x "$D/build/hill.dtb" "$flash" qcom,cci-master)" = 0
for prop in qcom,flash-source qcom,torch-source qcom,switch-source; do
    test "$(fdtget -tx "$D/build/hill.dtb" "$flash" "$prop")" = \
         "$(fdtget -tx "$C/talkman-camera-duke.dtb" "$flash" "$prop")"
done
test "$(fdtget -t x "$D/build/hill.dtb" "$flash" mmo,hill-enable-gpio)" = \
    "$(fdtget -t x "$C/talkman-camera-duke.dtb" /leds/flashlight gpios)"
test "$(fdtget -t x "$D/build/hill.dtb" "$rear" qcom,led-flash-src)" = \
    "$(fdtget -t x "$D/build/hill.dtb" "$flash" phandle)"
if fdtget -p "$D/build/hill.dtb" /leds/flashlight >/dev/null 2>&1; then
    echo "GPIO owner gpio-leds survives"
    exit 1
fi
dtc -q -s -I dtb -O dts "$C/talkman-camera-duke.dtb" > "$D/build/v21-normalized.dts"
dtc -q -s -I dtb -O dts "$D/build/hill.dtb" > "$D/build/hill-normalized.dts"
diff -u --label v21 --label hill "$D/build/v21-normalized.dts" "$D/build/hill-normalized.dts" || test "$?" = 1
printf 'PASS pinned v21 DTB, rear flash phandle and exclusive GPIO12\n'
