# F2 — poziom 1, 18.12.2026

Praca offline. Kopie w orig/ z zachowaniem ścieżek od work/. Nazwy re16.* mają prefiks persist.vendor.camera.talkman. Plan w PLAN.md.

## 1. A3 i stan F1/F1b

W obu dokumentach mylono zimny start procesu z brakiem akceleracji. PLAN-GPU-ARC.md wskazuje gamma/private_d3d11_gles.h i 57 shaderów DXBC przez HLSLcc. Replay F1b ARM32 na Mesa wykonał 698 przebiegów na klatkę FA/FB (22 różne PS w FA). Zgodność co do użycia GPU, NIE 1:1 z Windows dla API, czasu ani gwarancji zgodności pikseli. Korekta dokumentacji, bez modułu, nowego propa i buildu. Kontrola czterech wpisów i usunięcia błędnego opisu w obu dokumentach rc=0.

I1/30: Icaros 0x10118d46–0x10118d66 pomija LSCA bez mapy wejściowej. F1b re16.frontcolor=1 dostarcza 17×13. D3/13: log A:788, ccApp=0 nie dowodzi poprawnej kompensacji. F1 re16.srgb=1 chroni offsety, cap nadal przybliżony. D1/7: A:1023 i C:1283, preset 5 nie jest AUTO. F1 wycofał wymuszenie awbmode5. Na telefonie według odłożonych prób F1/F1b w KOLEJKA-1do1.md zebrać logi, JPEG/DNG, mapę, pakiet i Kurre. Szukać grid=matched camera=1, ARC_REQUEST status=0, RE16_SRGB_IOCTL z offsetami lub RE16_SRGB_OFFSETS_SKIP oraz windowsMode=0. Test GPU na hoście nie mierzy czasu Adreno.

## 2. C1 — sterowanie AWB w AEC (luka 3)

**Dowód i korekta założenia.** F00-orient0.logcat.txt:6642 pokazuje legacy {1,0}, a w. 6927 route=original. Od P3 re16.aecawb=1 wymusza oddzielne {0,1}. Żadna z tych par nie opisuje wszystkich etapów. W decomp/qccamcore8992.sys/00452100_nips_run3a.c w. 98–135 po 0x4960f0 i przy config+0xa5 oraz podstanie +0x4c różnym od 5 Windows kopiuje słowo +0x3c do +0x1c i przekazuje config+0x18 jako piąty argument 0x4977b8.

- Pierwsze pole jest bajtem. Zero włącza normalny tor IIR (0x4b9570 → 0x4b99d8) i kopię adapter+0xb8 → +0xc8. Niezerowy bajt umożliwia użycie widma lampy przy ważnych danych +0x12c…138, sam nie oznacza błysku. Konstruktor 0x495e9e, reset 0x49624c i zwykła aktualizacja 0x496322 zapisują zero. W logs/config.asm są instrukcje. Unicorn po 0x495e78, 0x496218, 0x495f8c i 0x4960f0 z czystym stanem daje 0 dla etapów 0,1,3,5, a 0xff dla 2,4,6,7. To próbki wejścia w etap, nie stała tablica dla całej sesji.
- Drugie pole to etap 3A, nie przełącznik IIR. Dla 0 i 5 po pięciu sukcesach adapter pomija wywołanie, gdy suma +0x408 i input+0x140 jest poniżej 20 i nie zachodzi przyspieszenie. Przy resecie input+0x13c lub liczniku +0x410 <8 wystarczy suma ≥2. Inne etapy nie pomijają w tej bramie. Wynik skip trafia do +0x78 i config+0xb7. Tryb AWB 5 z D1 jest innym parametrem.

**Zmiana.** talkman-stock-awbd normalizuje dane przed krokiem konfiguracji, następnie przekazuje do oryginalnego solvera sam wskaźnik config+0x18. re16.aecawbctl=1 zatrzaskiwany przy konstrukcji ma pierwszeństwo przed aecawb. Domyślnie 0 zachowuje P3 i ABI (.preview_control=1 to wartość zgodności IPC). Samodzielny AWB bez zmian. 1:1 dla źródła pary w Run3A, **NIE 1:1 z Windows** dla pełnego harmonogramu. W porcie pozostaje ograniczona maszyna stanów, brak dowodu zgodności resetu, liczby utraconych statystyk i bram uruchomienia AWB z urządzeniem Windows. Dlatego opt-in.

