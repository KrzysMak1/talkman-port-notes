# RE16 PDAF — Port PDAF IMX230 (Lumia 950 / talkman) wierny Windows 10 Mobile

**Zakres:** Praca w pełni offline na drzewie LineageOS 19.1 (`android-19/device/msft/talkman/camera/`), bez `adb`, bez commitów git, bez wysyłania binariów. Wszystkie nowe zmiany są domyślnie **WYŁĄCZONE** (`0`) za niezależnymi właściwościami `persist.camera.talkman.*` do testów A/B na telefonie. Wszystkie poprawki P0 w `windows_af` (znak postury, WIDE `+504`, `af_caf_controls.h`) zostały zachowane bez zmian.

---

## 1. Werdykty dla otwartych tropów PDAF (z poziomem dowodów)

### 1(a). Orientacja sensora IMX230 `0x0101 = 0x03` (Windows) vs `0x00` (Android)
- **Werdykt:** **PROVEN** (rozbieżność sprzętowa + pełny łańcuch SW Windows + wpływ na Bayer/orientację) · **HYPOTHESIS** (czy sama zmiana `0x0101` usuwa stały offset `+80..+95` i płaskie nachylenie `dW/dDAC ≈ 0.05` w krzemie IMX230 — rozstrzyga test na telefonie).
- **Dowody z binariów Windows:**
  - `qccamrearsensor_primarySMIApp8992.sys:0x408528` czyta klucz rejestru `RFC\Rotation\FlipMirror = 1` → ustawia `orient = 3` → `0x411064` (`movw r1, #0x101`) zapisuje **`0x0101 = 0x03`** (bit 0 = H-mirror, bit 1 = V-flip; zweryfikowane w emulacji Unicorn `[P3]`).
  - `qccamrearsensor:0x40ec80` (repack 5 B→4 B RAW10 lub `memcpy` RAW8) oraz `LumiaDeviceMFT.dll:0x10032804` (kalibracja 8×6 BE U16 z NVM typ 1, zeruje 48 offsetów), `0x10032514` (dekoder 192 komórek, `asrs #13`), `0x1003d32c` (interpolacja dwuliniowa 8×6), `0x1003d874` (węzeł bez biasu) i `qccamcore:0x493188` / `0x4f1dd4` (`target = dac - min_defocus`) **nie wykonują żadnego obrotu 180°, żadnej negacji fazy ani żadnej korekcji offsetu**.
  - W logach Androida (`R15-dcc12-distance`, `0x0101 = 0x00`), zbliżenie sceny (`1–3 m → 0,5 m`, gdzie obiekt bliżej wymaga **większego DAC**, więc `defocus` musi być **ujemny**) zwiększało fazę **dodatnio** (`+46..+68 → +100..+108`) — znak odwrotny względem Windows.
  - Mapa nachyleń 8×6 w NVM właściciela (`original-parsed-nvm.bin`, typ 1, 96 B BE) jest wyraźnie asymetryczna (lewa kolumna `11878..14254` vs prawa `10558..12958`, różnica przy obrocie 180° do **22,0%**, średnio **4,3%**).
