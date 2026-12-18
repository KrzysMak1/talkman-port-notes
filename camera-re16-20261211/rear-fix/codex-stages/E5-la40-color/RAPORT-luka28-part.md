# LUKA 28 (E5) - metadane Windows DNG także w torze ARC DNG (bez łatki aplikacji)

## Przyczyna
Tor ARC DNG (`persist.camera.talkman.arc_dng=1`, protokół v5) omija DngCreator i HAL3. Proces `talkman-icaros-dng` budował naglowek TIFF/DNG na sztywno: BlackLevel=64 (jedna wartosc SHORT), AsShotNeutral={7619,10000,5192}/10000, bez NoiseProfile (51041), tylko tyl. Metadane z luki 28 (HAL3, `QCamera3HWI.cpp`, `talkman_dng_win.h`) trafialy wiec tylko do DngCreator. Protokół v5 niesie tylko pakiet RAW (naglowek 56 B), nie wynik Camera2, a `talkman_icarosd.c` (poza zakresem edycji) nie przekazuje wyniku do workera.

## Rozwiazanie
Przy `persist.vendor.camera.talkman.re16.dngwin=1` (domyslnie 0 = naglowek bajt w bajt jak dotad):
1. HAL, w `translateFromHalMetadata` (te same wartosci, ktore juz wylicza dla DngCreatora: AG/DG, BlackLevel, noise S/O, neutral sterownika albo z `COLOR_CORRECTION_GAINS`), dopisuje rekord 80 B do pierscienia (16 ostatnich klatek RAW16) w `/data/vendor/camera/dngwin-meta-rear.bin` (przod: `-front.bin`, nieuzywany). Zapis calego pliku atomowo (mkstemp w tym samym katalogu + `fchmod 0644` + `rename`) pod mutexem. Rekord: wersja, flagi waznosci, timestamp ns, AG/DG Q8, black[4], noise S/O (bity IEEE), neutral 3x(num,den), numer sekwencji, suma FNV-1a. Plik: naglowek 16 B (`DWM1`, wersja, liczba slotow, rozmiar rekordu) + 16 slotow = 1296 B.
2. `talkman-icaros-dng` czyta plik (O_NOFOLLOW, dokladny rozmiar, walidacja struktury, sumy i wartosci: black <= 1023, S/O skonczone i >= 0, neutral > 0, brak nieznanych flag, kamera tyl) i dopasowuje rekord po timestampie z naglowka pakietu (slowa [10..11], ten sam ANDROID_SENSOR_TIMESTAMP, ktory aplikacja i tak sprawdza z wynikiem).
   - dopasowanie: tagi z rekordu, `source=hal`;
   - brak dopasowania, ale pakiet ma gainy ([12],[13] ustawione przez usluge z ISO, 256..16384): BlackLevel i NoiseProfile z gainow pakietu, stary neutral, `source=gains`;
   - nic z tego: stary naglowek, `source=none`.
   Log `TalkmanDng`: `DNGWIN_META match=<0|1> source=hal|gains|none packet_ag=.. packet_dg=.. black=win|fixed noise=win|none neutral=frame|fixed hal_ag=.. hal_dg=..`. Przy `dngwin=0` zadnego nowego logu.
3. Zapis tagow (posortowane, extra data w buforze 1024 B, liczba tagow liczona, kontrola przepelnienia): 50713 BlackLevelRepeatDim={2,2} + 50714 BlackLevel jako 4 SHORT (CFA), 50728 AsShotNeutral z rekordu, 51041 NoiseProfile typ DOUBLE (12), count 2 (jedna para S,O dla R/G/B jak Windows 0x4db9fc). TAG_COUNT: 30 -> 32. Kazdy blad budowy naglowka = fallback do dotychczasowego naglowka.

Dlaczego plik, a nie zmiana protokolu: `talkman_icarosd.c` i aplikacja sa poza zakresem, a plik nie zmienia protokolu v5 ani nie wymaga lacki APK. Lepsza docelowo opcja (poza zakresem): usluga przekazuje rekord w `TALKMAN_ARC_INPUTS`/env workera.

