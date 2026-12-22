#!/usr/bin/env bash
# W2 mini-deploy (Lumia 950 talkman, LineageOS 19.1): ONLY two vendor files, no boot, no APK, no props.
#   vendor/lib/hw/camera.msm8992.so  (HAL3: MemAvailable fallback for kernel 3.10 + RE16_ZSL_SESSION log)
#   vendor/bin/talkman-icarosd       (daemon: MemAvailable fallback for the persistent ARC worker gate)
# Flow: connect (IP:port serial ok) -> root (reconnects after adbd restart) -> precondition (phone has W1 versions)
#       -> backup from phone (+ SHA record) -> stop camera services -> remount /vendor -> push to tmp name + mv
#       -> chown/chmod/restorecon -> verify SHA -> start services (MODE=restart, default) or reboot (MODE=reboot)
#       -> health check.
# Phone: LUMIA=<PHONE-IP>:5555 (default) or any adb serial.  MODE=restart|reboot.  FORCE=1 skips the W1-baseline check.
# Re-runnable: files already identical on the phone are skipped; an existing phone-backup/ is never overwritten
# (it holds the first, pre-W2 copy that rollback.sh restores).
set -euo pipefail

D=$(cd "$(dirname "$0")" && pwd)
SERIAL="${LUMIA:-<PHONE-IP>:5555}"
A=(adb -s "$SERIAL")
B="$D/phone-backup"
MODE="${MODE:-restart}"
# SHA-256 of the W1 builds that must currently be on the phone (W1-paczka-wdrozenia/deploy/new.sha256)
W1_HAL_SHA=74a4e498ca130aed6728ec5a6598b0fbae801af53a5ad4073ee98eb0e2b00852
W1_ICAROSD_SHA=ee1ef21236d947b837d749ddff6c40001740c5e8abbc0edbc391555209895bb3

case "$MODE" in restart|reboot) ;; *) echo "ERROR: MODE must be restart or reboot"; exit 2 ;; esac
echo "=== W2 deploy (device: $SERIAL, mode: $MODE) ==="

connect_dev() {
  case "$SERIAL" in *:*) adb connect "$SERIAL" >/dev/null 2>&1 || true ;; esac
}
wait_dev() {
  local i
  for i in $(seq 1 40); do
    connect_dev
    if [ "$("${A[@]}" get-state 2>/dev/null | tr -d '\r')" = "device" ]; then return 0; fi
    sleep 2
  done
  echo "ERROR: device $SERIAL not reachable"; return 1
}
ensure_root() {
  wait_dev
  if [ "$("${A[@]}" shell -n id -u | tr -d '\r')" != "0" ]; then
    "${A[@]}" root >/dev/null 2>&1 || true
    sleep 3
    wait_dev   # over TCP adbd restarts and the transport drops: reconnect
    [ "$("${A[@]}" shell -n id -u | tr -d '\r')" = "0" ] || { echo "ERROR: adb root failed"; exit 2; }
  fi
}
rsha() { "${A[@]}" shell -n "sha256sum '/$1' 2>/dev/null" | tr -d '\r' | cut -d' ' -f1 || true; }

ensure_root
mkdir -p "$B"
"${A[@]}" shell -n getprop | grep -E 'camera\.talkman|vendor\.camera' > "$B/props-before-$(date +%H%M%S).txt" || true

# 1. Local integrity of the package
(cd "$D/new" && sha256sum -c "$D/new.sha256" >/dev/null) || { echo "ERROR: package SHA mismatch (new.sha256)"; exit 2; }

# 2. Precondition: the phone must carry the W1 builds (otherwise rollback target is unknown)
if [ "${FORCE:-0}" != "1" ]; then
  hal_now=$(rsha vendor/lib/hw/camera.msm8992.so); icd_now=$(rsha vendor/bin/talkman-icarosd)
  new_hal=$(sha256sum "$D/new/vendor/lib/hw/camera.msm8992.so" | cut -d' ' -f1)
  new_icd=$(sha256sum "$D/new/vendor/bin/talkman-icarosd" | cut -d' ' -f1)
  if [ "$hal_now" != "$W1_HAL_SHA" ] && [ "$hal_now" != "$new_hal" ]; then
    echo "ERROR: camera.msm8992.so on phone is not the W1 build ($hal_now); FORCE=1 to continue"; exit 2
  fi
  if [ "$icd_now" != "$W1_ICAROSD_SHA" ] && [ "$icd_now" != "$new_icd" ]; then
    echo "ERROR: talkman-icarosd on phone is not the W1 build ($icd_now); FORCE=1 to continue"; exit 2
  fi
  echo "baseline ok (W1 builds on phone or W2 already present)"
fi

