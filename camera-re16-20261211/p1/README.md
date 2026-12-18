# RE16 P1 — audyt kamery Lumia 950

Drzewo kompilacji to `android-19/device/msft/talkman/camera`. Adresy `0x4…` i `0x5…` w akapitach o qccamcore to adresy VA w `qccamcore8992.sys` (ImageBase `0x400000`). Audyt porównuje dekompilację z instrukcjami Thumb-2 i z wywołaniami w drzewie Androida. Diagnoza tap-to-focus jest w [raporcie tap AF](../tapaf/README.md).

## Werdykty

### 7 — PARTLY · adapter AWB

`0x4978e4` odczytuje pierwszy element `exposure[]` jako przysłonę w setnych części liczby f. Zero korzysta z DCC, którego pole adaptera `+0x364` ustawia konstruktor w `0x497be8–0x497bf0`. Windows nadal zapisuje drugi element przy `0x452332`, ale adapter go nie odczytuje. Usunąłem martwe przeliczenie w rehoście. `0x497818–0x49782c` oraz `0x497a7a–0x497a82` rozróżniają normalną ścieżkę z kopią `+0xb8 → +0xc8` oraz wejście w warunkową logikę flash. `0x497830–0x497888` pozwala pominąć pełne obliczenie przy `controls[1]=0` lub 5 po spełnieniu dalszych warunków stanu i liczników. Unicorn potwierdza różne ścieżki dla par 1/0 i 0/1 i odczyt DCC 2,40 oraz jawnego 1,90.

`windows_awb/windows_awb_bridge.c` wrócił do `p1/orig`. `windows_awb/original_awb_engine.h` i `original_awb_worker.c` wprowadzają parę 0/1 wyłącznie dla samodzielnego AWB pod bramką RE16. Zmiana flagi resetuje stan adaptera. Współdzielony silnik w żądaniach AEC zachowuje dotychczasowe sterowanie. Dobór parametrów z twarzami i pełna sekwencja flash wymagają osobnego dowodu.

### 8 — PARTLY · adapter Gamma

`0x48bba8` zmienia znak `powf(2,EV)` dla nieujemnego EV i zerowego pola deskryptora `+0x0c`. Wywołanie Windows zasila flagę z CResults (`0x48ef86` kopiuje AE `+0x10` do CResults `+0x1950`). W live ścieżce Androida worker akceptuje tylko EV=0, a pętla `0x4b6a62–0x4b6a6a` przelicza LUT wyłącznie dla skali większej niż 1. Unicorn z identycznym wejściem IIR potwierdza takie same 256 bajtów przy obu flagach i rozbieżność dla syntetycznego EV=+1. Przywróciłem `windows_gamma/original_gamma_engine.h` z `p1/orig`.

### 9 — PARTLY · źródło indeksu LTM i pending AEC

W `windows_tone_index.c` wywołanie `dlsym("talkman_windows_aec_tone_sample_v1")` w `libtalkman_windows_af.so` obecnie nie znajduje eksportu i konsument używa proxy Clarka. `0x64054c` bierze całkowity wiersz z historii z opóźnieniem SOF i dodaje korektę `log10(target/max(mean_luma,1))/0.012837225`. Może wyjść ponad 393 przez samą korektę jasności. Test z targetem 50 i luma 25 daje około 416,45, a dopuszczony opóźniony wiersz 100 zastępuje 393 przed korektą. `0x648778` ładuje tabelę i target z Chromatix `+0xc07c`. `0x649410` wyznacza liczbę aktywnych wierszy z FPS, a tor LED w `0x6454cc` ogranicza wynik do ostatniego aktywnego wiersza.

`pending-windows_aec.patch` dodaje ekstrapolację z bieżącego iloczynu ekspozycji, która miesza jego klatkę z opóźnioną klatką odczytu indeksu i omija oryginalne ograniczenie końcowe. Zmienia też odpowiedź V1 z 280 do 288 B i publikowałby wynik dla już włączonego `wintoneidx`. Zachowałem bieżące źródło AEC. Wznowienie eksportu wymaga udowodnienia pochodzenia targetu, wiersza i luma mierzonej dla odpowiedniego SOF, z zachowaniem granic epoki i sesji w ABI konsumenta.