## NIE 1:1 z Windows (heurystyki)
- Dopasowanie po timestampie i plik posredni to mechanizm Androida, Windows ma te dane w CResults tej samej klatki.
- AG/DG w rekordzie to estymacja HAL z ISO klatki (`talkman_dng_win_gains`, nie ACK rejestrow). Gainy w pakiecie liczy usluga oryginalnym kalkulatorem sensora (blizsze Windows) - przy dopasowaniu pierwszenstwo ma rekord HAL (ma tez neutral); log pokazuje obie pary (packet_ag/dg, hal_ag/dg) do porownania na telefonie.
- BlackLevel jako 4 wartosci + BlackLevelRepeatDim: DNG tego wymaga; czy Windows dodaje RepeatDim, nie potwierdzono (zapisuje 4 SHORT).
- Przy braku dopasowania neutral zostaje stary staly (7619/10000/5192) - NIE 1:1 (Windows uzywa neutral klatki).
- Krzywe/model szumu tylko z tych dwoch DCC, stale wzgledem temperatury (jak w raporcie luka28).

## Zmienione / nowe pliki
- `$WORK/android-19/device/msft/talkman/camera/windows_arc/talkman_icaros_dng.c` (build_header z opcjonalnym `dng_dyn`, `select_dyn`, `make_header`, odczyt propa; `main()` bez zmian poza wywolaniem `make_header`)
- `$WORK/android-19/device/msft/talkman/camera/windows_arc/talkman_dng_meta.h` (NOWY: format rekordu/pierscienia, czytnik, pisarz, kopia C black/noise)
- `$WORK/android-19/device/msft/talkman/camera/QCamera2/HAL3/QCamera3HWI.cpp` (include + wypelnienie rekordu + publikacja na koncu `translateFromHalMetadata`, tylko gdy `dngWin`)
- `talkman_dng_win.h`: bez zmian (kopia w `orig/` dla porzadku).
- Testy (nowe): `$WORK/camera-re16-20261211/rear-fix/codex-stages/E5-la40-color/tests/dng-run.sh`, `dng-test.c`, `dng-cxx.cpp`, `dng-ref.c`, `dng-stub/`, `dng-fixtures/ref-header-{3744,3008}.bin`
- Kopie oryginalow: `.../E5-la40-color/orig/android-19/device/msft/talkman/camera/{windows_arc/talkman_icaros_dng.c,QCamera2/HAL3/QCamera3HWI.cpp,QCamera2/HAL3/talkman_dng_win.h}`

