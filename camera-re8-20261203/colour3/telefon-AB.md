# A/B na RM-1104 · ROM v22 z łatą colour3

Wykonać na telefonie po włączeniu łaty do `libtalkman_windows_gamma.so`. Dla diagnozy pozostawić konfigurację obrazu v22 w obu fazach. Faza A ma `wincolourdiag=0`, faza B1 ma `wincolourdiag=1`, A1 powtarza A. W aktualnej łacie porównujemy wpływ diagnostyki i obserwujemy pakiety. Oba przełączniki obrazu, `wincontrast` i `winsrgb`, wymagają dalszej implementacji przed optycznym A/B.

## Z użyciem ab_kit.py

Przed pierwszym ujęciem sprawdzić w UI aparatu, czy miejsce zapisu to dokładnie `DCIM/LumiaCameraTest` i czy SAF jest wyłączony. Statyw, niezmienny kadr, zoom 1×, lampa i Rich Capture wyłączone. Zachować profil wideo i wersję aplikacji w protokole. Po każdym przejściu odczekać co najmniej 2 s stabilnego podglądu.

```bash
KIT=camera-re7-20261203/abkit/ab_kit.py
python3 -B "$KIT" plan colour2
python3 -B "$KIT" run colour2 --variant B1 --variant A1 --count 3 \
  --case rampa-0-jpg-ev0 --case rampa-0-mp4-ev0 \
  --case rampa-1-jpg-ev0 --case rampa-1-mp4-ev0
python3 -B "$KIT" run colour2 --variant B1 --variant A1 --count 3 \
  --case dzien-0-jpg --case dzien-0-mp4 \
  --case 2850K-0-jpg --case 2850K-0-mp4 \
  --case mieszane-0-mp4 --case dzien-1-mp4 --case 2850K-1-mp4
```

Zestaw automatycznie dodaje A, w B1 włącza także `ispackdiag=1 gammadiag=1 windiag=1`, restartuje `qcamerasvr`, zapisuje wizjer, logi, media oraz diagnostykę kernela i przywraca wcześniejsze wartości. Jeśli sesja zostanie przerwana w trakcie, użyć `python3 -B "$KIT" restore ŚCIEŻKA_SESJI`. Do izolacji samego `wincolourdiag` użyć procedury ręcznej poniżej.

- **Rampa K.** Szary klin, jasne okno, ciemna faktura i dwa pola o tym samym kolorze chromatycznym, lecz różnym Y. W 1080p30 nagrać 35 s. Pierwsze 5 s stabilne, pięć kroków światła w dół co 4 s, powrót do stanu początkowego. Zapisać obraz wizjera w stabilnej fazie i po zmianie światła. Powtórzyć tyłem, przodem i przy EV −1/+1, jeżeli krzywa w EV 0 nie zmienia banku ani FNV.
- **Tablica C.** ColorChecker, neutralna karta i jasna biel. Światło dzienne, 2850 K i mieszane. Na każdym iluminancie 3 zdjęcia i 3 filmy po 10 s lub czas wymagany przez zestaw. Ostrość i ekspozycję trzeba ustabilizować przed każdym ujęciem, a automatyczny WB musi dostać czas na reakcję. Zapisać w logu CCT, wejściowe AG/DG, tryb zdjęcia i czy użyto ARC. Do porównania toru sprzętowego użyć przede wszystkim MP4 i wizjera.
- **Przejścia.** Po osobnej, świeżej fazie B1 przejść wizjer → film → wizjer, przełączyć kamerę i wrócić. W 4:3 i przy ręcznym WB sprawdzić, czy pierwsze pakiety po powrocie do Auto mają nową macierz, a aplikacja zapisuje wszystkie próby. Próbę z lampą oznaczyć osobno, ponieważ konfiguracja v21 może ją blokować. Ten przypadek nie decyduje o wyniku zwykłego Auto.

## Ręczna izolacja i logi

Urządzenie `<SERIAL>`, konto z dostępem do restartu `qcamerasvr`. Ten blok poleceń jest dla operatora próby. Używać bieżącej aplikacji Aparat na v22, a po przerwaniu logowania wykonać `restore_colour3`.

```bash
D=camera-re8-20261203/colour3/phone
mkdir -p "$D"
A=(adb -s <SERIAL>)
PROP=persist.camera.talkman.wincolourdiag
"${A[@]}" shell getprop "$PROP" | tr -d '\r' > "$D/before-wincolourdiag.txt"
"${A[@]}" shell getprop ro.build.fingerprint > "$D/fingerprint.txt"
"${A[@]}" shell getprop | grep 'persist.camera.talkman' > "$D/properties.txt"
"${A[@]}" shell 'test -d /sdcard/DCIM/LumiaCameraTest && test ! -L /sdcard/DCIM && test ! -L /sdcard/DCIM/LumiaCameraTest'

phase_colour3() {
  local previous pid state value="$1"
  previous=$("${A[@]}" shell pidof qcamerasvr | tr -d '\r')
  "${A[@]}" shell am force-stop org.lineageos.lumiacamera || return 1
  "${A[@]}" shell "setprop $PROP '$value'" || return 1
  "${A[@]}" shell setprop ctl.restart qcamerasvr || return 1
  for i in {1..15}; do
    pid=$("${A[@]}" shell pidof qcamerasvr | tr -d '\r')
    state=$("${A[@]}" shell getprop init.svc.qcamerasvr | tr -d '\r')
    [[ "$state" == running && -n "$pid" && "$pid" != "$previous" ]] && return 0
    sleep 1
  done
  return 1
}
restore_colour3() {
  phase_colour3 "$(cat "$D/before-wincolourdiag.txt")"
}
phase_colour3 1
```