### 10 — PARTLY · blend LTM i banki

`0x526014` interpoluje pięć parametrów. Przy włączonym RE16 most czyta dwa zestawy w Chromatix (`0xe7b0–0xe7c0` i `0xe4d4–0xe4e4`). Dla dwóch obecnych fabrycznych zestawów wartości bazowe to odpowiednio 256/320, 461, 4096, 5 i 20, czyli dla czterech progów tyle, ile wcześniej wpisano na stałe. W ELF Clarka `libmmcamera_isp_ltm44.so` ścieżka `write_lut_to_dmi` kieruje `state+0x350` do pary SC `0x24/25` (`0x3618/0x3624`) i `state+0x250` do pary SS `0x26/27` (`0x3650/0x365c`). Wariant RE16 naprawia tę zamianę w przygotowaniu trzech zastępowanych LUT (MC, SC, SS) i przywraca bufory dawcy po wywołaniu.

Bank `0x2a/2b` dostaje 72 B z `+0x550`, a `0x28/29` dostaje 256 B z `+0x450`. Donor zapisuje sześć banków w ścieżce już wymuszanej przez most. Tylko trzy zawierają dane podmieniane przez most. Statyczne tablice maski, master scale i obie wagi 18×32-bit są identyczne w badanych binariach Windows i Clarka. Wybór stripe w `0x5269d4` i ścieżka `0x5265c0/0x5267f0` nadal wymagają dopasowania programowania sprzętowego dla wszystkich wariantów. Dotychczasowy limit 250 ms chroni powiązanie z aktualnym AEC. Wydłużenie do 5 s z przerwanej łaty nie ma uzasadnienia w sprawdzonym ABI. Pozostały zmiany w `windows_gamma/windows_ltm_algo.h` i `windows_ltm_hook.c`.

### 11 — PARTLY · CCM, YBoost i Vibrance

- **Piąty argument jest wymagany.** `0x48fef8` rezerwuje na stosie `0x24+0x54` bajtów. W `0x48ff22` ładuje więc ze `[sp,#0x78]` piąty argument i w `0x48ff2a` czyta jego pole `+4`. Wartości 2 i 4 ustawiają flagę przekazaną do `0x48ffc4`, która wybiera osobne progi desaturacji. Rehost `original_color_math.h` podaje 2 dla STILL i 0 dla VF. Zachowałem wywołanie pięcioargumentowe. Test `test_color_entry.py` uruchamia wejście Windows ze atrapami czterech wywołań wewnętrznych i sprawdza flagę na stosie `0x48ffc4`.
- `Icaros.dll:0x100cf2c4/0x100cf2ce` mnoży AG przez DG i ucina `>>8` przed interpolacją strength. `0x1013bc84` wywołuje `0x1013bd28` dla dwóch płaszczyzn chromy, a ten liczy promień względem środka kodowania i waży zmianę przez progi i współczynniki z obiektu. Androidowy `winsat` pobiera wartości YBoost i miesza **wiersze liniowej CCM** przed wywołaniem Clark CC40. Przeniesienie ucinania z interpolatora Vibrance do tej heurystyki nie daje parytetu YBoost. Proponowany zapis innej macierzy do metadanych dodatkowo rozdzielałby macierz zgłaszaną przez Camera2 i macierz przekazaną do ISP, pozostawiając tę samą heurystykę w obrazie.
- `0x5234fc` pakuje współczynniki w kolejności GBR i używa przesunięcia `q+7`. W obecnym moście `winsrgb` raportuje full i plain z workera, a do natywnego wywołania przekazuje tylko plain przez kopię zdarzenia AWB. Ślad `WIN_SRGB_IOCTL` obserwuje zapis Clarka. Samo odtworzenie pakowania w nagłówku nie potwierdza wspólnej własności WB40/CC40, aktualizacji banku ani zgodności wyniku z metadanymi. Przywróciłem `windows_color/windows_color_bridge.c` z `p1/orig` i usunąłem nieużywany nagłówek `windows_ccm_pack.h` dostawiony przez patch 11.

