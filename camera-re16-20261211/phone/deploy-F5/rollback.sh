#!/usr/bin/env bash
# F1–F5 rollback: previous vendor files from phone-backup, then reboot.
set -eu
D=$(cd "$(dirname "$0")" && pwd); A=(adb -s ${LUMIA:-<SERIAL>}); B=$D/phone-backup
"${A[@]}" wait-for-device
[ "$("${A[@]}" shell -n id -u)" = 0 ] || { "${A[@]}" root; sleep 3; "${A[@]}" wait-for-device; }
"${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
while read -r f; do
  if [ -e "$B/$f" ]; then "${A[@]}" push "$B/$f" "/$f" >/dev/null; else "${A[@]}" shell -n "rm -f /$f"; fi
done < "$D/files.txt"
"${A[@]}" shell -n 'chmod 755 /vendor/bin/talkman-*; chmod 644 /vendor/lib/*.so /vendor/lib/hw/camera.msm8992.so /vendor/etc/init/hw/init.talkman.camera.rc /vendor/etc/selinux/vendor_property_contexts /vendor/etc/selinux/precompiled_sepolicy /vendor/etc/selinux/vendor_sepolicy.cil; restorecon -R /vendor/lib /vendor/bin /vendor/etc/selinux /vendor/etc/init; sync'
"${A[@]}" reboot; echo "ROLLED BACK + REBOOTED"
