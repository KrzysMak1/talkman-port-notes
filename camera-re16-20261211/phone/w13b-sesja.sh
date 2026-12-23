#!/usr/bin/env bash
# W13b: jedna sesja zbierania danych. Uruchamia właściciel telefonu po wgraniu paczki W13b.
#   ./w13b-sesja.sh               wszystkie jeszcze niezrobione sceny (po przerwaniu: wznawia)
#   ./w13b-sesja.sh S6            tylko ta scena, także gdy była już zrobiona (stara zostaje obok)
#   ./w13b-sesja.sh --wifi        adb przez Wi-Fi (sceny w ruchu); najpierw podłącz kabel
#   W13_OUT=katalog ./w13b-sesja.sh   inny katalog wyników (nowa sesja od zera)
# Niczego nie zmienia w obrazie poza sceną S11 (cafwait=1, poprawka spustu W13).
# Lampa błyskowa jest wymuszana na „wyłączona” poza sceną S12; ustawienia wracają na końcu.
# Dane (zdjęcia, logi, twarze) zostają lokalnie w w13b-sesja-DATA/; nigdzie ich nie wysyłaj.
set -u
P=$(cd "$(dirname "$0")" && pwd)
S=${LUMIA:-<SERIAL>}
PKG=org.lineageos.lumiacamera
PREFS=/data/data/$PKG/shared_prefs/${PKG}_preferences.xml
DIAG=/data/vendor/camera/diag
PHOTOS=/sdcard/DCIM/LumiaCamera
OUT=${W13_OUT:-$P/w13b-sesja-DATA}
CHECK=$P/../rear-fix/codex-stages/W13b-dane-analizatory/tests/analiza/sprawdz.py
V=persist.vendor.camera.talkman.re16
C=persist.camera.talkman
# Logging only; none of these changes exposure, focus or processing.
LOG_PROPS=("$V.diagpack" "$V.shottime" "$C.afdiag" "$C.wingainstatsdiag" "$C.wintoneidxdiag"
  "$C.ackdiag" "$C.ispackdiag" "$C.flashtrace")
ALL_PROPS=("${LOG_PROPS[@]}" "$V.diagmb" "$V.diagstats" "$C.arcdump" "$V.cafwait")
STOP="am force-stop $PKG; sleep 1; stop cameraserver; stop qcamerasvr; stop talkman-stock-af; stop talkman-stock-awb-rear; stop talkman-stock-awb-front; stop talkman-stock-lsc; stop talkman-stock-front-lsc; rm -f /data/vendor/camera/talkman-native-preview.failed /data/vendor/camera/talkman-native-preview.pending"
START="start talkman-stock-lsc; start talkman-stock-front-lsc; start talkman-stock-awb-rear; start talkman-stock-awb-front; start talkman-stock-af; start qcamerasvr; sleep 2; start cameraserver; sleep 2"
# Literal paths on the phone: only the files this session creates.
CLEAR_DIAG="rm -f /data/vendor/camera/diag/*.tkdg /data/vendor/camera/diag/still"
CLEAR_DUMPS="rm -f /data/vendor/camera/arc-dump-rear.packet /data/vendor/camera/arc-dump-front.packet"

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
die() { echo "BŁĄD: $*" >&2; exit 1; }
sh_() { adb -s "$S" shell -n "$1"; }
root_() {
  if [ "$(sh_ 'id -u' | tr -d '\r')" != 0 ]; then
    adb -s "$S" root >/dev/null || die "adb root się nie udał"
    adb -s "$S" wait-for-device
    [ "$(sh_ 'id -u' | tr -d '\r')" = 0 ] || die "potrzebny adb root (build userdebug)"
  fi
}

WIFI=0
WANT=()
for a in "$@"; do
  case "$a" in
    --wifi) WIFI=1;;
    S[0-9]*) WANT+=("$a");;
    *) die "nieznany argument: $a";;
  esac
done
[ "$(adb -s "$S" get-state 2>/dev/null)" = device ] || die "telefon $S niedostępny (ustaw LUMIA=numer lub adres)"
root_
USB=$S
if [ "$WIFI" = 1 ]; then
  IP=$(sh_ 'ip -o -4 addr show wlan0' | sed -n 's/.* inet \([0-9.]*\).*/\1/p' | head -1)
  [ -n "$IP" ] || die "telefon nie ma adresu Wi-Fi (włącz Wi-Fi w tej samej sieci co komputer)"
  adb -s "$USB" tcpip 5555 >/dev/null || die "nie udało się włączyć adb przez Wi-Fi"
  sleep 3
  adb connect "$IP:5555" >/dev/null
  S=$IP:5555
  adb -s "$S" wait-for-device
  [ "$(adb -s "$S" get-state 2>/dev/null)" = device ] || die "nie mogę połączyć się z $S"
  root_
  say "Połączono przez Wi-Fi ($S). Możesz odłączyć kabel. Na końcu adb wróci na USB."