### 12 — PARTLY · LuxLevelFloat w LSC

`0x5393f8` przekazuje do `0x458f10` wskaźnik zwrócony przez `0x442e80`, czyli CResults **+8**. Wejście `+0x710` z `0x49f978` jest więc bezwzględnym CResults `+0x718`. `0x48efa4` zapisuje tam bity floata AWB `+0x48`. Test dowodzi przekazania dokładnie 12,25 do wejścia LSC i wyniku 576 dla gain Q8 = 512×288/256. `0x4d5420` ma pierwszeństwo tabeli lux tam, gdzie jest dostępna i wartość jest prawidłowa. Wartość −1 wybiera dotychczasową ścieżkę bez pomiaru. Różnica 19 pp w poprzednim RE16 dotyczy syntetycznej tabeli zastępczej.

`windows_lsc/lsc_protocol.h`, `lsc_client.c`, `lsc_isp_bridge.c` i `full_wb_worker.c` przekazują ten float przez dwa nowe magic w zachowanym rozmiarze żądania 20 B, dla mesha sprzętowego i metadanych. Bramka wymaga skojarzonego wyniku pełnego AWB z bieżącej epoki, zgodności RGB/CCT, niepominiętego przebiegu i wieku źródła do 250 ms. Natywne wejście LSC identyfikuje AWB po wartościach RGB/CCT, dlatego dopasowanie pozostaje ograniczone do najnowszego pasującego wyniku. Port zachowuje wywołania bez lux przy braku aktualnej próbki. Test na urządzeniu wymaga geometrii już wspieranej przez most, np. tylnego 4992×3744 lub wspieranego trybu przedniego. Tylny DCC12 2496×1872 nie spełnia istniejącego warunku sprzętowego LSC.

### 13 — PARTLY · CPP ASF · plan

`0x508b48–0x508b70` czyta sześć par progów z krokiem `0x9b0` i offsetami `0x13f4/0x13f8`; `0x5085f0` odczytuje progi skali z `+0x6178/+0x617c/+0x6180`. `0x460a18` parsuje elementy DCC Sharpen dla innego pipeline'u, którego konsumentów zawiera Icaros (`0x100cebc4`, `0x1010c8b0`). W HAL3 `talkmanIsoEdgeStrength` działa dla tylnego STILL z ręcznym AE i aktywnym EDGE tylko przy `sharpeniso=1` i wyłączonym `winasf`. Przeliczenie fabrycznej czułości na publiczne ISO 50 w `aec_live.c` uzasadnia skalę progów 50…3200. Tryby automatyczne korzystają z profili CPP, a istniejący wrapper ma 12 wariantów tylnych i reguluje tablice na podstawie natywnego triggera CPP. `winasf=2` używa dopasowań na danych Clarka.

