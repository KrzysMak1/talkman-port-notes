#!/usr/bin/env bash
# Wgrywa pakiet RE16 z 12.12: kopia z telefonu -> push różniących się plików -> boot.img (dd) -> reboot.
set -eu
D=$(cd "$(dirname "$0")" && pwd); A=(adb -s <SERIAL>); B=$D/phone-backup
"${A[@]}" wait-for-device
[ "$("${A[@]}" shell -n id -u)" = 0 ] || { "${A[@]}" root; sleep 3; "${A[@]}" wait-for-device; }
BOOT=$("${A[@]}" shell -n readlink -f /dev/block/bootdevice/by-name/boot | tr -d '\r')
[ "$BOOT" = /dev/block/mmcblk0p37 ] || { echo "boot partition unexpected: $BOOT"; exit 2; }
mkdir -p "$B"; "${A[@]}" shell -n getprop | grep -E 'camera\.talkman|vendor\.camera' > "$B/props.txt" || true
[ -e "$B/boot.img" ] || "${A[@]}" exec-out "dd if=$BOOT bs=1M 2>/dev/null" > "$B/boot.img"
CH=()
while read -r f; do
  l=$(sha256sum "$D/new/$f" | cut -c1-16); r=$("${A[@]}" shell -n "sha256sum /$f 2>/dev/null" | cut -c1-16)
  [ "$l" = "$r" ] && continue
  mkdir -p "$B/$(dirname "$f")"; [ -e "$B/$f" ] || "${A[@]}" pull "/$f" "$B/$f" >/dev/null 2>&1 || true
  CH+=("$f")
done < "$D/files.txt"
echo "changed: ${#CH[@]}"; printf ' %s\n' "${CH[@]}"
if [ ${#CH[@]} -gt 0 ]; then
  "${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
  for f in "${CH[@]}"; do "${A[@]}" push "$D/new/$f" "/$f" >/dev/null; done
  "${A[@]}" shell -n 'chmod 755 /vendor/bin/talkman-stock-*; chmod 644 /vendor/lib/*.so /vendor/lib/hw/*.so; restorecon -R /vendor/lib /vendor/bin /vendor/etc/selinux; sync'
  for f in "${CH[@]}"; do l=$(sha256sum "$D/new/$f"|cut -c1-16); r=$("${A[@]}" shell -n sha256sum "/$f"|cut -c1-16); [ "$l" = "$r" ] && echo "ok $f" || { echo "MISMATCH $f"; exit 3; }; done
fi
"${A[@]}" push "$D/new/boot.img" /data/local/tmp/boot-new.img >/dev/null
"${A[@]}" shell -n "dd if=/data/local/tmp/boot-new.img of=$BOOT bs=1M conv=fsync && sync"
r=$("${A[@]}" shell -n "dd if=$BOOT bs=1M count=$(( ($(stat -c%s "$D/new/boot.img")+1048575)/1048576 )) 2>/dev/null | head -c $(stat -c%s "$D/new/boot.img") | sha256sum" | cut -c1-16)
[ "$r" = "$(sha256sum "$D/new/boot.img" | cut -c1-16)" ] && echo "boot ok" || { echo "BOOT MISMATCH"; exit 4; }
"${A[@]}" reboot; echo REBOOTED
