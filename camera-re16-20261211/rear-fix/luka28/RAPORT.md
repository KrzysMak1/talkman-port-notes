# LUKA 28 — metadane DNG Lumii 950

## Stan prac

Punkty wyjścia to raport neon-p4, mapa LUK 28 i `specs/front-camera-and-dng.md`. Ścieżka `decomp/Icaros.dll/` zawiera starsze eksporty C. Do analizy binarnej używam ARMv7 PE z `publish-prep/extract/mainos/files/Windows/System32/Icaros.dll` (SHA-256 `d30b51a1827f9af6a68de03073d660fb11b75d1be0dac06966818e07afeb4a44`) i lokalnego `local-resources/extracted/windows-camera-audio/qccamcore8992.sys` (SHA-256 `3c36766de08837d39409564773c4f9b1be2fa05796d1e9f1b1863fa25dc7389b`). Drugi plik jest identyczny z obrazem z MainOS.

Plan: wyeksportować funkcje z Ghidry, prześledzić czytnik i zapis tagów oraz porównać wynik z DNG z Windows. Następnie w HAL3 podpiąć potwierdzone metadane bieżącej klatki za `persist.vendor.camera.talkman.re16.dngwin=1`, zapewnić przejście aplikacji do DngCreator i zweryfikować ścieżkę offline.

## Dowody z kodu Windows

- Ghidra 12.2 otworzyła oba obrazy i wyeksportowała C z instrukcjami i odwołaniami w `decomp/`. Skrypt powtórzeniowy to `scripts/export-ghidra.sh`.
- `Icaros:0x1019d1a8` wiąże wejścia CDCC/NVM z obiektem kodera (`+0x78/+0x7c` w obiekcie podrzędnym), następnie konfiguruje go przez `0x1019da88 → 0x101abf24` i `0x1019d4b0 → 0x101ac49c`. `0x100e2384`, `0x100e259c` i `0x100e294c` należą do czytnika: pobierają odpowiednio zapisane trzy rationals `0xc628`, BlackLevel `0xc61a` (do wewnętrznego skalarnego Lin.BlackLevel pobiera pierwszy element) oraz dwa DOUBLE typu TIFF 12 z `0xc761`.
- Właściwy zapis szumu jest w `qccamcore:0x4db9fc` (wywołanie `0x4a043e`), a odpowiednik w Icaros to funkcja z instrukcją `0x101bf5bc`. Sterownik rezerwuje **jedną parę** w `0x4a13f4–0x4a1402`, wspólną dla R/G/B. `0x459be6/0x459bea` przenosi dolne 32 bity obu wyników int64 z `0x449cdc`. `0x4dba56–0x4dba66` interpretuje je jako signed int32 i dzieli przez `2^35` (stała double `0x4dbab8`). Jeżeli `P1_signed32 <= 0`, zapisuje `(0,0)`, a w pozostałych przypadkach `S = P1_signed32 / 2^35`, `O = abs(P2_signed32) / 2^35`. To stałoprzecinkowe składowe wariancji znormalizowanej `var(x) = S*x + O`. Brak dodatkowego dzielenia przez DN, white lub zakres white−black w zapisie tagu.
- `0x459bd2–0x459bda` daje `g = (AG_q8 * DG_q8) >> 8`. `0x449cdc` liczy `P1 = ((a1*g)>>4)+a0`, `P2 = ((((b2*g)>>10)*g)>>7)+((b1*g)>>7)+b0` dla krańcowych węzłów temperatury, a `0x44b2fc` interpoluje już obliczone wyniki przez dzielenie całkowite. `0x4446b8` wybiera alternatywny zestaw „PedestalRemoved” zależnie od właściwości DCC i trybu. RAW16 z zachowanym pedestałem używa zestawu podstawowego. Oryginalny parser DCC (`0x456c88 → 0x49b348`) zwrócił dla obu dostarczonych DCC węzły 20, 40 i 60°C o identycznych współczynnikach w obrębie danego sensora. Temperatura może zmienić model w Windows przy innych tabelach. Dla tych DCC zarówno zestaw podstawowy, jak i alternatywny są temperaturowo stałe. Dla podstawowych węzłów `0AEACA05.dcc` odpowiadające rekordy są przy offsetach `0x2e912/0x2e926/0x2e93a`, a w `0A214000.dcc` przy `0xbbfe/0xbc12/0xbc26`.
- `0x44a4fc` wybiera tabelę DG, gdy DG > 256 i wszystkie cztery tablice istnieją, w pozostałych przypadkach tabelę AG. `0x44a460` przycina zakres gainu i interpoluje pedestał, zaokrąglając do DN przez `float + 0.5` i obcięcie. Tabele dostarczonych DCC mają tę samą krzywą dla czterech kanałów. Tył AG (Q8: 256/512/1024/2048) daje 64/64/64/65 i DG daje 65. Przód AG daje 66/66/66/65 i DG daje 64. `0x4a0604 → 0x4db55c` zapisuje cztery SHORT w kolejności wynikającej z CFA. Funkcja BLC nie przyjmuje temperatury. Rozdział AG/DG może zmienić BlackLevel przy takim samym całkowitym gainie.
- Live AWB: `0x48efa4` przenosi neutral AWB do CResults (`+0x6e8/+0x6ec/+0x6f0`), `0x459bec–0x459bfc` kopiuje go do parametrów enkodera, a `0x4a03de–0x4a0428` zapisuje trzy rationals z mianownikiem 10000. Nie ma tu przeliczenia z ISO ani temperatury fizycznej sensora. Android może użyć gotowego neutral z tej samej klatki lub wyznaczyć go z jej gainów RGGB.