1. Ustalić rzeczywiste mapowanie profili Windows na tryby. Blok `0x884c` przy offsetcie pliku `0x47aa8` ma ten sam SHA-256 `c1a677823e8cbdccb9590272239a989f1558807c87111135d6af93c2f338a722` w sterownikach primary, secondary i tertiary. Zawiera wiarygodne sześć par gain, od 1,4/1,68 do 16/19,2, i pola zoom 0,25/12/2. To kandydat na wspólne dane, więc trzeba prześledzić ich adresy i wybór profilu do wejścia CPP podczas inicjalizacji VF, wideo i still dla obu sensorów.
2. Porównać schemat z ARM32 Clark `load_chromatix()` dla wszystkich użytych ról. Zweryfikować granice i rozmiar tablic, tryb triggera, typy i jednostki kerneli/LUT, ograniczenia i parametry zoom. Porównać pakowane wyniki Windows `0x5091bc` oraz odpowiednika Clarka na progach i pomiędzy nimi, przy skali poniżej 0,7, przy 1 i przy granicach zoomu. Potwierdzić ABI powiązanych pól pod kątem zależności z WNR przed podmianą.
3. Po zgodności ABI podłączyć zweryfikowane pola ASF przez wrapper danego profilu pod proponowaną właściwością `persist.vendor.camera.talkman.re16.cpp` (domyślnie 0). Dobrać frontowy wrapper osobno po sprawdzeniu donorów `ov5693`. Zmierzyć różnice na tablicy ostrości i płaskim polu dla VF, wideo oraz zdjęć z kilkoma ISO i skalami i skontrolować halo, szum i zachowanie EDGE_OFF. WNR i BPC44 wymagają odrębnego dopasowania ABI i testów.

## Właściwości

| Właściwość | Domyślnie | Działanie przy wartości `1` |
|---|---:|---|
| `persist.vendor.camera.talkman.re16.awb` | 0 | Adapter AWB w samodzielnym torze Windows używa sterowania 0/1 i przelicza stan od początku przy zmianie flagi. |
| `persist.vendor.camera.talkman.re16.ltm` | 0 | LTM czyta pięć parametrów z Chromatix i poprawia przypisanie SC/SS. Wymaga dotychczasowych `winltm=1` i `winltmalgo=1`. |
| `persist.vendor.camera.talkman.re16.lsclux` | 0 | LSC może użyć bieżącego `LuxLevelFloat` z oryginalnego AWB. |

`sepolicy/property_contexts` przypisuje prefiks RE16 do istniejącego typu `vendor_talkman_camera_prop`. Aktywację rozpoznaje wyłącznie dokładna wartość `1`. Stare właściwości kamery zachowują ustawienia produktu.

## Testy offline

Z katalogu `work` uruchomiłem testy P1 i P0 AF oraz skompilowałem watchdog na hoście z `-std=c11 -O2 -Wall -Wextra -Werror -Iandroid-19/device/msft/talkman/camera/windows_aec`. Wszystkie poniższe polecenia zakończyły się kodem 0.

```bash
export PYTHONPATH=camera-re16-20261211/.pylib
for t in camera-re16-20261211/p1/tests/test_*.py; do python3 -B "$t"; done
bash camera-re16-20261211/p1/tests/run-ltm.sh
bash camera-re16-20261211/p0-af/tests/run.sh
```

```text
PASS AWB: skip vs a new solver pass, normal branch copy, DCC 2.40 and override 1.90
PASS LSC: original AWB +0x48 delivered verbatim to LSC and Q8 gain product=576
PASS LSC: per-frame priorities tuned lux=0.42, built-in lux=0.51, gain fallback=0.70
PASS 0x48fef8 fifth argument: mode 0/1/2/4 -> desaturation flag 0/0/1/1
PASS: gamma EV=0 descriptor 0/1 yields identical 256 bytes; +1 EV differentiates
PASS: WinCore 393 can grow through luma correction; delayed integer row wins
PASS: LTM C strength matches Windows at the float32 bit level in 112 cases
PASS: LTM default OFF, selected SC/SS banks and native restore
PASS posture: Android lens-up (-g) -> NIPS Z +1 (Windows gravity convention)
PASS CAF controls: VideoCapture only for runmode 2 with afvideocaf=1
PASS WIDE PD geometry: +504 crop, 8 valid rows; FULL/LEGACY unchanged
PASS Windows 0x4e6348 emulation: fixed conversion gives 1300 for lens up (was 1080)
forced on frame #11, 6 of 66 frames
PASS gain_stats watchdog
```

