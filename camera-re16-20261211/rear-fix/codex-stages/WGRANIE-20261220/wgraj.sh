#!/usr/bin/env bash
# Zbiorcze wgranie pracy offline od W1 (19.12): W2 -> W3 -> W6 -> W4(+W5) -> W7 (boot+SELinux+APK, reboot) -> W8.
# Każdy etap uruchamiany własnym, przetestowanym deploy.sh (kontrola bazy SHA, kopia, rollback).
# Użycie:  LUMIA=<SERIAL> bash wgraj.sh            (USB – zalecane, bo W7 restartuje telefon)
#          bash wgraj.sh --sprawdz                 (tylko kontrola offline + odczyt stanu telefonu, bez zmian)
#          START=W6 bash wgraj.sh                  (wznowienie od etapu po przerwie)
# Propy re16.* zostają bez zmian (testy włączania osobno, wg PROCEDURA-TESTU.md każdego etapu).
set -euo pipefail
S=$WORK/camera-re16-20261211/rear-fix/codex-stages
export LUMIA=${LUMIA:-<SERIAL>}
ETAPY=(W2:W2-meminfo-310 W3:W3-tnrwin W6:W6-reszta-luk W4:W4-af-zoom W7:W7-latki-pending W8:W8-zgodnosc-windows)
log=$S/WGRANIE-20261220/wgranie-$(date +%Y%m%d-%H%M%S).log
exec > >(tee -a "$log") 2>&1
echo "== wgranie $(date '+%F %T'), urządzenie $LUMIA"

# 1. kontrola offline: sumy paczek i łańcuch baz
for e in "${ETAPY[@]}"; do d=$S/${e#*:}/deploy; (cd $d/new && sha256sum -c --quiet ../new.sha256) || { echo "BŁĄD sum $e"; exit 2; }; done
h(){ awk -v f="$2" '$2==f{print $1}' "$S/$1/deploy/new.sha256"; }
hal=vendor/lib/hw/camera.msm8992.so
grep -q "$(h W3-tnrwin $hal)" $S/W6-reszta-luk/deploy/deploy.sh || { echo "BŁĄD łańcucha W3->W6"; exit 2; }
grep -q "$(h W6-reszta-luk $hal)  $hal" $S/W8-zgodnosc-windows/deploy/base.sha256 || { echo "BŁĄD łańcucha W6->W8"; exit 2; }
grep -q "$(h W4-af-zoom vendor/lib/libtalkman_windows_af.so)" $S/W8-zgodnosc-windows/deploy/base.sha256 || { echo "BŁĄD łańcucha W4->W8"; exit 2; }
cmp -s <(sort $S/W7-latki-pending/deploy/prereq.sha256) <(cat $S/W6-reszta-luk/deploy/new.sha256 $S/W4-af-zoom/deploy/new.sha256 | sort) || { echo "BŁĄD prereq W7"; exit 2; }
for e in "${ETAPY[@]}"; do [ -e $S/${e#*:}/deploy/phone-backup ] && echo "UWAGA: istnieje $S/${e#*:}/deploy/phone-backup (stara kopia?)"; done
echo "OK kontrola offline"

# 2. stan telefonu
adb connect "$LUMIA" >/dev/null 2>&1 || true
adb -s "$LUMIA" wait-for-device
adb -s "$LUMIA" root >/dev/null; sleep 3; adb -s "$LUMIA" wait-for-device
echo "telefon: $(adb -s "$LUMIA" shell getprop ro.product.device | tr -d '\r') serial $(adb -s "$LUMIA" shell getprop ro.serialno | tr -d '\r')"
for f in $hal vendor/bin/talkman-icarosd vendor/lib/libtalkman_windows_af.so vendor/lib/libtalkman_windows_color.so; do
  echo "  $(adb -s "$LUMIA" shell sha256sum /$f | tr -d '\r' | cut -c1-16)  $f"; done
[ "${1:-}" = "--sprawdz" ] && { echo "tylko sprawdzenie – koniec"; exit 0; }

# 3. etapy po kolei
start=${START:-W2}; go=0
for e in "${ETAPY[@]}"; do
  n=${e%%:*}; d=$S/${e#*:}/deploy
  [ "$n" = "$start" ] && go=1; [ $go = 1 ] || { echo "-- pomijam $n"; continue; }
  echo "==== $n $(date '+%T')"
  case $n in
    W7) bash $d/deploy.sh || { echo "W7 przerwany – NIE kontynuuję. Zobacz $d/README.md (rollback / LK2ND)"; exit 3; }
        echo "W7: czekam na restart"; sleep 20; adb connect "$LUMIA" >/dev/null 2>&1 || true
        adb -s "$LUMIA" wait-for-device
        until [ "$(adb -s "$LUMIA" shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; do sleep 5; done
        adb -s "$LUMIA" root >/dev/null; sleep 3; adb -s "$LUMIA" wait-for-device
        echo "W7 jądro: $(adb -s "$LUMIA" shell uname -v | tr -d '\r')" ;;
    *)  MODE=restart bash $d/deploy.sh || { echo "$n przerwany – stop. Wznowienie: START=$n, wycofanie: $d/rollback.sh"; exit 3; } ;;
  esac
done
echo "== WSZYSTKO WGRANE $(date '+%F %T'). Dalej: PROCEDURA-TESTU.md etapów (propy włączać po jednym)."