**Test.** test-c1.py przed zmianą rc=1, po rc=0 (logs/c1.log). W scene-1217/C i scene-1213/F00 jest po 8 agregatów NATIVE_AF_BG, bez pełnego BG/BHIST. Na ich podstawie rozłożono sum0/count0 na neutralną siatkę i przybliżony histogram, potem podano po 32 pełne archiwalne próbki private-shadow-24590 z danej kamery. Osobny stan dla każdej pary. Dla {1,0}, {0,0}, {0,5} po 24 pominięcia na 40, dla {0,1} zero. Końcowe CCT {1,0} → {0,0} tył 5594 → 6103, przód 3258 → 6370. To test mechanizmu na sekwencji mieszanej, nie pomiar CCT scen grudniowych.

**Telefon.** Sceny A i B, AUTO, lampa OFF, windowsae=2, quietpreview=0, świeże sesje obu kamer. Porównać aecawbctl 0/1 przy aecawb=0 i kontrolnie 1. Zebrać log, PNG i film pierwszych sekund. Wymagać route=original, RE16_AEC_AWB_CONTROLS profile=0 lub 1 source=Run3A control0=0 control1=0 w etapie 0, ORIGINAL_AEC_SOLVER i ORIGINAL_AEC_APPLIED. Sprawdzić reakcję na zmianę oświetlenia i stabilność WB. Build i SHA niżej.

## 3. I2 — początek podglądu (luka 31)

**Przyczyna.** C-bez-awbmode5/props.txt:154,165,172 ma jednocześnie frontstart=1, rearstart=1 i winstartdrop=1. Log C w. 1280 i 1796 pokazuje szybkie WB i koniec okna, w. 6098 nową inicjalizację z frames=0. E2 ustawiał pole sensora niezależnie od pięciu odbiorców przełączników czasowych. W SMIApp obu sensorów 0x4038a8 zwraca zero dla zwykłego startu. qccamcore 0x435098 → 0x512ab8 przekazuje licznik do VFE w op 5. QCom 0x63d080 pomija osobno jedną próbkę statystyk. MFT 0x1001eb48 czeka na zgodne niezerowe ID lub dziesiątą próbkę.

**Poprawka.** windows_aec/start_policy.h daje re16.winstartdrop=1 pierwszeństwo we wszystkich pięciu miejscach (AEC, inicjalizacja ekspozycji Ducati, bridge AWB, worker AWB i LSC). Nie ma dodatkowej rampy, okna 750 ms czy wymuszonej nastawy przez stare przełączniki. Przy 0 lub braku pozostają domyślnie wyłączone frontstart/rearstart do A/B. Zmieniać tylko między restartami procesów, ponieważ sensory ładują deskryptory raz. Bez zmian E2 w sensorach i bez zmiany HDR. Moduły libtalkman_windows_af, libtalkman_windows_awb, talkman-stock-awbd i libtalkman_windows_lsc. **1:1** dla wartości licznika zwykłego startu. **NIE 1:1 z Windows** dla reszty startu, w tym momentu prezentacji w aplikacji, metadanych i związku z SOF.

**Testy.** test-i2.sh przed zmianą rc=1, po rc=0 (64 kombinacje i pięciu odbiorców). E2 test-winstartdrop.sh rc=0 (Ducati 3/3/0), replay-preview.py rc=0 (oba PE, rozmiary pełne i połówkowe, MFT i QCom). Wrapper IMX230 sprawdzony źródłowo. Szczegóły w logs/I2.log oraz logs/E2-*.log.

**Telefon.** Sceny A i B, 3 zimne starty i 3 przełączenia, stare przełączniki na 1. Porównać winstartdrop=0/1 po restarcie usług. Dla 1 oczekiwać RE16_WIN_START_DROP sensor=front/rear frames=0, init_frame_drop=0 zamiast 3/2, bez RE16_FRONT_START_AE_INIT, RE16_*_START_WB phase=fast i RE16_START_LSC_GAIN. Zebrać SOF/AXI, log AE/AWB, pierwsze 15 YUV z czasem i film ≥30 fps. Sprawdzić clipping, uszkodzenia, czas do pierwszego i stabilnego obrazu.

