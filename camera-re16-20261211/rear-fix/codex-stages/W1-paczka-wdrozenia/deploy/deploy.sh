#!/usr/bin/env bash
# W1 full offline-work deploy (Lumia 950 talkman, LineageOS 19.1):
#   root -> backup (props, differing vendor files, boot partition, current APK) ->
#   remount /vendor -> push differing vendor files -> chmod/chown/restorecon ->
#   verify SHA-256 -> dd boot.img (with mmcblk0p37 + E7 SHA check) -> verify boot ->
#   install -r APK 9664 -> reboot.
#
# All new re16.* props and kernel params remain at their default (0).
# Phone serial: LUMIA=<serial> (default <SERIAL>).
# Expected boot on phone: E7 boot-hill-full.img (SHA 072a831e...45c02); otherwise set FORCE=1 knowingly.
# Optional flags: SKIP_BOOT=1, SKIP_APK=1.
set -euo pipefail

D=$(cd "$(dirname "$0")" && pwd)
A=(adb -s "${LUMIA:-<SERIAL>}")
B="$D/phone-backup"
PKG="org.lineageos.lumiacamera"
APK="$D/apk/Aparat-Lumia-9664-w1.apk"
BOOT_IMG="$D/new/boot.img"

E7_BOOT_SHA="<SHA>"
E7_BOOT_BYTES=10375168
W1_BOOT_SHA="<SHA>"
BOOT_PART_MAX=35651584

echo "=== W1 deploy (device: ${LUMIA:-<SERIAL>}) ==="
"${A[@]}" wait-for-device
if [ "$("${A[@]}" shell -n id -u | tr -d '\r')" != "0" ]; then
  "${A[@]}" root
  sleep 3
  "${A[@]}" wait-for-device
fi

BOOT=$("${A[@]}" shell -n readlink -f /dev/block/bootdevice/by-name/boot | tr -d '\r')
[ "$BOOT" = "/dev/block/mmcblk0p37" ] || { echo "ERROR: unexpected boot partition: $BOOT"; exit 2; }

mkdir -p "$B"
"${A[@]}" shell -n getprop | grep -E 'camera\.talkman|vendor\.camera' > "$B/props.txt" || true

# 1. Backup current boot partition & verify expected E7 baseline before touching anything
if [ ! -s "$B/boot.img" ]; then
  echo "Backing up $BOOT -> $B/boot.img ..."
  "${A[@]}" exec-out "dd if=$BOOT bs=1M 2>/dev/null" > "$B/boot.img"
  [ -s "$B/boot.img" ] || { echo "ERROR: empty boot backup"; rm -f "$B/boot.img"; exit 2; }
fi

if [ "${SKIP_BOOT:-0}" != "1" ]; then
  boot_n=$(stat -c%s "$BOOT_IMG")
  [ "$boot_n" -le "$BOOT_PART_MAX" ] || { echo "ERROR: boot.img ($boot_n B) exceeds partition ($BOOT_PART_MAX B)"; exit 2; }
  loc_boot_sha=$(sha256sum "$BOOT_IMG" | cut -d' ' -f1)
  [ "$loc_boot_sha" = "$W1_BOOT_SHA" ] || { echo "ERROR: local boot.img SHA mismatch ($loc_boot_sha != $W1_BOOT_SHA)"; exit 2; }
  e7_cnt=$(( (E7_BOOT_BYTES + 1048575) / 1048576 ))
  cur_boot=$("${A[@]}" shell -n "dd if=$BOOT bs=1M count=$e7_cnt 2>/dev/null | head -c $E7_BOOT_BYTES | sha256sum" | tr -d '\r' | cut -d' ' -f1)
  if [ "$cur_boot" != "$E7_BOOT_SHA" ] && [ "${FORCE:-0}" != "1" ]; then
    echo "ERROR: boot on phone is not E7 ($cur_boot != $E7_BOOT_SHA); set FORCE=1 to continue"
    exit 2
  fi
  echo "boot baseline ok: $cur_boot"
fi