- **Co musi się zmienić spójnie z `0x0101 = 0x03` (PROVEN):**
  1. **Kolejność Bayer (`output.bayer`):** Disassembly `libmmcamera2_sensor_modules.so:sensor_util_get_fourcc_format` (`0x6d24`) dowodzi mapowania Clarka: `0 = BGGR` (`BA81`/`BG10`/`bBA8`), `1 = GBRG`, `2 = GRBG`, `3 = RGGB` (`RGGB`/`RG10`/`bRA8`). Clark `mot_imx230` ma `output.bayer = 3` (RGGB przy `0x0101 = 0x00`). Przy `0x0101 = 0x03` na parzystej matrycy `5344×4016` wyjście zmienia się na **BGGR** → zmiana `lib->output.bayer = 0` automatycznie przełącza ISP44/VFE (`BG10` dla RAW10 i `bBA8` dla DPCM8) oraz `ANDROID_SENSOR_INFO_COLOR_FILTER_ARRANGEMENT`, utrzymując poprawne kolory demosaic i statystyk AWB/AEC/BF (ISP44 oddziela kanały R/B/Gr/Gb według wzorca Bayer).
  2. **Dekodowanie PD (`af_pdaf.h`):**
     - Przy `pdaforient=1` (sprzętowe `0x0101=0x03` + `output.bayer=0`): **zero zmian w dekoderze** — sensor pracuje dokładnie jak Windows (brak obrotu 180°, brak negacji znaku).
     - Przy `pdaforient=2` (wariant programowy bez ruszania `0x0101`/Bayer/obrazu): dla wyjściowej komórki `(col, row)` czytamy komórkę źródłową `(15 - col, 11 - row)`, negujemy `phase` (zachowując sentinel `-512`) i mapujemy środek komórki na `(5344 - x, 4016 - y)` w siatce 8×6 NVM. Udowodnione **192/192 bit-exact** przeciwko Unicorn `[P1]`.
  3. **Pozostałe podsystemy przy trwałym włączeniu `0x0101 = 0x03` (po walidacji na telefonie):**
     - `msm8992_camera.xml`: `MountAngle` `90 → 270` (inaczej podczas testu A/B podgląd jest obrócony o 180°, ale kolory są poprawne).
     - `QCamera2/HAL3/talkman_arc_hal.cpp:127` (`hd[6]`: RGGB `2u` → BGGR `3u`, wg SMIA+1 — do weryfikacji w Icaros) i `windows_arc/talkman_icaros_dng.c:80,121` (`CFAPattern`: `0x02010100u` RGGB → `0x00010102u` BGGR). Przygotowane jako `camera-re16-20261211/pdaf/pending-01-pdaforient-hal3-xml.patch` (nieedytowane w drzewie z powodu równoległej pracy Codexa na `HAL3/*`).
     - **LSC / Chromatix:** Kadrowania `4992×3744 (+176,+136)` i `5344×3008 (0,+504)` są dokładnie symetryczne względem środka matrycy `(2672,2008)`. Siatka LSC z Windows NVM/DCC była kalibrowana właśnie przy `0x0101=0x03`, więc obrót sensora wyrównuje orientację LSC z Windows (w `lsc_isp_bridge.c:152` ewentualna zamiana Gr/Gb dla metadanych HAL3 do sprawdzenia dopiero po promocji).
     - **Maski pikseli PD:** IMX230 wykonuje korelację PD na chipie (`0x3121=1, 0x3123=1`). Jeśli `+85` i płaskie nachylenie wynikają ze sprzętowego niedopasowania par L/R przy `0x0101=0x00`, naprawi to **wyłącznie `pdaforient=1`** (wariant `pdaforient=2` odwróci tylko znak `+85 → -85`).

### 1(b). Rejestry DCC blok `0x0000` (brak w Clarku) i nadmiarowe Clark `0x31a4..0x31ae`
Pełny diff `0AEACA05.dcc` blok `0x0000` (392 rejestry) + `0xff00..0xff11` vs Clark `init[0..1]` + `mode[0..6]` (**PROVEN** z binariów; wpływ na objaw `+85` = **HYPOTHESIS** do testu A/B):

