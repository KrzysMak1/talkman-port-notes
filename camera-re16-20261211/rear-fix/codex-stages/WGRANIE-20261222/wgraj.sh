#!/usr/bin/env bash
# Zbiorcze wgranie 22.12: W9 -> restart -> W9 --po-restarcie -> W10 (popr.) -> W11 -> W12 (popr.) -> restart -> L1 vendor+boot -> restart -> L2 vendor+boot -> restart -> W13 -> restart.
# Każdy etap własnym, przetestowanym deploy.sh (kontrola bazy SHA, kopia, cofnięcie). Propy re16.* bez zmian.
# Użycie:  LUMIA=<SERIAL> bash wgraj.sh        (USB zalecane — trzy restarty)
#          bash wgraj.sh --sprawdz             (kontrola offline + stan telefonu, bez zmian)
#          START=W10 bash wgraj.sh             (wznowienie: W9 W9R W10 W11 W12 R12 L1V L1B L2V L2B W13)
#          KONIEC=W12 bash wgraj.sh            (zatrzymaj po etapie, np. bez lampy L1)
set -euo pipefail
S=$WORK/camera-re16-20261211/rear-fix/codex-stages
export LUMIA=${LUMIA:-<SERIAL>}
log=$S/WGRANIE-20261222/wgranie-$(date +%Y%m%d-%H%M%S).log
exec > >(tee -a "$log") 2>&1
echo "== wgranie $(date '+%F %T'), urządzenie $LUMIA"
A=(adb -s "$LUMIA")

# 1. offline: sumy paczek i łańcuch
for d in W9-czas-analyzer/deploy W13-diagnostyka-domkniecie/deploy-poprawione/W10 W11-luki-dalej/deploy W13-diagnostyka-domkniecie/deploy-poprawione/W12 L1-lampa-blysk/deploy/vendor L1-lampa-blysk/deploy/boot L2-lampa-sensor/deploy/vendor L2-lampa-sensor/deploy/boot W13-diagnostyka-domkniecie/deploy; do
  (cd $S/$d/new && sha256sum -c --quiet ../new.sha256) || { echo "BŁĄD sum $d"; exit 2; }
  [ -e $S/$d/phone-backup ] && echo "UWAGA: istnieje $S/$d/phone-backup (stara kopia?)"
done
(cd $S/L1-lampa-blysk && sha256sum -c --quiet SHA256SUMS) || { echo "BŁĄD SHA256SUMS L1"; exit 2; }
(cd $S/L2-lampa-sensor && sha256sum -c --quiet SHA256SUMS) || { echo "BŁĄD SHA256SUMS L2"; exit 2; }
[ -x $S/W11-luki-dalej/tests/chain.sh ] && { bash $S/W11-luki-dalej/tests/chain.sh >/dev/null && echo "OK chain W11"; } || true
echo "OK kontrola offline"