# 2. Identify differing / new vendor files and back up every existing file before overwriting
CH=()
while IFS= read -r f; do
  [ -n "$f" ] || continue
  loc_sha=$(sha256sum "$D/new/$f" | cut -d' ' -f1)
  rem_sha=$("${A[@]}" shell -n "sha256sum '/$f' 2>/dev/null" | tr -d '\r' | cut -d' ' -f1 || true)
  if [ "$loc_sha" = "$rem_sha" ]; then
    continue
  fi
  exists=$("${A[@]}" shell -n "test -e '/$f' && echo Y || echo N" | tr -d '\r')
  if [ "$exists" = "Y" ]; then
    mkdir -p "$B/$(dirname "$f")"
    if [ ! -e "$B/$f" ]; then
      "${A[@]}" pull "/$f" "$B/$f" >/dev/null 2>&1 || true
    fi
    [ -s "$B/$f" ] || { echo "ERROR: BACKUP MISSING for existing file /$f"; exit 4; }
  else
    touch "$B/new-files.txt"
    grep -Fqx "$f" "$B/new-files.txt" || echo "$f" >> "$B/new-files.txt"
  fi
  CH+=("$f")
done < "$D/files.txt"

echo "vendor files to push: ${#CH[@]}"
if [ "${#CH[@]}" -gt 0 ]; then
  printf '  %s\n' "${CH[@]}"
  "${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
  for f in "${CH[@]}"; do
    "${A[@]}" shell -n "mkdir -p '/$(dirname "$f")'"
    "${A[@]}" push "$D/new/$f" "/$f" >/dev/null
    case "$f" in
      vendor/bin/*)
        "${A[@]}" shell -n "chown 0:2000 '/$f' && chmod 0755 '/$f'"
        ;;
      *)
        "${A[@]}" shell -n "chown 0:0 '/$f' && chmod 0644 '/$f'"
        ;;
    esac
  done
  "${A[@]}" shell -n 'restorecon -R /vendor/bin /vendor/lib /vendor/etc/init /vendor/etc/selinux && sync'

  for f in "${CH[@]}"; do
    loc_sha=$(sha256sum "$D/new/$f" | cut -d' ' -f1)
    rem_sha=$("${A[@]}" shell -n "sha256sum '/$f'" | tr -d '\r' | cut -d' ' -f1)
    if [ "$loc_sha" = "$rem_sha" ]; then
      echo "ok $f (${loc_sha:0:16})"
    else
      echo "ERROR: SHA MISMATCH /$f (local=$loc_sha phone=$rem_sha)"
      exit 3
    fi
  done
fi

# 3. Flash new W1 boot.img and verify readback SHA-256
if [ "${SKIP_BOOT:-0}" != "1" ]; then
  boot_n=$(stat -c%s "$BOOT_IMG")
  boot_cnt=$(( (boot_n + 1048575) / 1048576 ))
  "${A[@]}" push "$BOOT_IMG" /data/local/tmp/boot-new.img >/dev/null
  "${A[@]}" shell -n "dd if=/data/local/tmp/boot-new.img of=$BOOT bs=1M conv=fsync && sync"
  rb_sha=$("${A[@]}" shell -n "dd if=$BOOT bs=1M count=$boot_cnt 2>/dev/null | head -c $boot_n | sha256sum" | tr -d '\r' | cut -d' ' -f1)
  "${A[@]}" shell -n 'rm -f /data/local/tmp/boot-new.img'
  if [ "$rb_sha" = "$W1_BOOT_SHA" ]; then
    echo "boot ok (${rb_sha:0:16}, $boot_n B)"
  else
    echo "ERROR: BOOT MISMATCH (got $rb_sha, expected $W1_BOOT_SHA) - run rollback.sh before reboot!"
    exit 4
  fi
fi

# 4. Install APK 9664 (keeping backup of previous APK)
if [ "${SKIP_APK:-0}" != "1" ]; then
  [ -s "$APK" ] || { echo "ERROR: APK missing: $APK"; exit 5; }
  old_apk=$("${A[@]}" shell -n "pm path $PKG" | tr -d '\r' | sed -n '1s/^package://p' || true)
  if [ -n "$old_apk" ] && [ ! -s "$B/app-before.apk" ]; then
    "${A[@]}" pull "$old_apk" "$B/app-before.apk" >/dev/null 2>&1 || true
    [ -s "$B/app-before.apk" ] || { echo "ERROR: failed to back up $old_apk"; exit 5; }
  fi
  "${A[@]}" install -r "$APK"
  vc=$("${A[@]}" shell -n "dumpsys package $PKG | grep -m1 versionCode" | tr -d '\r')
  echo "apk: $vc"
  echo "$vc" | grep -q 'versionCode=9664' || { echo "ERROR: expected versionCode=9664, got: $vc"; exit 5; }
fi

"${A[@]}" reboot
echo "REBOOTED"
