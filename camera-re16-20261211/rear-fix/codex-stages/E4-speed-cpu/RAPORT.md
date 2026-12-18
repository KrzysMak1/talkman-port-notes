# E4-speed-cpu · Lumia 950 (talkman)

## A. LUKA 26 · oś zdjęcia

Czas od znacznika przed wysłaniem dotyku do `saved` wynosi **13,571–19,336 s** (R00–R12, timer 2 s). Ostatnie próby przekraczają 17 s. `phone/shoot.sh` sonduje katalog co 0,5 s plus narzut transportu i odczekuje dodatkowe 1,5 s. Zatem `saved` jest górnym ograniczeniem czasu publikacji. Poniżej wartości w ms. Pierwsza kolumna czasu odejmuje nominalne 2000 ms. Zawiera też dostarczenie dotyku i operacje przed skonfigurowaniem sesji. `VF` to czas od dotyku do logu konfiguracji sesji podglądu po zdjęciu, jako przybliżenie powrotu podglądu. Logi nie mają bezpośredniego znacznika gotowości do kolejnej migawki.

| Próba | Dotyk→still − timer | Sesja→FnF | RAW FnF | Referencja→START | Precapture | READY→metadane | Metadane→pakiet | VF | Pakiet→ARC app | Worker | App→reply | pread | UV | JPEG | EXIF | Reply→ARC done | ARC done→saved | Dotyk→saved |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| R00 | 391 | 16 | 1180 | 5 | 618 | 247 | 1353 | 6217 | 26 | 4790 | 4891 | 84 | 424 | 505 | 36 | 1062 | 2336 | 14125 |
| R01 | 379 | 14 | 991 | 10 | 617 | 236 | 1549 | 6166 | 15 | 4482 | 4598 | 66 | 438 | 555 | 50 | 1127 | 2035 | 13571 |
| R02 | 403 | 12 | 1058 | 5 | 614 | 241 | 1326 | 6061 | 28 | 5061 | 5163 | 66 | 394 | 529 | 42 | 1046 | 2815 | 14711 |
| R03 | 387 | 8 | 1061 | 15 | 602 | 235 | 1360 | 6078 | 23 | 4926 | 5030 | 83 | 406 | 566 | 69 | 1136 | 2448 | 14305 |
| R04 | 390 | 10 | 1064 | 11 | 605 | 247 | 1569 | 6292 | 29 | 5077 | 5192 | 78 | 489 | 615 | 45 | 1257 | 2030 | 14404 |
| R05 | 413 | 13 | 1060 | 10 | 625 | 239 | 1684 | 6471 | 25 | 5224 | 5314 | 79 | 478 | 525 | 32 | 1140 | 2439 | 14962 |
| R06 | 389 | 14 | 1053 | 20 | 627 | 241 | 1614 | 6388 | 31 | 5684 | 5803 | 75 | 502 | 589 | 47 | 1229 | 1998 | 15019 |
| R07 | 407 | 12 | 1023 | 9 | 611 | 245 | 1827 | 6625 | 41 | 5533 | 5646 | 96 | 518 | 686 | 50 | 1370 | 2370 | 15561 |
| R08 | 400 | 7 | 1063 | 10 | 614 | 243 | 1828 | 6594 | 18 | 5674 | 5778 | 90 | 540 | 626 | 48 | 1328 | 2369 | 15658 |
| R09 | 404 | 9 | 1045 | 8 | 632 | 244 | 2051 | 6847 | 21 | 6630 | 6755 | 76 | 616 | 702 | 35 | 1441 | 2592 | 17202 |
| R10 | 395 | 18 | 1080 | 23 | 623 | 239 | 2674 | 7539 | 68 | 7589 | 7802 | 96 | 488 | 690 | 58 | 1350 | 2505 | 18777 |
| R11 | 414 | 18 | 1091 | 20 | 621 | 233 | 2388 | 7252 | 63 | 6567 | 6678 | 72 | 568 | 683 | 42 | 1377 | 2216 | 17119 |
| R12 | 386 | 8 | 1072 | 10 | 607 | 246 | 3444 | 8226 | 67 | 7446 | 7572 | 89 | 638 | 804 | 57 | 1604 | 2320 | 19336 |

