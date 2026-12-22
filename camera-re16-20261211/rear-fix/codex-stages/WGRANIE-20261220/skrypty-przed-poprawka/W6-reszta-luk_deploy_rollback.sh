#!/usr/bin/env bash
# W6 HAL, sensor ACK and ARC daemon. Install after W2 and W3. Keep the original phone-backup.
set -euo pipefail

D=$(cd "$(dirname "$0")" && pwd)
SERIAL="${LUMIA:-<PHONE-IP>:5555}"
A=(adb -s "$SERIAL")
B="$D/phone-backup"
MODE="${MODE:-restart}"
case "$MODE" in restart|reboot) ;; *) echo "ERROR: MODE must be restart or reboot"; exit 2 ;; esac
echo "=== W6 rollback (device: $SERIAL, mode: $MODE) ==="

connect_dev() { case "$SERIAL" in *:*) adb connect "$SERIAL" >/dev/null 2>&1 || true ;; esac; }
wait_dev() {
  local i
  for i in $(seq 1 40); do
    connect_dev
    if [ "$("${A[@]}" get-state 2>/dev/null | tr -d '\r')" = "device" ]; then return 0; fi
    sleep 2
  done
  echo "ERROR: device $SERIAL not reachable"; return 1
}
wait_dev
if [ "$("${A[@]}" shell -n id -u | tr -d '\r')" != "0" ]; then
  "${A[@]}" root >/dev/null 2>&1 || true
  sleep 3
  wait_dev
  [ "$("${A[@]}" shell -n id -u | tr -d '\r')" = "0" ] || { echo "ERROR: adb root failed"; exit 2; }
fi

# Every file in files.txt that has a backup is restored; refuse if none (nothing to roll back to).
n=0
while IFS= read -r f; do [ -n "$f" ] && [ -s "$B/$f" ] && n=$((n + 1)); done < "$D/files.txt"
[ "$n" -gt 0 ] || { echo "ERROR: no backups in $B (deploy.sh never replaced anything)"; exit 2; }

(cd "$B" && sha256sum -c backup.sha256)
# A stale backup must never silently downgrade a later release.
while read -r file; do
  [[ -s "$B/$file" ]] || continue
  saved=$(sha256sum "$B/$file" | cut -d' ' -f1)
  grep -Fxq "$saved  $file" "$B/backup.sha256" || { echo "ERROR: unverified backup /$file"; exit 4; }
  current=$("${A[@]}" shell -n "sha256sum '/$file'" | tr -d '\r' | cut -d' ' -f1)
  if [[ "$current" != "$(sha256sum "$D/new/$file" | cut -d' ' -f1)" &&
        "$current" != "$saved" ]]; then
    echo "ERROR: unexpected rollback base /$file"; exit 2
  fi
done < "$D/files.txt"
arc_before=$("${A[@]}" shell -n 'getprop init.svc.talkman-icarosd' | tr -d '\r')
resume_arc() {
  if [[ $arc_before == running ]]; then "${A[@]}" shell -n 'start talkman-icarosd'; fi
}
# Preserve the original transport error, including failures before rename.
recover() {
  local rc=$? file
  trap - EXIT
  if (( rc != 0 )); then
    while read -r file; do
      "${A[@]}" shell -n "rm -f '/$file.w6tmp'" || echo "cleanup failed: $file" >&2
    done < "$D/files.txt"
    if [[ $MODE == restart ]]; then
      "${A[@]}" shell -n 'start qcamerasvr; start camera-provider-2-4; start cameraserver' || echo "restart failed" >&2
      resume_arc || echo "ARC restart failed" >&2
    fi
  fi
  exit "$rc"
}
trap recover EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
[ "$MODE" = "restart" ] && { "${A[@]}" shell -n 'stop cameraserver; stop camera-provider-2-4; stop qcamerasvr; stop talkman-icarosd'; sleep 2; }
"${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
restored=0
while IFS= read -r f; do
  [ -n "$f" ] || continue
  if [ -s "$B/$f" ]; then
    "${A[@]}" push "$B/$f" "/$f.w6tmp" >/dev/null
    tmp_sha=$("${A[@]}" shell -n "sha256sum '/$f.w6tmp'" | tr -d '\r' | cut -d' ' -f1)
    [[ $tmp_sha == "$(sha256sum "$B/$f" | cut -d' ' -f1)" ]] || { echo "ERROR: SHA MISMATCH tmp /$f"; exit 3; }
    case "$f" in
      vendor/bin/*) "${A[@]}" shell -n "chown 0:2000 '/$f.w6tmp' && chmod 0755 '/$f.w6tmp'" ;;
      *) "${A[@]}" shell -n "chown 0:0 '/$f.w6tmp' && chmod 0644 '/$f.w6tmp'" ;;
    esac
  fi
done < "$D/files.txt"
while IFS= read -r f; do
  if [[ -s "$B/$f" ]]; then
    "${A[@]}" shell -n "mv -f '/$f.w6tmp' '/$f'"
    loc_sha=$(sha256sum "$B/$f" | cut -d' ' -f1)
    rem_sha=$("${A[@]}" shell -n "sha256sum '/$f'" | tr -d '\r' | cut -d' ' -f1)
    [ "$loc_sha" = "$rem_sha" ] || { echo "ERROR: rollback SHA mismatch /$f"; exit 3; }
    echo "restored $f (${loc_sha:0:16})"
    restored=$((restored + 1))
  fi
done < "$D/files.txt"
echo "restored vendor files: $restored"
"${A[@]}" shell -n 'restorecon -R /vendor/bin /vendor/lib && sync'

if [ "$MODE" = "reboot" ]; then
  "${A[@]}" reboot; echo "ROLLED BACK + REBOOTED"; exit 0
fi
"${A[@]}" shell -n 'start qcamerasvr; start camera-provider-2-4; start cameraserver'
resume_arc
sleep 5
services=(qcamerasvr camera-provider-2-4 cameraserver)
if [[ $arc_before == running ]]; then services+=(talkman-icarosd); fi
for svc in "${services[@]}"; do
  echo "init.svc.$svc=$("${A[@]}" shell -n "getprop init.svc.$svc" | tr -d '\r')"
done
echo "ROLLED BACK (services restarted; use MODE=reboot if the camera does not open)"
