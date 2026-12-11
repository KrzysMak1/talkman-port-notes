# Lumia 950 RM-1104 · tryby sensora i długość ramki w v22

v21 wybiera tryb Clark 0 w obu proporcjach zdjęć. W sesji 16:9 Aparat wystawia JPEG 5344×3008, ale równolegle żąda RAW 5344×3744. Clark wybiera tryb dla **całej sesji**. Film 1080p w smoke również współdzieli sesję z żądaniem większego zdjęcia 3840×2160 i włącza Clark 2. JPEG, MP4 i okno fizyczne sensora opisują różne etapy tego toru. [Log 16:9](../../camera-12l-20261129/smoke-v21/logcat.txt#L13144) · [Log wideo](../../camera-12l-20261129/smoke-v21/logcat.txt#L44960)

Dostarczam przełącznik `persist.camera.talkman.winmodes=1`. Zmienia wybór dla jednoznacznego, zgodnego żądania pełnego zdjęcia RAW10. Dla DPCM i długości ramki działa obserwacyjnie, a osobna łata jądra odczytuje rejestry przy starcie strumienia. Do aktywacji DPCM w tylnym torze i pisania FLL potrzebne są pomiary opisane niżej.

## Windows na własnych danych

- **[OWN-PROVEN]** W lokalnym `0AEACA05.dcc` DCC *n* odpowiada identyfikatorowi `0xff00+n−1`. DCC 1/2/3 mają RAW10 `0112=0x0a0a`, bez binningu. DCC 2, blok `ff01` od offsetu `0xAB1`, ustawia 5344×3008, okno `[0,504..5343,3511]`. DCC 3, `ff02` od `0xB8F`, ustawia 4992×3744, okno `[176,136..5167,3879]`. Żaden z 18 bloków trybów nie zawiera `0340` ani `0341`. [Odczyt katalogu DCC, PLL i Clark](evidence/tables.json)
- **[OWN-PROVEN]** DCC 4 ma 2672×1504, RAW10 i binning 2×2. Tryby 10/11 mają to samo okno i binning w DPCM `0x0a08`. DCC 12 ma 2496×1872 i binning 2×2. DCC 13 ma 2672×1504 w cropie 1:1, okno `[1336,1256..4007,2759]`, także DPCM. Przy czterech liniach zegara VT wzór PLL z lokalnych bajtów daje dla DCC 4 VT 460,8 MHz, dla 10–13 VT 595,2 MHz oraz OP odpowiednio 595,2 / 379,2 / 379,2 / 595,2 MHz. Tryby 10 i 11 mają ten sam limit wynikający z VT/FLL. Wybrania 10 przy 60 fps nie da się wyprowadzić z samej reguły najniższego OP. [Tabela](evidence/tables.json)
- **[OWN-PROVEN]** W 101 rekordach `EmbeddedDataLines` z lokalnej sesji Windows DNG kod formatu `0x0a08`, okno (0,504), wyjście 2672×1504, mnożniki VT/OP 124/79 i `0820=3033` wskazują DCC 11. Zarejestrowano `FLL=3293` i `LL=6024`, około 30,00 fps przy wyliczonym VT. Lokalny `R01_S1_auto16mp_try1.jpg` ma 5344×3008. Rekordy osadzone dokumentują tryb towarzyszącego strumienia, a sam rozmiar JPEG nie ujawnia okna sensora w klatce ekspozycji. [Wynik dekodera](evidence/tables.json)
- **[OWN-PROVEN]** W `qccamrearsensor_primarySMIApp8992.sys` wybór pod VA `0x4049A4` / plik `0x3DA4` przechodzi po liście trybów. Sprawdza różnicę proporcji `≤7`, maskę operacji, wymiary, interwał z wyjątkiem STILL, a dla częstotliwości powyżej 32 fps przechodzi do gałęzi HS video. To wspiera wybór zależny od żądania. Dane modelu nie obejmują rzeczywistych żądań AVStream dla wszystkich konkretnych scen. [Wybór trybu](evidence/windows-picker.asm)
- **[OWN-PROVEN]** Ten sam PE czyta limity `0x1138/39`, `0x1140`, `0x114A` i blok binned od `0x1700`. Zwykła gałąź obliczeń `0x412A88–0x412B10` / plik `0x11E88–0x11F10` liczy `min = max(window_h / (bin_y × sub_y) + min_blank, min_fll)` i `required = ((VT_Hz / fps100) × 100) / LL` z dwoma obcięciami. Dodatkowe gałęzie rozpatrują limit szybkości pikseli, blanking klienta i maksima FLL/LL. VA `0x411132–0x41113E` / plik `0x10532–0x1053E` podaje pole deskryptora `+0x8A` do zapisu słowa pod `0340`. Unicorn odtworzył sześć przypadków, w tym 2549 linii dla DCC 4 przy 30 fps i podanych limitach, 1590 po ograniczeniu przez aktywny obraz oraz przypadek dokładnego obcięcia 2666. [Odczyt limitów](evidence/windows-limits.asm) · [Obliczenie FLL](evidence/windows-fll.asm) · [Zapis 0340](evidence/windows-fll-write.asm) · [Replay](evidence/tables.json)
- **[EXTERNAL-ONLY]** 86 linii blankingu i 234 linie minimalnej ramki oraz cztery linie zegara VT odczytano na zewnętrznym egzemplarzu. Własny PE potwierdza adresy i algorytm, a zgodność DCC 11 z własnymi rekordami wspiera cztery linie VT. Własne limity Talkmana zmierzy `WINMODES_I2C`. Doniesienie o 4106 liniach i 18,6 fps dotyczy sterownika eksperymentalnego ET, a nie Androida v21 ani fabrycznej sesji Windows. [ET §4–5 i §10](../../camera-community-refs-20261204/ET-dev-ops_Lumia950XL-Camera/reverse-engineering/reports/SENSOR_MODE_SELECTION.md)
- **[EXTERNAL-ONLY]** Konkretne wybory DCC 3 dla zdjęcia 4:3, DCC 2 dla 16:9, DCC 12 dla wizjera 4:3, DCC 13 dla 1080p30 HQ oraz DCC 10 dla 1080p60 opisuje model ET. Brak rodzimego trybu DCC 3840×2160 jest **[OWN-PROVEN]**, a skalowanie wycinka DCC 13 w fabrycznym 4K pozostaje **[EXTERNAL-ONLY]**. 1080p30 bez flagi HQ może mieć odmienny wybór. W repozytoriach zewnętrznych użyłem wyłącznie opisów. Implementację i wartości wyprowadziłem z prywatnych danych właściciela. [Opracowanie §2.3](../../camera-parity-20261113/full-plan/ZRODLA-ZEWNETRZNE-APARAT-20261204.md#23-tryby-sensora-długość-ramki-liczba-klatek) · [ET §7 i §11](../../camera-community-refs-20261204/ET-dev-ops_Lumia950XL-Camera/reverse-engineering/reports/SENSOR_MODE_SELECTION.md) · [Plan ET](../../camera-community-refs-20261204/ET-dev-ops_Lumia950XL-Camera/reverse-engineering/reports/V054B_MODE_SWITCH_PLAN.md)

## Mapa Clark i różnice

**[OWN-PROVEN]** Wszystkie tryby tylnego Clark używają `0x0a0a` / RAW10 i nominalnie mają LL 6024. Geometria v21 to `longexp=1 windowsgeometry=1 fullraw=1`. Kolumna FLL to program tabeli i deskryptor, a FPS to ich iloraz `VT/(FLL×LL)`, bez bieżącej korekty ekspozycji. Model FLL Windows w tabeli stosuje założone 86/234 i zwykłą gałąź. [Właściwości](../../rom-current-20261124/ROM-12L-v21/properties-after-flash.txt) · [Geometria](../../android-19/device/msft/talkman/camera/sensors/imx230_long_exposure/windows_geometry.c) · [Deskryptory z ELF](evidence/tables.json)

| Clark ID | Donor → v21 | Binning i typ Clark | FLL / VT / FPS nominalne | Najbliższe okno DCC |
| --- | --- | --- | --- | --- |
| 0 | 5344×4016 → 5344×3744 RAW, po bocznym cropie 4992×3744 | 1×1, zwykły | 4150 / 600 MHz / 24,00 | DCC 1 dla RAW. DCC 3 dopiero przy `fullraw=0` |
| 1 | 5344×4016 → 4992×3744 | 1×1, wolny wariant Clark | 4200 / 360 MHz / 14,23 | DCC 3 geometrycznie. Inny timing i program |
| 2 | 5344×3006 → 5344×3008 | 1×1, zwykły | 3320 / 600 MHz / 30,00 | DCC 2 geometrycznie, z innym VT/OP/FLL |
| 3 | 4664×2624 | 1×1, zwykły, cyfrowy crop/skalowanie | 3104 / 561 MHz / 30,00 | Okno analogowe DCC 2, brak identycznego wyjścia |
| 4 | 1336×752 | 4×4, HFR | 842 / 600 MHz / 118,30, deskryptor 120 | DCC 14 tylko jako przybliżony odpowiednik funkcji, 1284×724 crop, DPCM |
| 5 | 5344×3006 → 5344×3008 | 1×1, flaga 4 Clark | 3320 / 600 MHz / 30,00 | DCC 2 geometrycznie. Osobny program Clark |
| 6 | 4664×2624 | 1×1, flaga 4 Clark | 3104 / 561 MHz / 30,00 | Okno DCC 2, jak 3, z osobnym programem |

### Sesje odtworzone w ROM v21

| Żądanie | v21 **[OWN-PROVEN]** | Różnica względem Windows |
| --- | --- | --- |
| 4:3 zdjęcie | ID 0, wejście 5344×3744, limit 23,95 przy żądaniu 30. JPEG 4992×3744, DNG 5344×3744. [Tryb](../../camera-12l-20261129/smoke-v21/logcat.txt#L1355) · [DNG](../../camera-12l-20261129/smoke-v21/logcat.txt#L6433) | **[OWN-PROVEN]** RAW v21 jest szerszy o 352 kolumny od DCC 3. Oba RAW10 bez binningu. Clark FLL 4150 przy 600 MHz, DCC 3 bez FLL w bloku, model 3830 przy 476,16 MHz daje 20,64 fps. **[EXTERNAL-ONLY]** DCC 3 dla fabrycznej ekspozycji 4:3. |
| 16:9 zdjęcie | ID 0, limit 23,95, fizycznie 5344×3744. JPEG 5344×3008, równoległy RAW nadal 5344×3744. [Strumienie](../../camera-12l-20261129/smoke-v21/logcat.txt#L13144) · [Tryb](../../camera-12l-20261129/smoke-v21/logcat.txt#L13275) | **[OWN-PROVEN]** 736 dodatkowych linii readoutu w Androidzie względem DCC 2 i inny FLL/VT. Format i binning są takie same. DCC 2 z założonym blankingiem ma FLL 3094 i 25,55 fps. **[EXTERNAL-ONLY]** DCC 2 jako faktyczny wybór do zdjęcia. |
| Podgląd w sesji zdjęcia | ID 0, m.in. podgląd 1920×1080 ze wspólnym RAW i JPEG. Żądane 30, cap 23,95. [Sesja](../../camera-12l-20261129/smoke-v21/logcat.txt#L13144) · [Cap](../../camera-12l-20261129/smoke-v21/logcat.txt#L13282) | **[OWN-PROVEN]** W porównaniu z DCC 11 z rekordów Windows Clark czyta pełne RAW10, bez binningu, 4150 linii przy 600 MHz. Rekord DCC 11 to 2672×1504, bin2, DPCM i 3293 linii przy 595,2 MHz. **[EXTERNAL-ONLY]** DCC 12 dla podglądu 4:3, model 3293 linii przy 30 fps. W smoke brak osobnej sesji Androida wyłącznie z powierzchnią podglądu. |
| 1080p30 | Przełączenie 0→2→0, sensor widzi żądanie 3840×2160 z maską `81a`, koder i MP4 1920×1080. ID 2 dostarcza 5344×3008. Koder około 29,70 fps, mediana 141 kolejnych przerw `WINEIS_BUFFER` to 33,423 ms, około 29,92 fps. [Koder](../../camera-12l-20261129/smoke-v21/logcat.txt#L44519) · [Tryb](../../camera-12l-20261129/smoke-v21/logcat.txt#L45156) · [Stop](../../camera-12l-20261129/smoke-v21/logcat.txt#L48851) · [MP4](evidence/smoke-video.txt) | **[OWN-PROVEN]** Clark 2 vs DCC 13 to pełne okno vs centralny crop 2672×1504, oba 1×1, RAW10 vs DPCM, 3320/600 MHz vs model 3293/595,2 MHz dla 30 fps. **[EXTERNAL-ONLY]** Zastosowanie DCC 13 w Windows HQ. |
| 4K30 i 1080p60 | Brak nagrania obu przypadków w smoke/regresji. Wewnętrzne żądanie 3840×2160 z wiersza 1080p pozostaje dowodem jedynie na rozmiar sesji. Przedni ID 4 przy 30 fps jest odrębnym indeksem przedniej biblioteki. [Smoke](../../camera-12l-20261129/smoke-v21/smoke.md) · [Regresja](../../android-19-port/regress-results/v21-20261204/result.md) | **[OWN-PROVEN]** Tabela Clark nie ma tylnego 1920×1080@60, tryb 4 ma tylko 1336×752. Tabela DCC nie ma rozmiaru 3840×2160. DCC 10 deklaruje 2672×1504 bin2 DPCM, model FLL 1646 przy 60 fps. **[EXTERNAL-ONLY]** Fabryczny wybór 10 dla 60 oraz upscaling 4K z 13. Różnic rzeczywistych FPS i FLL z v21 brak podstaw do wyliczenia. |

**[OWN-PROVEN]** Starsze serie v19 `logcat-winflash0`, `logcat-noguard` i `logcat-final` też pokazują 0→2 w wideo. To wskazuje, że ten wybór nie pojawił się wraz z opcjami v21. W dmesg v21 jest 10 wpisów `0xa28` i osobny status `0x80c8079e` po rozpoczęciu wymiany strumieni. Licz je od granicy konkretnej sesji. **[INFERRED]** Bez skojarzenia FLL, CSID, CAMIF i klatek nie da się przypisać tych błędów polityce wyboru lub PDAF. [v19](../../camera-12l-20261129/all-fixes-v19-20261203/README.md) · [dmesg v21](../../camera-12l-20261129/smoke-v21/dmesg.txt#L6603)

## Łaty dla v22

| Łata | Włączenie i zachowanie |
| --- | --- |
| [01 · winmodes Clark](patches/01-winmodes-clark.patch) | `persist.camera.talkman.winmodes=1`, domyślnie 0. Dodaj do właściwości v22 z aktywnym wariantem źródłowym i `longexp=1`. Odczyt przy otwarciu biblioteki w `qcamerasvr`. Obowiązują warunki ABI re5/re8. Dodatkowo sprawdza adres tablicy rozszerzenia `lib+0x1734 → ELF VA 0x9C18`, trzy adresy funkcji, sygnaturę kodu selektora oraz liczniki i kształt tabel. |
| [02 · jądro, odczyt WINMODES_I2C](patches/02-kernel-winmodes-readback.patch) | Wymaga boot v22 z łatą. Parametr `/sys/module/msm_sensor/parameters/talkman_winmodes_trace` domyślnie 0. Ustaw 1 wyłącznie na serię odczytów. Wykonuje 11 synchronicznych odczytów po udanym zapisie `0100=1` dla `mot_imx230`. W trybie zgodności 32-bit korzysta z istniejącego wywołania diagnostyki po zapisie I²C. |

**[OWN-PROVEN]** Clark `sensor_pick_resolution` pobiera prywatny callback przy VA `0x132CA–0x132DC` z rozszerzenia deskryptora. Oryginał pod VA/plikiem `0x1710` wybiera według maski wideo, ustawień Clark i żądania zespołu strumieni. Nowy callback najpierw wywołuje oryginał. Może wybrać istniejący ID 0 lub 2 dla jednoznacznego zdjęcia o rozmiarze dokładnie 4992×3744 lub 5344×3008. Warunki obejmują brak RAW w masce, tryb zwykły zamykający żądany rozmiar, brak aktywnej flagi PDAF dla trybu docelowego, zgodne RAW10 w CSI, zerowy crop deskryptora oraz zgodne rozmiary i timing w opisie i tabeli. Pozostałe żądania używają indeksu Clark. Unicorn sprawdził oryginalny callback i zmianę 0→2 przy czystym żądaniu 5344×3008 oraz 2→0 przy dokładnym 4992×3744 z `fullraw=0`. Z konfiguracją v21 zdjęcie w Aparacie pozostaje sesją wielostrumieniową z ID 0. [Wywołanie Clark](evidence/clark-picker-caller.asm) · [Oryginał](evidence/clark-picker.asm) · [Replay](tests/replay_picker.py)

**[INFERRED]** Główny brak przed aktywnym przełączeniem w podglądzie i wideo to mapa żądania Camera2 do strumieni Clark oraz konfiguracja tylnego DPCM dla konkretnego ID, jego wyjść i statystyk. Clark opisuje RAW jako 5344×3744 nawet przy JPEG 16:9. Wybranie DCC 11/12/13/10 pod istniejącym ID z mniejszym oknem i innym formatem wymaga zmiany negocjacji buforów RAW/CAMIF, formatu CSI, kalibracji fazy, ścieżek ARC i strojenia dla wideo. Przedni Ducati potwierdza dekodowanie DPCM na tym SoC, lecz używa osobnego routingu i tabel. Zmiana samego `0340` może zostać nadpisana przez `sensor_set_fps` lub program ekspozycji. Wpis `fll_model` daje model bazowy ze sterownika Windows, a nie zapis rejestru. W logu `role` to 0 wizjer, 1 zdjęcie, 2 wideo, 3 sesja z RAW. `dcc_model=0` oznacza brak dopasowania dla wymiarów żądania zbiorczego. W filmie 1080p z wewnętrznym żądaniem 3840×2160 spodziewam się właśnie 0. [DPCM przodu](../../android-19/device/msft/talkman/camera/sensors/ducati/README.md) · [Obsługa RAW w HAL](../../android-19/device/msft/talkman/camera/QCamera2/HAL3/talkman_arc_hal.cpp)

Ryzyka próby to krótsze pole viewfindera w sesji czystego zdjęcia po zmianie 0→2, zmiana maksymalnej szybkości, różnice crop/AF oraz latencja przy synchronicznych odczytach. Porównanie obrazu i FPS A/B wykonaj przy wyłączonej sondzie I²C, a odczyt uruchom w oddzielnej serii C. Kernel temp pozostaje wyłączony przez temp2/03. Hill jest osobną propozycją.

## Weryfikacja offline i zgodność nakładania

`bash camera-re10-20261204/modes/tests/offline.sh` uruchamia test C, Unicorn z rzeczywistym ELF Clark, skan własnych DCC/DNG i sześć replayów PE z przechwyceniem zapisu słowa pod 0340. Obie łaty przechodzą `patch -p1 --dry-run --fuzz=0` przeciwko v21. Po nałożeniu osobno pliki są bajtowo identyczne z kopiami w `src/`. ARM32 kompiluje wrapper, winmodes i geometrię. GCC AArch64 kompiluje pojedynczy `msm_sensor.c` z istniejącą konfiguracją w trybie odczytu. [Pełny zapis](evidence/verification.txt)

- Kolejności `winmodes → gainstats + pdaf2 + pdafall + temp2/02` i odwrotna względem winmodes przechodzą bez fuzz. Wynikowe pliki są identyczne bajtowo. Wspólny wrapper to gainstats/01, pdaf2/01 i pdafall/01. Wspólne `msm_sensor.c` to pdaf2/02 i temp2/02. Kod winmodes wpina się po inicjalizacji geometrii i PDAF, sprawdza finalny deskryptor i zostawia tablice I²C oraz pola PDAF do dyspozycji tych łatek.
- detail2, eiswarp 01/90, toneidx, colour3, flash2 01–03, temp2 01/03 i toneidx2 mają rozłączne ścieżki względem winmodes. PDAFALL/02 zmienia CSID/VFE w innych plikach. Wstępny konflikt `flash2/03 × toneidx2/01` w `aec_live.c` jest już udokumentowany przez PDAFALL. [Analiza stosu v22](../pdafall/README.md#weryfikacja-offline-i-integracja)

## Próba telefonu dla Claude

Obraz v22 z łatą 01, z łatą 02 w boot do serii C. Przygotuj statyw, nieruchomą tablicę z ukośną krawędzią 3–7°, drobnym drukiem w środku i rogach, szarą kartą i ramką do oceny pola widzenia. Daj ciągłe światło pozwalające na czasy krótsze niż 1/120 s w próbie 60 fps. W Aparacie wybierz tył, 1×, Camera2, folder **DCIM/LumiaCameraTest**, wyłącz SAF, błysk, HDR/Rich Capture i automatyczny zoom. Dobierz ostrość i WB ręcznie, zachowaj ustawienia dla pary. Dla każdej pary zrób po trzy zdjęcia lub trzy nagrania. Jeśli testujesz Windows na tym samym egzemplarzu, użyj tego samego kadru, ekspozycji i oświetlenia oraz katalogu prób na multimedia.

Uruchom niżej polecenia z katalogu `work`. Funkcje zostaw w tej samej sesji bash. Tryb aparatu wybierz przed każdą próbą w jego UI. Marker `ACTION_...` postaw po ustabilizowaniu wizjera i bezpośrednio przed pierwszym naciśnięciem spustu.

```bash
adbw() { adb -s <SERIAL> "$@"; }
adbw root
adbw wait-for-device
D=camera-re10-20261204/modes/phone
mkdir -p "$D"
P=org.lineageos.lumiacamera
C="$P/net.sourceforge.opencamera.MainActivity"
SN=/sys/module/msm_sensor/parameters
MEDIA=/sdcard/DCIM/LumiaCameraTest
prop=persist.camera.talkman.winmodes
old_win=$(adbw shell getprop "$prop" | tr -d '\r')
old_ack=$(adbw shell getprop persist.camera.talkman.ackdiag | tr -d '\r')
old_trace=$(adbw shell "cat '$SN/talkman_winmodes_trace' 2>/dev/null || echo N" | tr -d '\r')
adbw shell getprop > "$D/props-before.txt"
adbw shell "mkdir -p '$MEDIA' && test ! -L '$MEDIA' &&
  cat '$SN/talkman_sensor_temp'"
adbw shell 'sha256sum /vendor/lib/libmmcamera_mot_imx230_longexp.so /vendor/lib/libmmcamera_mot_imx230_clark.so /vendor/lib/libmmcamera2_sensor_modules.so' > "$D/vendor-sha256.txt"
# talkman_sensor_temp oczekiwane N albo 0. Jeśli Y, ustaw 0 przed próbą.

media_list() {
  adbw shell "ls -1 '$MEDIA'" | tr -d '\r' | LC_ALL=C sort
}
restart_camera() {
  adbw shell 'stop cameraserver; stop qcamerasvr; sleep 1; start qcamerasvr; sleep 2; start cameraserver'
}
start_pass() {
  local name=$1 enabled=$2 reading=$3
  adbw shell am force-stop "$P"
  adbw shell "setprop '$prop' '$enabled'
    setprop persist.camera.talkman.ackdiag '$reading'
    if test -e '$SN/talkman_winmodes_trace'; then
      echo '$reading' > '$SN/talkman_winmodes_trace' || exit 1
    elif test '$reading' = 1; then
      exit 1
    fi" || return 1
  media_list > "$D/$name.before-files.txt"
  adbw shell dmesg > "$D/$name.dmesg-before.txt"
  adbw logcat -b main -b system -b crash -v threadtime -T 1 > "$D/$name.logcat.txt" &
  CAPTURE_PID=$!
  adbw shell log -t WINMODES_TEST "START_$name"
  restart_camera
  adbw shell 'date +%s; cat /proc/uptime; pidof mm-qcamera-daemon' > "$D/$name.clock.txt"
  adbw shell dumpsys media.camera > "$D/$name.camera-before.txt"
  adbw shell input keyevent KEYCODE_WAKEUP
  adbw shell wm dismiss-keyguard
  adbw shell am start -W -n "$C"
}
action() { adbw shell log -t WINMODES_TEST "ACTION_$1"; }
end_pass() {
  local name=$1 file
  adbw shell dumpsys media.camera > "$D/$name.camera.txt"
  adbw shell am force-stop "$P"
  sleep 2
  adbw shell log -t WINMODES_TEST "END_$name"
  adbw shell dmesg > "$D/$name.dmesg.txt"
  media_list > "$D/$name.after-files.txt"
  kill "$CAPTURE_PID"
  wait "$CAPTURE_PID" 2>/dev/null || true
  mkdir -p "$D/$name"
  while IFS= read -r file; do
    case "$file" in *.jpg|*.jpeg|*.dng|*.mp4) adbw pull "$MEDIA/$file" "$D/$name/" ;; esac
  done < <(LC_ALL=C comm -13 "$D/$name.before-files.txt" "$D/$name.after-files.txt")
  rg -n -i 'WINMODES_|New Res ID|SENSOR_SET_RESOLUTION|requested dim|capping to max|TALKMAN_AVC|Stream type.*Resolution|WINEIS_BUFFER|KERNEL_WRITE_SUCCESS|PDAF(ALL|2|_PROBE)|Fatal signal|CAMIF' \
    "$D/$name.logcat.txt" > "$D/$name.markers.txt"
  diff -u "$D/$name.dmesg-before.txt" "$D/$name.dmesg.txt" |
    rg -n '^\+.*(WINMODES_I2C|camif error|page fault|IOMMU.*fault|overflow|CSID)' \
    > "$D/$name.kernel-markers.txt" || true
}
```

Powtórz każdy wiersz z `start_pass A-<wiersz> 0 0`, `action A-<wiersz>`, `end_pass A-<wiersz>` i analogicznie `B-<wiersz> 1 0`. Dla odczytu stanu dodaj `C-<wiersz> 1 1` z jednym ujęciem. A/B bez ACK i sondy I²C. Przy braku właściwej opcji 4K lub 60 fps zapisz stan UI oraz `dumpsys media.camera` i oznacz daną próbę jako niedostępną. W przypadku istniejącego klienta Camera2 bez RAW, wykonaj też osobne próby JPEG-only z docelowymi rozmiarami i preview-only z jedną powierzchnią. Obowiązuje ten sam katalog zapisu.

| Wiersz | Akcja | Oczekiwane kontrole |
| --- | --- | --- |
| `still43` | 4:3 18,7 MP JPEG, potem osobny przebieg JPEG+DNG | Aparat z RAW, ID 0, JPEG 4992×3744 i DNG 5344×3744. `req=5344x3744 role=3 chosen=0`. Nominalny FLL 4150, cap 23,95. |
| `still169` | 16:9 16 MP, JPEG, potem kontrola w trybie bez ARC/RAW jeśli klient taką wystawia | W sesji Aparatu ID 0 i JPEG 5344×3008. Dla rzeczywistego żądania 5344×3008 bez RAW/wideo/HFR i z bezpiecznym deskryptorem `dcc_model=2 fll_model=3094 chosen=2`. C powinno pokazać Clark 5344×3008, LL 6024 i fizyczne FLL porównywalne z 3320, zależnie od AE. Aktywny PDAF docelowego trybu może zachować indeks natywny. |
| `preview43`, `preview169` | Ustaw docelowe proporcje, obserwuj wizjer 10 s bez spustu. Przełącz do wideo i do zdjęć. Dodatkowo pojedynczy strumień 800×600 lub 1920×1080, jeśli dostępny | Sesja wielostrumieniowa może pozostać ID 0. Dla czystych żądań `role=0` kandydaci 12 i 11, `fll_model=3293` przy 30 fps. Zapisz rozmiar fizyczny i efekt przełączenia. |
| `fhd30` | 1080p30 przez 12 s. Odcinek statyczny 4 s, kontrolowana panorama 4 s, zatrzymanie 4 s | Clark 0→2→0 przy takim samym przebiegu jak v21. `TALKMAN_AVC 1920x1080 fps=30`, stabilne ~30 fps, rozmiar klatek 1920×1080. `dcc_model=13` tylko gdy żądanie sensora faktycznie ma proporcje 1080p i rozmiar mieszczący się w 2672×1504 bez HFR. |
| `uhd30` | 3840×2160@30, te same odcinki | Rozmiar potwierdzi koder i MP4. Zapisz faktyczny ID i FLL zamiast wyciągać je z testu 1080p. Dla żądania 3840×2160 oczekiwany `dcc_model=0` i natywny wybór. |
| `fhd60` | 1920×1080@60, widoczny zegar lub jednostajny ruch obiektu, te same odcinki | Sprawdź równocześnie `hfr`, `fps100`, ID, wyjście kodera i różne klatki w próbce. Warunkiem 60 fps jest ~16,7 ms na nowe klatki. ID 4 daje tylko 1336×752. Kandydat 10 / FLL 1646 dla rzeczywistego żądania 1080p60 mieści się w modelu. Żądanie zastąpione większym zespołem strumieni może dać 0. |
| `night-long` | 4:3 przy 1 s, potem 10 ms w tej samej sesji | Kontrola integracji longexp i powrotu do krótkiej ekspozycji. Sprawdź zmianę `shift` i skuteczne FLL w ACK w serii C oraz zapis JPEG. |

W C oczekuj `WINMODES_INIT picker=clark-1711`, `WINMODES_PICK` oraz `WINMODES_I2C valid=0x7ff`. Maska ważności odpowiada kolejności pól od FLL do `min_binned_fll`, a 0 w nieważnym polu jest wartością zastępczą. Dla źródłowego v21 oczekiwany format `0x0a0a`, bin `0x0011` w 0 i 2. `clk_tree_vt=0x0104`, `min_fll=234`, `min_blank=86` i `min_binned_fll=234` potwierdzą liczby z hipotezy ET na Talkmanie. `TalkmanSensorACK KERNEL_WRITE_SUCCESS profile=0` pokazuje późniejszy program AE. Przy `shift>0` użyj FLL×2^shift jako długości efektywnej programu. Brak `WINMODES_PICK` przy obecnym `WINMODES_INIT` wskaże ścieżkę omijającą callback. Zestawiaj według czasu, żądania i kolejnych `New Res ID`. Przy komunikacie `WINMODES_REJECT` zachowaj skróty bibliotek i `logcat`.

Przy czarnym obrazie, serii nowych błędów CAMIF po stabilizacji sesji, nowych overflow/CSID, IOMMU page fault lub restarcie usług zakończ próbę i zachowaj log. Porównaj liczbę błędów na sekundę i moment względem `STREAM-ON/OFF`. Oddziel capping 30→23,95 od rzeczywistego rytmu buforów. Dla prób z błędem powtórz parę A/B po izolacji PDAF za pomocą wyłączenia `pdafall`, `pdafprobe`, `pdafbottom`, `pdafmotor` i `persist.camera.pdaf.enable`. Zapisz osobno te wartości i przywróć je po próbie. W parze z pozostawionym PDAF zachowaj `PDAF2_TABLE` i `PDAF2_I2C`, żeby rozróżnić flagę, program i stan danych.

Poniższe polecenia zestawiają klatki filmu i wywołują metryki obrazu z istniejącego `ab_kit.py`. Przy wykresie porównań zachowaj tę samą domenę JPEG/DNG, pozycję kratek, ekspozycję i ROI. W razie zmiany pola widzenia dopasuj wspólny fragment sceny przed porównaniem MTF50, kontrastu i poziomu szumu. Pozostaw natywne wymiary w raporcie.

```bash
for f in "$D"/{A,B}-*/*.mp4; do
  test -f "$f" || continue
  ffprobe -v error -select_streams v:0 -show_entries \
    stream=width,height,r_frame_rate,avg_frame_rate,duration,nb_frames \
    -of json "$f" > "$f.stream.json"
  ffprobe -v error -select_streams v:0 -show_entries \
    frame=best_effort_timestamp_time -of csv=p=0 "$f" > "$f.pts.csv"
  ffmpeg -nostdin -v error -i "$f" -map 0:v:0 -f null -
done
python3 -B - "$D" <<'PY' > "$D/image-metrics.json"
from pathlib import Path
import json
import sys
sys.path.insert(0, 'camera-re7-20261203/abkit')
from ab_kit import image_metrics
root = Path(sys.argv[1])
files = [p for p in root.glob('*/*') if p.parent.name.startswith(('A-','B-'))
         and p.suffix.lower() in {'.jpg','.dng','.mp4'}]
grey, edge = (0.16,0.43,0.12,0.14), (0.44,0.30,0.12,0.40)
print(json.dumps({str(p.relative_to(root)): image_metrics(p,grey,edge)
                  for p in sorted(files)}, indent=2, ensure_ascii=False))
PY
adbw shell am force-stop "$P"
adbw shell "setprop '$prop' '$old_win'
  setprop persist.camera.talkman.ackdiag '$old_ack'
  if test -e '$SN/talkman_winmodes_trace'; then
    echo '$old_trace' > '$SN/talkman_winmodes_trace'
  fi"
restart_camera
```

**Kryterium rozstrzygnięcia.** W zdjęciach porównaj wymiary poszczególnych strumieni i rzeczywisty readout. Jeżeli oba zdjęcia stale żądają wspólnego RAW 5344×3744, wybór między DCC 2 i 3 wymaga rozdzielenia ich sesji od RAW, a sama zmiana selektora sensora nie wystarczy. Dla wideo zapisz mapę żądania, odczyt FLL i cadence. Jeżeli C pokazuje nominalny FLL przy starcie, a ACK wysyła inny FLL w pierwszych klatkach, port wyliczania powinien wejść w tor FPS/AE, który gaśnie przy przejściu między trybami. Do potwierdzenia trybu fabrycznego 4K, 60 fps i rzeczywistej ekspozycji zdjęcia w Windows potrzeba dopasowanych rekordów rejestrów z tych sesji, w szczególności `0112`, `0340/42`, `0344–034F`, `0900/01` i PLL. Rozmiar pliku MP4/JPEG rozstrzyga wyłącznie wymiary wyjściowe.
