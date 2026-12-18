# Lumia 950 · IMX230 · B5 i P0

Zmierzone 10,903–12,111 s to czas pomiędzy znacznikami skryptu, który dopisuje co najmniej 1,5 s po wykryciu pliku. Z tego **1,503–1,506 s** pochłania zbędne oczekiwanie HAL na RAW, a **3,859–4,403 s** zajmuje jednoklatkowy Windows Analyzer. Łata B5 usuwa oczekiwanie po włączeniu właściwości. Wszystkie trzy zmienione moduły skompilowały się przez Ninja. Polecenie `m` zatrzymało się na ograniczeniu gniazda środowiska.

## B5 · czas od migawki do JPEG

Czas w sekundach od `RE16SHUTTER press`. Dla J1 początek to 12:23:48.856, dla J3 12:28:55.627, dla Q0 12:31:10.716. [J1](../../phone/J1-caf.logcat.txt) · [J3](../../phone/J3-tap-box.logcat.txt) · [Q0](../../phone/Q0-base.logcat.txt).

| Zdarzenie | J1 CAF | J3 tap | Q0 |
|---|---:|---:|---:|
| Zmiana sensora z podglądu slot 8 na 5344×3744, slot 0 | 0,458 | 0,385 | 0,547 |
| `WINFLASH_PRECAPTURE_START` po RAW referencyjnym | 1,605 | 1,225 | 1,478 |
| `LUMIA_FLASH_PRECAPTURE_READY` | 2,327 | 2,736 | 2,199 |
| `LUMIA_FLASH_STILL` | 2,580 | 2,988 | 2,437 |
| `encodeData: ARC snapshot`, start oczekiwania na RAW HAL | 2,601 | 3,009 | 2,465 |
| `ARC_FALLBACK … no same-frame RAW` | 4,107 | 4,513 | 3,968 |
| Start natywnego zadania JPEG | 4,145 | 4,532 | 4,000 |
| Callback natywnego JPEG | 4,211 | 4,595 | 4,062 |
| Wejście procesu potomnego Icaros Analyzer | 4,355 | 4,712 | 4,170 |
| Powrót sensora do podglądu 1440×1080, slot 8 | 4,748 | 5,258 | 4,651 |
| Odpowiedź `talkman-icarosd`, `frames=1` | 8,825 | 8,653 | 8,098 |
| `ARC_APPLIED`, JPEG po obróbce aplikacji | 9,767 | 9,509 | 9,058 |
| `RE16SHUTTER saved` | 12,111 | 11,446 | 10,903 |