## Wdrożenie i ograniczenia

- `QCamera2/HAL3/talkman_dng_win.h` zawiera fabryczne krzywe obu sensorów, odtworzenie gainu oraz przeliczenia metadanych. W `QCamera3HWI.cpp` bramka obejmuje wynik żądania z buforem RAW16, standardowe Bayer CFA, sensor 10-bitowy oraz pozycję front/rear. `persist.vendor.camera.talkman.re16.dngwin` domyślnie wynosi 0. HAL zapamiętuje wartość na czas procesu, więc po zmianie trzeba zrestartować proces HAL albo urządzenie.
- Do `ANDROID_SENSOR_NOISE_PROFILE` trafiają cztery identyczne pary `S/O` w kolejności CFA. `DngCreator` grupuje je w trzy płaszczyzny kolorów i zapisuje sześć liczb. Windows zapisuje równoważny model jako dwa DOUBLE wspólne dla wszystkich płaszczyzn. `ANDROID_SENSOR_DYNAMIC_BLACK_LEVEL` zawiera cztery oszacowane wartości DN, także w kolejności CFA. WhiteLevel pochodzi z istniejącej charakterystyki RAW.
- Androidowy ISO klatki odpowiada nominalnemu gainowi Clark `ISO/50`. Obliczenie odtwarza kwantyzator Clark (callback Thumb ELF `0x10e8`) i Ducati (`calculate_exposure`), ogranicza gain cyfrowy do zakresu sensora i uwzględnia tryby `wingainsplit` oraz `winfrontgain`. Windowsowy bazowy ISO 80 dotyczy skali Windows, więc podstawienie go do androidowego ISO zmieniłoby gain. Wartości AG/DG są estymacją z klatki. Dostępny `sensor_ack` potwierdza zakończony zapis sterownika bez powiązania z klatką, więc użycie ostatniego ACK mogłoby dobrać ekspozycję z innego zdjęcia. Brak lub nieprawidłowe ISO pozostawia zwykłą ścieżkę metadanych. Na telefonie pozostaje porównać pedestał RAW z oszacowaniem w ciemnych klatkach dla obu sensorów.
- `AsShotNeutral` najpierw korzysta z poprawnego neutral zgłoszonego przez sterownik dla tej klatki. W razie jego braku korzysta z jej `COLOR_CORRECTION_GAINS` jako `(G/R, 1, G/B)`, gdzie `G` jest średnią dwóch zieleni. Odrzuca NaN, nieskończoność, niepoprawne gainy i wartości poza zakresem reprezentacji. Przy braku obu źródeł HAL nie ma wiarygodnego neutral dla tej klatki.
- [Łatka APK](talkman_camera_app-dngwin.patch) wybiera `DngCreator` dla wyniku oznaczonego `org.lineageos.lumia.camera.dngWin`. Aplikacja nie musi czytać właściwości vendor. Gdy ARC DNG jest wyłączony, istniejąca aplikacja już używa `DngCreator` i wykorzysta nowe metadane także bez łatki. Konfiguracja RAW przodu w aplikacji już uwzględnia `getHighResolutionOutputSizes(RAW_SENSOR)`. W nowej ścieżce przedni DNG łączy metadane Ducati z istniejącymi charakterystykami i macierzami Androida. Oryginalny frontowy profil barwny CDCC+NVM nie jest potwierdzony. Lokalny testowy wynik przedniego enkodera Icaros ma jednostkową ColorMatrix1 i Illuminant1=0, co nie dostarcza profilu do wdrożenia.
- Wybrano ścieżkę HAL3/DngCreator. Protokół ARC i jego prosty enkoder TIFF nie wymagają zmiany. Kopie czterech edytowanych plików HAL są w `orig/`. APK przygotowano w formie łatki.