[Ekstrakcja ze znacznikami i liniami źródłowymi](logs/timeline-lines.txt). Worker jest częścią czasu app→reply, a pread, UV, JPEG i EXIF są częściami reply→ARC done. Przykład R00: w. 6447, 6491, 7583, 7589 i 8069 oddzielają konfigurację, referencję i precapture. W. 8230 metadane częściowe mają `flash=4` (PARTIAL), w. 8889 pełna klatka ma `flash=false`. W. 9334 podgląd wraca jeszcze podczas obróbki. W. 11722 worker spędził 4790 ms, kopia wyjścia trwała 53,7 ms. W. 12139 koniec renderu, w. 12277 otwarcie JPEG przez MediaProvider. Różnica pomiędzy metadanymi stilla i pakietem zawiera oczekiwanie na bufory i obsługę aplikacji, w tym 89 ms od `ARC_RAW_SIGNAL` do `ARC_RAW_QUEUED` w R00. Z logów nie wynika, że całą tę różnicę powoduje HAL guard. Trzynaście prób wykonano kolejno, ze zmiennymi propami i temperaturą. Wzrost czasu do R12 przy powrocie do bazy wyklucza przypisanie trendu pojedynczemu propowi bez kontrolowanego A/B.

### Windows i odpowiednik w porcie

- `qccamcore:0x41677c` uruchamia precapture. Selektor `0x452c86/0x49a044–0x49a0c2` używa stanu lampy. Plan FnF `0x4bf604–0x4bf61c`, FE9D `FlashFrameIndex=1`, oznacza klatkę ambient przed klatką z błyskiem. W R00 podgląd wcześniej raportuje FLASH_REQUIRED (w. 5310–5472). Decyzja o porzuceniu referencji jest możliwa po dostarczeniu stilla. Pominięcie FnF na podstawie końcowego `flash=false` wymagałoby wiedzy niedostępnej przy migawce. [Analiza selektora](../../../../camera-parity-20261113/full-plan/r14-auto-hdr-re-20261123/README.md)
- LumiaDeviceMFT `0x1000bf58` konfiguruje ARC z urządzeniem GPU, Icaros `0x101e13bc` zapisuje parametry zadania. Lokalny ślad Windows opisuje `Analyzer_Gpu` oraz oddzielny Photo pin. Krótka gotowość zgłoszona przez właściciela nie wyznacza czasu zakończenia renderu ani zapisu. Brakuje zsynchronizowanego śladu Windows z tej sceny.
- W Androidzie JPEG do zwykłego zdjęcia trafia do ograniczonej kolejki `ImageSaver`. W tym wątku działa ARC, kodowanie i zapis. Intencja przechwytywania zachowuje zapis synchroniczny. Usługa ARC obsługuje połączenia w oddzielnych procesach, dzięki czemu zapytanie o tryb może być obsługiwane w trakcie renderu. Sam Analyzer ma zimny proces i EGL na zdjęcie. Trwałe EGL i ZSL wymagają odrębnej integracji z weryfikacją życia buforów i zgodności renderu.

---

## Kontynuacja: Sonnet 14.12

Codex przerwał pracę limitem po części A (analiza osi zdjęcia) i po zmianach w porcie/łatce aplikacji. Przejęcie: przegląd `orig/` kontra bieżące pliki, build zwykłym `m` (bez piaskownicy), testy, dokończenie B i C, propozycja produkcyjnych propów, LUKI.md. Zmian Codexa nie cofałem.

### Stan odziedziczony po Codexie (zweryfikowany diffem `orig/` ↔ drzewo)

