#!/usr/bin/env bash
# Wycofanie w odwrotnej kolejności: W8 -> W7 (reboot) -> W4 -> W6 -> W3 -> W2. KONIEC=W6 zatrzymuje po wycofaniu W6.
set -euo pipefail
S=$WORK/camera-re16-20261211/rear-fix/codex-stages
export LUMIA=${LUMIA:-<SERIAL>}
for e in W8:W8-zgodnosc-windows W7:W7-latki-pending W4:W4-af-zoom W6:W6-reszta-luk W3:W3-tnrwin W2:W2-meminfo-310; do
  n=${e%%:*}; d=$S/${e#*:}/deploy
  [ -d $d/phone-backup ] || { echo "-- $n nie był wgrany (brak phone-backup)"; continue; }
  echo "==== wycofuję $n"
  MODE=restart bash $d/rollback.sh
  if [ $n = W7 ]; then sleep 20; adb connect "$LUMIA" >/dev/null 2>&1 || true; adb -s "$LUMIA" wait-for-device
    until [ "$(adb -s "$LUMIA" shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; do sleep 5; done; adb -s "$LUMIA" root; sleep 3; adb -s "$LUMIA" wait-for-device; fi
  [ "${KONIEC:-}" = "$n" ] && break
done