| Grupa rejestrów | Windows `0AEACA05.dcc` | Clark `init` / `mode[0..4]` | Rola i znaczenie dla PDAF |
|---|---|---|---|
| `0x3a27..0x3a2e` | `01,01,00,01,01,01,00,00` (blok 0 `[351..358]`) | **BRAK** | Leżą dokładnie w środku bloku geometrii odczytu/binningu/PD `0x3a21..0x3a39` (`3a22=20`, `3a23..26` okno, `3a2f..36` crop, `3a38` binning). **Wysoki priorytet.** |
| `0x6902`, `0x6914`, `0x6915` | `00, 01, 01` (blok 0 `[360..363]`; `6914=01` w `ff00..ff10`, `00` w `ff11`) | **BRAK** (też pominięte w `winmodes_native.inc`) | **`0x6914` przełącza się 1:1 z `0x31e0`!** (`31e0=03 ↔ 6914=01` w 17 trybach normalnych; `31e0=3f ↔ 6914=00` w HDR `ff11`). **Wysoki priorytet.** |
| `0x3000`, `0x3001`, `0x3013` | blok 0: najpierw `3000=74`, potem `[371..375]` **`3000=64`, `3013=00`, `3121=01`, `3001=01`, `3123=01`** | `mode[0..4]`: **`3000=74`, `3001=00`, `3013=01`** (nadpisują przy każdej zmianie trybu!) | `0x3000=0x64` (zeruje bit 4 względem Clarka `0x74`) i `0x3001=0x01` są przeplatane bezpośrednio z `0x3121/0x3123` w Windows! Muszą być nadpisane także w tabelach trybów (`resolutions.setting[]`), inaczej Clark przywraca `74`/`00`. (`mode[5..6]` HDR z `3000=65` pozostawione bez zmian.) **Wysoki priorytet.** |
| `0x3004`, `0x3050`, `0x30a2` | `00, 00, 00` (blok 0 `[361,378,379]`) | **BRAK** | Rejestry kontrolne Sony `0x30xx` sąsiadujące z `0x6914`/`0x0220..0222`; wartości zerowe (prawdopodobnie domyślne po resecie, jawnie wpisywane przez `pdafdccregs=1`). |
| Clark-only `0x31a4..0x31a7`, `0x31ac..0x31ae` | **100% BRAK** w DCC i `qccamrearsensor` | `init[1]`: `31a4:a5=0x03e8` (1000), `31a6:a7=0x0046` (70), `31ac..ae=00,00,00` | Leżą bezpośrednio w bloku silnika korelacji PDAF `0x3198..0x31b0` (obok `31a0..a3={04,03,02,01}` i `31a8=18`). Pominięcie ich (`pdafnoclarkregs=1`) przywraca sprzętowe wartości po resecie jak na Windows. **Wysoki priorytet.** |

*(Uwaga o wiedzy publicznej Sony IMX2xx: nie znaleziono wiarygodnej publicznej dokumentacji z dokładnymi nazwami bitów rejestrów zastrzeżonych Sony `0x3a27..3a2e`, `0x6914`, `0x31a4..31ae` dla IMX230 — w otwartych źródłach `0x3000/0x3001` z innych serii jak IMX290/IMX334 mają inne znaczenie niż w SMIA IMX230, gdzie sterowanie strumieniem to `0x0100`/`0x0104`. Wszystkie powyższe wnioski oparto wyłącznie na dowodach z `0AEACA05.dcc`, `qccamrearsensor` i `libmmcamera_mot_imx230.so`.)*

### 1(c). Pełny łańcuch Windows po dekodowaniu vs `af_pdaf.h` / `original_af_worker.c`
Porównanie `LumiaDeviceMFT.dll` (`0x10032804`, `0x1003270c`, `0x10032514`, `0x1003d1ec`, `0x1003d32c`, `0x1003d58c`, `0x1003d874`, `0x1004dd84`, `0x1004de34`) + `qccamcore8992.sys` (`0x493188`, `0x4e3fd4`, `0x4f1dd4`, `0x4f1ff0`, `0x4e5f48`) z naszym kodem:

1. **Co już jest bit-exact (PROVEN, `[P1]`):**
   - Rozpakowanie RAW10/RAW8 (`0x40ec80`), format komórki (`conf8 | phase_s10`, sentinel `-512`), 48 BE U16 nachyleń z NVM typ 1, zerowe offsety afiniczne, brak SPC/gain-mapy, brak korekcji od pozycji DAC, separowalna interpolacja dwuliniowa z obcięciem ku zeru (`1004dd84`/`1004de34`), przesunięcie arytmetyczne `>> 13` (`asrs #13`), odrzucenie wyniku `0x1003d58c` (surowa ufność `0..255`), próg NIPS `conf >= 230` (`> 0xe5`), wybór `min(defocus)` i filtr uśredniający pierścienia `0x4f1ff0` w `talkman-stock-afd`.