| Plik | Zmiana | Ocena |
|---|---|---|
| `windows_arc/talkman_icarosd.c` | tryb `direct`: gdy worker nie zapisał w memfd (rozmiar ≠ W·H·3/2), kopia z pliku pośredniego (`transport=file`), log `RE16_ARC_DIRECT … transport=memfd\|file` | poprawne: wcześniej błąd 25. Bez propa (korekta). Dalej pod `re16.arcdirect=1` |
| `windows_gamma/isp_ioctl_observer.c` | pod `quietpreview=1` żądania LIST/DEQUEUE/REG_UPDATE idą wprost do `ioctl()`; `wincolourdiag` bez drugiego sprawdzenia quiet | tryb 0 obserwatora i tak tylko przekazuje wywołanie. Bypass pomija odczyt propa i `winblack`. Efekt czysto diagnostyczny |
| `windows_af/original_af_worker.c`, `af_measure_event.h` | pod `quietpreview` bez `inspect_pdaf` i bez cenzusu/hexdumpu PDAF | tylko logi/obserwacja |
| `talkman_camera_app-E4.patch` | skumulowana (E1 + E4): `RE16_STILL_*` znaczniki, wspólna sesja i brak `stopRepeating` dla OFF/AUTO bez lampy, brak `System.gc()` w szybkim stillu, EXIF czas/ISO z RAW (E1), timer 0 dla wideo, `RE16_VIDEO_STAGE` | patrz niżej; wszystko za bitami v6 z `talkman-icarosd` (`stillfast`, `videostart`, `arclsc`, `arcstill`) = domyślnie 0 |

Brak zmian LUKI.md i brak testów E4 u Codexa; uzupełnione poniżej.

### A. LUKA 26 · wnioski z osi zdjęcia (uzupełnienie tabeli powyżej)

**Rozkład (R00, ms od dotyku, bez timera 2 s):** konfiguracja/dotyk 391 → RAW referencji FnF 1180 → precapture 618 → metadane→pakiet 1353 → worker Analyzer 4790 (+ odczyt/UV/JPEG/EXIF ≈ 1,06 s) → zapis ≈ 2,3 s. Powrót podglądu (VF) następuje po 6,1–8,2 s, a plik po 13,6–19,3 s: **dłuższa część czasu to praca w tle, nie blokada migawki**. Windows kończy do <1 s „gotowość”, zapis ARC jest asynchroniczny.

**Nowy dowód: koszt CPU workera ARC** (`ARC_STAGE … worker_ms user_us sys_us`, R00–R12):

| | R00 | R04 | R08 | R12 |
|---|---:|---:|---:|---:|
| ściana worker (s) | 4,79 | 5,08 | 5,67 | 7,45 |
| user (s) | 4,09 | 4,26 | 4,92 | 6,14 |
| sys (s) | 1,76 | 2,06 | 2,37 | 3,52 |
| CPU/ściana | 1,22 | 1,24 | 1,28 | 1,30 |
| sys w CPU | 30% | 33% | 33% | 36% |

(Wszystkie 13 prób: [logs/arc-worker-cpu.txt](logs/arc-worker-cpu.txt).) Wnioski: (1) worker używa ≈1,2–1,3 rdzenia; (2) **czas CPU rośnie o 65% (5,85→9,66 s) dla tej samej pracy**, więc trend R00→R12 to obniżanie taktowania (temperatura/rząd), a nie rosnąca ilość pracy. Hipoteza do potwierdzenia na telefonie (temperatura i `scaling_cur_freq` w trakcie zdjęcia); (3) 30–36% czasu CPU to kernel (strony pamięci, mmap/mprotect strzeżonej sterty PE, odczyt/zapis NV12): `arcdirect` usuwa tylko zapis/odczyt 30 MB (kopia kosztowała 54–77 ms), ale nie alokacje.

