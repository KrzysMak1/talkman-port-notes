#!/bin/bash
set -euo pipefail
D=$(cd "$(dirname "$0")" && pwd)
cd "$D/../../../.."
exec 9>"$PWD/.android-build.lock"
flock 9
export LC_ALL=C.UTF-8 PYTHONDONTWRITEBYTECODE=1 ASAN_OPTIONS=detect_leaks=0
E=$D/../E7-full-flash
R=$D/../..
K=android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash
V=android-19/device/msft/talkman
B=$D/build
for script in "$D"/*.sh "$D"/{scripts,tests,deploy/*}/*.sh; do bash -n "$script"; done
sh -n "$D/deploy/vendor/new/vendor/bin/talkman-hill-setup.sh"
(
  source "$D/../E6c-flash-emu/scripts/env.sh"
  python3 "$D/tests/windows.py"
  python3 "$E/tests/test_btable.py"
)
bash "$D/tests/host.sh"
gcc -no-pie -std=gnu99 -Wall -Wextra -Werror -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=undefined -I"$K" -o "$B/core" "$E/tests/hill_win_test.c"
"$B/core" "$E/tests/budget-vectors.txt"
g++ -std=c++14 -Wall -Wextra -Werror -O1 -I"$V/camera/QCamera2/util" -o "$B/hal" "$E/tests/flash_logic_test.cpp" -lm
"$B/hal"
sed 's/^gcc /gcc -no-pie /' "$E/tests/run-nvm-regress.sh" >"$D/tests/.nvm.sh"
trap 'rm -f "$D/tests/.nvm.sh"' EXIT
bash "$D/tests/.nvm.sh"
(cd "$D"; sha256sum -c SHA256SUMS)
for part in boot vendor; do (cd "$D/deploy/$part/new"; sha256sum -c ../new.sha256); done
for f in hill.c hill_win.c; do
 test "$B/kernel-hill/drivers/media/platform/msm/camera_v2/sensor/flash/${f%.c}.o" -nt "$K/$f"
done
cmp "$B/w7/ramdisk" "$B/l1/ramdisk"
cmp "$B/l1/kernel" "$B/kernel-hill/arch/arm64/boot/Image.gz-dtb"
cmp "$B/control.img" "$D/../W7-latki-pending/deploy/new/boot.img"
cmp "$D/deploy/vendor/new/vendor/bin/talkman-hill-setup.sh" "$V/camera/sensors/hill_flash/talkman-hill-setup.sh"
cmp "$D/deploy/vendor/new/vendor/ueventd.rc" "$V/rootdir/etc/ueventd.talkman.rc"
grep -Eq '^/sys/class/leds/flash-torch +brightness +0660 +system +camera$' "$D/deploy/vendor/new/vendor/ueventd.rc"
python3 "$D/tests/permissions.py" "$D/deploy/vendor/new/vendor/bin/talkman-hill-setup.sh"
python3 "$D/tests/transport.py"
for t in codex-p2 neon-p3 front-colour-start; do
 echo "Regresja $t"
 bash "$R/$t/run-checks.sh" >"$D/logs/$t.log" 2>&1 || { tail -30 "$D/logs/$t.log"; exit 1; }
 tail -2 "$D/logs/$t.log"
done
echo 'PASS L1 offline'