Przed uruchomieniem aparatu w terminalu B włączyć log. Zmieniać `RUN` dla każdej kamery, sceny i fazy. W terminalu A uruchomić `adb -s <SERIAL> shell am start -a android.media.action.STILL_IMAGE_CAMERA -p org.lineageos.lumiacamera`, potwierdzić folder zapisu w UI i wykonać scenę. W terminalu B zakończyć log przez Ctrl-C, po czym zebrać kernel i listę plików. Powtórzyć z `phase_colour3 0` jako A i A1, a po ostatniej fazie wykonać `restore_colour3`.

```bash
D=camera-re8-20261203/colour3/phone
RUN=B1-K-tyl
adb -s <SERIAL> logcat -b main -b system -b crash -v threadtime -T 1 |
  tee "$D/log-$RUN.txt" |
  grep --line-buffered -Ei 'ISP_COLOUR_(WRITE|WB|CC)|ISP_FRAME_EVENT|GAMMA_CONTEXT|CONSUMED_ORIGINAL_GAMMA|WINDOWS_BASE_GAMMA|WINDOWS_LTM_DMI|ORIGINAL_AWB_APPLIED|Windows base CCM consumed|Fatal signal|cannot locate symbol|linker'

adb -s <SERIAL> shell dmesg > "$D/kernel-$RUN.txt"
adb -s <SERIAL> shell ls -l /sdcard/DCIM/LumiaCameraTest > "$D/files-$RUN.txt"
grep -Ei 'cmd_data_offset|msm_isp_(send_hw_cmd|proc_cmd_list)|dmi|vfe' "$D/kernel-$RUN.txt"
```

## Odczyt wyniku

- **A i A1** mają zero markerów `ISP_COLOUR_*` z nowej fazy. Oba aparaty, wizjer, JPEG i film działają. Przy tej samej ekspozycji porównać w A/B1/A1 medianę Y, rozrzut i odstępy między timestampami. Duża zmiana czasu przy włączonym logowaniu jest wynikiem pomiaru.
- **K:** w B1 zestawić `GAMMA_G/B/R` po fd, indeksie węzła i czasie z `GAMMA_BANK`. Dla LA sprawdzić `bytes=256`, bank, `selectorBytes` i błędy zakresu w kernelu. Sprawdzić również CE/CS/SCE. Dla tej samej klatki wideo zapisać Y i `hypot(U−128,V−128)` w polach o różnych Y przy tej samej barwie, z zachowaniem macierzy i zakresu YUV z metadanych. Korelacja FNV z ruchem jasności zawęża podejrzane bloki. Ślad DMI i wartości Y/UV z klatki Windows są potrzebne do przypisania aktywnego konsumenta.
- **C:** zachować `ISP_COLOUR_WB` z dwiema liczbami, `ISP_COLOUR_CC` z 9 współczynnikami, 3 offsetami i q. Wspólne fd i `observedUs` łączą węzły z jednej listy. Zestawić z najbliższym `ORIGINAL_AWB_APPLIED`, `AWBframe`, CCT, AG/DG i typem strumienia. To korelacja list, nie przypisanie do fizycznej klatki. Dla ujęć o porównywalnej ekspozycji i źródle światła zmierzyć odchylenie neutralnych pól, ΔE tablicy i udział pikseli z klipem w R/G/B. Mierzyć osobno warianty ARC i warianty toru podglądu/wideo. Zanik markerów po długim strumieniu wymaga powtórki od świeżego procesu z uwagi na limit.
- **Kiedy pojawi się rzeczywista łata winsrgb:** dla zwykłego Auto zacząć od osobnych przebiegów `winsrgb=0/1/0` przy `wincolourdiag=1` i reszcie ustawień stale takiej samej. Porównać dla jednej pary wynik producenta, listę WB/CC i fizyczny efekt. Oczekiwane kody unity dla udokumentowanych wejść to WB `00800080/00000080` i CCM z 13 słowami przewidzianymi przez dany wynik, w tym q i offsety. Sprawdzić stabilność przy przejściu światła 2850 K → dzienne, programowanie początku i końca filmu, przełączenie kamer oraz powrót z ręcznego WB. Przerwać przy awarii usługi, utracie obrazu, trwałym klipowaniu lub jednostronnej zmianie WB/CC między trybami. Do pomiaru zgodności użyć dopasowanej fizycznej sceny referencyjnej Windows.

Wyniki fotografowania z każdej fazy mają pozostać w `DCIM/LumiaCameraTest`. Polecenia powyżej nie były uruchamiane na telefonie w tej rundzie.