**Co jest zrobione w kodzie (wszystko opt-in, NIE 1:1 z Windows):**
- `re16.arcdirect=1` + naprawiony fallback transportu (ten etap).
- `re16.stillfast=1` (łatka APK): wspólna sesja podgląd+still zamiast przebudowy (0,4–0,55 s), precapture pomijany tylko gdy `AE_STATE_CONVERGED` zostało potwierdzone w ≤250 ms przed migawką (`recentFastAutoConvergence`), brak `System.gc()` w `saveImage`/`onRawPictureTaken`, podgląd nie jest zatrzymywany dla OFF/AUTO bez lampy. R00 miało `FLASH_REQUIRED` w podglądzie, więc w tej scenie wybór **zachowuje** FnF+precapture (Windows `0x41677c`, plan `0x4bf604`).
- Znaczniki do pomiaru na telefonie: `RE16_STILL_SESSION`, `RE16_STILL_FAST`, `RE16_STILL_UI_READY capturedMs=… queueAccepts=…`, `RE16_STILL_FILE_READY capturedMs=…` (dzięki nim po raz pierwszy da się zmierzyć „gotowość do kolejnej migawki” i „plik gotowy” bez sondowania `shoot.sh`).

**Co zostaje otwarte i dlaczego nie da się tego zrobić offline:** ciepły worker (Windows ma trwały serwis RichCapture), sprzętowy JPEG, kolejka ZSL. Worker ARC (`rom/talkman-icaros-arc`, `…direct-analyzer`) jest prebuiltem z odtworzonym środowiskiem PE; zmiana modelu „proces na zdjęcie” wymaga zmiany tego środowiska i testu na sprzęcie. **NIE 1:1 z Windows** pozostaje cały tor zapisu.

**Próba na telefonie (scena `SCENA-TESTOWA.md`):** ustawić `re16.arcdirect=1 re16.stillfast=1 persist.camera.talkman.arcfast=2` (+ APK z łatki E4 i `/vendor/bin/talkman-icarosd`), timer 0, trzy warianty: flash OFF, AUTO jasno, AUTO ciemno. Oczekiwane linie: `RE16_STILL_SESSION shared=true`, `RE16_STILL_FAST flash=auto-not-required` (tylko AUTO bez potrzeby lampy), `RE16_ARC_DIRECT … status=0 transport=memfd`, `ARC_STAGE … worker_ms=…` i `RE16_STILL_UI_READY`. Przy tym samym teście zapisać temperaturę i `scaling_cur_freq` (hipoteza throttlingu). Zrzuty: JPEG ze starego i bezpośredniego workera dla tego samego RAW (porównanie bit-w-bit NV12 po `arcdump`).

### B. Start nagrywania wideo

Nowe narzędzie: `video-start.py` (powtarzalne, tylko z zachowanych logów). V01 i V02 dają ten sam rozkład (ms od otwarcia pliku przez MediaProvider):

| Etap | V01 | V02 | Kto |
|---|---:|---:|---|
| otwarcie pliku → `StagefrightRecorder` prepare | 135 | 34 | aplikacja/MediaProvider |
| koder AVC + AAC gotowy | 306 | 329 | mediaserver (stock) |
| początek zmiany sesji (`STREAM-OFF` podglądu) | 484 | 502 | Camera2 po `prepare()` |
| `WINMODES_HAL video=1` (sesja skonfigurowana) | 662 | 655 | HAL (+178/153 ms) |
| `MediaRecorder.start()` | 675 | 668 | +13 ms |
| CAMIF skonfigurowany (stream-on sensora) | 826 | 831 | mm-camera stock (+151/163 ms) |
| **pierwsza próbka wideo w muxerze** | **1159** | **1168** | +284/+360 ms (≈9–11 klatek) |

Rozkład: ≈0,5 s to `prepare()` i koder w mediaserverze, ≈0,33 s zmiana sesji Camera2 plus uruchomienie strumieni mm-camera, ≈0,3 s do pierwszej klatki wideo. Po uruchomieniu strumienia pierwsza klatka przychodzi po ≈10 klatkach, z czego `init_frame_drop = 2` (stock AXI) i start 3A (AEC `sensor_set_aec_init_settings`); to część sterownika stock. **Nie znalazłem po stronie portu żadnego opóźnienia do usunięcia bez ryzyka** (nie ma tam dodatkowego `sleep`/oczekiwania portu: oś pokrywa się z konfiguracją mm-camera). Największy kontrolowalny koszt to timer 2 s także dla wideo (`Preview.takePicturePressed`), który znika za `re16.videostart=1` (łatka). Windows pokazuje nagrywanie bez tej zwłoki, ale nie mam jego śladu czasowego (**NIE 1:1**).

