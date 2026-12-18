#!/usr/bin/env bash
# E8 (LUKA A4, hardware JPEG of the ARC render, v2: engine scaling, HAL releases the JPEG core after each job) deploy: backup from the phone -> push the differing vendor files ->
# chmod/restorecon -> verify SHA -> install the app (-r) -> reboot. The boot partition (E7 kernel) is NOT touched.
# Nothing changes in behaviour until persist.vendor.camera.talkman.re16.hwjpeg=1 (see PROCEDURA-TESTU.md).
# Phone: LUMIA=<serial> (default <SERIAL>). SKIP_APK=1 leaves the installed app alone.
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
echo "changed: ${#CH[@]}"; printf ' %s\n' "${CH[@]}"
if [ ${#CH[@]} -gt 0 ]; then
  "${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
  for f in "${CH[@]}"; do "${A[@]}" push "$D/new/$f" "/$f" >/dev/null; done
  "${A[@]}" shell -n 'chmod 755 /vendor/bin/talkman-*; chmod 644 /vendor/lib/libmmjpeg_interface.so /vendor/lib/hw/camera.msm8992.so /vendor/etc/selinux/precompiled_sepolicy /vendor/etc/selinux/vendor_sepolicy.cil; restorecon -R /vendor/lib /vendor/bin /vendor/etc/selinux; sync'
  for f in "${CH[@]}"; do l=$(sha256sum "$D/new/$f"|cut -c1-16); r=$("${A[@]}" shell -n sha256sum "/$f"|cut -c1-16); [ "$l" = "$r" ] && echo "ok $f" || { echo "MISMATCH $f"; exit 3; }; done
fi
if [ "${SKIP_APK:-0}" != 1 ]; then
  apk=$(ls "$D"/apk/*.apk | head -1); pkg=org.lineageos.lumiacamera
  old=$("${A[@]}" shell -n "pm path $pkg" | tr -d '\r' | sed -n '1s/^package://p')
  if [ -n "$old" ] && [ ! -e "$B/app-before.apk" ]; then "${A[@]}" pull "$old" "$B/app-before.apk" >/dev/null 2>&1 || true; fi
  "${A[@]}" install -r "$apk" | tail -1
  "${A[@]}" shell -n "dumpsys package $pkg | grep -m1 versionCode"
fi
"${A[@]}" reboot; echo REBOOTED
