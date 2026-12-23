#!/usr/bin/env bash
# W13: sesja zbierania danych (re16.diagpack). Uruchamia właściciel telefonu po wgraniu paczki W13.
#   ./w13-sesja.sh            wszystkie sceny
#   ./w13-sesja.sh S1 S10     tylko wybrane
# Niczego nie zmienia w obrazie poza sceną S11 (cafwait=1, poprawka spustu W13).
# Właściwości telefonu są przywracane na końcu, także po Ctrl-C.
# Dane (zdjęcia, logi, twarze) zostają lokalnie w w13-sesja-DATA/; nigdzie ich nie wysyłaj.
set -u
P=$(cd "$(dirname "$0")" && pwd)
S=${LUMIA:-<SERIAL>}
A=(adb -s "$S")
PKG=org.lineageos.lumiacamera
DIAG=/data/vendor/camera/diag
PHOTOS=/sdcard/DCIM/LumiaCamera
OUT=${W13_OUT:-$P/w13-sesja-$(date +%Y%m%d-%H%M)}
V=persist.vendor.camera.talkman.re16
C=persist.camera.talkman
# Logging only; none of these changes exposure, focus or processing.
LOG_PROPS=("$V.diagpack" "$V.shottime" "$C.afdiag" "$C.wingainstatsdiag" "$C.wintoneidxdiag"
  "$C.ackdiag" "$C.ispackdiag" "$C.flashtrace")
ALL_PROPS=("${LOG_PROPS[@]}" "$C.arcdump" "$V.cafwait")
STOP="am force-stop $PKG; sleep 1; stop cameraserver; stop qcamerasvr; stop talkman-stock-af; stop talkman-stock-awb-rear; stop talkman-stock-awb-front; stop talkman-stock-lsc; stop talkman-stock-front-lsc; rm -f /data/vendor/camera/talkman-native-preview.failed /data/vendor/camera/talkman-native-preview.pending"
START="start talkman-stock-lsc; start talkman-stock-front-lsc; start talkman-stock-awb-rear; start talkman-stock-awb-front; start talkman-stock-af; start qcamerasvr; sleep 2; start cameraserver; sleep 2"

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
die() { echo "BŁĄD: $*" >&2; exit 1; }
sh_() { "${A[@]}" shell -n "$1"; }

[ "$("${A[@]}" get-state 2>/dev/null)" = device ] || die "telefon $S niedostępny (ustaw LUMIA=numer lub adres)"
if [ "$(sh_ 'id -u' | tr -d '\r')" != 0 ]; then
  "${A[@]}" root >/dev/null || die "adb root się nie udał"
  "${A[@]}" wait-for-device
  [ "$(sh_ 'id -u' | tr -d '\r')" = 0 ] || die "potrzebny adb root (build userdebug)"
fi
mkdir -p "$OUT" || die "nie mogę utworzyć $OUT"

declare -A OLD
for p in "${ALL_PROPS[@]}"; do OLD[$p]=$(sh_ "getprop $p" | tr -d '\r'); echo "$p=${OLD[$p]}"; done > /dev/null
for p in "${ALL_PROPS[@]}"; do echo "$p=${OLD[$p]}"; done > "$OUT/props-przed.txt"
LOGPID=
FAILED=0
restore() {
  trap - EXIT
  trap '' INT TERM # W13b: a second Ctrl-C must not interrupt the restore
  [ -n "$LOGPID" ] && kill "$LOGPID" 2>/dev/null
  say "Przywracam ustawienia telefonu..."
  local cmd= p
  for p in "${ALL_PROPS[@]}"; do cmd+="setprop $p '${OLD[$p]}'; "; done
  if sh_ "$STOP; $cmd"; then
    while read -r p cmd; do set_flash "$p" "$cmd"; done < "$OUT/lampa-przed.txt"
    sh_ "$START"
  else
    echo "UWAGA: nie udało się przywrócić; wartości są w $OUT/props-przed.txt" >&2
  fi
}
# W13b: the app keeps the flash mode per camera in its preferences; rewrite in place
# (same inode, owner and label) while the app is stopped.
PREFS=/data/data/$PKG/shared_prefs/${PKG}_preferences.xml
set_flash() { # camera value
  sh_ "[ -f $PREFS ] || exit 0; sed 's|\\(name=\"flash_value_$1\">\\)[^<]*|\\1$2|' $PREFS > /data/local/tmp/w13-prefs && cat /data/local/tmp/w13-prefs > $PREFS; rm -f /data/local/tmp/w13-prefs"
}
flash_off() {
  local id bad
  for id in 0 1 2; do set_flash "$id" flash_off; done
  bad=$(sh_ "grep -o 'name=\"flash_value_[0-9]\">[^<]*' $PREFS 2>/dev/null" | grep -v '>flash_off' || true)
  [ -z "$bad" ] || die "nie udało się wyłączyć lampy w ustawieniach aparatu: $bad"
}
sh_ "grep -o 'name=\"flash_value_[0-9]\">[^<]*' $PREFS 2>/dev/null" | tr -d '\r' \
  | sed -n 's/name="flash_value_\([0-9]\)">\(.*\)/\1 \2/p' > "$OUT/lampa-przed.txt"
