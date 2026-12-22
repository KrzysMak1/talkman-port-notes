#!/usr/bin/env bash
# Zbiorcze wgranie 21.12: W9 -> restart -> W9 --po-restarcie -> W10 -> W11 -> W12 -> restart -> L1 vendor -> L1 boot -> restart.
# Każdy etap własnym, przetestowanym deploy.sh (kontrola bazy SHA, kopia, cofnięcie). Propy re16.* bez zmian.
# Użycie:  LUMIA=<SERIAL> bash wgraj.sh        (USB zalecane — trzy restarty)
#          bash wgraj.sh --sprawdz             (kontrola offline + stan telefonu, bez zmian)
#          START=W10 bash wgraj.sh             (wznowienie: W9 W9R W10 W11 W12 R12 L1V L1B)
#          KONIEC=W12 bash wgraj.sh            (zatrzymaj po etapie, np. bez lampy L1)
set -euo pipefail
S=$WORK/camera-re16-20261211/rear-fix/codex-stages
export LUMIA=${LUMIA:-<SERIAL>}
log=$S/WGRANIE-20261221/wgranie-$(date +%Y%m%d-%H%M%S).log
exec > >(tee -a "$log") 2>&1
echo "== wgranie $(date '+%F %T'), urządzenie $LUMIA"
A=(adb -s "$LUMIA")

# 1. offline: sumy paczek i łańcuch
for d in W9-czas-analyzer/deploy W10-zsl-aplikacja/deploy W11-luki-dalej/deploy W12-czas-zdjecia/deploy L1-lampa-blysk/deploy/vendor L1-lampa-blysk/deploy/boot; do
  (cd $S/$d/new && sha256sum -c --quiet ../new.sha256) || { echo "BŁĄD sum $d"; exit 2; }
  [ -e $S/$d/phone-backup ] && echo "UWAGA: istnieje $S/$d/phone-backup (stara kopia?)"
done
(cd $S/L1-lampa-blysk && sha256sum -c --quiet SHA256SUMS) || { echo "BŁĄD SHA256SUMS L1"; exit 2; }
[ -x $S/W11-luki-dalej/tests/chain.sh ] && { bash $S/W11-luki-dalej/tests/chain.sh >/dev/null && echo "OK chain W11"; } || true
echo "OK kontrola offline"

up(){ adb connect "$LUMIA" >/dev/null 2>&1 || true; "${A[@]}" wait-for-device
      until [ "$("${A[@]}" shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; do sleep 5; done
      "${A[@]}" root >/dev/null; sleep 3; adb connect "$LUMIA" >/dev/null 2>&1 || true; "${A[@]}" wait-for-device; sleep 10; }
rb(){ echo "restart $(date +%T)"; "${A[@]}" reboot; sleep 25; up; echo "po restarcie: $("${A[@]}" shell uname -v | tr -d '\r')"; }

up
echo "telefon: $("${A[@]}" shell getprop ro.product.device | tr -d '\r'), selinux $("${A[@]}" shell getenforce | tr -d '\r')"
for f in vendor/lib/hw/camera.msm8992.so vendor/bin/talkman-icarosd vendor/etc/selinux/vendor_file_contexts; do
  echo "  $("${A[@]}" shell sha256sum /$f | tr -d '\r' | cut -c1-16)  $f"; done
"${A[@]}" shell 'pm list packages --show-versioncode org.lineageos.lumiacamera' | tr -d '\r'
[ "${1:-}" = "--sprawdz" ] && { echo "tylko sprawdzenie – koniec"; exit 0; }
"${A[@]}" shell 'getprop | grep -E "camera\.talkman|vendor\.camera"' > $S/WGRANIE-20261221/props-przed-$(date +%H%M%S).txt

ETAPY=(W9 W9R W10 W11 W12 R12 L1V L1B)
start=${START:-W9}; koniec=${KONIEC:-}; go=0
for n in "${ETAPY[@]}"; do
  [ "$n" = "$start" ] && go=1; [ $go = 1 ] || { echo "-- pomijam $n"; continue; }
  echo "==== $n $(date '+%T')"
  case $n in
    W9)  (cd $S/W9-czas-analyzer/deploy && bash deploy.sh) || { echo "W9 przerwany rc=$? – stop. README W9 (rollback.sh)"; exit 3; }; rb ;;
    W9R) rc=0; (cd $S/W9-czas-analyzer/deploy && bash deploy.sh --po-restarcie) || rc=$?
         if [ $rc = 7 ]; then echo "rc=7: ponowny restart"; rb; (cd $S/W9-czas-analyzer/deploy && bash deploy.sh --po-restarcie) || { echo "W9 --po-restarcie rc=$? – stop"; exit 3; }
         elif [ $rc != 0 ]; then echo "W9 --po-restarcie rc=$rc – stop"; exit 3; fi ;;
    W10) (cd $S/W10-zsl-aplikacja/deploy && bash deploy.sh) || { echo "W10 rc=$? – stop. Wznowienie START=W10"; exit 3; } ;;
    W11) (cd $S/W11-luki-dalej/deploy && bash deploy.sh) || { echo "W11 rc=$? – stop. Wznowienie START=W11"; exit 3; } ;;
    W12) (cd $S/W12-czas-zdjecia/deploy && bash deploy.sh) || { echo "W12 rc=$? – stop. Wznowienie START=W12"; exit 3; } ;;
    R12) rb; echo "AVC talkman: $("${A[@]}" shell 'logcat -b all -d | grep -c "avc.*talkman_arc"' | tr -d '\r')"
         "${A[@]}" shell 'ls -Z /vendor/bin/talkman-icarosd; ps -AZ | grep talkman-icarosd; pm list packages --show-versioncode org.lineageos.lumiacamera' ;;
    L1V) (cd $S/L1-lampa-blysk && bash deploy/vendor/deploy.sh) || { echo "L1 vendor rc=$? – stop, NIE restartować. README L1 pkt 5"; exit 3; } ;;
    L1B) (cd $S/L1-lampa-blysk && bash deploy/boot/deploy.sh) || { echo "L1 boot rc=$? – stop, NIE restartować. Najpierw deploy/boot/rollback.sh (README L1 pkt 5)"; exit 3; }
         rb; "${A[@]}" shell 'cat /sys/module/msm_flash/parameters/hill_win_status; ls -l /sys/class/leds/flash-torch/brightness' ;;
  esac
  [ -n "$koniec" ] && [ "$n" = "$koniec" ] && { echo "KONIEC=$koniec – zatrzymuję"; break; }
done
echo "== GOTOWE $(date '+%F %T'). Propy bez zmian; testy wg PROCEDURA-TESTU.md etapów (opcje po jednej, rawfd nie razem z arcreserve)."