## Weryfikacja offline

```sh
PYTHONDONTWRITEBYTECODE=1 python3 camera-re16-20261211/rear-fix/luka28/tests/test_dngwin.py
```

- **PASS**. 13 wartości ISO od 50 do 12800 porównano z oryginalnym kalkulatorem Clark w Unicorn. Produkcyjny C++ porównano z `0x449cdc → 0x4db9fc` i `0x44a4fc` dla 26 wektorów na sensor, w siedmiu temperaturach od −128°C do 90°C, z odczytem tabel przez oryginalny parser obu DCC. Sprawdzono dokładne pary double, cztery wartości BlackLevel, próg zaokrąglenia analogowej krzywej, ujemny P2 i obcięcie do dolnego słowa. Osobne asercje sprawdzają przeliczenie RGGB na neutral oraz odrzucanie niepoprawnych danych. [Log testów](tests.log)
- **PASS**. Łatka aplikacji przechodzi `patch --dry-run -p1`. Zmieniony `RawImage.java` skompilowano na kopii tymczasowej względem Android API 32, z atrapami dwóch lokalnych zależności aplikacji. To sprawdzenie kompilacji pliku, bez budowy APK. [Log kompilacji Java](app-test.log)
- Odczyt TIFF istniejących plików RAW potwierdził przedni DNG Androida o wymiarach 2592×1944 z tagami BlackLevel i AsShotNeutral, lecz bez NoiseProfile. Tylny plik z tego samego zestawu miał sześcioliczbowy NoiseProfile z O=0. Próbka z uruchomienia oryginalnego enkodera Windows na wejściu testowym potwierdziła zapis jednej pary `S/O`. To materiały archiwalne, bez klatki z nowej binarki. [Odczyt tagów](dng-fixtures.log)

## Build i moduły

```sh
build-host/run-ubuntu -C android-19 /bin/bash -lc 'source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && m -j12 camera.msm8992'
build-host/run-ubuntu -C android-19 /bin/bash ../camera-re16-20261211/rear-fix/luka28/scripts/build-kati-ninja.sh
```

Pierwsza komenda zakończyła się błędem `setsockopt: operation not permitted` przy `out/.path_interposer_log`, przed kompilacją. Bezpośrednie Kati i Ninja w tym samym kontenerze Ubuntu i przy tym samym lunchu zakończyły się kodem 0. Ostatni przebieg skompilował zmieniony HAL i zainstalował wynik w 6/6 krokach. [Log m](build.log) · [Log Kati i Ninja](build-kati-ninja.log)

Do późniejszego testu potrzebny jest **`camera.msm8992.so`** z `android-19/out/target/product/talkman/vendor/lib/hw/` (ARM32, 591500 B, SHA-256 `4fd763c3e0a58583c166469f7a9bf061961ec7153e5319bfc9305b596009d34a`). Jeśli aplikacja ma automatycznie wybierać nową ścieżkę przy jednoczesnym `arc_dng=1`, należy zbudować APK po zastosowaniu łatki.

## Sprawdzenie DNG na komputerze

Po ustawieniu `dngwin=1` i restarcie HAL zapisać JPEG+DNG osobno z obu aparatów. Do porównania zebrać serię przy kilku ISO i dwóch różnych oświetleniach z automatycznym balansem bieli oraz serię kontrolną przy `dngwin=0`. Przy aktualnym APK bez łatki wyłączyć `persist.debug.lumia.arc_dng`, żeby zdjęcie przeszło przez DngCreator.

```sh
dng_validate -v przod.dng
dng_validate -v tyl.dng
exiftool -G1 -a -s -ISO -CFARepeatPatternDim -CFAPattern2 -NoiseProfile -BlackLevel -AsShotNeutral przod.dng tyl.dng
```

`NoiseProfile` z HAL ma trzy identyczne pary `S/O` dla płaszczyzn RGB. Przy zmianie ISO porównać je z odpowiednim wektorem modelu, a `BlackLevel` z ciemnym RAW i oczekiwanym wyborem tabeli AG/DG. Przy zmianie oświetlenia porównać `AsShotNeutral` z neutral klatki i jej gainami zapisanymi w CaptureResult. W obu plikach zweryfikować rozmiar i układ CFA. Przy `dngwin=0` pliki wracają do dotychczasowej ścieżki.
