# E2-front-start · Lumia 950 RM-1104

Analiza offline. Zakres obejmuje start podglądu obu kamer, F1 w scenie B i geometrię przedniej kamery.

## (b) LUKA 30 · zielono-turkusowy JPEG z przodu

**Przyczyna pozostaje otwarta.** [G2, w. 513, 517, 529, 869, 920](../../../phone/G2.logcat.txt) i [H1, w. 3138, 3140, 3148, 3573, 3607](../../../phone/H1.logcat.txt) potwierdzają pojedynczy RAW przodu w Icaros Analyzer. W G2 RAW raportuje 66 ms, ISO 800, raportowany sygnał nad czernią 76 (1,440 po normalizacji ekspozycji). W H1 odpowiednio 63,610 ms, ISO 664, 123,7 i 2,928. `ARC_GAIN_DERIVED` daje AG/DG Q8 = 2048/511 i 2048/424. To rozkład wyprowadzony przez ARC z ISO. Sam log nie potwierdza wzmocnienia zatrzaśniętego przez sensor na tej fizycznej klatce. Ważne ograniczenie: `LumiaWindowsArc.java:159–168` próbkuje z krokiem 16 od (x,y)=(972,729) w RAW 2592×1944. Przy GRBG log `ARC_RAW_SIGNAL` mierzy **tylko fazę B (y nieparzyste, x parzyste)**. Wg [poprzedniego pomiaru](../../front/RAPORT.md) ściana ma RGB ok. 18/89/88 wobec 82/99/85. Drewno pozostaje ciepłe, a różnica ściany jest dużo większa. To uzasadnia osobny pomiar czerni i chromy, ponieważ istniejący log sygnału nie mierzy fazy R. Pomiar powtórzony na JPEG po EXIF (Pillow, ROI podane w ułamku szerokości/wysokości): ściana (0,57; 0,17)–(0,81; 0,30) ma 32,3/161,3/151,3 vs 123,7/150,6/141,1. Drewno (0,19; 0,42)–(0,31; 0,52) ma 171,1/124,2/65,3 vs 190,8/114,0/61,0.

`Icaros:0x10102f42–0x10102f70` uruchamia obliczenia Analyzera (AWB/LSCA), a `0x1013bd28` bierze udział w obróbce nasycenia. Mogą zmienić chromę po odczycie RAW. Logi `WIN_FRONT_COLOUR_CCM` i `WIN_FRONT_COLOUR_WINDOWS` opisują tor ISP podglądu, więc służą do porównania, a decyzje o JPEG trzeba odczytać z wyjścia Analyzera. Próbki G2/H1 zawierają JPEG i logi, bez pasujących pakietów Bayera. Sam wynik ekspozycji i JPEG nie rozróżnia przycięcia czerwonego przed ARC od wyniku AWB/CCM/desaturacji lub clippingu wewnątrz ARC. Wpływ post-processingu i różnicy światła pozostaje do rozdzielenia.

**Poprawka, prop, build.** Analiza i procedura. Brak uzasadnienia do zmiany DG, pedestału, CCM lub domyślnych propów. Diagnostyka używa istniejących `persist.camera.talkman.arcdump=1` i `persist.camera.talkman.wincolourdiag=1`. Z usługą E1 także `persist.vendor.camera.talkman.re16.arcdiag=1` dla metadanych. Do bazowego przechwytu wystarczy dotychczasowy APK i daemon. Dodatkowy Kurre wymaga `talkman-icarosd` z E1. Zgodność F1 z Windows pozostaje nieustalona.

### Przechwyt telefoniczny do wykonania po etapie offline