trap restore EXIT
trap 'exit 130' INT TERM

{
  sh_ "dumpsys package $PKG" | grep -m2 -E 'versionCode|versionName'
  sh_ "sha256sum /vendor/lib/hw/camera.msm8992.so /vendor/bin/talkman-icarosd /vendor/bin/talkman-icaros-worker /vendor/lib/libtalkman_windows_af.so /vendor/lib/libtalkman_sensor_ack.so"
  sh_ "getprop ro.vendor.build.fingerprint; getprop sys.boot_completed"
} > "$OUT/telefon.txt" 2>&1
grep -q 'versionCode=9669' "$OUT/telefon.txt" || echo "UWAGA: aplikacja to nie 9669 (W13). Sesja ma sens tylko po wgraniu W13."
# Owner camera (mm-qcamera-daemon) and cameraserver both write here.
sh_ "mkdir -p $DIAG && chown camera:camera $DIAG && chmod 0770 $DIAG && restorecon -R $DIAG" || die "nie mogę przygotować $DIAG"

# collect SCENE_DIR: stop the camera stack, pull everything, clear only what was verified.
collect() {
  local d=$1 name want got
  sleep 3
  [ -n "$LOGPID" ] && { kill "$LOGPID" 2>/dev/null; wait "$LOGPID" 2>/dev/null; LOGPID=; }
  sh_ dmesg > "$d/dmesg.txt"
  sh_ getprop | grep -E 'camera\.talkman' > "$d/props.txt"
  sh_ "$STOP"
  mkdir -p "$d/diag"
  want=$(sh_ "cat $DIAG/*.tkdg 2>/dev/null | wc -c" | tr -dc 0-9)
  "${A[@]}" pull "$DIAG/." "$d/diag/" >/dev/null 2>&1
  got=$(cat "$d"/diag/*.tkdg 2>/dev/null | wc -c)
  if [ "${want:-0}" = "$got" ]; then sh_ "rm -f $DIAG/*.tkdg"
  else echo "UWAGA: diag pobrane częściowo ($got z $want B); pliki zostały na telefonie w $DIAG"; fi
  [ "$got" -gt 0 ] || echo "UWAGA: brak danych diag w tej scenie"
  sh_ "ls $PHOTOS 2>/dev/null" | tr -d '\r' | sort > "$d/zdjecia-po.txt"
  comm -13 "$d/zdjecia-przed.txt" "$d/zdjecia-po.txt" | while IFS= read -r name; do
    "${A[@]}" pull "$PHOTOS/$name" "$d/$name" >/dev/null 2>&1 < /dev/null || echo "UWAGA: nie pobrano $name"
  done
  for name in arc-dump-rear.packet arc-dump-front.packet; do
    [ -n "$(sh_ "ls /data/vendor/camera/$name 2>/dev/null")" ] &&
      "${A[@]}" pull "/data/vendor/camera/$name" "$d/$name" >/dev/null 2>&1
  done
  echo "Zapisano: $d  (zdjęć: $(find "$d" -maxdepth 1 -name '*.jpg' | wc -l), diag: $got B)"
}

# scene NAME "extra=value ..." "instruction"
scene() {
  local name=$1 extra=$2 text=$3 d="$OUT/$1" cmd= p kv answer
  [ ${#WANT[@]} -eq 0 ] || [[ " ${WANT[*]} " == *" ${name%%-*} "* ]] || return 0
  say "=== $name ==="
  echo "$text"
  printf 'Enter = przygotuj aparat, s = pomiń, q = zakończ: '
  read -r answer || answer=q
  case "$answer" in s*) return 0;; q*) exit 0;; esac
  mkdir -p "$d"
  for p in "${LOG_PROPS[@]}"; do cmd+="setprop $p 1; "; done
  cmd+="setprop $C.arcdump 0; setprop $V.cafwait ${OLD[$V.cafwait]:-0}; "
  for kv in $extra; do cmd+="setprop ${kv%%=*} ${kv#*=}; "; done
  sh_ "$STOP; rm -f /data/vendor/camera/diag/*.tkdg /data/vendor/camera/arc-dump-rear.packet /data/vendor/camera/arc-dump-front.packet; $cmd"
  flash_off
  sh_ "$START; logcat -c; dmesg -C"
  if [[ "$extra" == *cafwait=1* ]] && [ -z "$(sh_ 'pidof talkman-icarosd' | tr -d '\r')" ]; then
    echo "BŁĄD: talkman-icarosd nie działa, więc poprawka spustu nie może zadziałać. Scena niezaliczona." >&2
    FAILED=1
    return 0
  fi
  sh_ "ls $PHOTOS 2>/dev/null" | tr -d '\r' | sort > "$d/zdjecia-przed.txt"
  "${A[@]}" logcat -b main -b system -b crash -v threadtime > "$d/logcat.txt" 2>/dev/null &
  LOGPID=$!
  sh_ "input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; am start -W -n $PKG/net.sourceforge.opencamera.MainActivity >/dev/null"
  echo
  echo "APARAT GOTOWY. Wykonaj polecenie powyżej na telefonie."
  printf 'Po zapisaniu zdjęć (ikona galerii się zmieniła) naciśnij Enter: '
  read -r answer || true
  collect "$d"
  if [[ "$extra" == *cafwait=1* ]] && ! grep -q RE16_CAF_WAIT "$d/logcat.txt"; then
    echo "BŁĄD: w logu nie ma RE16_CAF_WAIT, poprawka spustu nie została uruchomiona. Powtórz: $0 ${name%%-*}" >&2
    FAILED=1
  fi
}

WANT=("$@")
say "Sesja W13, telefon $S, wyniki: $OUT"
echo "Ustaw tryb Standard, format 4:3, HDR i lampę wyłączone, chyba że scena mówi inaczej."
scene S1-dobre-swiatlo "$C.arcdump=1" "Dobre światło (dzień lub mocna lampa). Telefon oparty, nieruchomy, biurko z drukiem. Poczekaj 5 s, zrób 3 zdjęcia co kilka sekund."
scene S2-ruch-reki "" "To samo miejsce, telefon w ręku. Lekko poruszaj ręką i w tym czasie zrób 3 zdjęcia."
scene S3-polmrok "$C.arcdump=1" "Półmrok (jedna słaba lampka). Telefon nieruchomy. Poczekaj 5 s, zrób 3 zdjęcia."
scene S4-ciemno "" "Prawie ciemno (tylko światło z innego pokoju). Telefon nieruchomy. Zrób 2 zdjęcia i poczekaj, aż się zapiszą."
scene S5-zmiana-swiatla "" "Skieruj aparat na białą kartkę i przedmioty. Zgaś światło na 5 s, zapal, po 5 s zmień na lampę o innej barwie (jeśli masz). Na końcu 1 zdjęcie."
scene S6-zoom-2x "" "Dobre światło. Ustaw zoom 2x (suwak), poczekaj na ostrość, 2 zdjęcia."
scene S7-zoom-4x "" "Dobre światło. Ustaw zoom 4x, poczekaj na ostrość, 2 zdjęcia."
scene S8-przod "" "Przełącz na przednią kamerę. 2 zdjęcia z twarzą w kadrze (twarz zostaje tylko na tym komputerze), potem 1 bez twarzy. Wróć na tylną."
scene S9-wideo-1080p "" "Przełącz na wideo 1080p. Nagraj ok. 20 s idąc przez pokój, zatrzymaj, wróć do zdjęć i zrób 1 zdjęcie."
scene S10-spust-caf-stary "$V.cafwait=0" "Ustaw ostrość na bliski przedmiot (30 cm), potem szybko przenieś aparat na daleki i NATYCHMIAST naciśnij spust, zanim obraz się wyostrzy. Powtórz 5 razy (przed każdym poczekaj 3 s na bliskim)."
scene S11-spust-caf-nowy "$V.cafwait=1" "To samo co w S10 (5 razy), teraz z poprawką: zdjęcie powinno powstać dopiero po wyostrzeniu, najpóźniej po 5 s. Zapamiętaj, czy któreś było nieostre albo nie powstało."
if [ ${#WANT[@]} -eq 0 ] || [[ " ${WANT[*]} " == *" S12 "* ]]; then
  printf '\nCzy paczki L1 i L2 (lampa) są wgrane i lampa była sprawdzona według ich instrukcji? [t/N]: '
  read -r lamp || lamp=n
  case "$lamp" in
    t*) scene S12-lampa "" "Półmrok. Włącz lampę (tryb zawsze), 2 zdjęcia z odstępem co najmniej 10 s, potem WYŁĄCZ lampę. Nie świeć w oczy. Przy zapachu lub mocnym grzaniu przerwij.";;
    *) echo "Scena z lampą pominięta.";;
  esac
fi
say "Koniec. Analiza:"
echo "python3 $P/../rear-fix/codex-stages/W13-diagnostyka-domkniecie/tests/analiza/analiza.py $OUT -o $OUT/analiza.txt"
exit "$FAILED"