Łatka zawiera też `stopRepeating()` przed `prepare()` (za `videostart`): to heurystyka (dławi podgląd na czas prepare; błąd `prepare` przechodzi przez standardowe `reconnectCamera`). Nie ma dowodu zysku z logów. Do zdecydowania po A/B na telefonie (`RE16_VIDEO_STAGE viewfinderDrainRequested/prepareUs/sessionUs/recorderStartUs/totalUs`). Jeśli A/B nie pokaże zysku, usunąć.

Próba na telefonie: 1080p/30, timer 2 s i 0 s, `videostart=0/1`, porównać `video-start.py` z nowych logów i `ffprobe` (czas pierwszej klatki).

### C. Obciążenie podglądu (mm-qcamera-daemon 25–73% CPU)

**1. Profil wątków offline** ([logs/preview-profile.tsv](logs/preview-profile.tsv), 13 scen, okno 3,6 s przed migawką). Zestawienie z R00 (wszystkie diagnostyki włączone jak w `vendor.prop`): 1 547 linii logu, 237 kB w 3,66 s = 423 linii/s, 65 kB/s.

| Źródło | linii/s | B/s | Własność | Pod `quietpreview=1` |
|---|---:|---:|---|---|
| `port_iface_proc_mct_ctrl_cmd`, `iface_util_update_buf_info` | 149 | 17 100 | stock mm-camera | bez zmian |
| `af_port_*` | 89 | 11 100 | stock | bez zmian |
| `WIN_SRGB_IOCTL` + `ISP_BLACK_WRITE` (+kolor) | 60 | 16 200 | port, diag (`winsrgb`, `winblack`) | znika |
| `PDAF_NIPS`, `AF_POSTURE*`, `PDAF_SHADOW` | 33 | 7 700 | port | tylko pierwsze 32 + co 120 |
| `imx230_parse_PDAF_stats` | 30 | 3 500 | stock sensor lib | bez zmian |
| `WIN_TONE_SOF` | 30 | 5 600 | port, diag (`wintoneidxdiag`) | znika |
| `TALKMAN_FLASH_URGENT` | 30 | 3 300 | port, diag (`flashtrace`) | znika |

Port odpowiada za ≈153 linii/s (36%) i ≈33 kB/s (51%) logu; `quietpreview` usuwa z tego prawie wszystko (≈120 linii/s znika całkowicie, `PDAF_NIPS` zostaje tylko dla pierwszych 32 klatek i co 120). Dodatkowo hexdumpy `PDAF2_RDI` (400 B/linię, pierwsze 8 klatek) znikają pod `quietpreview`, widać je w V01 jako setki linii przy starcie strumienia.

**2. Szacunek kosztu logowania:** ≈150 linii/s × ≈20–50 µs (formatowanie + zapis do logd, Cortex-A53 ~1 GHz) ≈ 0,3–0,75% jednego rdzenia po stronie daemona plus koszt `logd`. **To jest szacunek, nie pomiar**. Wniosek: logi port-owe nie tłumaczą 25–73% CPU daemona. Wcześniej zmierzone 130→27% CPU aplikacji (Living Images) już usunięte (WNIOSKI.md pkt 4). Pozostały koszt to stock ISP/3A (ścieżka Q3A/stats, 7 strumieni statystyk, CPP) i algorytmy Windows uruchamiane w procesie (AEC `qccamcore` na wątku SOF, AF/AWB w oddzielnych workerach). Te algorytmy są **tym samym kodem co w Windows** (nie ma dodatkowej pracy portu poza otoczką), więc koszt algorytmiczny jest równy; brak pomiaru Windows (nie ma śladu CPU z telefonu z Windows), więc „porównanie z Windows” ogranicza się do tej równości kodu.