# 3. Which files differ; back up every existing one first (never overwrite an existing backup)
CH=()
while IFS= read -r f; do
  [ -n "$f" ] || continue
  loc_sha=$(sha256sum "$D/new/$f" | cut -d' ' -f1)
  rem_sha=$(rsha "$f")
  [ "$loc_sha" = "$rem_sha" ] && { echo "unchanged $f"; continue; }
  if [ -n "$rem_sha" ]; then
    mkdir -p "$B/$(dirname "$f")"
    if [ ! -s "$B/$f" ]; then
      "${A[@]}" pull "/$f" "$B/$f" >/dev/null 2>&1 || true
      [ -s "$B/$f" ] || { echo "ERROR: BACKUP MISSING for /$f"; exit 4; }
      [ "$(sha256sum "$B/$f" | cut -d' ' -f1)" = "$rem_sha" ] || { rm -f "$B/$f"; echo "ERROR: backup SHA differs from phone for /$f"; exit 4; }
      echo "$rem_sha  $f" >> "$B/backup.sha256"
    fi
    saved=$(sha256sum "$B/$f" | cut -d' ' -f1)
    grep -Fxq "$saved  $f" "$B/backup.sha256" || { echo "ERROR: unverified backup /$f"; exit 4; }
  else
    echo "ERROR: missing remote SHA /$f"; exit 4
  fi
  CH+=("$f")
done < "$D/files.txt"

echo "vendor files to push: ${#CH[@]}"
if [ "${#CH[@]}" -gt 0 ]; then
  printf '  %s\n' "${CH[@]}"
arc_before=$("${A[@]}" shell -n 'getprop init.svc.talkman-icarosd' | tr -d '\r')
# Preserve the original transport error, including failures before rename.
recover() {
  local rc=$? file
  trap - EXIT
  if (( rc != 0 )); then
    while read -r file; do
      "${A[@]}" shell -n "rm -f '/$file.w2tmp'" || echo "cleanup failed: $file" >&2
    done < "$D/files.txt"
    if [[ $MODE == restart ]]; then
      "${A[@]}" shell -n 'start camera-provider-2-4; start cameraserver' || echo "restart failed" >&2
      if [[ $arc_before == running ]]; then "${A[@]}" shell -n 'start talkman-icarosd' || true; fi
    fi
  fi
  exit "$rc"
}
trap recover EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
  # 4. Stop users of the files BEFORE replacing them (the HAL .so is mmap'ed by the camera provider)
  if [ "$MODE" = "restart" ]; then
    "${A[@]}" shell -n 'stop cameraserver; stop camera-provider-2-4; stop talkman-icarosd' || true
    sleep 2
  fi
  "${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
  for f in "${CH[@]}"; do
    "${A[@]}" shell -n "mkdir -p '/$(dirname "$f")'"
    "${A[@]}" push "$D/new/$f" "/$f.w2tmp" >/dev/null
    tmp_sha=$("${A[@]}" shell -n "sha256sum '/$f.w2tmp'" | tr -d '\r' | cut -d' ' -f1)
    [[ $tmp_sha == "$(sha256sum "$D/new/$f" | cut -d' ' -f1)" ]] || { echo "ERROR: SHA MISMATCH tmp /$f"; exit 3; }
    case "$f" in
      vendor/bin/*) "${A[@]}" shell -n "chown 0:2000 '/$f.w2tmp' && chmod 0755 '/$f.w2tmp'" ;;
      *)            "${A[@]}" shell -n "chown 0:0 '/$f.w2tmp' && chmod 0644 '/$f.w2tmp'" ;;
    esac
    "${A[@]}" shell -n "mv -f '/$f.w2tmp' '/$f'"
  done
  "${A[@]}" shell -n 'restorecon -R /vendor/bin /vendor/lib && sync'
  for f in "${CH[@]}"; do
    loc_sha=$(sha256sum "$D/new/$f" | cut -d' ' -f1)
    rem_sha=$(rsha "$f")
    if [ "$loc_sha" = "$rem_sha" ]; then echo "ok $f (${loc_sha:0:16})"
    else echo "ERROR: SHA MISMATCH /$f (local=$loc_sha phone=$rem_sha) - run rollback.sh"; exit 3; fi
  done
fi

# 5. Bring the camera stack back
if [ "$MODE" = "reboot" ]; then
  "${A[@]}" reboot
  echo "REBOOTED (wait ~1.5 min, then reconnect adb)"
  exit 0
fi
"${A[@]}" shell -n 'start camera-provider-2-4; start cameraserver'
if [ "$("${A[@]}" shell -n getprop persist.camera.talkman.windowsarc | tr -d '\r')" = "1" ]; then
  "${A[@]}" shell -n 'start talkman-icarosd' || true
fi
sleep 5
bad=0
for svc in camera-provider-2-4 cameraserver; do
  st=$("${A[@]}" shell -n "getprop init.svc.$svc" | tr -d '\r')
  echo "init.svc.$svc=$st"; [ "$st" = "running" ] || bad=1
done
if [ "$("${A[@]}" shell -n getprop persist.camera.talkman.windowsarc | tr -d '\r')" = "1" ]; then
  st=$("${A[@]}" shell -n "getprop init.svc.talkman-icarosd" | tr -d '\r'); echo "init.svc.talkman-icarosd=$st"
  [ "$st" = "running" ] || bad=1
fi
if [ "$bad" != "0" ]; then
  echo "WARNING: a camera service is not running -> repeat with MODE=reboot (or rollback.sh)"; exit 6
fi
echo "W2 DEPLOYED (services restarted). Open the camera once; first open may need a second try."
