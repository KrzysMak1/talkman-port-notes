#!/bin/bash
# Nakłada stos łatek aparatu ROM v22 (Claude, 6.12.2026).
#   apply-v22.sh check   – próba na kopii plików (nic w drzewie nie zmienia)
#   apply-v22.sh apply   – kopia oryginałów do android-19-port/fixes-20261129-orig/v22/, potem nałożenie na drzewo
# Kolejność: główny stos v22 jak w camera-re11-20261205/quality/tools/patch_matrix.py
# (re8, re9 bez flash2/03, re10 bez hill/hill2, quality 10–16), potem re11 srgb 01–03,
# speed2 02 (zastępuje speed/01), speed2 01 (Aparat 9658, nagłówek manifestu po 9657).
# Lampa Hill (hill, hill2) to osobny obraz – nie wchodzi do v22.
set -euo pipefail
W=$WORK
cd "$W"
MODE=${1:-check}

mapfile -t MAIN < <( { ls camera-re8-*/*/patches/*.patch camera-re9-*/*/patches/*.patch | LC_ALL=C sort;
                       ls camera-re10-*/*/patches/*.patch | LC_ALL=C sort;
                       ls camera-re11-20261205/quality/patches/*.patch | LC_ALL=C sort; } \
  | grep -v -e '/hill/' -e '/hill2/' -e 'flash2/patches/03-aec-native-flash.patch' )
EXTRA=(camera-re11-20261205/srgb/patches/01-winsrgb-protocol-shadow.patch
       camera-re11-20261205/srgb/patches/02-winsrgb-clark-observe.patch
       camera-re11-20261205/srgb/patches/03-boot-winsrgb-vfe-trace.patch
       camera-re11-20261205/speed/patches/01-arcfast-wait-timing.patch)
# speed2 (poziom 2) z temp2: gotowe źródła z camera-re11-20261205/speed2/tests/native.sh (README speed2 §32)
ARC=android-19/device/msft/talkman/camera/windows_arc
SP2=camera-re11-20261205/speed2
SP2_COPY=("$SP2/build/talkman_icarosd-v22-temp2.c:$ARC/talkman_icarosd.c"
          "$SP2/build/talkman_arc_wait-v22-temp2.h:$ARC/talkman_arc_wait.h"
          "$SP2/src/$ARC/talkman_arc_hdr_temperature.h:$ARC/talkman_arc_hdr_temperature.h")
APP=camera-re11-20261205/speed2/patches/01-aparat-9658-arcfast2.patch
app_patch() {  # nagłówek manifestu 9656→9657 (Aparat 9657 z flash2 jest już nałożony)
  sed -e 's/^-    android:versionCode="9656"/-    android:versionCode="9657"/' \
      -e 's/^-    android:versionName="1.56.2-lumia.40"/-    android:versionName="1.56.2-lumia.41"/' "$APP"
}
ALL=("${MAIN[@]}" "${EXTRA[@]}" "$APP")
FILES=$( { for p in "${ALL[@]}"; do grep -E '^\+\+\+ b/' "$p" | awk '{print $2}' | sed 's#^b/##'; done; echo "$ARC/talkman_arc_hdr_temperature.h"; } | LC_ALL=C sort -u)

if [ "$MODE" = check ]; then
  T=$(mktemp -d /tmp/claude-1000/v22check.XXXX)
  for f in $FILES; do [ -f "$f" ] && { mkdir -p "$T/$(dirname "$f")"; cp -p "$f" "$T/$f"; }; done
  ROOTDIR=$T
elif [ "$MODE" = apply ]; then
  B=android-19-port/fixes-20261129-orig/v22
  [ -e "$B" ] && { echo "Kopia $B już istnieje – przerwano"; exit 1; }
  mkdir -p "$B"
  for f in $FILES; do [ -f "$f" ] && { mkdir -p "$B/$(dirname "$f")"; cp -p "$f" "$B/$f"; }; done
  printf '%s\n' $FILES > "$B/FILES.txt"
  ROOTDIR=$W
else echo "użycie: $0 check|apply"; exit 2; fi

n=0
for p in "${MAIN[@]}" "${EXTRA[@]}"; do
  patch -d "$ROOTDIR" -p1 --fuzz=0 --forward --batch -s < "$p" || { echo "FAIL $p"; exit 1; }
  n=$((n+1)); echo "OK   $p"
done
# poziom 2 demona: sprawdź, że baza = temp2 + speed/01, potem podmień na gotowe źródła speed2
for pair in "${SP2_COPY[@]}"; do src=${pair%%:*}; dst=${pair##*:}; cp "$src" "$ROOTDIR/$dst"; echo "COPY $src -> $dst"; done
app_patch | patch -d "$ROOTDIR" -p1 --fuzz=0 --forward --batch -s || { echo "FAIL $APP"; exit 1; }
echo "OK   $APP (manifest po 9657)"
echo "NAŁOŻONO $((n+1)) łatek w trybie $MODE ($ROOTDIR)"