## 4. A6 — dostęp qcamerasvr do A57 (luka 35)

**Przyczyna.** Przed zmianą rootdir/etc/init.talkman.camera.rc:29 wpisywał PID mm-qcamera-daemon do system-background/tasks. init.talkman.rc:315 ustawia tam 0-2. CPU 0–3 to A53, 4–5 to A57. Android init/service.cpp:533 wywołuje WritePidToFiles przed task_profiles i exec. qcamerasvr nie ma task_profiles. Wątek startowy przekazuje cpuset nowym wątkom. Nie ma podstaw, aby przypisywać ten limit wszystkim procesom aparatu. cameraserver ma CameraServiceCapacity (camera-daemon) i MaxPerformance. AF, AWB, LSC i Icaros są osobnymi usługami init bez tego writepid. W props-1217.txt w. 105/142 oraz 215/251 widać odrębne usługi i PID 743/658.

**Zmiana.** Prywatna grupa talkman-camera w post-fs-data ma mems 0 i maskę 0-2. WritePidToFiles (system/core/init/service_utils.cpp:310–315) wykonuje zapisy po kolei. Pierwszy zachowuje system-background jako zabezpieczenie, drugi przenosi proces do prywatnej grupy. Przy domyślnym re16.camcpu=0 zmienia się nazwa grupy, dozwolone CPU pozostają 0-2. Bez zmian globalnych masek, zegarów i ochrony termicznej.

Przy re16.camcpu=1 aktywny strumień w windows_awb_bridge.c wysyła vendor.camera.talkman.streaming=1. Pod blokadą liczone są aktywne, rozpoznane porty. STREAMOFF, podmiana sesji lub zwolnienie ostatniego portu wysyła 0. Init rozwija maskę do 0-2,4-5 tylko dla obu jedynek. Wyłączenie propa, zamknięcie lub onrestart przywraca 0-2. Sygnał ulotny typu bool ma własny typ SELinux z prawem ustawienia dla camera i vendor_init, bez dostępu demona do cgroup. **NIE 1:1 z Windows**. To dopuszczenie CPU w aktywnym torze Clark z mostkiem AE/AWB. Przy obu torach Windows wyłączonych observe pomija zdarzenia. Wartość ustawiać przed otwarciem. Niepowodzenie publikacji (rc różne od zera) wymaga sprawdzenia maski, ponowienie następuje przy kolejnym zdarzeniu. Sam wpis w logu nie dowodzi migracji ani przyspieszenia.

**Testy.** test-a6.sh rc=1 przed implementacją i 0 po niej, dodatkowa próba zabezpieczenia writepid rc=1 → 0. Test C obejmuje brak propa, błędną wartość, dwie kamery, ostatnie zamknięcie i błędy zapisu. Sprawdzono również reguły init. host_init_verifier początkowo rc=1 (błędna pisownia --property_contexts w pomocy programu), z --property-contexts rc=0. Moduły libtalkman_windows_awb, init.talkman.camera.rc i trzy pliki SELinux, sumy niżej.

**Telefon.** Po uruchomieniu systemu z kompletem plików, statyw i to samo zasilanie, sceny A i B, po 60 s statycznego podglądu obu kamer, taka sama temperatura na początku serii 0/1. Zanotować RE16_CAMCPU streams=1 active=1 rc=0 i streams=0 active=0 rc=0, zmierzyć /dev/cpuset/talkman-camera/cpus oraz cpuset i Cpus_allowed_list wszystkich TID przed startem, podczas i po zamknięciu. Sprawdzić również przełączenie kamer, powrót z tła i restart usługi. Zebrać top -H, częstotliwości, obciążenie CPU 4/5, temperature thermal_zone*, błędy init/AVC, FPS, czas do pierwszego obrazu, AF, migawka→plik i powrót wizjera. Przy zamknięciu lub wyłączeniu oczekiwane 0-2. Nie ma pomiaru sprzętowego w F2.