**3. Nowa przyczyna systemowa (do sprawdzenia na telefonie): daemon aparatu jest zamknięty na 3 rdzeniach LITTLE.** `rootdir/etc/init.talkman.camera.rc:29`: `service qcamerasvr … writepid /dev/cpuset/system-background/tasks`, a `init.talkman.rc:315` ustawia `system-background/cpus 0-2`. MSM8992 ma 4×A53 (0-3) + 2×A57 (4-5), więc **cały ISP/3A daemona (a przez dziedziczenie także `talkman-stock-afd`/`awbd`, jeśli są jego dziećmi) pracuje na trzech rdzeniach A53 dzielonych z całym tłem systemu**. Procenty 25–73% to procenty jednego rdzenia A53 i rosną gdy rdzenie są zajęte lub taktowanie obniżone. Zmiana `writepid` nie jest możliwa za propem (to opcja usługi init), więc **nie wprowadzam jej w ROM bez pomiaru**. Pomiar bez przebudowy:
```
adb shell 'P=$(pidof mm-qcamera-daemon); for t in /proc/$P/task/*; do echo ${t##*/} > /dev/cpuset/foreground/tasks; done'
adb shell top -H -b -n 5 -d 3 -p $(pidof mm-qcamera-daemon)    # przed/po, 60 s statycznego podglądu
```
Porównać %CPU wątków, FPS podglądu, zbieżność AE/AWB/AF i temperaturę (`/sys/class/thermal/thermal_zone*/temp`). Jeśli przejście na rdzenie A57 daje lepsze FPS/czas AF, ale gorszą temperaturę, to decyzja jest kompromisem moc/ciepło (właściciel zgłaszał 49,5 °C). **NIE 1:1 z Windows** (Windows planuje wątki aparatu sam).

**4. Zmiany portu w tym etapie (Codex + uzupełnienia):** rozszerzony zakres `quietpreview` (obserwator ISP, PDAF cenzus/hexdump, inspekcja PDAF w workerze AF). Test statyczny: `run-checks.sh` sprawdza każdą bramę.

**5. Propozycja produkcyjnych propów diagnostycznych:** plik [production-camera.prop.proposal](production-camera.prop.proposal). Stan obecny w `vendor.prop` (ROM v22 „test release”): `wincolourdiag=1`, `pdafdiag=1`, `flashtrace=1`, `wintoneidxdiag=1`, plus obserwatory `winblack=1`, `winsrgb=1`, `ispgaincap=1` (wszystkie tylko logują/obserwują; nie zmieniają rejestrów). Rekomendacja: na produkcji **wszystkie =0**, `re16.quietpreview=1`; propy funkcyjne (`wintoneidx`, `wingainstats`, `pdafall`, `arcfast=2`, `flashnative`) bez zmian. `vendor.prop` **nie został zmieniony** (to zmiana domyślnych wartości wydanego ROM-u testowego; decyzja właściciela). Wszystkie diagnostyki można włączyć ad hoc przez `setprop`.

### Testy, regresje i build (Sonnet 14.12, wyniki rzeczywiste)

- `bash E4-speed-cpu/run-checks.sh`: **PASS** (bramy `quietpreview` w 7 plikach, fallback `transport=file`, brak domyślnych `re16.*`, propozycja produkcyjna, `timeline.py` 13 wierszy, `preview-profile.py`, `video-start.py`, kompilacja całej aplikacji z łatką E4 i 163 testy jednostkowe: `OK (163 tests)`). Log: [logs/run-checks-sonnet.log](logs/run-checks-sonnet.log). Uwaga: testy aplikacji wymagają locale z kropką (`JAVA_TOOL_OPTIONS=-Duser.language=en -Duser.country=US`). W polskim locale `testFormatLevelAngle` zgłasza `0,1` zamiast `0.1` (niezwiązane z łatką).
- Regresje: `codex-p2/run-checks.sh`, `neon-p3/run-checks.sh`, `front-colour-start/run-checks.sh`, `E3-af-awb-lsc/run-checks.sh` (dotykany `original_af_worker.c`/`af_measure_event.h`): **wszystkie rc=0** ([logs/reg-summary-sonnet.log](logs/reg-summary-sonnet.log), `reg-*-sonnet.log`).
- Build zwykłym `m -j12 talkman-icarosd libtalkman_windows_gamma libtalkman_windows_af talkman-stock-afd` (bez piaskownicy): **build completed successfully**, `ninja: no work to do` (wyjścia z 16:41/16:43 nowsze od źródeł z 16:40/16:43) ([logs/build-m-sonnet.log](logs/build-m-sonnet.log)).
- Nie wykonano: testów na telefonie (offline), testu jednostkowego samego `copy_out`/transportu (daemon nie ma harnessu hostowego; logika przeczytana, log `RE16_ARC_DIRECT … transport=` zweryfikuje to na urządzeniu), A/B CPU.

