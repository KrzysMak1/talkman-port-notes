#!/usr/bin/env bash
# E7 rollback: previous boot partition (from phone-backup), previous vendor files, props off, new files removed.
set -eu
D=$(cd "$(dirname "$0")" && pwd); A=(adb -s ${LUMIA:-<SERIAL>}); B=$D/phone-backup
"${A[@]}" wait-for-device
[ "$("${A[@]}" shell -n id -u)" = 0 ] || { "${A[@]}" root; sleep 3; "${A[@]}" wait-for-device; }
"${A[@]}" shell -n 'setprop persist.vendor.camera.talkman.re16.hillflash 0; echo 0 > /sys/module/msm_flash/parameters/hill_stage 2>/dev/null; echo 0 > /sys/module/msm_flash/parameters/hill_win_mode 2>/dev/null; echo 0 > /sys/class/leds/flash-torch/brightness 2>/dev/null' || true
BOOT=$("${A[@]}" shell -n readlink -f /dev/block/bootdevice/by-name/boot | tr -d '\r'); [ "$BOOT" = /dev/block/mmcblk0p37 ] || exit 2
[ -s "$B/boot.img" ] || { echo "no boot backup"; exit 2; }
"${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
while read -r f; do
  if [ -e "$B/$f" ]; then "${A[@]}" push "$B/$f" "/$f" >/dev/null; else "${A[@]}" shell -n "rm -f /$f"; fi
done < "$D/files.txt"
"${A[@]}" shell -n 'chmod 644 /vendor/lib/*.so /vendor/lib/hw/*.so; restorecon -R /vendor/lib /vendor/bin /vendor/etc/init; rm -f /data/vendor/camera/hill_btable.txt; sync'
"${A[@]}" push "$B/boot.img" /data/local/tmp/boot-old.img >/dev/null
"${A[@]}" shell -n "dd if=/data/local/tmp/boot-old.img of=$BOOT bs=1M conv=fsync && sync"
"${A[@]}" shell -n 'rm -f /data/local/tmp/boot-old.img'
"${A[@]}" reboot; echo "ROLLED BACK + REBOOTED"