up(){ local t=$((SECONDS+300))
      until [ "$("${A[@]}" shell -n getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do
        [ $SECONDS -lt $t ] || { echo "Telefon nie wstał w 5 min, stan: $("${A[@]}" get-state 2>&1). STOP"; exit 9; }
        sleep 4; done
      "${A[@]}" root >/dev/null; sleep 3; timeout 60 "${A[@]}" wait-for-device; sleep 8; }
rb(){ echo "restart $(date +%T)"; "${A[@]}" reboot; sleep 25; up; echo "po restarcie: $("${A[@]}" shell -n uname -v | tr -d '\r')"; }

up
echo "telefon: $("${A[@]}" shell -n getprop ro.product.device | tr -d '\r'), selinux $("${A[@]}" shell -n getenforce | tr -d '\r')"
for f in vendor/lib/hw/camera.msm8992.so vendor/bin/talkman-icarosd vendor/etc/selinux/vendor_file_contexts; do
  echo "  $("${A[@]}" shell -n sha256sum /$f | tr -d '\r' | cut -c1-16)  $f"; done
"${A[@]}" shell -n 'pm list packages --show-versioncode org.lineageos.lumiacamera' | tr -d '\r'
[ "${1:-}" = "--sprawdz" ] && { echo "tylko sprawdzenie – koniec"; exit 0; }
"${A[@]}" shell -n 'getprop | grep -E "camera\.talkman|vendor\.camera"' > $S/WGRANIE-20261222/props-przed-$(date +%H%M%S).txt

ETAPY=(W9 W9R W10 W11 W12 R12 L1V L1B L2V L2B W13)
start=${START:-W9}; koniec=${KONIEC:-}; go=0
for n in "${ETAPY[@]}"; do
  [ "$n" = "$start" ] && go=1; [ $go = 1 ] || { echo "-- pomijam $n"; continue; }
  echo "==== $n $(date '+%T')"
  case $n in
    W9)  (cd $S/W9-czas-analyzer/deploy && bash deploy.sh) || { echo "W9 przerwany rc=$? – stop. README W9 (rollback.sh)"; exit 3; }; rb ;;
    W9R) rc=0; (cd $S/W9-czas-analyzer/deploy && bash deploy.sh --po-restarcie) || rc=$?
         if [ $rc = 7 ]; then echo "rc=7: ponowny restart"; rb; (cd $S/W9-czas-analyzer/deploy && bash deploy.sh --po-restarcie) || { echo "W9 --po-restarcie rc=$? – stop"; exit 3; }
         elif [ $rc != 0 ]; then echo "W9 --po-restarcie rc=$rc – stop"; exit 3; fi ;;
    W10) (cd $S/W13-diagnostyka-domkniecie/deploy-poprawione/W10 && bash deploy.sh) || { echo "W10 rc=$? – stop. Wznowienie START=W10"; exit 3; } ;;
    W11) (cd $S/W11-luki-dalej/deploy && bash deploy.sh) || { echo "W11 rc=$? – stop. Wznowienie START=W11"; exit 3; } ;;
    W12) (cd $S/W13-diagnostyka-domkniecie/deploy-poprawione/W12 && bash deploy.sh) || { echo "W12 rc=$? – stop. Wznowienie START=W12"; exit 3; } ;;
    R12) rb; echo "AVC talkman: $("${A[@]}" shell -n 'logcat -b all -d | grep -c "avc.*talkman_arc"' | tr -d '\r')"
         "${A[@]}" shell -n 'ls -Z /vendor/bin/talkman-icarosd; ps -AZ | grep talkman-icarosd; pm list packages --show-versioncode org.lineageos.lumiacamera' ;;
    L1V) (cd $S/L1-lampa-blysk && bash deploy/vendor/deploy.sh) || { echo "L1 vendor rc=$? – stop, NIE restartować. README L1 pkt 5"; exit 3; } ;;
    L1B) (cd $S/L1-lampa-blysk && bash deploy/boot/deploy.sh) || { echo "L1 boot rc=$? – stop, NIE restartować. Najpierw deploy/boot/rollback.sh (README L1 pkt 5)"; exit 3; }
         rb; "${A[@]}" shell -n 'cat /sys/module/msm_flash/parameters/hill_win_status; ls -l /sys/class/leds/flash-torch/brightness' ;;
    L2V) (cd $S/L2-lampa-sensor && bash deploy/vendor/deploy.sh) || { echo "L2 vendor rc=$? – stop, NIE restartować. README L2 pkt 5"; exit 3; } ;;
    L2B) (cd $S/L2-lampa-sensor && bash deploy/boot/deploy.sh) || { echo "L2 boot rc=$? – stop, NIE restartować. Najpierw deploy/boot/rollback.sh (README L2 pkt 5)"; exit 3; }
         rb; "${A[@]}" shell -n 'cat /sys/module/msm_flash/parameters/hill_win_status /sys/module/msm_flash/parameters/hill_win_sensor' ;;
    W13) (cd $S/W13-diagnostyka-domkniecie/deploy && bash deploy.sh) || { echo "W13 rc=$? – stop. Wznowienie START=W13"; exit 3; }; rb ;;
  esac
  [ -n "$koniec" ] && [ "$n" = "$koniec" ] && { echo "KONIEC=$koniec – zatrzymuję"; break; }
done
echo "== GOTOWE $(date '+%F %T'). Propy bez zmian; testy wg PROCEDURA-TESTU.md etapów (opcje po jednej, rawfd nie razem z arcreserve)."