### Uzupełnienie C1 i A6 po sprawdzeniu identyfikatorów sesji

F00 w. 1112 to tylny sensor 0 w trybie 2496×1872 z profile=-1. NATIVE_AF_BG w w. 1787–2088 poprzedza przełączenie na sensor 1 w w. 6159. W C w. 849 jest tył 5344×3744, a w. 1469–1776 zawierają BG. Dlatego liczby z pierwszej próby mieszanej w pkt 2 są wyłącznie wynikiem próby technicznej. W końcowym teście oba zestawy agregatów odtworzono na tyle. Dla przodu użyto wyłącznie rzeczywistych archiwalnych BG/BHIST. Nie ma pełnych siatek BG/BHIST w logach tych dwóch scen.

W związku z profile=-1 rozdzielono obsługę CPU od selekcji profilu Windows. Powyższe ograniczenie A6 dla wyłączonych torów 3A zostało usunięte. Ostateczny observe odczytuje tożsamość z MCT przed wywołaniem natywnym. Po udanym STREAMON rejestruje unikalny identyfikator, także dla trybu binning. STREAMOFF usuwa tylko właściwy wpis. Nowa sesja zastępuje poprzednią na tym porcie, zwolnienie portu czyści cały zbiór. Osiem strumieni na port według cam_types.h:57. Sygnał 0 wychodzi po zamknięciu ostatniego strumienia. Wymagany jest załadowany hook portu Clark. Test wielostrumieniowy, duplikaty oraz spóźniony STREAMOFF z poprzedniej sesji rc=1 → 0. Ponowny build rc=0.

## Build, moduły i regresje

Build z work/, build-host/run-ubuntu -C android-19, lunch lineage_talkman-userdebug. Skrypt build.sh m lub build.sh ninja. Logi i kody wyjścia w logs/. Zmienione pliki pod android-19/out/target/product/talkman, do wspólnej próby po zgodzie właściciela. Nie ruszano APK, jądra, produkcyjnych wartości propów ani chronionych archiwów.

| Plik | SHA-256 (16) | Punkt |
|---|---|---|
| `vendor/lib/libtalkman_windows_af.so` | `6689e84f6f6fd98f` | I2 |
| `vendor/lib/libtalkman_windows_awb.so` | `6ddb9140054f9f9c` | I2, A6 |
| `vendor/lib/libtalkman_windows_lsc.so` | `d8ca2514fc24e127` | I2 |
| `vendor/bin/talkman-stock-awbd` | `aacb9e750c5eb167` | C1, I2 |
| `vendor/etc/init/hw/init.talkman.camera.rc` | `2caa4dd5e77c4186` | A6 |
| `vendor/etc/selinux/vendor_property_contexts` | `bde9987450fee5d4` | A6 |
| `vendor/etc/selinux/vendor_sepolicy.cil` | `0d9a236b1f130426` | A6 |
| `vendor/etc/selinux/precompiled_sepolicy` | `cc0108bc595aab3a` | A6 |

W manifeście modules.sha256 są pełne sumy, sha256sum -c z katalogu produktu rc=0 (8/8). Wymagane są istniejące sensory E2 z obsługą winstartdrop, bez zmian w F2. Pierwsze ustawienie CPU wymaga uruchomienia z nowym init i zgodną polityką.