fi
mkdir -p "$OUT" || die "nie mogę utworzyć $OUT"
[ "$(df -Pk "$OUT" | awk 'NR==2{print $4}')" -gt 5000000 ] || die "mniej niż 5 GB wolnego miejsca na komputerze ($OUT)"
FREE=$(sh_ 'df -k /data' | awk 'NR==2{print $4}' | tr -dc 0-9)
[ "${FREE:-0}" -gt 3000000 ] || die "mniej niż 3 GB wolnego miejsca w telefonie (/data)"

# Original settings: kept from an interrupted run, so that they are never lost.
if [ ! -e "$OUT/nieprzywrocone" ]; then
  for p in "${ALL_PROPS[@]}"; do echo "$p=$(sh_ "getprop $p" | tr -d '\r')"; done > "$OUT/props-przed.txt"
  sh_ "grep -o 'name=\"flash_value_[0-9]\">[^<]*' $PREFS 2>/dev/null" | tr -d '\r' \
    | sed -n 's/name="flash_value_\([0-9]\)">\(.*\)/\1 \2/p' > "$OUT/lampa-przed.txt"
fi
: > "$OUT/nieprzywrocone"
declare -A OLD
while IFS= read -r line; do OLD[${line%%=*}]=${line#*=}; done < "$OUT/props-przed.txt"

# The app keeps the flash mode per camera in its preferences. Rewrite in place
# (same inode, owner and label) while the app is stopped.
set_flash() { # camera value
  sh_ "[ -f $PREFS ] || exit 0; sed 's|\\(name=\"flash_value_$1\">\\)[^<]*|\\1$2|' $PREFS > /data/local/tmp/w13b-prefs && cat /data/local/tmp/w13b-prefs > $PREFS; rm -f /data/local/tmp/w13b-prefs"
}
flash_off() {
  local id bad
  for id in 0 1 2; do set_flash "$id" flash_off; done
  bad=$(sh_ "grep -o 'name=\"flash_value_[0-9]\">[^<]*' $PREFS 2>/dev/null" | grep -v '>flash_off' || true)
  [ -z "$bad" ] || die "nie udało się wyłączyć lampy w ustawieniach aparatu: $bad"
  bad=$(sh_ 'cat /sys/class/leds/flash-torch/brightness 2>/dev/null' | tr -dc 0-9)
  [ "${bad:-0}" = 0 ] || die "latarka lampy świeci (brightness=$bad); wyłącz ją i uruchom ponownie"
}

LOGPID=
SYSPID=
stop_logs() {
  local pid
  for pid in $LOGPID $SYSPID; do kill "$pid" 2>/dev/null; wait "$pid" 2>/dev/null; done
  LOGPID=
  SYSPID=
}
restore() {
  trap - EXIT
  trap '' INT TERM # a second Ctrl-C must not interrupt the restore
  stop_logs
  say "Przywracam ustawienia telefonu (nie przerywaj)..."
  local cmd= p id value
  for p in "${ALL_PROPS[@]}"; do cmd+="setprop $p '${OLD[$p]:-}'; "; done
  if sh_ "$STOP; $cmd"; then
    while read -r id value; do set_flash "$id" "$value"; done < "$OUT/lampa-przed.txt"
    sh_ "$START"
    rm -f "$OUT/nieprzywrocone"
  else
    echo "UWAGA: nie udało się przywrócić; uruchom skrypt ponownie z podłączonym telefonem (wartości: $OUT/props-przed.txt)" >&2
  fi
  if [ "$WIFI" = 1 ]; then adb -s "$S" usb >/dev/null 2>&1; fi
}
trap restore EXIT
trap 'exit 130' INT TERM

{
  sh_ "dumpsys package $PKG" | grep -m2 -E 'versionCode|versionName'
  sh_ "sha256sum /vendor/lib/hw/camera.msm8992.so /vendor/bin/talkman-icarosd /vendor/bin/talkman-icaros-worker /vendor/lib/libtalkman_windows_af.so /vendor/lib/libtalkman_sensor_ack.so /vendor/lib/libtalkman_windows_gamma.so /vendor/lib/libtalkman_wineis_warp.so /vendor/lib/libtalkman_wineis_observer.so"
  sh_ "getprop ro.vendor.build.fingerprint; getprop sys.boot_completed; getenforce; uname -a"
} > "$OUT/telefon.txt" 2>&1
# Owner camera (mm-qcamera-daemon) and cameraserver both write here.
sh_ "mkdir -p $DIAG && chown camera:camera $DIAG && chmod 0770 $DIAG && restorecon -R $DIAG" || die "nie mogę przygotować $DIAG"

# collect SCENE_DIR: stop the camera stack, pull everything, clear only what was verified.
collect() {
  local d=$1 name want got
  sleep 3
  stop_logs
  sh_ dmesg > "$d/dmesg.txt"
  sh_ getprop | grep -E 'camera\.talkman' > "$d/props.txt"
  sh_ "$STOP"
  mkdir -p "$d/diag"
  want=$(sh_ "cat $DIAG/*.tkdg 2>/dev/null | wc -c" | tr -dc 0-9)
  adb -s "$S" pull "$DIAG/." "$d/diag/" >/dev/null 2>&1
  got=$(cat "$d"/diag/*.tkdg 2>/dev/null | wc -c)
  if [ "${want:-0}" = "$got" ]; then sh_ "$CLEAR_DIAG"
  else echo "UWAGA: diag pobrane częściowo ($got z $want B); pliki zostały na telefonie w $DIAG"; fi
  sh_ "ls $PHOTOS 2>/dev/null" | tr -d '\r' | sort > "$d/zdjecia-po.txt"
  comm -13 "$d/zdjecia-przed.txt" "$d/zdjecia-po.txt" | while IFS= read -r name; do
    adb -s "$S" pull "$PHOTOS/$name" "$d/$name" >/dev/null 2>&1 < /dev/null || echo "UWAGA: nie pobrano $name"
  done
  for name in arc-dump-rear.packet arc-dump-front.packet; do
    [ -n "$(sh_ "ls /data/vendor/camera/$name 2>/dev/null")" ] &&
      adb -s "$S" pull "/data/vendor/camera/$name" "$d/$name" >/dev/null 2>&1
  done
}

# scene NAME "prop=value ..." "check options" "instruction"
scene() {
  local name=$1 extra=$2 check=$3 text=$4 d="$OUT/$1" cmd= p kv answer n
  if [ ${#WANT[@]} -ne 0 ]; then
    [[ " ${WANT[*]} " == *" ${name%%-*} "* ]] || return 0
  elif [ -e "$d/OK" ]; then
    echo "$name: już zrobiona, pomijam (powtórka: $0 ${name%%-*})"
    return 0
  fi
  while :; do
    say "=== $name ==="
    echo "$text"
    printf 'Enter = przygotuj aparat, p = pomiń, q = zakończ: '
    read -r answer || exit 0
    case "$answer" in p*) return 0;; q*) exit 0;; esac
    if [ -e "$d" ]; then
      n=1
      while [ -e "$d.poprzednia-$n" ]; do n=$((n+1)); done
      mv "$d" "$d.poprzednia-$n"
    fi
    mkdir -p "$d"
    cmd=
    for p in "${LOG_PROPS[@]}"; do cmd+="setprop $p 1; "; done
    cmd+="setprop $V.diagmb 512; setprop $V.diagstats 15; setprop $C.arcdump 0; setprop $V.cafwait ${OLD[$V.cafwait]:-0}; "
    for kv in $extra; do cmd+="setprop ${kv%%=*} ${kv#*=}; "; done
    sh_ "$STOP; $CLEAR_DIAG; $CLEAR_DUMPS; $cmd"
    flash_off
    sh_ "$START; logcat -c; dmesg -C"
    if [[ "$extra" == *cafwait=1* ]] && [ -z "$(sh_ 'pidof talkman-icarosd' | tr -d '\r')" ]; then
      echo "BŁĄD: talkman-icarosd nie działa, więc poprawka spustu nie może zadziałać. Scena niezaliczona."
      return 0
    fi
    sh_ "ls $PHOTOS 2>/dev/null" | tr -d '\r' | sort > "$d/zdjecia-przed.txt"
    adb -s "$S" logcat -b main -b system -b crash -v threadtime > "$d/logcat.txt" 2>/dev/null &
    LOGPID=$!
    adb -s "$S" shell -n 'while :; do echo "== $(cut -d" " -f1 /proc/uptime)"; grep . /sys/class/thermal/thermal_zone*/temp /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq /sys/class/power_supply/battery/current_now /sys/class/power_supply/battery/voltage_now 2>/dev/null; grep -E "MemAvailable|MemFree" /proc/meminfo; for p in $(pidof cameraserver mm-qcamera-daemon talkman-icarosd); do grep -E "^(Name|VmRSS|Cpus_allowed_list)" /proc/$p/status; done; sleep 2; done' > "$d/system.txt" 2>/dev/null &
    SYSPID=$!
    sh_ "input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; am start -W -n $PKG/net.sourceforge.opencamera.MainActivity >/dev/null"
    echo
    echo "APARAT GOTOWY. Wykonaj polecenie powyżej na telefonie."
    printf 'Po zapisaniu zdjęć (ikona galerii się zmieniła) naciśnij Enter: '
    read -r answer || true
    collect "$d"
    # shellcheck disable=SC2086
    if python3 "$CHECK" "$d" $check; then
      : > "$d/OK"
      return 0
    fi
    printf 'Powtórzyć tę scenę teraz? [T/n]: '
    read -r answer || return 0
    case "$answer" in n*) return 0;; esac
  done
}

say "Sesja W13b, telefon $S, wyniki: $OUT"
echo "Ustaw tryb Standard, format 4:3, HDR wyłączony. Lampę skrypt wyłącza sam. Cała sesja: ok. 20 minut."
scene S1-dobre-swiatlo "$C.arcdump=1" "--photos 4" "Dobre światło. Telefon oparty, nieruchomy, biurko z drukiem. Poczekaj 5 s i zrób 3 zdjęcia co kilka sekund. Potem zmień format na 16:9, zrób 4. zdjęcie i wróć na 4:3."
scene S2-ruch-reki "" "--photos 3" "To samo miejsce, telefon w ręku. Lekko poruszaj ręką, dotknij ekranu w jednym miejscu (ostrość) i zrób 3 zdjęcia."
scene S3-polmrok "$C.arcdump=1" "--photos 2" "Półmrok (jedna słaba lampka). Telefon nieruchomy. Poczekaj 5 s i zrób 2 zdjęcia."
scene S4-ciemno "" "--photos 1" "Prawie ciemno (światło tylko z innego pokoju). Telefon nieruchomy. Zrób 1 zdjęcie i poczekaj na zapis."
scene S5-kartka-i-swiatlo "$C.arcdump=1" "--photos 2" "Biała kartka lub jednolita ściana na CAŁY kadr, równe światło: 1 zdjęcie. Potem zgaś światło na 3 s, zapal (albo zmień na lampkę o innej barwie), odczekaj 5 s i zrób 2. zdjęcie."
scene S6-zoom "" "--photos 2" "Dobre światło. Zoom 2x, poczekaj na ostrość, 1 zdjęcie. Zoom 4x, poczekaj, 1 zdjęcie. Wróć na 1x."
scene S8-twarze "" "--photos 3" "Tylna kamera: dwie twarze w kadrze (osoby albo zdjęcia twarzy na ekranie), 1 zdjęcie. Przełącz na przód: 2 zdjęcia z twarzą, telefon pionowo, w lewej ręce kartka z napisem. Wróć na tył i poczekaj 5 s."
scene S9-wideo "" "--photos 1" "Przełącz na wideo 1080p. Nagraj ok. 20 s idąc przez pokój i obracając telefon w lewo i w prawo, zatrzymaj, wróć do zdjęć i zrób 1 zdjęcie."
scene S10-spust-caf-stary "$V.cafwait=0" "--photos 4" "Ustaw ostrość na bliski przedmiot (30 cm), potem szybko przenieś aparat na daleki i NATYCHMIAST naciśnij spust. Powtórz 4 razy (przed każdym poczekaj 3 s na bliskim)."
scene S11-spust-caf-nowy "$V.cafwait=1" "--photos 4 --cafwait" "To samo co w S10 (4 razy), teraz z poprawką: zdjęcie powinno powstać dopiero po wyostrzeniu, najpóźniej po 5 s."
if { [ ${#WANT[@]} -eq 0 ] && [ ! -e "$OUT/S12-lampa/OK" ]; } || [[ " ${WANT[*]} " == *" S12 "* ]]; then
  printf '\nCzy lampa (L1, L2) była już sprawdzona według ich instrukcji i chcesz ją teraz mierzyć? [t/N]: '
  read -r lamp || lamp=n
  case "$lamp" in
    t*) scene S12-lampa "" "--photos 2 --lamp" "Półmrok. Włącz lampę w aparacie (tryb zawsze), 2 zdjęcia z odstępem co najmniej 10 s, potem WYŁĄCZ lampę. Nie świeć w oczy. Przy zapachu lub mocnym grzaniu przerwij.";;
    *) echo "Scena z lampą pominięta.";;
  esac
fi
say "Koniec. Sceny bez pliku OK możesz powtórzyć: $0 S<numer>. Analiza:"
echo "python3 ${CHECK%/*}/analiza.py $OUT -o $OUT/analiza.txt"
echo "python3 ${CHECK%/*}/werdykty.py $OUT -o $OUT/werdykty.txt"
