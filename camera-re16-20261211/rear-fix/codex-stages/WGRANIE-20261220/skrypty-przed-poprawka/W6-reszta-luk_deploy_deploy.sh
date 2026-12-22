#!/usr/bin/env bash
# W6 HAL, sensor ACK and ARC daemon. Install after W2 and W3. Keep the original phone-backup.
set -euo pipefail

D=$(cd "$(dirname "$0")" && pwd)
SERIAL="${LUMIA:-<PHONE-IP>:5555}"
A=(adb -s "$SERIAL")
B="$D/phone-backup"
MODE="${MODE:-restart}"
case "$MODE" in restart|reboot) ;; *) echo "ERROR: MODE must be restart or reboot"; exit 2 ;; esac
echo "=== W6 deploy (device: $SERIAL, mode: $MODE) ==="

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
"${A[@]}" shell -n getprop | grep -E 'camera\.talkman|vendor\.camera|camera\.CDS|hal3\.prv' > "$B/props-before-$(date +%H%M%S).txt" || true

# 1. Local integrity of the package
(cd "$D/new" && sha256sum -c "$D/new.sha256" >/dev/null) || { echo "ERROR: package SHA mismatch (new.sha256)"; exit 2; }

# Require W3 HAL, W2 daemon and W1 ACK (or this package on retry).
baseline() {
  case "$1" in
    vendor/lib/hw/camera.msm8992.so) echo b25696a85a3dcdff5a221c238b9d79a78ff305d63302c6d5bbbcdb4038d49ba6 ;;
    vendor/bin/talkman-icarosd) echo 7c10cd51a50d922914a20658c0408a595767798cbfc11ce0a56b40bea0cdb251 ;;
    vendor/lib/libtalkman_sensor_ack.so) echo 816d272b35d85440990875376b8889c55bec75a63d0f74907aeeb10eaf0f8c41 ;;
    *) return 2 ;;
  esac
}

# 3. Which files differ; back up every existing one first (never overwrite an existing backup)
CH=()
while IFS= read -r f; do
  [ -n "$f" ] || continue
  loc_sha=$(sha256sum "$D/new/$f" | cut -d' ' -f1)
  rem_sha=$(rsha "$f")
  [ "$loc_sha" = "$rem_sha" ] && { echo "unchanged $f"; continue; }
  expected=$(baseline "$f")
  [[ "$rem_sha" == "$expected" ]] || { echo "ERROR: unexpected W6 base $f"; exit 2; }
  mkdir -p "$B/$(dirname "$f")"
  if [[ ! -s "$B/$f" ]]; then
    "${A[@]}" pull "/$f" "$B/$f.part" >/dev/null
    [[ $(sha256sum "$B/$f.part" | cut -d' ' -f1) == "$expected" ]] || exit 4
    mv "$B/$f.part" "$B/$f"
  fi
  [[ $(sha256sum "$B/$f" | cut -d' ' -f1) == "$expected" ]] || exit 4
  if ! grep -Fxq "$expected  $f" "$B/backup.sha256" 2>/dev/null; then
    echo "$expected  $f" >>"$B/backup.sha256"
  fi
  CH+=("$f")
done < "$D/files.txt"

if [[ -f "$B/backup.sha256" ]]; then (cd "$B" && sha256sum -c backup.sha256); fi
echo "vendor files to push: ${#CH[@]}"
if (( ${#CH[@]} == 0 )); then echo "W6 already installed"; exit 0; fi
  printf '  %s\n' "${CH[@]}"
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
# 4. Stop users of camera files BEFORE replacing them (HAL in camera-provider/cameraserver, sensor ACK in qcamerasvr)
if [ "$MODE" = "restart" ]; then
  "${A[@]}" shell -n 'stop cameraserver; stop camera-provider-2-4; stop qcamerasvr; stop talkman-icarosd'
  sleep 2
fi
"${A[@]}" shell -n 'mount -o rw,remount /vendor' || "${A[@]}" remount
for f in "${CH[@]}"; do
  "${A[@]}" shell -n "mkdir -p '/$(dirname "$f")'"
  "${A[@]}" push "$D/new/$f" "/$f.w6tmp" >/dev/null
  tmp_sha=$("${A[@]}" shell -n "sha256sum '/$f.w6tmp'" | tr -d '\r' | cut -d' ' -f1)
  [[ $tmp_sha == "$(sha256sum "$D/new/$f" | cut -d' ' -f1)" ]] || { echo "ERROR: SHA MISMATCH tmp /$f"; exit 3; }
  case "$f" in
    vendor/bin/*) "${A[@]}" shell -n "chown 0:2000 '/$f.w6tmp' && chmod 0755 '/$f.w6tmp'" ;;
    *) "${A[@]}" shell -n "chown 0:0 '/$f.w6tmp' && chmod 0644 '/$f.w6tmp'" ;;
  esac
done
for f in "${CH[@]}"; do
  "${A[@]}" shell -n "mv -f '/$f.w6tmp' '/$f'"
done
"${A[@]}" shell -n 'restorecon -R /vendor/bin /vendor/lib && sync'
for f in "${CH[@]}"; do
  loc_sha=$(sha256sum "$D/new/$f" | cut -d' ' -f1)
  rem_sha=$(rsha "$f")
  if [ "$loc_sha" = "$rem_sha" ]; then echo "ok $f (${loc_sha:0:16})"
  else echo "ERROR: SHA MISMATCH /$f (local=$loc_sha phone=$rem_sha) - run rollback.sh"; exit 3; fi
done

# 5. Bring the camera stack back
if [ "$MODE" = "reboot" ]; then
  "${A[@]}" reboot
  echo "REBOOTED (wait ~1.5 min, then reconnect adb)"
  exit 0
fi
"${A[@]}" shell -n 'start qcamerasvr; start camera-provider-2-4; start cameraserver'
resume_arc
sleep 5
bad=0
services=(qcamerasvr camera-provider-2-4 cameraserver)
if [[ $arc_before == running ]]; then services+=(talkman-icarosd); fi
for svc in "${services[@]}"; do
  st=$("${A[@]}" shell -n "getprop init.svc.$svc" | tr -d '\r')
  echo "init.svc.$svc=$st"; [ "$st" = "running" ] || bad=1
done
if [ "$bad" != "0" ]; then
  echo "WARNING: a camera service is not running -> repeat with MODE=reboot (or rollback.sh)"; exit 6
fi
echo "W6 DEPLOYED (services restarted). Open the camera once; first open may need a second try."