| Próba | rc | Wynik |
|---|---:|---|
| m -j12 | 1 | Soong nie może otworzyć out/.path_interposer_log, setsockopt EPERM |
| Ninja z out/combined-lineage_talkman.ninja | 1 | brak python2.7 w PATH dla build_sepolicy |
| Ninja z prebuilts/python/linux-x86/2.7.5/bin | 1 | 32-bitowy interpreter, Bad system call. Biblioteki, usługa i sepolicy_neverallows zbudowane |
| Ninja z prebuilts/build-tools/path/linux-x86 | 0 | interpreter 64-bitowy, pełny zestaw, w tym CIL i precompiled_sepolicy |
| Ninja po zabezpieczeniu writepid, po obsłudze ID, weryfikacja | 0 / 0 / 0 | instalacja init, przebudowa AWB, na końcu no work to do |
| codex-p2, neon-p3, front-colour-start | 0 / 0 / 0 | również po zmianie obsługi ID, odpowiednio 79, 96 i 10 wpisów PASS w przebiegu z E8 |
| F1-scena1217 | 0 | offsety, AUTO, replay i frontcolor |
| F1b-front-turkus | 0 | standardowy run-checks.sh, FA, FA-fixed, wyłączenie i brak mapy, kontrola zachowanych FB i A |
| E5-la40-color bez zmian | 1 | srgb-offsets-test SIGSEGV, la40-consumer-test 6 błędów. process_vm_readv na sobie zwraca -1, errno 1 |
| F1b-front-turkus/tests/e5-host.sh | 0 | ponowny E5 z adaptacją F1 odczytu własnej pamięci w dwóch testach przez /proc/self/mem. Oba testy Windows włączone |
| E8-hw-jpeg przez test-e8.sh | 1 | szczegóły poniżej |
| E7-full-flash oddzielnie z filtrem F1b | 1 | wyłącznie dwa porównania z chronionym archiwum |
| test-local-baselines.py | 0 | lokalny boot.img ma SHA z E7, zgodne parametry, ramdisk i kernel E7. Kopia phone-backup E8 → E8 new ma dokładnie cztery reguły |
| test-artifacts.py | 1 → 0 | początkowo test błędnie zakładał dopisanie kontekstu na końcu scalonego pliku. Po uwzględnieniu sekcji Lineage potwierdzone jedyne dodanie, ABI ARM32, napisy, init i polityka. Po przebudowie AWB ponownie 0 |

**E8.** Nie uruchamiano poleceń dotyczących chronionych archiwów. BASH_ENV z F1b zwraca 125 przed trzema porównaniami (jedno E8 i dwa E7). Ślad w logs/archives-excluded.log. LSAN_OPTIONS=detect_leaks=0. E8 sprawdza też identyczność dwóch bieżących plików polityki z wersją E8. Po dodaniu odrębnego typu F2 obie sumy muszą się różnić. Test uzupełniający potwierdza zgodność kopii sprzed F2 z E8 i zachowanie wszystkich dotychczasowych reguł po odjęciu typu streaming. W E8 przeszły m.in. core ASan/UBSan, lock, kompilacja hosta i JUnit 167/167. E2E rc=1 (daemon did not start), powtórna kompilacja hosta rc=0, proces 32-bitowy -31 (SIGSYS), bind AF_UNIX EPERM. Dowód w logs/host-limits.log. Testy uzupełniające nie zmieniają rc oryginalnych zestawów.

**Końcowy run-checks.sh F2 rc=0** (logs/F2-verified.log). Wcześniej rc=1 przez nazwę opcji weryfikatora i rc=1 w przebiegu, który trafił na nowy test identyfikatorów przed wdrożeniem obsługi. Końcowo dokumenty, C1, I2, replay E2, A6, host_init_verifier i artefakty po 0. Wynik C1 dla właściwych profili zastępuje próbę techniczną z pkt 2.

| Kamera | Statystyki | Pominięcia {1,0} / {0,0} / {0,1} / {0,5} | Ostatnie CCT w tej samej kolejności |
|---|---|---|---|
| Tył | 16 odtworzonych z agregatów C i F00 + 32 archiwalne | 29 / 29 / 0 / 29 | 5594 / 6100 / 5791 / 6100 |
| Przód | 32 archiwalne | 18 / 18 / 0 / 18 | 3500 / 5741 / 4145 / 5741 |

## STAN ETAPU: zakończony offline

Punkty 1–4 wykonane. Pomiary telefonu przeniesione do sekcji „Testy odłożone” w KOLEJKA-1do1.md. Punkty 5 i 6 pominięte zgodnie z briefem. Niezaliczone pozostają oryginalny E5 w piaskownicy oraz pełny E8 z E7 i E2E. Brak sprzętowego potwierdzenia harmonogramu 3A, pierwszych buforów oraz wpływu A57 na szybkość i temperaturę.
