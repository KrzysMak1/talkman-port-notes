#!/usr/bin/env bash
# RE16: backup phone files + props, then push the new camera modules. Usage: deploy.sh backup|push|restore
set -eu
P=$(cd "$(dirname "$0")" && pwd)
OUT=$WORK/android-19/out/target/product/talkman
A=(adb -s <SERIAL>)
FILES=(vendor/lib/hw/camera.msm8992.so vendor/lib/libmmcamera_mot_imx230_longexp.so vendor/lib/libtalkman_sensor_ack.so
 vendor/lib/libtalkman_windows_af.so vendor/lib/libtalkman_windows_gamma.so vendor/lib/libtalkman_windows_color.so
 vendor/lib/libtalkman_windows_lsc.so vendor/bin/talkman-stock-afd vendor/bin/talkman-stock-awbd
 vendor/bin/talkman-stock-lscd vendor/etc/selinux/vendor_property_contexts)
case "$1" in
backup)
  B=$P/backup-pre-re16
  [ -e "$B/done" ] && { echo "backup exists, not overwriting"; exit 0; }
  "${A[@]}" shell -n getprop | grep -E 'camera\.talkman|vendor\.camera' > "$P/props-before.txt"
  for f in "${FILES[@]}"; do mkdir -p "$B/$(dirname "$f")"; "${A[@]}" pull "/$f" "$B/$f" >/dev/null; done
  touch "$B/done"; find "$B" -type f | wc -l; wc -l < "$P/props-before.txt" ;;
push|restore)
  SRC=$OUT; [ "$1" = restore ] && SRC=$P/backup-pre-re16
  "${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
  for f in "${FILES[@]}"; do "${A[@]}" push "$SRC/$f" "/$f" >/dev/null; done
  "${A[@]}" shell -n 'chmod 755 /vendor/bin/talkman-stock-afd /vendor/bin/talkman-stock-awbd /vendor/bin/talkman-stock-lscd; restorecon -R /vendor/lib/hw /vendor/lib /vendor/bin /vendor/etc/selinux; sync'
  for f in "${FILES[@]}"; do l=$(sha256sum "$SRC/$f" | cut -c1-10); r=$("${A[@]}" shell -n sha256sum "/$f" | cut -c1-10); [ "$l" = "$r" ] && echo "ok $f" || echo "MISMATCH $f"; done ;;
esac
