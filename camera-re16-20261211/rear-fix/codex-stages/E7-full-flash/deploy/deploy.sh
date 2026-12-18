#!/usr/bin/env bash
# E7 (LUKA 29) deploy: backup from the phone -> push differing vendor files -> table -> boot.img (dd, with backup) -> verify SHA -> reboot.
# Nothing lights after this: all re16.* props stay at their defaults (hillflash=0).  Phone: LUMIA=<serial> (default <SERIAL>).
# The main boot.img (SHA 3a3aafc0...f172) is expected on the phone; otherwise set FORCE=1 knowingly.
set -eu
D=$(cd "$(dirname "$0")" && pwd); A=(adb -s ${LUMIA:-<SERIAL>}); B=$D/phone-backup
MAINBOOT=<SHA>
"${A[@]}" wait-for-device
[ "$("${A[@]}" shell -n id -u)" = 0 ] || { "${A[@]}" root; sleep 3; "${A[@]}" wait-for-device; }
BOOT=$("${A[@]}" shell -n readlink -f /dev/block/bootdevice/by-name/boot | tr -d '\r')
[ "$BOOT" = /dev/block/mmcblk0p37 ] || { echo "boot partition unexpected: $BOOT"; exit 2; }
mkdir -p "$B"; "${A[@]}" shell -n getprop | grep -E 'camera\.talkman|vendor\.camera' > "$B/props.txt" || true
if [ ! -e "$B/boot.img" ]; then
  "${A[@]}" exec-out "dd if=$BOOT bs=1M 2>/dev/null" > "$B/boot.img"
  [ -s "$B/boot.img" ] || { echo "empty boot backup"; rm -f "$B/boot.img"; exit 2; }
fi
bs=$(stat -c%s "$B/boot.img")
cur=$("${A[@]}" shell -n "dd if=$BOOT bs=1M 2>/dev/null | head -c $(stat -c%s "$D/../../../deploy-1212/new/boot.img") | sha256sum" | cut -d' ' -f1)
if [ "$cur" != "$MAINBOOT" ] && [ "${FORCE:-0}" != 1 ]; then echo "boot on the phone is not the main boot.img ($cur); FORCE=1 to continue"; exit 2; fi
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
  "${A[@]}" shell -n 'chmod 755 /vendor/bin/talkman-hill-setup.sh; chmod 644 /vendor/lib/*.so /vendor/lib/hw/*.so /vendor/etc/init/talkman-hill-flash.rc; restorecon -R /vendor/lib /vendor/bin /vendor/etc/init; sync'
  for f in "${CH[@]}"; do l=$(sha256sum "$D/new/$f"|cut -c1-16); r=$("${A[@]}" shell -n sha256sum "/$f"|cut -c1-16); [ "$l" = "$r" ] && echo "ok $f" || { echo "MISMATCH $f"; exit 3; }; done
fi
# B table of THIS unit (optional file; data of the owner's unit, not for publication)
if [ -e "$D/new/data/vendor/camera/hill_btable.txt" ]; then
  "${A[@]}" shell -n 'mkdir -p /data/vendor/camera'
  "${A[@]}" push "$D/new/data/vendor/camera/hill_btable.txt" /data/vendor/camera/hill_btable.txt >/dev/null
  "${A[@]}" shell -n 'chmod 600 /data/vendor/camera/hill_btable.txt; restorecon /data/vendor/camera/hill_btable.txt'
  l=$(sha256sum "$D/new/data/vendor/camera/hill_btable.txt"|cut -c1-16); r=$("${A[@]}" shell -n sha256sum /data/vendor/camera/hill_btable.txt|cut -c1-16)
  [ "$l" = "$r" ] && echo "ok table" || { echo "MISMATCH table"; exit 3; }
fi
# boot.img with the variant kernel; the backup of the previous partition content is $B/boot.img
"${A[@]}" push "$D/new/boot.img" /data/local/tmp/boot-new.img >/dev/null
"${A[@]}" shell -n "dd if=/data/local/tmp/boot-new.img of=$BOOT bs=1M conv=fsync && sync"
n=$(stat -c%s "$D/new/boot.img")
r=$("${A[@]}" shell -n "dd if=$BOOT bs=1M count=$(( (n+1048575)/1048576 )) 2>/dev/null | head -c $n | sha256sum" | cut -c1-16)
[ "$r" = "$(sha256sum "$D/new/boot.img" | cut -c1-16)" ] && echo "boot ok" || { echo "BOOT MISMATCH - restore with rollback.sh"; exit 4; }
"${A[@]}" shell -n 'rm -f /data/local/tmp/boot-new.img'
"${A[@]}" reboot; echo REBOOTED
