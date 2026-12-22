#!/usr/bin/env bash
# F1–F5 deploy (18.12): backup from the phone -> push differing vendor files -> chmod/restorecon -> verify SHA -> reboot. Boot partition and app untouched.
set -eu
D=$(cd "$(dirname "$0")" && pwd); A=(adb -s ${LUMIA:-<SERIAL>}); B=$D/phone-backup
"${A[@]}" wait-for-device
[ "$("${A[@]}" shell -n id -u)" = 0 ] || { "${A[@]}" root; sleep 3; "${A[@]}" wait-for-device; }
mkdir -p "$B"; "${A[@]}" shell -n getprop | grep -E 'camera\.talkman|vendor\.camera' > "$B/props.txt" || true
CH=()
while read -r f; do
  l=$(sha256sum "$D/new/$f" | cut -c1-16); r=$("${A[@]}" shell -n "sha256sum /$f 2>/dev/null" | cut -c1-16)
  [ "$l" = "$r" ] && continue
  mkdir -p "$B/$(dirname "$f")"; [ -e "$B/$f" ] || "${A[@]}" pull "/$f" "$B/$f" >/dev/null 2>&1 || true
  CH+=("$f")
done < "$D/files.txt"
for f in "${CH[@]}"; do [ -s "$B/$f" ] || { echo "BACKUP MISSING $f"; exit 4; }; done
echo "changed: ${#CH[@]}"; printf ' %s\n' "${CH[@]}"
if [ ${#CH[@]} -gt 0 ]; then
  "${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
  for f in "${CH[@]}"; do "${A[@]}" push "$D/new/$f" "/$f" >/dev/null; done
  "${A[@]}" shell -n 'chmod 755 /vendor/bin/talkman-*; chmod 644 /vendor/lib/*.so /vendor/lib/hw/camera.msm8992.so /vendor/etc/init/hw/init.talkman.camera.rc /vendor/etc/selinux/vendor_property_contexts /vendor/etc/selinux/precompiled_sepolicy /vendor/etc/selinux/vendor_sepolicy.cil; restorecon -R /vendor/lib /vendor/bin /vendor/etc/selinux /vendor/etc/init; sync'
  for f in "${CH[@]}"; do l=$(sha256sum "$D/new/$f"|cut -c1-16); r=$("${A[@]}" shell -n sha256sum "/$f"|cut -c1-16); [ "$l" = "$r" ] && echo "ok $f" || { echo "MISMATCH $f"; exit 3; }; done
fi
"${A[@]}" reboot; echo REBOOTED