2. **Różnica #1 — Zbyt wczesne odrzucanie celów spoza `[lens_min, lens_max]` (PROVEN, naprawione pod `pdafwin=1`):**
   - `af_pdaf.h:419` zerował `confidence[i]` gdy `physical - defocus[i]` wychodził poza `[621, 1481]` (np. obiektyw przy `700` i `defocus = +150 → 550 < 621`), przez co duże skoki PDAF blisko końców zakresu były wyrzucane. Windows `0x10032514` i `0x4f1dd4` przekazują wszystkie ważne komórki bez tego filtra, a dopiero `0x4e5f48` (`nips_caf_pdaf_jump`) przycina cel do `[far, near]`.
3. **Różnica #2 — Brak wygaszania pierścienia celów PD przy `pd_usable == 0` (PROVEN, naprawione pod `pdafwin=1`):**
   - Gdy zdekodowana ramka PD nie ma żadnej komórki z `conf >= 230`, `original_af_worker.c:228` pomijał wywołanie `0x493188` i przekazywał `pd_available = 0`, omijając `0x4f1dd4` (stare cele zostawały w pierścieniu). Windows zawsze przekazuje `pd_available = 1`, dzięki czemu `0x4f1dd4:181-185` dekrementuje licznik pierścienia (`ring->count--`).
4. **Różnica #3 — Brak offsetu cropu `(0,+136)` / `(+176,+136)` w trybie `FULL` z `windowsgeometry=1` (PROVEN, naprawione pod `pdafwin=1`):**
   - `windows_geometry.c:72-103` ustawia `0x0346=136` (wys. `3744`) dla `5344×3744` (`fullraw=1`) i `0x0344=176, 0x0346=136` dla `4992×3744` (`fullraw=0`). Dotychczasowe `AF_PD_LAYOUT_FULL` przyjmowało `(0,0)` i wysokość `4016` (wiersz 11 i kolumna 15 wychodziły poza aktywny odczyt). Dodano układy `AF_PD_LAYOUT_FULL_WIN_5344` (`16×11`, `y+136`) i `AF_PD_LAYOUT_FULL_WIN_4992` (`15×11`, `x+176, y+136`).
5. **Różnice pozostałe (nieimplementowane / otwarte):**
   - **Dynamiczne okno ROI PD (`0x1003270c -> 0x417028`):** Windows potrafi w locie przesuwać sprzętową siatkę `0x3150..0x3156` na okno AF z NIPS (domyślnie `0.7×0.7` ze środka kadru w `0x10032028`, albo okno Touch AF). U nas `0x3150..0x3156` są statyczne w tabeli trybu (cały kadr), ponieważ zmiana przez I2C w locie wymagałaby ścieżki w sterowniku jądra / sensor daemon.
   - **Jednostki `0x3150/0x3154` w 2×2 binned DCC 12 (HYPOTHESIS):** Rozkład przestrzenny w `R15-dcc12-distance` (1588 klatek) ma maksimum w kolumnach środkowych `7..9` (`col_cnt[7..9] = 2898, 3061, 2983` vs skrajne `988`/`68`), co silnie wspiera bieżące jednostki post-bin (`x0=32, dx=152`), ale ostateczne potwierdzenie wymaga sweepu z działającą fazą.

---

## 2. Co zmieniono w drzewie (plik:linia)

Wszystkie oryginały przed zmianami zapisano w `camera-re16-20261211/pdaf/orig/`, a diffy w `camera-re16-20261211/pdaf/patches/` (`01-sensor-pdaf-regs-orient.patch`, `02-windows-af-pdaf.patch`). Nie edytowano żadnego pliku używanego przez Codexa (`QCamera2/HAL3/*`, `sensor_ack/*`, `sepolicy/*`, `winmodes.c`, `native_ready.h`). `sepolicy/property_contexts:38` ma już regułę prefiksową `persist.camera.talkman.`, więc żaden patch sepolicy nie jest wymagany.