### Moduły do wgrania (ścieżki w `android-19/out/target/product/talkman/`)

- `vendor/bin/talkman-icarosd` (direct + fallback, v6 bity `stillfast/videostart/arclsc/arcstill`)
- `vendor/lib/libtalkman_windows_gamma.so` (obserwator ISP pod `quietpreview`)
- `vendor/lib/libtalkman_windows_af.so`, `vendor/bin/talkman-stock-afd` (PDAF pod `quietpreview`)
- Do pomiaru CPU razem z poprzednią rundą: `vendor/lib/hw/camera.msm8992.so`, `libtalkman_windows_color.so`, `libtalkman_windows_awb.so`, `talkman-stock-awbd` (zmiany z `scene-fixes`, bez zmian w E4).
- Aplikacja: `talkman_camera_app-E4.patch` do zbudowania i podpisania kluczem właściciela (nie edytowano `publish-prep/`).

### Co wymaga telefonu

1. A/B zdjęcia: `arcdirect`, `stillfast`, `arcfast=2` (A), z temperaturą i `scaling_cur_freq`.
2. Start wideo: `videostart=0/1`, `RE16_VIDEO_STAGE`, usunięcie lub zachowanie `stopRepeating`.
3. CPU: `top -H` przed/po `quietpreview=1`; przeniesienie wątków daemona do `foreground` (C.3).
4. Walidacja propozycji produkcyjnych propów (zdjęcie/wideo/AF/kolor bez regresji po wyłączeniu obserwatorów).

### Otwarte kwestie i ryzyka

- Ciepły worker ARC, HW JPEG i kolejka ZSL (Windows: <1 s do gotowości): poza zakresem offline.
- `queryWindowsFeaturesAsync` w łatce APK działa asynchronicznie (limit 250 ms): przy bardzo szybkim pierwszym zdjęciu po otwarciu aparatu bity mogą jeszcze nie być ustawione (wtedy działa ścieżka zwykła). Bezpieczne, ale może zafałszować pierwszy pomiar.
- Odrzucanie RAW o niezgodnym `SENSOR_TIMESTAMP` w `offerRaw` (E1) może po stronie aplikacji skutkować fallbackiem JPEG HAL; sprawdzić częstość `ARC_RAW_UNMATCHED` na telefonie.
- Hipoteza o throttlingu (CPU worker +65%) i o rdzeniach LITTLE daemona wymaga pomiaru; bez niego nic nie zmieniono w init.

## STAN ETAPU: zakończony (offline)

Punkty (a), (b), (c) briefu domknięte w zakresie możliwym offline: pełny rozkład czasu zdjęcia i wideo z logów, poprawki portu i APK za propami (domyślnie 0, **NIE 1:1 z Windows**), narzędzia pomiarowe (`timeline.py`, `video-start.py`, `preview-profile.py`), testy (`run-checks.sh`), build, propozycja produkcyjnych propów i nowa luka 35 (cpuset daemona). Niedokończone (wymagają telefonu lub osobnej integracji): ciepły worker ARC/HW JPEG/ZSL, A/B opisane powyżej, decyzja o `stopRepeating` i o cpuset.