- `p0-aec/tests/test_run3a_glue.py` na Pythonie 3.14 początkowo przerwał się na `PermissionError: [Errno 1] Operation not permitted` przy gnieździe procesu forkserver. Uruchomienie tego samego skryptu przez `runpy` po `multiprocessing.set_start_method("fork")` dało exit 0 i `TOTAL AE/WB output differences: 0`. Różnice liczników sterownika nadal występowały w części wariantów. Test porównuje modele glue dla identycznych statystyk.
- `publish-prep/generalize/tests/run.sh` początkowo zwrócił exit 1 i `LeakSanitizer has encountered a fatal error`. Ponowne uruchomienie z `LSAN_OPTIONS=detect_leaks=0` zwróciło exit 0. Wyjście obejmowało `PASS eaca nvm: owner values, synthetic units, rejection, fuzz`, `PASS parsed-NVM structural validation`, `PASS af lens range: reference range identical to old constants, other unit mapped`, `PASS color table validation (stock pinned, per-phone bound to its NVM)` i dziewięć `PASS clang ARM32 -fsyntax-only`. ASan i UBSan pozostały włączone.
- Pięć skryptów z `camera-re16-20261211/tests/test_*.py` zakończyło się kodem 0. Ich wyniki obejmują starsze założenia, w tym demonstrację ekstrapolacji 1,03× liczoną w Pythonie, bez wywołania funkcji Windows dla tej części, oraz mylną etykietę modelu szumu opisaną w P0. Werdykty powyżej opierają się na sprawdzonych wywołaniach, a nie na tych etykietach.
- `analyzeHeadless` 12.2 otworzył `lumia_core` w trybie `-readOnly -noanalysis` i wyeksportował m.in. `0048fef8_ccm_entry.c`, `0048ffc4_ccm_desat.c`, `00508b0c_cpp_asf_calc.c` i `005085f0_cpp_asf_scale.c`. Dekompilację zestawiłem z `llvm-objdump -d --triple=thumbv7-windows` i testami Unicorn ARM32.

## Kompilacja Android

Zgodnie z żądaniem uruchomiłem komendę przez `build-host/run-ubuntu -C android-19` z `source build/envsetup.sh`, `lunch lineage_talkman-userdebug` i `m -j12`. Sandbox przerwał `m` przed kompilacją (exit 1).

```text
Build sandboxing disabled due to nsjail error.
Failed to listen for path logs: listen unix out/.path_interposer_log: setsockopt: operation not permitted
#### failed to build some targets ####
```

W tym samym kontenerze użyłem istniejącego grafu Soong/Kati. Polecenie zakończyło się kodem 0.

```bash
build-host/run-ubuntu -C android-19 /bin/bash -lc '
  prebuilts/build-tools/linux-x86/bin/ninja -f out/combined-lineage_talkman.ninja -j12 \
    libtalkman_windows_awb talkman-stock-awbd libtalkman_windows_gamma \
    libtalkman_windows_color libtalkman_windows_lsc talkman-stock-lscd \
    libtalkman_windows_af talkman-stock-afd vendor_property_contexts vendor_sepolicy.cil
'
```

```text
[4/41] target thumb C: libtalkman_windows_gamma_32 <= device/msft/talkman/camera/windows_gamma/windows_ltm_hook.c
[5/41] target thumb C: libtalkman_windows_lsc_32 <= device/msft/talkman/camera/windows_lsc/lsc_isp_bridge.c
[21/41] target thumb C: talkman-stock-lscd <= device/msft/talkman/camera/windows_lsc/full_wb_worker.c
[26/41] target thumb C: talkman-stock-awbd <= device/msft/talkman/camera/windows_awb/original_awb_worker.c
[41/41] Install: out/target/product/talkman/vendor/bin/talkman-stock-afd
```

Oddzielne wywołania tego samego Ninja skompilowały też `lsc_client.c` i `windows_color_bridge.c`, a targety polityki wygenerowały i zainstalowały `vendor_property_contexts` oraz `vendor_sepolicy.cil`. Końcowa kontrola wszystkich targetów zwróciła `ninja: no work to do.`, osiem ELF ARM32 było obecnych w `out/target/product/talkman/vendor`, a zainstalowany plik kontekstów miał prefiks RE16 w linii 39. Kod live AEC jest częścią `libtalkman_windows_af`, a worker AEC częścią `talkman-stock-awbd`.