- **[NOWY]** `android-19/device/msft/talkman/camera/sensors/imx230_long_exposure/pdaf_sensor_regs.h:1-178` — czyste tabele rejestrów DCC blok `0x0000` (16 wpisów), nadpisania trybowe (`3000/3001/3013/6914`), filtr Clark-only `0x31a4..31a7, 0x31ac..31ae`, parser `pdaforient` (bez relokacji wskaźnikowych).
- `android-19/device/msft/talkman/camera/sensors/imx230_long_exposure/winmodes_native.inc:18,163-169` — opcjonalne (`pdafdccregs`/`pdaforient=1`) dopisanie rejestrów trybowych wewnątrz `native_regs[]` przed `register_roi_tables()` (zachowuje tożsamość wskaźników dla `libtalkman_sensor_ack.so`).
- `android-19/device/msft/talkman/camera/sensors/imx230_long_exposure/imx230_longexp_wrapper.c:17,377-478,528-551,575` — `apply_pdaf_sensor_overrides()` na końcu `initialize()` (obsługa `init[0]`, `init[1]`, `resolutions.setting[]` z pominięciem HDR `0x3000=0x65`, przełączenie `output.bayer = 0` BGGR dla `pdaforient=1`, logi `PDAF_ORIENT` i `PDAF_REG`).
- `android-19/device/msft/talkman/camera/windows_af/af_pdaf.h:31-78,365-512` — układy `AF_PD_LAYOUT_FULL_WIN_5344`/`4992`, `af_pd_rdi_layout_win()`, `af_pd_window_center()`, `af_pd_windows_vectors_orient()` (`sw_flip180`), `af_pd_limit_vectors_ex()` (`win_unclamped`).
- `android-19/device/msft/talkman/camera/windows_af/af_pdaf_wire.h:47-63,80` — `af_pd_win_enabled()`, `af_pd_orient_mode()`, dopuszczenie `AF_PD_LAYOUT_MAX` w `af_pd_sample_valid()`.
- `android-19/device/msft/talkman/camera/windows_af/af_live_bridge.c:174-182` — wybór `af_pd_rdi_layout_win()` / `AF_PD_LAYOUT_FULL_WIN_4992` wyłącznie gdy `pdafwin=1`.
- `android-19/device/msft/talkman/camera/windows_af/original_af_worker.c:55-68,94-109,235-272,295-305` — obsługa `pdaforient` (`1`/`2`) i `pdafwin=1` (w tym wygaszanie pierścienia przy `pd_usable == 0`), logi `PDAF_ORIENT`, `PDAF_WIN`, rozszerzone pola `orient=` i `win=` w `PDAF_SHADOW`/`PDAF_NIPS`.
- **[PENDING]** `camera-re16-20261211/pdaf/pending-01-pdaforient-hal3-xml.patch` — opcjonalna łata (`MountAngle 90→270`, BGGR w ARC/DNG) do zastosowania dopiero po potwierdzeniu `pdaforient=1` na telefonie.

---

## 3. Nowe właściwości (wszystkie domyślnie `0` = OFF)