- **Przygotowanie klatki.** Pierwsze 2,44–2,99 s obejmuje zmianę konfiguracji, referencyjny RAW Dynamic Flash, precapture (0,721–1,511 s do READY) i przejście do still (0,238–0,253 s od READY). Wszystkie trzy sesje osiągają READY. J3 dłużej pozostaje w stanie AE 5. `FNF_FALLBACK usableFlashPair=false stillFired=false referenceFired=false` potwierdza, że aplikacja odrzuciła parę do fuzji. Zachowanie precapture zależy od konfiguracji lampy. Porównanie OFF z AUTO/ON pokaże koszt tej ścieżki bez zgadywania skróconego timeoutu.
- **Błąd HAL.** W konfiguracji JPEG+RAW log ma `raw_explicit=1 raw_internal=0`. `QCamera3HWI::configureStreams` tworzy `mRawDumpChannel` wyłącznie bez jawnego RAW, a tylko callback `QCamera3RawDumpChannel::streamCbRoutine` wywołuje `talkmanArcStoreRaw`. Dotychczas `encodeData` mimo to wołał `talkmanArcApply`, który czeka w pętli na RAW do ok. 1,5 s, po czym loguje oba puste sloty. `halarcrawguard=1` uzależnia próbę renderowania HAL od istnienia producenta RAW. Natywny JPEG jest nadal podstawą EXIF i obrazem awaryjnym dla późniejszego ARC w aplikacji. Łata działa dla obu kamer przy tej konfiguracji, co jest celowe, bo tę samą lukę widać w G2 z przodu.
- **JPEG i reprocess.** Natywny start zadania do callbacku to 62–66 ms. `ARC snapshot` w `encodeData` wymaga źródła `CAM_STREAM_TYPE_SNAPSHOT`, podczas gdy offline reprocess dostarcza `CAM_STREAM_TYPE_OFFLINE_PROC`. Dla obserwowanych JPEG log nie pokazuje osobnego przebiegu offline. `pproc_port_add_modules_to_stream` opisuje konfigurację, a `TALKMAN_CPP_PROFILE … wnr=2` profil odszumiania CPP. W oknie zdjęcia widać po jednym zadaniu natywnego JPEG. Aplikacja później koduje obraz NV21 otrzymany z ARC w ok. 459–521 ms i wstawia EXIF.
- **Icaros.** `talkman-icarosd` używa wariantu `talkman-icaros-temp-analyzer` i transportu zdarzeniowego (`arcfast=2` już aktywny). Worker 5344×3744 pochłania 3,859–4,403 s. Odczyt danych, zamiana UV, kodowanie JPEG i EXIF zajmują łącznie 0,856–0,960 s od odpowiedzi do `ARC_APPLIED`. Powrót slotu 8 zachodzi **w trakcie** pracy workera. J3 ma `ARC_STAGE … frames=1` i `ARC_APPLIED`. Pozostałe dwa logi potwierdzają też `ARC_REQUEST … pipe=Analyzer frames=1 status=0`. Obecność modułu HDR w logach startowych wskazuje zgłoszoną funkcję. W tych trzech zapisach brak śladu aktywnego HDR albo wieloklatkowego MFNR.
- **Zapis.** Od `ARC_APPLIED` do znacznika upływa 1,845–2,344 s. `shoot.sh` odpytywał katalog co 0,5 s i dodawał `sleep 1.5` przed `saved`. Zatem górne granice do pierwszej widoczności pliku w katalogu wynoszą odpowiednio 10,611 s, 9,946 s i 9,403 s. Logi nie wyznaczają momentu fizycznego utrwalenia danych.
- **Przód i koszt jakości.** W G2 od `press` do `ARC_APPLIED` upływa 4,939 s. Ten log również zawiera 1,504 s oczekiwania RAW i jednoklatkowy Analyzer (2592×1944, worker 2,212 s). Brak równoważnego znacznika `saved` w G2. Do diagnostyki kosztu samego algorytmu służy wyłączenie preferencji `lumia_windows_arc` w aplikacji. Przyszły wariant za `persist.camera.talkman.arcrear_nativejpeg=1` mógłby wybrać natywny JPEG dla zwykłego zdjęcia tyłem, pozostawiając osobne ścieżki HDR/FNF. To propozycja, ponieważ zmieniałaby wygląd obrazu i wymaga decyzji po próbie A/B. Systemowa `windowsarc` steruje próbą HAL, a preferencja aplikacji steruje osobnym przetwarzaniem. [G2](../../phone/G2.logcat.txt) · [skrypt pomiaru](../../phone/shoot.sh).

**Pliki i test.** `QCamera2/HAL3/QCamera3HWI.{h,cpp}`, `QCamera2/HAL3/QCamera3PostProc.cpp`. Osiem przypadków bramki RAW/ARC, replay trzech logów oraz linkowanie `camera.msm8992` w Ninja zakończyły się powodzeniem. Przy `halarcrawguard=1` sprawdzić JPEG+RAW z ARC aplikacji i zwykły JPEG z wewnętrznym RAW. W pierwszej konfiguracji powinien zniknąć log `ARC snapshot` z HAL, a `ARC_APPLIED` i EXIF z aplikacji powinny pozostać. W drugiej próba HAL powinna nadal działać. Ryzyko pozostaje w sesjach z wewnętrznym RAW, gdzie zgubienie klatki nadal uruchamia poprzedni timeout. Oszczędność około 1,5 s wynika z usuniętej ścieżki, brak pomiaru po zmianie na urządzeniu.

## P0-2 · przełącznik kleju AEC i Run3A

**Werdykt.** `original_aec_engine.h` wykonywał bezwarunkowo zmiany z `p0-aec/patches/01-p0-aec.patch` pochodzące z fragmentów `0x452100` Run3A. `persist.camera.talkman.run3aglue=0` przywraca cztery dawne liczniki, zerowanie `d+0xb4` po udanym AWB, wybór limitu DG z `s+0x38c/0x394` oraz pomija nowe operacje po AE. Brak właściwości i `1` zachowują aktualne liczniki, limit zależny od etapu i operacje po AE. Przełącznik jest odczytywany przy konstrukcji obiektu AEC, żeby stan kontrolera nie mieszał obu wariantów. Test odnosi się do portu istniejącego dyspozytora. Funkcje całego Windows Run3A mają szerszy zakres.

**Plik i test.** `windows_aec/original_aec_engine.h`. Host kompiluje właściwy fragment i oba wzorce (`tree-before` oraz `p0-aec/orig`). 1280 przypadków porównuje wynikowe pola stanu, kolejność wywołań i limit DG dla etapów 0–9, AWB skip, AE lock i pozostałych flag. Wartość `0` pasuje do kodu sprzed kleju. Brak, `1` i wartość niepoprawna pasują do bieżącej ścieżki. `talkman-stock-awbd` skompilowany i zlinkowany w Ninja.

