#!/usr/bin/env bash
# W1 rollback: disable W1/E7 opt-in knobs -> restore backed-up vendor files & remove newly added files ->
# chmod/chown/restorecon -> restore boot partition from phone-backup/boot.img -> restore app-before.apk -> reboot.
# Phone serial: LUMIA=<serial> (default <SERIAL>). Optional flags: SKIP_BOOT=1, SKIP_APK=1.
set -euo pipefail

D=$(cd "$(dirname "$0")" && pwd)
A=(adb -s "${LUMIA:-<SERIAL>}")
B="$D/phone-backup"
PKG="org.lineageos.lumiacamera"

echo "=== W1 rollback (device: ${LUMIA:-<SERIAL>}) ==="
"${A[@]}" wait-for-device
if [ "$("${A[@]}" shell -n id -u | tr -d '\r')" != "0" ]; then
  "${A[@]}" root
  sleep 3
  "${A[@]}" wait-for-device
fi

# 1. Safety: turn off opt-in W1/N5/N6/F9/N2/E7 knobs before restoring binaries & kernel
"${A[@]}" shell -n '
  for p in hillflash ois redeye nativemodes arcworker zsl arcwin1to1 flashawb yboost la40frame wbcap arcrawlsc arcframe3a abfoff colorconv demosaic chromaoff ltmwin cppdyn tnrwin; do
    setprop "persist.vendor.camera.talkman.re16.$p" 0 2>/dev/null || true
  done
  setprop vendor.camera.talkman.arcboost 0 2>/dev/null || true
  echo 0 > /sys/module/msm_flash/parameters/hill_stage 2>/dev/null || true
  echo 0 > /sys/module/msm_flash/parameters/hill_win_mode 2>/dev/null || true
  echo 0 > /sys/module/msm_actuator/parameters/talkman_eaca_ois_powerdown_standby 2>/dev/null || true
  echo 0 > /sys/module/msm_sensor/parameters/talkman_cci_ack_stamp 2>/dev/null || true
  echo 0 > /sys/class/leds/flash-torch/brightness 2>/dev/null || true
' || true

BOOT=$("${A[@]}" shell -n readlink -f /dev/block/bootdevice/by-name/boot | tr -d '\r')
[ "$BOOT" = "/dev/block/mmcblk0p37" ] || { echo "ERROR: unexpected boot partition: $BOOT"; exit 2; }
if [ "${SKIP_BOOT:-0}" != "1" ]; then
  [ -s "$B/boot.img" ] || { echo "ERROR: missing boot backup $B/boot.img"; exit 2; }
fi

# 2. Restore backed-up vendor files and remove ONLY newly added files recorded in new-files.txt
"${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
restored=0
while IFS= read -r f; do
  [ -n "$f" ] || continue
  if [ -e "$B/$f" ]; then
    "${A[@]}" push "$B/$f" "/$f" >/dev/null
    case "$f" in
      vendor/bin/*)
        "${A[@]}" shell -n "chown 0:2000 '/$f' && chmod 0755 '/$f'"
        ;;
      *)
        "${A[@]}" shell -n "chown 0:0 '/$f' && chmod 0644 '/$f'"
        ;;
    esac
    loc_sha=$(sha256sum "$B/$f" | cut -d' ' -f1)
    rem_sha=$("${A[@]}" shell -n "sha256sum '/$f'" | tr -d '\r' | cut -d' ' -f1)
    [ "$loc_sha" = "$rem_sha" ] || { echo "ERROR: rollback SHA mismatch /$f"; exit 3; }
    restored=$((restored + 1))
  fi
done < "$D/files.txt"
echo "restored vendor files: $restored"

removed=0
if [ -f "$B/new-files.txt" ]; then
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    "${A[@]}" shell -n "rm -f '/$f'"
    removed=$((removed + 1))
  done < "$B/new-files.txt"
fi
echo "removed new vendor files: $removed"

"${A[@]}" shell -n 'restorecon -R /vendor/bin /vendor/lib /vendor/etc/init /vendor/etc/selinux && sync'

# 3. Restore boot partition from phone-backup/boot.img
if [ "${SKIP_BOOT:-0}" != "1" ]; then
  boot_n=$(stat -c%s "$B/boot.img")
  boot_cnt=$(( (boot_n + 1048575) / 1048576 ))
  exp_sha=$(sha256sum "$B/boot.img" | cut -d' ' -f1)
  "${A[@]}" push "$B/boot.img" /data/local/tmp/boot-old.img >/dev/null
  "${A[@]}" shell -n "dd if=/data/local/tmp/boot-old.img of=$BOOT bs=1M conv=fsync && sync"
  rb_sha=$("${A[@]}" shell -n "dd if=$BOOT bs=1M count=$boot_cnt 2>/dev/null | head -c $boot_n | sha256sum" | tr -d '\r' | cut -d' ' -f1)
  "${A[@]}" shell -n 'rm -f /data/local/tmp/boot-old.img'
  if [ "$rb_sha" = "$exp_sha" ]; then
    echo "boot restored ok (${rb_sha:0:16}, $boot_n B)"
  else
    echo "ERROR: restored boot SHA mismatch ($rb_sha != $exp_sha)"
    exit 4
  fi
fi

# 4. Restore previous APK (allow version downgrade with -d)
if [ "${SKIP_APK:-0}" != "1" ] && [ -s "$B/app-before.apk" ]; then
  "${A[@]}" install -r -d "$B/app-before.apk"
  vc=$("${A[@]}" shell -n "dumpsys package $PKG | grep -m1 versionCode" | tr -d '\r' || true)
  echo "apk restored: $vc"
fi

"${A[@]}" reboot
echo "ROLLED BACK + REBOOTED"