| Właściwość | Domyślna | Wartości i efekt | Log potwierdzający aktywność |
|---|---|---|---|
| `persist.camera.talkman.pdaforient` | `0` | `0`: bez zmian (`0x0101=0x00` RGGB). `1`: sprzętowe `0x0101=0x03` (H-mirror+V-flip) w `init[0]` i trybach + `output.bayer=0` (BGGR); dekoder bez zmian. `2`: sensor bez zmian (`0x00` RGGB), programowy obrót 180° + negacja fazy w `af_pdaf.h`. | `TalkmanLongExp: PDAF_ORIENT mode=hw reg0101=0x03 bayer=0(BGGR) prev_bayer=3 init0=1 modes=...` (lub `mode=sw_only`) oraz `TalkmanWindowsAF: PDAF_ORIENT worker=... sw_flip=... sw_negate=...` |
| `persist.camera.talkman.pdafdccregs` | `0` | `1`: dopisuje 16 brakujących rejestrów bloku `0x0000` DCC (`3a27..3a2e`, `6902/14/15`, `3004/50/a2`, `3000=64`, `3001=01`) w `init[0]` oraz nadpisuje `3000=64, 3001=01, 3013=00, 6914=01` w trybach non-HDR. | `TalkmanLongExp: PDAF_REG applied=dcc_block0 init0_ok=1 init0_added=16 modes_updated=...` |
| `persist.camera.talkman.pdafnoclarkregs` | `0` | `1`: usuwa 7 rejestrów Clark-only (`31a4..31a7`, `31ac..31ae`) z `init[1]` (`22 → 15` wpisów), zachowując wspólne rejestry PDAF (`3198, 31a0..a3, 31a8, 31b0`). | `TalkmanLongExp: PDAF_REG applied=noclark_31a4_ae ok=1 skipped=7 init1=22->15` |
| `persist.camera.talkman.pdafwin` | `0` | `1`: wyłącza odrzucanie komórek przekraczających `[lens_min, lens_max]`, przekazuje do `0x493188` też ramki z `pd_usable=0` (wygaszanie pierścienia `0x4f1dd4`), włącza offsety `(0,+136)`/`(+176,+136)` dla `FULL` z `windowsgeometry=1`. | `TalkmanWindowsAF: PDAF_WIN active=1 unclamped_targets=1 ring_ageout=1 full_crop_offset=1 orient=...` oraz `win=1` w `PDAF_SHADOW`/`PDAF_NIPS` |

---

## 4. Wyniki testów offline i kompilacji

1. **Nowy zestaw host-C vs Unicorn (`camera-re16-20261211/pdaf/tests/run.sh`) — PASS (3/3):**
   - `PASS [P1]`: 192/192 komórek bit-exact — Unicorn `qccamrearsensor:0x40ec80` + `LumiaDeviceMFT:0x1003d32c` (pełna dwuliniowa 8×6 na realnych nachyleniach NVM właściciela) + `asrs #13` == host `af_pdaf.h` dla **obu** orientacji (`pdaforient=1` HW i `pdaforient=2` SW).
   - `PASS [P2]`: Unicorn `qccamcore:0x4f1dd4` (nieprzycięty cel `700 - 150 = 550`, wygaszanie pierścienia `count 1 → 0`) + host `af_pd_limit_vectors_ex(..., win_unclamped=1)` + geometria `FULL_WIN_5344`/`4992`.
   - `PASS [P3]`: Unicorn `qccamrearsensor:0x411064` (`0x0101 = 0x03`) + host `pdaf_sensor_regs.h` na realnych tabelach `libmmcamera_mot_imx230.so` vs `0AEACA05.dcc`: 16/16 rejestrów bloku 0 zgodnych bajt w bajt, 7/7 Clark-only usuniętych (`22 → 15`), `3000/3001/3013/6914` nadpisane w `mode[0,2]`, HDR `mode[5]` (`3000=65`) nienaruszony.
2. **RE16 v2 (`v2/tests/test_v2_*.py`) — PASS (4/4 zestawy, 14/14 podtestów).**
3. **RE16 P0 AF (`p0-af/tests/run.sh` + `p0-af/tests/test_rdi.c` na 5 realnych ramkach RDI) — PASS.**
4. **RE15 (`camera-re15-20261210/tests/offline.sh`) — częściowy (znane zewnętrzne awarie, zero regresji od naszych zmian):**
   - `test_policy.c` (C27 RAW8, geometria, guard, ready): **PASS**.
   - `camera-re3-20261130/tests/test_pdaf.c`: **PASS**.
   - `camera-re14-20261210/tests/syntax.py` (ARM32 clang `-fsyntax-only` na 7 plikach): **7/7 PASS**.
   - `replay_picker.py`: **FAIL** (niezwiązany — `undefined symbol: dlopen/dlsym/dlclose` w `winmodes.c` dodanym przez Codexa w `register_roi_tables()`).
   - Stary `camera-re12/test_rdi.c`: **FAIL** na pre-P0 asercji WIDE (zastąpiony przez zaliczony `p0-af/tests/test_rdi.c`); odwracanie łańcucha łat 01–05: znana awaria.