**Telefon i ryzyko.** Powtórzyć stabilną scenę i skok światła na obu kamerach po ponownym otwarciu sesji z każdą wartością. Porównać split AG/DG, czas ekspozycji i stabilność podglądu. Przy `0` można zobaczyć inny limit ISP DG i przebieg zbieżności. Zmiana właściwości w trakcie sesji czeka na nową instancję AEC.

## P0-3 · dwa sporne adresy

**`0x449cdc` liczy model szumu CMCD.**

- Konstruktor `0x4662c2 → 0x4618b8` osadza CMCD pod `CDCC+0x478`. Serializator `0x461aec` nazywa pola `iNoiseCharacterization.NumberOfTemperatures`, `Temperatures`, `iNoiseModels[].A/.B` i `iNoiseModelsPedestalRemoved[].A/.B`. Odpowiadają one `CDCC+0x4e4/0x4e8/0x4ec/0x4f0` odczytywanym przez `0x449cdc`. Dwa wielomiany gainu (liniowy A i kwadratowy B) interpolują się po temperaturze. Wariant usuniętego pedestal wybiera drugi zestaw współczynników.
- Pakiet `0x459b0c` wywołuje `0x44a4fc` spod `0x459b96` i zapisuje cztery poziomy czerni do `+0x18..0x1e`. Osobne wywołanie `0x459bda → 0x449cdc` bierze `(AG_Q8 × SensorDG_Q8) >> 8` i temperaturę z `+0x1cc1`. Zapisuje A i B do `+0x20/+0x24`. W torze ISP wywołanie `0x47d496` daje te same dwa wyjścia, które `0x47d4b6` przekazuje do `0x449c64` do wyliczenia sigma dla VST/WNR. Sama funkcja nie operuje na położeniu piksela ani siatce pedestal. Błędna etykieta w pierwszej dekompilacji i opis w specyfikacji DNG mieszają dwa pola tego samego pakietu. [Serializator CMCD](../../v2/decomp/qccamcore8992.sys/00461aec_cmcd_serialize.c) · [Pakiet BLC i szumu](../../decomp/qccamcore8992.sys/00459b0c_dcc_0006_06_pedestal.c) · [Sigma VST](../../v2/decomp/qccamcore8992.sys/00449c64_cmcd_vst_noise_sigma.c).

**Piąty argument `0x48fef8` jest wskaźnikiem do konfiguracji trybu.** Run3A kopiuje etap `[d+0x3c]` do `[d+0x30]` pod `0x45244e`, po czym odkłada `d+0x2c` na stos przed wywołaniem pod `0x45246a`. Callee odkłada 0x24 B rejestrów i 0x54 B lokalnych, więc `ldr r2,[sp,#0x78]` pod `0x48ff22` ładuje argument nr 5. `0x48ff2a` pobiera jego drugie słowo. Wartości `2` i `4` ustawiają flagę still, która trafia do `0x48ffc4` (progi desaturacji) i do `0x4b767c`. Oba wywołania w `windows_lsc` używają `f5` i podają `mode[1]=2` dla still lub `0` dla preview. [Disassembly](../../../camera-lsc-20261105/analysis/0048fef8.asm) · [dekompilacja v2](../../v2/decomp/qccamcore8992.sys/0048fef8_nips_color_ccm_entry.c).

**Test i ryzyko.** Unicorn potwierdził interpolację A/B bit w bit oraz flagę still dla trybów 0, 1, 2, 4 i 5. W tej pozycji nie ma zmian produkcyjnych ani dodatkowego celu builda. Obecny DNG/Camera2 ma własne parametry szumu i black level. Podmiana wymaga osobnego odwzorowania jednostek i kalibracji, w tym sprawdzenia ISO, temperatury i zgodności z metadanymi. Przy przyszłej migracji porównać parę `NoiseProfile` i cztery wartości `BlackLevel` na ciemnych i równomiernie oświetlonych klatkach. Test koloru na telefonie może porównać macierze VF i still dla tych samych wejść AWB i gainu.

## P0-4 · AE twarzy tyłu

