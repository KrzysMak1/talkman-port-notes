#!/usr/bin/env bash
# E8 rollback: hwjpeg off, previous vendor files from phone-backup (talkman-hwjpeg did not exist before: removed),
# previous app (phone-backup/app-before.apk, if it was saved). The boot partition was never changed by E8.
set -eu
D=$(cd "$(dirname "$0")" && pwd); A=(adb -s ${LUMIA:-<SERIAL>}); B=$D/phone-backup
"${A[@]}" wait-for-device
[ "$("${A[@]}" shell -n id -u)" = 0 ] || { "${A[@]}" root; sleep 3; "${A[@]}" wait-for-device; }
"${A[@]}" shell -n 'setprop persist.vendor.camera.talkman.re16.hwjpeg 0' || true
"${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
while read -r f; do
  if [ -e "$B/$f" ]; then "${A[@]}" push "$B/$f" "/$f" >/dev/null; else "${A[@]}" shell -n "rm -f /$f"; fi
done < "$D/files.txt"
"${A[@]}" shell -n 'chmod 755 /vendor/bin/talkman-*; chmod 644 /vendor/lib/libmmjpeg_interface.so /vendor/lib/hw/camera.msm8992.so /vendor/etc/selinux/precompiled_sepolicy /vendor/etc/selinux/vendor_sepolicy.cil; restorecon -R /vendor/lib /vendor/bin /vendor/etc/selinux; rm -f /data/vendor/camera/mm_jpeg_hw.lock; sync'
if [ -s "$B/app-before.apk" ]; then "${A[@]}" install -r -d "$B/app-before.apk" | tail -1; fi
"${A[@]}" reboot; echo "ROLLED BACK + REBOOTED"