5. **Kompilacja LineageOS 19.1 (`m -j12 libtalkman_windows_af talkman-stock-afd libmmcamera_mot_imx230_longexp`) — PASS (3 s, 0 ostrzeżeń, 0 błędów):**
   - `out/target/product/talkman/vendor/lib/libmmcamera_mot_imx230_longexp.so`
   - `out/target/product/talkman/vendor/lib/libtalkman_windows_af.so`
   - `out/target/product/talkman/vendor/bin/talkman-stock-afd`

---

## 5. Plan testów na telefonie (krok po kroku, A/B + sweep DAC)

### Warunki stanowiska
- Telefon na statywie / nieruchomo, **płaski teksturowany cel (gazeta / wydruk)** w dobrze oświetlonym miejscu w odległości **~0,7–1,0 m** (tak, by optimum ostrości leżało pośrodku zakresu DAC ok. `950–1050`).
- Wgrać wszystkie 3 nowe binarki razem (`libmmcamera_mot_imx230_longexp.so`, `libtalkman_windows_af.so`, `talkman-stock-afd`).
- Przed każdym przebiegiem wyczyścić znaczniki strażnika (`rm -f /data/vendor/camera/talkman-native-preview.{failed,pending}`), zrestartować `talkman-stock-af`, `qcamerasvr`, `cameraserver`, wyczyścić `logcat -c`, uruchomić podgląd na **~20 s** (pełne 2 cykle trójkąta `pdafsweep`: `650..1400..650`, 25 DAC / 3 klatki).
- Wspólne propy diagnostyczne dla przebiegów 0–5 (sweep manualny bez domykania pętli):
  ```sh
  setprop persist.camera.talkman.nativemodes 1
  setprop persist.camera.talkman.nativepreview dpcm
  setprop persist.camera.talkman.nativepdaf 1
  setprop persist.camera.talkman.pdaf 1
  setprop persist.camera.talkman.pdafrdi 1
  setprop persist.camera.talkman.pdafdiag 1
  setprop persist.camera.talkman.pdafgrid 1
  setprop persist.camera.talkman.pdafsweep 1
  setprop persist.camera.talkman.pdafmotor 0
  ```

### Sekwencja A/B (po każdym przebiegu policzyć nachylenie `d(phase)/d(DAC)` i przejście przez 0 narzędziami z `camera-re15-20261210/tests/grids_from_log.py` + `pd_slope.c`)