## Propy
- `persist.vendor.camera.talkman.re16.dngwin` (0/1; HAL cache'uje przy starcie procesu, worker czyta przy kazdym zdjeciu) - bez nowych propow. Pokryty przez `property_contexts` (prefix `persist.vendor.camera.talkman.re16.`) i `get_prop(camera, vendor_talkman_camera_prop)`.
- Do uzycia toru: `persist.camera.talkman.arc_dng=1` (istniejacy) + app flag `persist.debug.lumia.arc_dng`.

## Testy (host, offline)
```
TMPDIR=<katalog> bash $WORK/camera-re16-20261211/rear-fix/codex-stages/E5-la40-color/tests/dng-run.sh   # exit 0 = PASS
```
Wynik (koncowka):
```
== compile (real talkman_icaros_dng.c, flags as in Android.mk) and run
model parity (C copy == talkman_dng_win.h): 1594866 gain pairs x 2 sensors
991 checks, 0 failed
DNG-TEST PASS
== clang -Wall -Wextra -Werror of the worker and the shared header
== AddressSanitizer + UBSan run
991 checks, 0 failed
DNG-TEST PASS
```
Pokrycie: (1) dngwin=0 -> naglowek identyczny bajt w bajt z naglowkiem zbudowanym z kopii `orig/` i z zatwierdzonymi fixturami (5344x3744 i x3008; takze przy istniejacym pasujacym rekordzie, braku pliku, braku gainow); (2) dngwin=1 + rekord -> 50713/50714/50728/51041 rowne wartosciom `talkman_dng_win_black/noise` z C++ (bitowo), rekord zbudowany jak w HAL z ISO 50..3200, timestamp > 2^32, rekord bez neutral; (3) inny timestamp, kazdy pojedynczy bit-flip rekordu i naglowka pliku, obciety/wydluzony/pusty plik, katalog, symlink, rekord przodu, wartosci poza zakresem, nieznane flagi -> fallback bez dopasowania, naglowek zawsze poprawny; (4) parser TIFF: posortowane tagi, offsety i rozmiary typow, brak nakladania i smieci, typ 12, next IFD=0; ring: 40 zapisow -> ostatnie 16, brak plikow tmp, mode 0644; rownosc modelu C z `talkman_dng_win.h` na 1,59 mln par gainow x 2 sensory. Test wylapuje bledy (mutacja typu 51041 -> FAIL). Dodatkowo `tiffinfo` (libtiff) czyta wygenerowany naglowek: BlackLevel 65x4, RepeatDim 2,2, AsShotNeutral 0.7421/1/0.5307, Tag 51041.
Regresje: `rear-fix/{codex-p2,neon-p3,front-colour-start}/run-checks.sh` rc=0, `luka28/tests/test_dngwin.py` PASS.

## Moduly do przebudowania
- `camera.msm8992` (`camera.$(TARGET_BOARD_PLATFORM)`, `camera/QCamera2/Android.mk`) - HAL z nowym zapisem rekordu.
- `talkman-icaros-dng` (`camera/windows_arc/Android.mk`, vendor, 32-bit) - worker.
Nie zmieniono: `talkman-icarosd`, APK, sepolicy. Build nie byl uruchamiany (kompilacja HAL jest tylko sprawdzona na hoscie dla naglowka w C/C++ gcc/clang -Wall -Wextra -Werror; sam `QCamera3HWI.cpp` wymaga drzewa Androida).

## Ryzyka / wymaga telefonu
- Pelna kompilacja `QCamera3HWI.cpp` i workera na ARM32 w drzewie Androida (zbuduje koordynator).
- SELinux: HAL (domena `hal_camera`) ma `create_file_perms` na `vendor_camera_data_file`, worker dziala w domenie `camera` (`create_file_perms`) - na papierze dziala bez zmian polityki; sprawdzic na telefonie brak avc przy zapisie/odczycie `dngwin-meta-rear.bin`.
- Sprawdzic w logcat: `TalkmanDng DNGWIN_META match=1 source=hal ...` oraz `ARC_DNG ... status=0`; porownac packet_ag/dg z hal_ag/dg; `dng_validate`/exiftool na pliku z telefonu (tagi 50713, 50714 x4, 50728, 51041).
- Gdy `match=0`: sprawdzic, czy HAL ma `dngwin=1` (restart HAL po zmianie propa), czy zadanie ma bufor RAW16 (rekord tylko dla takich wynikow) i czy timestamp aplikacji = wynik (aplikacja i tak to wymusza).
- Przod: protokol v5 przyjmuje tylko tyl (worker: width 5344, profil kolorow tylko aparatu 0, usluga: `DNG_EXE` w torze v5 bez frontowego profilu CDCC+NVM). HAL zapisuje tez rekord przodu (`-front.bin`), ale nic go nie czyta; rozszerzenie wymaga zmian w `talkman_icarosd.c`, workerze i profilu przodu (poza zakresem; wiersz do LUKI.md).
- Wiersz do LUKI.md (luka 28): ARC DNG dostaje dynamiczny BlackLevel/NoiseProfile/neutral za `dngwin=1`; NIE 1:1 z Windows: plik posredni + dopasowanie po timestampie, estymowane AG/DG, brak neutral bez rekordu.