**Werdykt.** Kod `0x49aca0` inicjalizuje 256 pozycji LUT wartością indeksu i 256 gainów wartością `0x100` pod `0x49acc4..0x49acd8`, a potem woła `0x49ad68` i `0x4c4500`. To krok krzywej tonalnej MICOPT. ROI twarzy ma osobną drogę. MFT `0x10025570` przekazuje pojedynczy `TROI` do AEC przy wolnym wejściu ROI. NIPS `0x452fcc` używa `r3=1` pod `0x4530da` i woła `0x48deb4` pod `0x4530e0`. Setter aktualizuje listę pod `s+0x6c` i licznik pod `s+0xa4`, respektując aktywny touch lock `s+0x1e0`. Windows obsługuje ROI w obu profilach. Ograniczenie do przodu było w lokalnej selekcji i walidacji transportu. [MFT](../../decomp/LumiaDeviceMFT.dll/10025570_mft_config_face_roi.c) · [NIPS](../../v2/decomp/qccamcore8992.sys/00452fcc_cnips3a_apply_face_roi.c) · [MICOPT](../../v2/decomp/qccamcore8992.sys/0049aca0_nips_micopt_tone_step.c).

**Zmiana.** `persist.camera.talkman.winrearface=1` pozwala tyłowi przeliczyć natywne prostokąty Clark (op21, crop op47) na istniejący format ROI. Wykorzystuje dyskryminację profilu po timingach, ważność sesji i geometrii, dotykowy override Clarka, krótki TTL oraz istniejące bramki manual AE i AE lock. Limit 7 prostokątów pochodzi z rozmiaru komunikatu Clark. Limit 10 z MFT dotyczy innego bufora. Tył wywołuje setter AE, a przód zachowuje kolejność AWB→AE i osobną właściwość `winfrontface`. Przy zniknięciu ważnego ROI worker wysyła do AEC count 0. Ustawienie aplikacji musi dostarczać detekcje.

**Pliki i test.** `windows_aec/aec_live.c`, `front_face.h` i `original_aec_engine.h`. Host sprawdził wybór profilu, współrzędne, blokadę dotyku, manual AE, crop, TTL i rozmiar listy. W emulatorze ARM z fabrycznym tuningiem tyłu syntetyczna ciemna twarz zmieniła wyjście AE w 8/10 klatek względem przebiegu bazowego. WB pozostał identyczny. Test wykazał wyzerowanie ROI i pierwszeństwo blokady dotykowej. Moduły `libtalkman_windows_af` (zawiera `aec_live.c`) i `talkman-stock-awbd` zbudowały się przez Ninja.

**Telefon i ryzyko.** Z `windowsae=2` i detekcją twarzy porównać `winrearface=0/1` na twarzy na tle okna. Sprawdzić `WIN_REAR_FACE_INPUT` i `WIN_REAR_FACE_SOLVER` oraz rzeczywistą ekspozycję w EXIF. Powtórzyć po zniknięciu twarzy, przy tap-to-meter, AE lock, zoomie i zmianie trybu. Sesje z dodatkowym cropem PP odrzucają ROI. Przy spóźnionych detekcjach TTL może wywoływać przejścia między pomiarem twarzy i całego kadru. Test ARM nie odtwarza harmonogramu ani geometrii rzeczywistych zdarzeń Clark.

## Kompilacja offline

Żądane polecenie zwróciło **1** przed kompilacją. [Pełne wyjście m](build.log).

```text
14:04:55 Build sandboxing disabled due to nsjail error.
14:04:55 Build sandboxing disabled due to nsjail error.
14:04:56 Failed to listen for path logs: listen unix out/.path_interposer_log: setsockopt: operation not permitted

#### failed to build some targets  ####
```

Kompilacja zastępcza z istniejącego `out/combined-lineage_talkman.ninja` w tym samym Ubuntu i pod blokadą `out/.lock` zwróciła **0**. Skompilowała i zlinkowała wszystkie trzy cele, po czym zapisała 32-bitowe ELF ARM w `out/target/product/talkman/vendor`. Graf pochodził z istniejącej konfiguracji LineageOS 19.1 i nie był regenerowany. [Pełne wyjście Ninja](build-ninja.log).

```text
[5/24] Install: out/target/product/talkman/vendor/lib/libtalkman_windows_af.so
[16/24] Install: out/target/product/talkman/vendor/bin/talkman-stock-awbd
[23/24] Install: out/target/product/talkman/vendor/lib/hw/camera.msm8992.so
[24/24] build out/target/product/talkman/obj_arm/SHARED_LIBRARIES/camera.msm8992_intermediates/camera.msm8992.so.toc
```

[Łaty i odtworzenie testów](README.md) · [pełne wyjście testów](tests.log). Prace wykonane offline, bez dostępu do telefonu i bez commitów. Zmiany produkcyjne dotyczą sześciu plików z HAL3 i `windows_aec/`. Katalogi `windows_af/` i `sensor_ack/` były poza zakresem edycji.