1. Ustaw scenę B z [instrukcji](../../../SCENA-TESTOWA.md#scena-b--słabe-światło-szum-odszumianie-ae-zielony-odcień-przodu). Skieruj ekran do sceny, unieruchom telefon, użyj lampki w stałej pozycji. W kadrze umieść matową czerń, szarość, biel, czerwony wzorzec oraz ścianę z G2. Wybierz aparat 1, 4:3, 1×, EV 0, Auto AE/AWB, timer 0, bez HDR/LLF/Living Images i z pojedynczym Analyzerem. Zachowaj `persist.camera.talkman.arcawb=0`. Zapisz wartości aktywnych propów, zwłaszcza `frontstill`, `arcgain`, `windowsae` i `windowsawb`. Pierwszy wariant ma odtworzyć G2 przy ograniczeniu VF do 66 ms. Odrębnie zrób po trzy zdjęcia w jaśniejszej wersji tej samej sceny, z tą samą lampą i bez zmiany jej barwy. Zrób też próbę B ze schodkiem czasu i niższym DG przy podobnym sygnale, jeśli dostępne jest potwierdzenie zastosowanej nastawy. Zmieniaj jedną rzecz między seriami.
2. Przy userdebug i dostępie root włącz diagnostykę przy zamkniętym aparacie. `wincolourdiag` ustawia obserwator ISP, więc ponownie otwórz sesję. Przed każdą pojedynczą migawką użyj nowego katalogu i usuń poprzednie pliki zrzutu, bo daemon zapisuje ponownie pod tą samą nazwą.

   ```sh
   adb root
   adb wait-for-device
   adb shell setprop persist.camera.talkman.arcdump 1
   adb shell setprop persist.camera.talkman.wincolourdiag 1
   # Jeśli jest daemon E1:
   adb shell setprop persist.vendor.camera.talkman.re16.arcdiag 1
   sample=e2-B-dark-01
   mkdir -p "$sample"
   adb shell rm -f /data/vendor/camera/arc-dump-front.packet \
       /data/vendor/camera/arc-dump-front-metadata.kurre
   adb shell getprop | rg 'camera\.talkman' > "$sample/props.txt"
   adb exec-out screencap -p > "$sample/preview.png"
   adb logcat -v threadtime -T 1 > "$sample/logcat.txt"
   ```

3. Po ustabilizowaniu podglądu zrób jedno zdjęcie. Poczekaj na zapis JPEG i `ARC_REQUEST … camera=1 pipe=Analyzer frames=1 status=0`, `ARC_APPLIED … camera=1` oraz, z usługą E1, `RE16_ARC_META camera=1 status=0`. Zakończ logcat. Zgraj pakiet i odpowiadający mu nowy JPEG. Zapisz ścieżkę JPEG oraz wynik EXIF. Sprawdź również `ARC_RAW_SIGNAL`, `ARC_GAIN_DERIVED`, ewentualny `ARC_GAIN_APPLIED`, `ORIGINAL_AEC_APPLIED`, `WIN_FRONT_COLOUR_CCM`, `WIN_FRONT_COLOUR_WINDOWS` i ich numery klatek. Po zgraniu sprawdź timestamp pakietu względem logu `RE16_ARC_META`. Używaj jednego katalogu dla każdej migawki.

   ```sh
   adb pull /data/vendor/camera/arc-dump-front.packet "$sample/"
   # Jeśli RE16_ARC_META potwierdził obecność:
   adb pull /data/vendor/camera/arc-dump-front-metadata.kurre "$sample/"
   adb pull '<ścieżka nowego JPEG na telefonie>' "$sample/final.jpg"
   python3 camera-re16-20261211/rear-fix/front/arc_packet_stats.py \
       "$sample/arc-dump-front.packet" 64 | tee "$sample/phase64.txt"
   python3 - "$sample/arc-dump-front.packet" <<'PY'
   import os, struct, sys
   with open(sys.argv[1], "rb") as packet:
       magic, version, w, h, stride, depth, bayer, et, iso, n, ts, extra0, extra1 = struct.unpack(
           "<10IQ2I", packet.read(56))
       assert magic == 0x5741524c and version == 2 and depth == 10
       assert (w, h) == (2592, 1944) and stride >= 2*w and stride % 2 == 0
       assert stride*h == n and os.fstat(packet.fileno()).st_size == 56+n
       print(f"bayer={bayer} raw_ns={ts} et_us={et} isoWord={iso:#010x} extra0={extra0} extra1={extra1}")
   PY
   ```

4. W istniejącym skrypcie pole `cam` oznacza **kod CFA** (offset 24, 1 dla GRBG w APK), a próbki dotyczą centralnego obszaru 50% × 50%. Dla rozmiaru 2592×1944 i GRBG kolejność, wg współrzędnych `(y,x)`: **Gr, R, B, Gb**. Potwierdź kod z pakietu przed przypisaniem koloru. Porównaj osobno pola ściany, neutralnej karty i matowej czerni z mapowaniem JPEG → RAW po uwzględnieniu EXIF i cropu. Podaj dla każdej fazy medianę, niski percentyl i udział `<=65`, a 64 sprawdź na czarnym polu. Duży odsetek pod poziomem czerni w samym R, obecny też na płaskiej neutralnej planszy i znikający przy niższym DG, kieruje do ręcznej serii DG/ET i weryfikacji czerni sensora. Przy prawidłowym R w RAW odtwórz ten sam pakiet w Analyzerze i porównaj Kurre (AWB gain/CCT, CCM, pedestal/LSC, ton), najlepiej z odpowiadającym zdjęciem Windows. Całościowa średnia ani pojedynczy CCT z live ISP nie rozstrzygają żadnego z tych przypadków.
5. Wyłącz zrzuty lub przywróć wcześniej zapisane wartości. Zarchiwizuj JPEG, pakiet, Kurre, log i podgląd oddzielnie dla każdej klatki.

**Weryfikacja offline.** Odczyt logów i obrazów G2/H1. Skrypt sprawdzony na syntetycznym pakiecie GRBG 2592×1944 z przycięciem wyłącznie w R. Zwrócił w (0,1) średnią 0,00 i 100,0% próbek przy pedestale. Pozostałe fazy dały dodatni sygnał i 0,0% przycięcia. [Wynik testu](arc-packet-stats.log).

## (c) Orientacja i lustro przodu

| Próbka | JPEG i EXIF | Po zastosowaniu EXIF |
|---|---|---|
| Android [F00](../../../phone/scene-1213/F00-orient0.jpg), `frontorient=0` | 2592×1944, Orientation **6** (90° CW) | Góra i dół zamienione względem rzeczywistej sceny. |
| Android [F01](../../../phone/scene-1213/F01-orient1.jpg), `frontorient=1` | 2592×1944, Orientation **8** (90° CCW) | Kadr w pionie, okno po lewej. Na odpowiadającym [podglądzie](../../../phone/scene-1213/F01-orient1.png) to samo okno jest po prawej. |
| Windows `WP_20261030_17_04_59_Pro.jpg` i `WP_20261030_17_05_08_Pro.jpg` | Microsoft Lumia 950, f/2,4, 2592×1456, Orientation **8** w obu, 49 152 B MakerNote | Prawidłowy pion i czytelne napisy na kartkach. JPEG nie ma odbicia w EXIF ani widocznego odbicia w pikselach. |

[Odczyt wszystkich EXIF](exif-orientacja.tsv). Cztery tylne JPEG Windows (f/1,9, 5344×3008) w tej samej kopii mają Orientation 6. W F01 [w. 9420](../../../phone/scene-1213/F01-orient1.logcat.txt#L9420) log potwierdza `FRONT_ORIENT: Ducati mount angle=270`. W obu próbach `ARC_APPLIED camera=1` potwierdza właściwy tor. `ducati_lib.c` zmienia `mount_angle` z 90 na 270, przy tym samym GRBG. Znak odbicia w wyświetlonym podglądzie i tag orientacji JPEG to odrębne transformacje. F01 potwierdza ich względne odbicie na asymetrycznym kadrze. APK domyślnie ma zapis selfie bez lustra (`MyApplicationInterface.java:3575`), opcja lustra to osobna transformacja obrazu. Tag EXIF 8 sam w sobie nie wyklucza odbicia wypalonego w pikselach. W Windows pomagają czytelne napisy, w F01 rozstrzyga również położenie okna względem ekranu.

Makernote właściwego stilla ma `003_Run3AAndLSCA/SensorOrientation=0` w obu plikach przodu ([w. 765 i 938](../../scene-fixes/logs/windows-still-makernotes.txt)). `LumiaDeviceMFT:0x1001f6e8` zapisuje `SensorOrientation.Flip/Mirror` jako geometrię odczytu sensora. `Icaros:0x101e3f50` czyta te pola. Nie wyznaczają one transformacji aplikacji Windows Camera na ekranie. Dostępne pliki dowodzą zgodności orientacji zapisanego JPEG w pionie. Zgodność domyślnego lustra podglądu Windows i metadanych wideo pozostaje do sprawdzenia.

**Rekomendacja.** Przyjąć `persist.vendor.camera.talkman.re16.frontorient=1` jako domyślną geometrię przodu w docelowym obrazie. Wariant 270° koryguje udokumentowany błąd montażu, a EXIF JPEG zgadza się z referencją. Zachować niezależną opcję lustra zdjęć. W E2 rekomendacja bez edycji domyślnej i bez łatki APK. Aktualne `0` jest punktem odniesienia A/B. Moduł zmiany domyślnej, jeśli trafi do wydania, to `libmmcamera_ducati.so` plus odświeżenie statycznych charakterystyk procesu kamery.

**Odbiór na telefonie.** Scena A, kartka z czytelnym napisem **LEWA → PRAWA** i znacznikiem u góry. Dla obu wartości propa odświeżyć usługę i charakterystyki (najpewniej restart systemu). Zapisać `dumpsys media.camera` (ID 1 FRONT i SENSOR_ORIENTATION 90/270), ekran, oryginalny JPEG z EXIF, krótki klip z metadanymi obrotu oraz log `FRONT_ORIENT`. Powtórzyć w pionie i obu orientacjach poziomych na Androidzie i Windows. Przy 270° oczekiwany jest prosty podgląd i prosty JPEG, normalny napis w domyślnym JPEG, tag 8 przy pionowej pozycji z F01. A/B opcji lustra APK wykonać osobno. Na Windows nagrać także ekran w trakcie podglądu. Brak pliku z taką próbą ogranicza wniosek o lustrze do zapisanych zdjęć.

## (a) LUKA 31 · start podglądu

### Łańcuch Windows

1. **Start sensora i ISP.** [qccamcore 0x413804](decomp/core/00413804_preview_start.c) to `CCameraEngine::OnStartVideo` dla podglądu. Konfiguruje sensor, inicjuje ELFS (3A, [0x422bd0](decomp/core/00422bd0_elfs_preview_start.c)), konfiguruje i uruchamia VFE, następnie uruchamia sensor i wystawia żądanie potwierdzenia przechwytu. [0x512fa4](decomp/core/00512fa4_configure_preview.c) konfiguruje osobno drop dla obrazu ([0x503434](decomp/core/00503434_configure_frame_drop.c)) i statystyk ([0x527b10](decomp/core/00527b10_configure_stats_frame_drop.c)). Odczyt vtable ustawień z PE `0x5e6bc8+0x394 → 0x435099` prowadzi do [0x435098](decomp/core/00435098_get_number_of_frames_to_skip.c). Getter pyta interfejs sensora `vtable+0x84` z deskryptorem trybu i typem `2`. Wynik staje się licznikiem początkowym w deskryptorze VFE `+0x7fc8` obok `+0x7fc0=5`. Wyjątek dla dwóch trybów i wartości 0 wymusza 1. Jest to mechanizm zależny od sensora i trybu. W ISP [0x41e384](decomp/isp/0041e384_set_frame_pattern.c) oraz [0x41ee70](decomp/isp/0041ee70_output_buffer.c) ustawiają i sprawdzają licznik/maskę przy obsłudze buforów wyjściowych.
2. **LumiaDeviceMFT.** [0x10016ae0](decomp/mft/10016ae0_ensure_preview_running.c) przy ustawieniu typu wyjściowego uruchamia pin statystyk i w razie potrzeby podgląd. [0x10016ee0](decomp/mft/10016ee0_process_internal.c) rozróżnia pin obrazu od ścieżki statystyk. Ścieżka obrazu przekazuje próbkę dalej po własnej obsłudze. Ścieżka statystyk sprawdza stan, parsuje próbkę w `0x1001dd38` i woła [0x1001ed30](decomp/mft/1001ed30_run_3a_and_lsca.c). [0x100767b4](decomp/mft/100767b4_first_sample.c) zapisuje flagę pierwszej próbki, którą [0x10076ffc](decomp/mft/10076ffc_output_pin_sample.c) używa przy oznaczeniu nieciągłości. Sprawdzone bramy dotyczą poprawności próbki i stanów strumienia. [0x10024d20](decomp/mft/10024d20_black_preview_during_flash.c) należy do lampy. Słowo `Skipping bad stats` w qccamcore [0x415500](decomp/core/00415500_core_sof.c) również wypada w stanie flash, więc nie dowodzi blokady zwykłego startu.
3. **Icaros i wyniki.** MFT woła eksport [Icaros 0x100400b8](decomp/icaros/100400b8_run_3a_entry.c) → [0x10045d2c](decomp/icaros/10045d2c_run_3a_internal.c) (NIPS 3A z AWB, CCM i AEC) oraz [0x10091db4](decomp/icaros/10091db4_run_statistics_analyzer.c) → [0x10092580](decomp/icaros/10092580_statistics_analyzer_internal.c). Po analizie [0x10020f70](decomp/mft/10020f70_send_video_results.c) wysyła `LumiaVideoConfigUpdate/LumiaVideo3aResults` do sterownika. [qccamcore 0x42212c](decomp/core/0042212c_read_lumia_video_configs.c) rozpoznaje rekord i przekazuje go przez slot `+0x3c` swojego interfejsu. [0x1001eb48](decomp/mft/1001eb48_fill_exposure.c) pobiera fizyczne AG/DG i czas z rekordu statystyk. Pending spada, gdy niezerowe `iResultId` próbki zgadza się z bieżącym ID żądania lub przy dziesiątym obrocie licznika. Jest to dopasowanie ekspozycji dla pętli 3A, a nie warunek przekazania pikseli po zbieżności AE/AWB. [qccamcore 0x539028](../../../decomp/qccamcore8992.sys/00539028_isp_combined_dg_desc.c) ma pokrewną gałąź porównania ET/AG/DG z danymi embedded i watchdog. [0x63d080](decomp/core/0063d080_aec_stream_on_skip.c) pomija statystyki procesora Qualcomm AEC przy dodatnim liczniku stream-on, niezależnie od dropu obrazu. AWB ELFS [0x54254c](decomp/core/0054254c_awb_performance.c) i [0x54294c](decomp/core/0054294c_awb_skip_conditions.c) mają osobne warunki FPS/flash/lock. Te mechanizmy nie odpowiadają oknu 750 ms lub porównaniu ekspozycji z innym solverem.

### Wartości licznika i publikacja nastaw

- Łańcuch licznika został potwierdzony do obu sensorów. `qccamcore:0x412ba0` → `0x4287a0` tworzy usługę sensora z vtable `0x5e5a88` i rejestruje ją przez `CCameraSettings+0x7ec` → `0x431854`. Z jej slotu `+0x84` [0x429344](decomp/core/00429344_sensor_query_mode.c) wysyła op `0x0e` do sterownika sensora. Dispatcher `0x402138` przekazuje op do **0x4038a8** zarówno w [Ducati](decomp/front-sensor/004038a8_query_sensor_mode.c), jak i w [IMX230](decomp/rear-sensor/004038a8_query_sensor_mode.c). Funkcja bezwarunkowo zapisuje **0** do pierwszego słowa poprawnie odebranego wyniku. Replay obu oryginalnych PE z pełnymi i zmniejszonymi rozmiarami daje 0. [0x512ab8](decomp/core/00512ab8_start_preview_vfe.c) bierze licznik z `+0x7fc8` i wysyła go w pierwszym słowie 40-bajtowego polecenia VFE **5**. [qccamisp:0x4090d0](decomp/isp/004090d0_vfe_manager_control.c) przekazuje start 5 do VFE. Oznacza to **0 początkowych klatek do pominięcia w zwykłej konfiguracji obrazu Windows**. Wyjątki zależne od trybu oraz późniejsza polityka UI wymagają osobnego sprawdzenia. Dopisek diagnostyki `0x40d62c` z napisem `initialFramesToSkip` jest w ścieżce op `0x20` sensora z innym rekordem, więc nie służy do ustalenia tego licznika.
- Rekord z MFT trafia do [qccamcore 0x4206b4](decomp/core/004206b4_apply_lumia_3a.c). Sterownik sprawdza długość `0x88`, wersje i flagi ważności. Aktywna gałąź kieruje ekspozycję przez `0x43860c` → [0x429728](decomp/core/00429728_sensor_set_lumia_3a.c) → op `0x46` sensora. `qccamcore:0x41ea08` uruchamia konfigurator aktualizacji VFE po przyjęciu rekordu. W MFT publikacja wyników ciągłych wynika z przetwarzania statystyk i flag poprawności. W sprawdzonym łańcuchu nie występuje brama podmiany po ustabilizowaniu natywnego AE. Dopasowanie ID nastawy działa w wejściu kolejnej iteracji; nie można podstawiać za nie opóźnienia zegarowego, zgodnej jasności lub samego wyniku ioctl. Dodatkowo tor Qualcomm AEC inicjuje `stream-on skip=1` w `0x6495d4`. Replay pokazuje pominięcie jednej próbki statystycznej przez `0x63d080`; to alternatywna pętla Qualcomm, więc tego licznika nie przeniesiono na główną ścieżkę NIPS.
- Replay konstruktorów z etapu poprzedniego potwierdza 15 ms/AG=DG=256 oraz AWB 256/256/256 z nieustalonym CCT. To stan **CResults**, a fizyczna pierwsza nastawa może zależeć od tabeli i kolejności aktualizacji. Żaden z zapisanych logów Windows nie wiąże go z pierwszą klatką widoczną w aplikacji.

### Porównanie z Clarkiem i poprawka

[ab4/fs1, w. 4744 i 5731–5758](../../front-colour-start/ab4/fs1.logcat.txt#L5731) potwierdza `init_frame_drop=2` dla tyłu i `3` dla przodu. Dalej `RE16_FRONT_START_AE_INIT` w. 5874 podaje 916 linii, w. 6063 zgłasza żądanie 1056000 µs×gain wobec 38199 natywnego, w. 6254 publikuje AWB ze statystyk 12, a w. 6311 brama z rundy 4 przejmuje AE w SOF 14 po 447 ms. WB wyłącza okno fast w. 6502. Dane A/B `ab`–`ab4` obejmują pierwsze żądania Windows 2,7–27,6× natywnego i bramy 332–955 ms (replay 7 startów, zachowany w pakiecie front-colour-start). W [rear-start5/r1, w. 1037, 1283](../../front-colour-start/rear-start5/r1.logcat.txt#L1037) występuje drop 2 i natywny AE flash AUTO (`reason=6`). W `rear-start4` przez osiem przebiegów brak rzeczywistej redukcji AE, a dwa ustawienia AWB dały zmianę udziału zdarzeń WB od 25–33% do 57–77% w badanej wersji. To wyniki polityki Clarka i portu, bez równoznaczności z liczbą zatajanych klatek Windows.

**Wdrożenie częściowe.** `persist.vendor.camera.talkman.re16.winstartdrop=1` (domyślnie **0**) ustawia `frame_skip=0` w deskryptorze Ducati i po sprawdzeniu ABI w wrapperze IMX230. To odwzorowanie potwierdzonej wartości dla zwykłego startu Windows. Clark używa wspólnego pola dla rozruchu strumieni sensora, więc prop może też zmienić początek innego strumienia. W donorze Clark `libmmcamera2_sensor_modules.so:0x1cf1c–0x1cf20` kopiuje `frame_skip` z deskryptora `+0x64c` do struktury strumienia `+0x24` w zwykłej gałęzi. Gałąź HDR uwzględnia dodatkowe pola. Do potwierdzenia na telefonie są efektywne `init_frame_drop` po stronie AXI i poprawność pierwszych dostarczonych buforów. [Instrukcje ARM](decomp/clark-sensor-start.asm). `hdr_frame_skip` oraz parametry opóźnienia sensora pozostają z dotychczasowej kalibracji. Kati potwierdził kompilację wersji źródłowej wrappera IMX230 dla tego produktu (`TALKMAN_PDAF_SENSOR_LAB=true`).

**NIE 1:1 z Windows dla pełnego startu.** `frontstart` i `rearstart` nadal zawierają heurystyki. Dotychczasowy port ma oddzielne pętle i `physical_frame_bound=false` w łączeniu BG/BHIST z zapisem sensora. Brakuje powiązania żądania z wynikiem z tej samej klatki w obu kamerach i publikacji pary AE/WB z jednego cyklu. Zastąpienie heurystyk arbitralnie krótszym timerem nie wykonałoby ustalonego kontraktu. Wdrożenie odtwarza obliczony parametr VFE. Pełne zastąpienie przejęcia AE/AWB wymaga powiązania embedded/ID wyniku ze statystykami i z timestampem pierwszego bufora. Do próby samego licznika wartości `frontstart=0` i `rearstart=0`.

### Odbiór na telefonie

1. Sceny A i B, zablokowany kadr, bez lampy i Living Images. Wykonać 3 zimne starty i 3 przełączenia tył → przód → tył z obiema wartościami `winstartdrop`. Zebrać ekran ≥30 fps (stałe parametry nagrania), logcat z markerami, `dmesg` z SOF/AXI i w miarę dostępności podgląd YUV z timestampem. Dopiero po potwierdzeniu stabilnego strumienia wykonać także przebieg zdjęcie, video i ponowne otwarcie oraz osobną próbę flash AUTO na tyle. Zmiana propa wymaga odświeżenia procesu ładowania sensorów (`pthread_once`).
2. Oczekiwany nowy log `RE16_WIN_START_DROP sensor=front|rear frames=0` przy poprawnym odczycie propa. Oczekiwane `iface_dump_axi_plane_config … init_frame_drop=0`, przy kontroli `0` odpowiednio 3 i 2 w tym samym trybie. Sprawdzić pierwsze 15 ramek obrazu względem SOF oraz pierwsze `NATIVE_AEC_SOF`, `WIN_GAIN_STATS_SAMPLE`, `ORIGINAL_AEC_APPLIED`, `ORIGINAL_AWB_APPLIED` i pierwszy ważny timestamp bufferu po obu stronach. Porównać liczbę ramek clippingu, czas do pierwszego obrazu i czas do stabilnego kadru oddzielnie. Brak lub uszkodzenie pierwszego bufora traktować jako niezaliczone A/B. Rollback `winstartdrop=0` i odświeżenie procesu.
3. Na Windows pozyskać w tych samych scenach zsynchronizowany ślad start/pierwszy SOF/pierwsze statystyki/odebrane `LumiaVideo3aResults`/echo `iResultId`/pierwszy sample AVStream i pierwszy widoczny obraz. Jeśli ślad potwierdzi inny start obrazu między VFE i aplikacją, odtworzyć odpowiednią warstwę. Na Androidzie zebrać powiązane dane embedded sensora obu kamer. Timestamp ACK może służyć do korelacji pomocniczej. Do warunku pending potrzebne jest przypisanie do tej klatki i tej sesji.

Moduły do próby: [`libmmcamera_ducati.so`](modules/vendor/lib/libmmcamera_ducati.so) i [`libmmcamera_mot_imx230_longexp.so`](modules/vendor/lib/libmmcamera_mot_imx230_longexp.so) w `/vendor/lib`, z istniejącym linkiem `libmmcamera_mot_imx230.so → libmmcamera_mot_imx230_longexp.so`. [SHA-256](modules/SHA256SUMS). [Kopie źródeł i LUKI przed edycją](orig.sha256). Badać zmianę z istniejącym APK i bez przestawiania propa `frontorient` w ramach tej próby.

### Testy i build

| Kontrola offline | Wynik |
|---|---|
| Oryginalne binaria Windows w Unicorn ARM32 | PASS. Echo niezerowego ID/timeout po 10 statystykach w MFT, jednokrotny skip statystyki przy liczniku 1 w Qualcomm AEC, zerowy licznik obrazu dla obu sterowników SMIApp. [Kod replayu](replay-preview.py) · [Log](replay-preview.log) |
| Hostowy test normalnego wejścia `sensor_open_lib` Ducati | PASS. Prop brak/`0` → 3, `1` → 0. Ustawienia HDR i opóźnienie pipeline sprawdzone niezależnie. Przed zmianą przypadek z `1` wywołał spodziewaną asercję. [Test](test-winstartdrop.sh) · [Przed](test-winstartdrop-red.log) · [Po](test-winstartdrop.log) |
| Regresje polecone w etapie | `codex-p2`, `neon-p3`, `front-colour-start` wszystkie exit 0. [P2](reg-codex-p2.log) · [P3](reg-neon-p3.log) · [Start](reg-front-colour-start.log) |
| `m -j12` w kontenerze | Soong przerwał na `Failed to listen for path logs … setsockopt: operation not permitted`. [Log m](build-m.log) |
| Kati + Ninja w tym samym kontenerze z `lineage_talkman-userdebug` | Exit 0, 13 kroków. Oba zmienione źródła skompilowane i zlinkowane, pliki w `modules/` to zweryfikowane ELF ARM32 z nowym propem. AEC/AWB/LSC i `camera.msm8992` były także celami, ich zależności były aktualne. [Skrypt](build-kati-ninja.sh) · [Log](build-kati-ninja.log) |

Sprawdziłem również zachowany `Microsoft.CameraApp.WP.dll`. Zawiera osobne nazwy `PreviewStartTask_Done`, `HandlePreviewStarted`, `IsActiveCameraMirrored` i `FlipHorizontal`. Pokazuje, gdzie badać prezentację klatki i lustro na poziomie aplikacji. Same nazwy nie dowodzą warunku startu ani wartości lustra dla przedniej kamery. Pełna analiza Ghidra tego dodatkowego modułu została przerwana przez limit pamięci sterty, więc wnioski o braku warunku zbieżności ograniczam do prześledzonej ścieżki MFT/ISP. [Nazwy w binarium](decomp/windows-camera-start.strings.txt) · [Log analizy](decomp/windows-camera-start.log)

## STAN ETAPU: niedokończone

- **LUKA 31**. Odtworzono licznik początkowych klatek VFE za `re16.winstartdrop=1`. Zdekompilowano drogę statystyk i publikacji wyniku AE/AWB. Pozostaje przypisanie nastaw do fizycznej klatki na Androidzie, próba A/B z nowymi modułami oraz ustalenie momentu prezentacji w aplikacji Windows. Heurystyczne przejęcie `frontstart/rearstart` w całości nie zostało zastąpione.
- **LUKA 30**. Gotowa procedura zrzutu sceny B. Do ustalenia przyczyny turkusu potrzebny pakiet RAW G2 z odpowiadającym JPEG i w miarę dostępności Kurre. Poprawkę koloru uzależniono od wyniku pomiaru.
- **Orientacja**. Zgodność pionowego frontowego JPEG z Windows potwierdzona dla `frontorient=1`. Rekomendacja domyślnego 270° gotowa. Lustro podglądu Windows i wideo pozostają do weryfikacji na scenie z napisem.