## Plan testu na telefonie

1. Zapisać obecne wartości właściwości i wersje modułów. Przeprowadzić próbę bazową z trzema bramkami RE16 równymi 0, potem zmieniać jedną bramkę naraz. Zweryfikować odczyt wartości i przy każdej próbie zacząć nową sesję kamery. Skrócone nazwy starszych właściwości mają prefiks `persist.camera.talkman.`.
2. **AWB.** Przy `windowsawb=1` sprawdzić tył i przód, AUTO w świetle dziennym i ciepłym, przejście pomiędzy nimi, preset, blokadę/odblokowanie AWB i próbę flash. Oczekiwane na początku `RE16_AWB_CONTROLS profile=0 enabled=0 control0=1 control1=0 aperture=profile-tuning`. Przy włączonej bramce oczekiwane `enabled=1 control0=0 control1=1`. Porównać przebieg `ORIGINAL_AWB_SOLVER ... CCT=... gainsQ8=...` i `ORIGINAL_AWB_APPLIED ... source_frame=... locked=...`. W czasie blokady sprawdzić stałość zgłaszanych gain, a po odblokowaniu sprawdzić wznowienie zmian.
3. **LTM.** Na tylnym rozpoznanym profilu z `winltm=1 winltmalgo=1` powtórzyć nagranie sceny o dużym kontraście i przejście jasne/ciemne. Oczekiwane `WINDOWS_LTM_DMI ... re16Ltm=0 indexSource=clark` w próbie bazowej i `re16Ltm=1 indexSource=clark` po włączeniu, z rosnącym `aecSof`. Przeciągnąć sesję przez krótkie zasłonięcie obiektywu i sprawdzić brak starej próbki po zmianie profilu. Osobna próba z `winltmalgo=0` służy porównaniu wyjścia natywnego, po przywróceniu przestają pojawiać się wpisy `WINDOWS_LTM_DMI`.
4. **LSC.** Użyć `windowsawb=1 winlsc=1 windowsgeometry=1 lscdiag=1` oraz `winfrontlsc=1` z przodu. Sprawdzić jednolitą planszę w obsługiwanej geometrii, niskie wzmocnienie przy ciemniejszej scenie i jasną scenę kontrolną. Dla tej samej ekspozycji zapisać stosunki środek/narożniki oraz mapę Camera2 lens shading. Oczekiwane `LSC_CCT_SOURCE ... originalAWB=1` i `CONSUMED_STOCK_LSC ... strength=... ... lux=... useLux=1` dla dopasowanego, świeżego AWB. Po wyłączeniu właściwości RE16 lub wygaśnięciu próbki przy blokadzie AWB oczekiwane `lux=-1.00 useLux=0` przy kolejnym zapisie LSC. Zweryfikować powrót po odblokowaniu.
5. **CCM i ASF.** Przy `winsrgb=1` zarejestrować `WIN_SRGB_SOURCE` oraz `WIN_SRGB_IOCTL` na scenie z tablicą kolorów i osobno przy ręcznym CCM. Przy `winasf=2 winwnr=2` oczekiwane `TALKMAN_CPP_PROFILE ... asf=2 wnr=2` dla rozpoznanego profilu tylnego. Próba kontrolna STILL z `winasf=0 sharpeniso=1`, ręcznym AE i aktywnym EDGE powinna dać `TALKMAN_ISO_ASF iso=... edge=...->...`. Przywrócić zapisane właściwości.
6. **Tap AF.** Porównać natywny DCC12 i tryb pełnego odczytu według osobnego [planu testu AF](../tapaf/README.md#test-na-telefonie-po-zakończeniu-prac-offline).

Próby telefonu pozostają do wykonania. Ta runda używała wyłącznie lokalnych plików, emulacji i kompilacji.