| Krok | Nowe propy (reszta = `0`) | Oczekiwane logi potwierdzające | Cel testu |
|---|---|---|---|
| **0. Baseline** | `pdaforient=0 pdafdccregs=0 pdafnoclarkregs=0 pdafwin=0` | Brak `PDAF_ORIENT`, `PDAF_REG`, `PDAF_WIN`; jest `PDAF_DIVERT ... stride=4` i `PDAF_GRID` | Potwierdzenie niezmienionego stanu bazowego (stała faza ~`+80..+95`, płaskie nachylenie ~0). |
| **1. Sam `pdafdccregs=1`** | `pdafdccregs=1` | `PDAF_REG applied=dcc_block0 init0_ok=1 init0_added=16 modes_updated=...` | Czy rejestry `3a27..3a2e`, `6902/14/15`, `3000=64`, `3001=01` uruchamiają zależność fazy od DAC? |
| **2. Sam `pdafnoclarkregs=1`** | `pdafnoclarkregs=1` | `PDAF_REG applied=noclark_31a4_ae ok=1 skipped=7 init1=22->15` | Czy usunięcie Clarkowych `31a4..31ae` zmienia zakres/nachylenie/offset fazy? |
| **3. Sam `pdaforient=1`** *(HW `0x0101=0x03`)* | `pdaforient=1` | `PDAF_ORIENT mode=hw reg0101=0x03 bayer=0(BGGR) prev_bayer=3 init0=1 modes=...` + `PDAF_ORIENT worker=hw_0101_03 sw_flip=0 sw_negate=0` | Czy sprzętowy H-mirror+V-flip odwraca znak fazy i/lub usuwa offset `+85`? *(Podgląd będzie obrócony o 180°, ale kolory muszą pozostać naturalne — jeśli kolory są fioletowo-zielone, `output.bayer` wymaga weryfikacji.)* |
| **4. Kombinacja rejestrów** | `pdaforient=1 pdafdccregs=1 pdafnoclarkregs=1` | Wszystkie 3 linie `PDAF_ORIENT` + `PDAF_REG` obecne w logu startu `qcamerasvr` | Pełna konfiguracja sprzętowa IMX230 wierna Windows. |
| **5. Wariant SW orientacji** *(jeśli krok 1/2 naprawił nachylenie bez `0x0101`)* | `pdaforient=2` + zwycięska kombinacja `pdafdccregs`/`pdafnoclarkregs` | `PDAF_ORIENT mode=sw_only reg0101=unchanged` + `PDAF_ORIENT worker=sw_decode_flip180_negate sw_flip=1 sw_negate=1` | Sprawdzenie czy sam obrót SW + negacja daje identyczny znak/nachylenie bez obracania obrazu o 180°. |
| **6. Kontrolny sweep RAW10 (Res 0)** | `nativemodes=0 nativepdaf=0 pdafall=1` + zwycięska kombinacja z kroków 1–4 | `PDAF_DIVERT ... stride=5` + `PDAF_GRID layout=1` | Oddzielenie ewentualnego błędu skali/ROI binningu 2×2 (DCC 12) od trybu pełnoklatkowego RAW10. |
| **7. Zamknięta pętla `pdafmotor=1` + `pdafwin=1`** | `pdafsweep=0 pdafgrid=0 pdafmotor=1 pdafwin=1 afframe=1` + zwycięska kombinacja z kroków 1–5 | `PDAF_WIN active=1 ...`, `PDAF_NIPS ... confidenceCells>0 minDefocus=... minDefocusTarget=... orient=... win=1` | Test realnego ostrzenia na przemian blisko (~0,4 m) ↔ daleko (>3 m). |

### Kryteria zaliczenia (PASS)
1. **Podczas sweepu DAC (kroki 1–6):**
   - Mediana fazy pól o wysokiej ufności (`conf >= 128`) **monotonicznie podąża za pozycją obiektywu DAC** (nie stoi płasko w `+80..+95`).
   - **Poprawny znak:** przy wzroście DAC w stronę makro (`650 → 1400`, przejście przez punkt ostrości) faza / `defocus` rośnie w stronę **dodatnią** (za blisko → `target = dac - defocus < dac`, jedź w dal), a przy małym DAC (dal, `650`) faza jest **ujemna** (`target = dac - defocus > dac`, jedź w makro).
   - **Przejście przez zero:** `phase ≈ 0` (w granicach ~±15 jednostek 1/16 px) wypada w pobliżu szczytu ostrości kontrastowej (FV) na tym samym celu.
   - **Nachylenie:** `|d(phase)/d(DAC)| ≈ 0,6..1,0` (1/16 px na 1 DAC, zgodnie z nachyleniami NVM ~`8850..9250 / 8192 ≈ 1,1 DAC/(1/16 px)`).
2. **Podczas zamkniętej pętli (krok 7, `pdafmotor=1 pdafwin=1`):**
   - Skok `resultTarget` jedzie w 1–2 klatkach bezpośrednio w stronę właściwego DAC ostrości (zarówno z makro w dal, jak i z dali w makro) bez uciekania na skraj zakresu, a `minDefocus` zbiega do ~`0`.
3. **Sprzątanie po teście:** ustawić z powrotem `pdaforient=0 pdafdccregs=0 pdafnoclarkregs=0 pdafwin=0 pdafsweep=0 pdafgrid=0 pdafmotor=0`.
