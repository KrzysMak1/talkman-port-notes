# RE14 — natywne okna IMX230 dla ROM-u v26

Tryb eksperymentalny tylnego Talkmana wybiera natywne okna sensora dla sesji JPEG i wizjera. Testy offline sprawdzają tablice, wybór trybu i oprogramowanie PDAF. Pomiary fizycznego readoutu, AE i CAF pozostają do wykonania na telefonie.

## Tryby i pochodzenie

| Operacja | Windows i status dowodu | v26 z `nativemodes=1` |
| --- | --- | --- |
| JPEG 4:3 | DCC 3, 4992×3744 RAW10, okno `[176,136..5167,3879]`, binning 1×1. Tabela **OWN-PROVEN**, wybór przez aplikację **EXTERNAL-ONLY**. | Clark slot 9, to samo okno i format. Nominalne 4150 linii, ok. 24 kl./s. |
| JPEG 16:9 | DCC 2, 5344×3008 RAW10, okno `[0,504..5343,3511]`, 1×1. Tabela **OWN-PROVEN**, wybór DCC dla ekspozycji **EXTERNAL-ONLY**. | Slot 2, to samo okno i format. Nominalne 3320 linii, ok. 30 kl./s. |
| Wizjer 4:3 | DCC 12, 2496×1872 DPCM 10→8, okno DCC 3 i binning 2×2. Tabela **OWN-PROVEN**, wybór **EXTERNAL-ONLY**. | Slot 8, ten sam readout. Nominalne 3320 linii, ok. 30 kl./s. |
| Wizjer 16:9 | DCC 11, 2672×1504 DPCM 10→8, okno DCC 2 i binning 2×2. Tabela oraz identyfikacja w 101 rekordach lokalnego DNG **OWN-PROVEN**. | Slot 7, ten sam readout. Nominalne 3320 linii, ok. 30 kl./s. |
| Jawny RAW | Pełny Androidowy rozmiar zgodny z dotychczasową umową Camera2. | Pełne żądanie 5344×3744 pozostaje w Clark 0. |
| Wideo i HFR | DCC 13 / 10 i 4K w planie etapu 2. | Dotychczasowy wybór indeksu Clark. Slot 2 jest współdzielony z JPEG 16:9, więc jeśli wideo wybierze 2, otrzyma aktualny program tego slotu przy timingach Clark. |

Bloki są sprawdzane bajtowo we własnym `0AEACA05.dcc` i nakładane w pamięci na sprawdzony deskryptor Clark. Format, okno analogowe, crop cyfrowy, binning i odpowiadające im pola `3Axx` pochodzą z DCC. Przy `3013=0` z DCC nie znamy wpływu na IQ, dlatego w parze PDAF ON/OFF ten bajt jest identyczny. Tabele zawierają LL 6024 i pomijają FLL. Windows ma VT/OP 476,16/476,16 MHz dla 2/3 oraz 595,2/379,2 MHz dla 11/12. Jego inicjalizacja `0136/37=0999` opisuje wejściowe 9,6 MHz. Talkman w Androidzie zasila moduł z 24 MHz. v26 zachowuje PLL, deklarowany VT/OP 600/600 MHz i nominalne FLL sprawdzonego dawcy Clark 0/2. Dzięki temu zmiana nie wprowadza programu PLL dla innego zegara referencyjnego. Pełna zgodność osiągów i FLL z Windows wymaga osobnego dowodu. [Tabele i dowody Windows](../camera-re10-20261204/modes/README.md) · [DTS Talkmana](../android-19/kernel/mmo/msm8994/arch/arm64/boot/dts/mmo/common/talkman-camera.dtsi#L103)

Selektor Windows pod `0x4049A4` sprawdza maskę operacji, wymiary, różnicę proporcji `≤7` w skali ×100 i interwał z wyjątkiem STILL. Port stosuje te kryteria do zbiorczego żądania Clark i ogranicza wizjer do 30 kl./s. Wideo, jawny RAW, HDR, HFR i wymiary spoza obsługiwanych okien korzystają z wyniku selektora Clark. Sloty 7–9 zajmują wszystkie trzy wolne miejsca 10-elementowego ABI. Próby z v25 `winmodes_binned` używają tych samych slotów, więc przy `nativemodes=1` pierwszeństwo ma RE14. [Selektor PE](../camera-re10-20261204/modes/evidence/windows-picker.asm) · [Selektor Clark](../camera-re10-20261204/modes/evidence/clark-picker.asm)

### Przełączenie przy migawce

Aplikacja z RE13 potrafi przejść z osobnej sesji wizjera do sesji zdjęcia na spust i wrócić po zapisie. W takim kliencie v26 zmienia tryb między sesjami, razem z negocjacją CAMIF/CSI i buforów. Standardowa sesja Camera2 z JPEG i wizjerem od początku pracuje w pełnym trybie zdjęciowym. HAL3 dostaje wymiary całej konfiguracji sesji, a przełączenie samego sensora na żądaniu BLOB pozostawiłoby aktywne bufory i konfigurację ISP z innego trybu. HAL pomija wewnętrzny RAW dla ARC na obsługiwanej tylnej sesji JPEG bez jawnego RAW i bez włączonego zrzutu RAW. Pełny RAW i dodatkowy zrzut mają pierwszeństwo. ARC korzystający z pełnego RAW traci wejście w takiej sesji JPEG. Klient z rozdzieleniem RE13 musi żądać JPEG bez DNG. [Rozdzielanie strumieni w RE13](../camera-re13-20261207/known-fixes/README.md#3-sesje-wizjera-wideo-i-pełnego-raw)

## PDAF, AE i CAF

**PDAF.** W C v25 pojawia się `PDAF_DIVERT used=965 usable=1 rdi=1`, przy zerowej liczbie `PDAF_SHADOW` i `PDAF_NIPS`. W tym przebiegu Clark wybrał fizyczne 5344×3744, a CAMIF przyciął X do 176…5167. AF pracował na 4992×3744, które most odrzucał jako `LEGACY`. Sam rozmiar AF nie rozróżnia tego przypadku od fizycznego DCC 3. RE14 rozpoznaje profil z tablic natywnych tylko po potwierdzeniu instalacji przez wrapper. Łączenie natywnej fazy z legacy `pdafall` lub `pdafbottom` jest blokowane, ponieważ oba tory mogłyby wystawić dane o tych samych wymiarach CAMIF. Osobna próba z `nativepdaf=1 nativemodes=0` dopuszcza CAMIF 4992×3744 z programu Clark 0 jako dawny układ FULL. Worker zachowuje dopasowanie sesji, numeru klatki, wieku i podpisu pakietu. [Log C, konfiguracja CAMIF](../camera-12l-20261129/af-ab-v25-20261210/C-pdaf-on.logcat.txt#L2447) · [Log C, divert](../camera-12l-20261129/af-ab-v25-20261210/C-pdaf-on.logcat.txt#L2790)

Windows wyznacza siatkę regularną poza blokiem trybu i zapisuje początek/pitch w `3150/52/54/56`, przy `31B0=0` dla 16×12. Model RE14 bierze limit kroku 320 px z tablic Clark, dzieli przez binning i ogranicza krok do największej parzystej wartości mieszczącej siatkę w wyjściu trybu. Początek centruje siatkę na parzystych współrzędnych. Do interpolacji 8×6 współrzędne środka przelicza z wyjścia na fizyczne piksele matrycy przez binning i położenie okna DCC. Wartości są wyliczone z geometrii. Lokalne dane nie zawierają zrzutu rzeczywistych argumentów Windows przy wszystkich czterech trybach i zgodność rejestrów ROI wymaga pomiaru. Przed włączeniem ruchu z fazy sprawdź ten model na bliskim i dalekim celu z `pdafmotor=0`. [Windows ROI](../camera-re3-20261130/evidence/windows-sensor-roi-write.asm) · [Clark i siatka kalibracji](../camera-re3-20261130/README.md)

| DCC | Układ wire | Początek X/Y w wyjściu | Krok X/Y |
| --- | --- | --- | --- |
| 2 | 3 | 112/4 | 320/250 |
| 3 | 4 | 0/0 | 312/312 |
| 11 | 5 | 56/8 | 160/124 |
| 12 | 6 | 0/0 | 156/156 |

**AE.** W C już natywny wynik AEC zwiększa ekspozycję do 6625 linii i 32,0049× w klatce 10. Linia `WIN_GAIN_SPLIT` powtarza się 35 razy, przy dwóch takich wpisach w A. `ORIGINAL_AEC_ROUTE` w tym przedziale pokazuje powody 6 i 4, czyli ścieżki z natywnym meteringiem błysku i ochroną sekwencji LED. Przy późniejszych klatkach występuje też `WIN_GAIN_STATS ... digitalQ8=0 status=unsettled`, co może blokować przekazanie statystyk do portu Windows. Porównanie A/C potwierdza objaw, ale nie rozstrzyga przyczyny. W C `first_line=0 last_line=3743` dla 3744 linii obrazu, a faza dotarła przez oddzielny DT. Nie ma dowodu, że PDAF trafia do BG. Windows zgłasza dodatkową linię osobno i dostarcza ją do `SMIApp_SendBottomEmbeddedData`. RE14 utrzymuje tę separację, zostawiając granicę PIX/CAMIF na ostatniej linii aktywnego obrazu i routing PDAF na CID 1 / DT 0x36. Nie ustalono poprawki AE poza tym rozdzieleniem i pomiarem. `NATIVE_AE_BG` wypisuje sumy i liczby próbek pierwszego oraz ostatniego wiersza BG z istniejącej diagnostyki `wingainstatsdiag`. Porównaj także globalny BHIST, stan LED, położenie cropu i faktyczne programy ekspozycji. [Wynik A/B](../camera-12l-20261129/af-ab-v25-20261210/WYNIK.md) · [Natywne AEC v25](../camera-12l-20261129/af-ab-v25-20261210/C-pdaf-on.logcat.txt#L3024) · [Windows dolna linia](../camera-re5-20261130/sections/sensor.md#proven--pdaf-różnica-programów-rejestrów)

**CAF.** A/C z v25 zawierają sesje `mode=single`, więc zakres DAC 790–981 nie opisuje pełnego przebiegu CAF. W C początkowe BF 8×8 z config ID 1 przechodzi na żądane 14×14 i worker akceptuje klatkę 7. Późniejsze logi oczekiwania pokazują również 14×14 ze starym ID lub ten sam ID przy oczekiwaniu na soczewkę. RE14 ponawia żądanie oryginalnego BF przy utrzymującym się braku zgodności, zachowuje generację oraz kwantyzację w aktualnych pikselach CAMIF i różnicuje oczekiwanie na konfigurację oraz na prawidłową klatkę po ruchu. Przy zmianie rozmiaru readoutu most odnawia konfigurację. DAC pochodzi z BU24210, a rosnący indeks Clark oznacza mniejszy DAC w kierunku dali. NIPS nadal podejmuje decyzję o ponownym skanowaniu na podstawie tej samej klatki BG/BF. Przejście monitora 6→1/2 pojawi się jako `NATIVE_CAF_RETRIGGER` tylko wtedy, gdy zgłosi je oryginalny silnik. W obu logach v25 skrót znormalizowanej siatki `02b7edc5` jest równy FNV-1a 9216 bajtów zerowych. W starszej [próbce ISP44 BG](../camera-parity-20261113/full-plan/af-rgb/historical-real-rear-bg.bin) wszystkie cztery płaszczyzny mają sumy zerowe i po 1521 próbek na komórkę. Odpowiadająca [siatka po konwersji](../camera-parity-20261113/full-plan/af-rgb/normalized-native.bin) zawiera wyłącznie zera. W tej próbce brak sygnału występował już na wejściu konwertera. `NATIVE_AF_BG` pozwala powtórzyć porównanie na klatkach v26. Automatyczny retrigger i pełny przemiat pozostają do potwierdzenia. [BF 8×8 → 14×14](../camera-12l-20261129/af-ab-v25-20261210/C-pdaf-on.logcat.txt#L2840) · [Konsument sceny CAF](../camera-parity-20261113/full-plan/caf-research-20261115/CAF_ABI_FINDINGS.md#required-rgbbfpdaf-statistics-abi)

## Przełączniki i próba na telefonie

Nowe `persist.camera.talkman.nativemodes` i `persist.camera.talkman.nativepdaf` mają domyślną wartość 0. Zmiany odczytywane przy instalacji wymagają restartu usług aparatu. Do obrazu testowego potrzebny jest wariant budujący źródła wrappera, np. dotychczasowy `TALKMAN_PDAF_SENSOR_LAB=true` lub `TALKMAN_WINGAINSPLIT_LAB=true`. Eksperyment nie zmienia kontekstów właściwości. Dla pełnej umowy Camera2 użyj `fullraw=1`. W próbie JPEG sprawdź, czy aplikacja nie żąda DNG i `persist.camera.raw.dump=0`. Przy istniejącej aplikacji RE13 wykorzystaj jej przełącznik rozdzielania sesji `persist.debug.lumia.winmodes_stream=1`. Zwykła aplikacja Camera2 może posłużyć do osobnych sesji wyłącznie JPEG i wyłącznie wizjera.

Zapisz początkowe wartości `adb shell getprop` i logcat/dmesg. Każdą próbę wykonaj po restarcie usług aparatu z zamkniętym klientem. Użyj tego samego statywu, równomiernie oświetlonej szarej planszy i naprzemiennych celów 0,3 m / ponad 5 m. Wyłącz błysk w UI. W każdej próbie zbierz stabilizację, ujęcie 4:3, powrót do wizjera, ujęcie 16:9 i osobną sesję JPEG+DNG. Sprawdź również zwykły podgląd w trybie ciągłego AF przez co najmniej 15 s, zmieniając odległość bez dotykania ekranu.

| Próba | Ustawienia i oczekiwane logi |
| --- | --- |
| A — obecne zachowanie | `nativemodes=0 nativepdaf=0`. Zanotuj żądania i faktyczny `New Res ID`. |
| B — natywne okna | `nativemodes=1 nativepdaf=0` i `pdafall=0 pdafbottom=0 pdafprobe=0`. Szukaj `NATIVEMODES_INIT installed=1`, `NATIVEMODES_HAL native_jpeg=1` i `NATIVEMODES_PICK`. Rozdzielona sesja 4:3 powinna wybrać 8→9→8, a 16:9 7→2→7. Dla B oczekuj `phase=0` w `NATIVEMODES_TABLE`. Jawny pełny RAW nadal prowadzi do 0. |
| C — transport fazy | B z `nativepdaf=1 pdaf=1 pdafrdi=1 pdafmotor=0` i `persist.camera.pdaf.enable=1` według istniejącej ścieżki Clark. Oczekuj `phase=1`, PIX CID 0 (`0x2b/2` albo `0x30/5`), PDAF CID 1 (`0x36/2`), `PDAF_DIVERT … usable=1`, `PDAF_SHADOW … layout=3..6 motor=0` na klatkach BF. W dmesg porównaj CAMIF `last_line=height-1` i liczniki CSID. |
| D — silnik i CAF | Po zgodnym C włącz `pdafmotor=1 afframe=1 windowsaf=1 windowscaf=1`. Oczekuj `ORIGINAL_AF_BEGIN mode=continuous`, zgodnych generacji 14×14, zmiennych danych RGB dla zmiany sceny, `PDAF_NIPS` przy użytecznej fazie i potwierdzonych `ORIGINAL_LENS_ACK`. Zweryfikuj, że po przejściu od celu bliskiego do dalekiego DAC maleje. Przebieg CAF musi obejmować reakcję po zmianie sceny i końcową ostrość. |
| E — izolacja AE | Powtórz B/C przy `wingainstatsdiag=1`. Zachowaj `NATIVE_AEC_SOF`, `ORIGINAL_AEC_ROUTE`, `NATIVE_AE_BG`, `WIN_GAIN_STATS_SAMPLE` i `WIN_GAIN_SPLIT`. Zestaw automatyczną ekspozycję i dodatkową kontrolę przy tej samej ręcznej ekspozycji w B/C. Dane BG mogą pojawić się dopiero po dopasowaniu programu ekspozycji. |

Przy `NATIVEMODES_INIT installed=0` zapisz powód i sprawdź obecność dopasowanego DCC pod `/vendor/etc/camera/windows-rear.dcc` oraz wersję wrappera. W tej sytuacji HAL nie przyjmie trybu natywnego (`NATIVEMODES_HAL property set but sensor library has not published native modes`) i zostaje przy ścieżce legacy z ARC. Przy czarnym obrazie, błędach CAMIF/CSID albo IOMMU zapisz log i wróć do A. Szczególnie DPCM z tylnego IMX230 i wspólna kolejka RDI z obrazem DPCM wymagają sprawdzenia na urządzeniu. Rozpoznawanie pojemności RDI dopuszcza dotychczasowe 21376 B oraz warianty wyliczone z reguły kolejki 4× szerokość obrazu. Każda próbka nadal podlega sprawdzeniu nagłówka i 192 grup. Pojemność odmienną od modelu pokaże `usable=0`. Po próbie przywróć zapisane właściwości i zrestartuj usługi.

## Etap 2 — plan

1. Dla 1080p30 HQ sprawdzić DCC 13 (2672×1504, centralne okno 1×1 `[1336,1256..4007,2759]`, DPCM), a dla 1080p60 DCC 10 (2672×1504, binning 2×2, DPCM). Parametry rejestrów są **OWN-PROVEN**, mapowanie sceny na konkretne ID jest **EXTERNAL-ONLY**. Zmierzyć rzeczywistą maskę/wymiary/fps w backendzie, cap kodera i różne klatki w PTS. Powiązać sensor, kodek, EIS i profile CSI z tym samym żądaniem.
2. Wyjaśnić zegar wejściowy oraz limity VT/OP/LL/FLL na działającym Talkmanie. Zebrać odczyty 0112/0340–034F/0900/PLL dla każdej sesji, w tym FLL po ustabilizowaniu AEC. Uzgodnić zapisy przy starcie i późniejszym programie ekspozycji.
3. DCC nie zawiera natywnego 3840×2160 (**OWN-PROVEN**). Skalowanie wycinka z DCC 13 przez fabryczne Windows 4K jest **EXTERNAL-ONLY**. Potrzeba lokalnego pomiaru odczytu sensora, FOV i wymiarów zakodowanego materiału 4K przed projektowaniem ścieżki. [Dowody i hipotezy dla wideo](../camera-re10-20261204/modes/README.md#windows-na-własnych-danych)

## Review 1 (10.12) — poprawki

Werdykt recenzenta: przy `nativemodes=0 nativepdaf=0` zachowanie bez zmian. Poprawki są w `patches/02-review-fixes.patch` (po `01-native-imx230-v26.patch`; `01` bez zmian). Dla wyłączonych przełączników wszystkie nowe ścieżki są nieaktywne: HAL pyta o lock dopiero po odczycie `nativemodes`, a AF liczy `native_modes/native_pdaf/legacy_pdaf` z tych samych właściwości co wcześniej.

1. **Walidacja instalacji.** `install_native_modes` sprawdza teraz `slave.sensor=="mot_imx230"` oraz tabelę donora (wskaźnik, rozmiar ≠ 0, rozmiar ≤ pojemność `native_regs`, typy adresu/danych) przed `memcpy`. Błąd daje `NATIVEMODES_REJECT …` i zero zmian w tabelach Clark. Kolejność: blokada gotowości jest brana przed pierwszym zapisem do tabel, a pętla instalacji nie ma wyjść błędu.
2. **Wspólny predykat i bramka gotowości.** HAL (cameraserver) i wrapper (mm-qcamera-daemon) to osobne procesy. Kanał to `sensors/imx230_long_exposure/native_ready.h`: po udanej instalacji demon trzyma blokadę POSIX (`F_SETLK`, zapis) na `/data/vendor/camera/talkman-native-modes.lock` do końca życia procesu. HAL pyta `F_GETLK` (nic nie zajmuje, nic nie zapisuje). Śmierć demona zwalnia blokadę, więc stary plik nigdy nie znaczy „gotowe”. Blokady POSIX (nie `flock`) są per proces, więc powtórna publikacja z tego samego procesu jest idempotentna. Sepolicy: `camera` i `hal_camera` (cameraserver przez `hal_client_domain`) mają już `create_file_perms` na `vendor_camera_data_file`, a ten zestaw zawiera `lock`; katalog `0770 camera:camera`, cameraserver w grupie `camera`. Nie dodano właściwości ani wpisów w `property_contexts` ani reguł sepolicy. Tego nie da się zweryfikować bez telefonu; przy odmowie HAL traktuje tryb jako niegotowy (bezpiecznie, z ostrzeżeniem w logu). Rozmiar zdjęcia „natywnego” w HAL to `win_native_dcc(WIN_STREAM_SNAPSHOT,…)`, ta sama funkcja co w selektorze wrappera (4000×3000 → DCC 3, 3840×2160 → DCC 2). Mapper cropu i `splitStreams` też używają `talkmanNativeModesReady`. AF czyta flagę `talkman_sensor_native_modes_v1()` z biblioteki sensora (ten sam proces).
3. **0x3121.** Zapis `0x3121=1` jest tylko przy `phase=1`; przy `nativepdaf=0` zostaje wartość donora Clark (test porównuje z donorem). Nie dowodzono, że Windows ma 1 zawsze, więc wybrano wariant bez zapisu.
4. **Diagnostyka siatki.** `NATIVEMODES_PD_GRID dcc=… modeled=192 outside=N` raz na tryb (funkcja `af_pd_native_cell_valid`). Model dla czterech trybów daje `outside=0`, czyli wszystkie komórki mieszczą się w oknie i w sensorze. `af_pd_window_valid` stosuje ten sam warunek per komórka (wcześniej dla natywnych zawsze „prawda”).
5. **DAC.** Odwrotność dla natywnych trybów to `talkman_af_index_from_dac` (`/860`, zaokrąglenie, zakres 621–1481) i pasuje do prostej `/999`; test sprawdza `dac→index→dac` dla wszystkich 861 wartości. Ścieżka legacy (`/1000`) bez zmian.
6. **PDAF_SHADOW.** Defocus liczony przez `af_pd_window_defocus_q14` z geometrią układu (natywną dla DCC 2/3/11/12, Clark dla pozostałych); `original_af_worker.c` używa tego samego helpera.
7. **Cache w AF.** `begin()` raz ustawia `native_modes`, `native_pdaf`, `legacy_pdaf`; `move()` i reszta czytają zbuforowane wartości, nie właściwości na żywo.

Testy: `tests/offline.sh` obejmuje teraz lock gotowości między procesami (fork, SIGKILL demona), odrzucenie przy zajętym locku i przy złej nazwie sensora w Unicornie na prawdziwym ELF Clark, `0x3121` dla `phase=0/1`, odwrotność DAC, predykat rozmiaru oraz łańcuch łat 01+02. Otwarte do telefonu: czy cameraserver widzi lock (sepolicy/uprawnienia katalogu), logi `NATIVEMODES_INIT installed=1`, `NATIVEMODES_PD_GRID`, `NATIVEMODES_HAL native_jpeg=1`.

## Test v26 / CAMIF

Łata: `patches/03-camif-fix.patch` (po `01` i `02`). Domyślnie `nativemodes=0`, wtedy zachowanie jest identyczne jak wcześniej (wszystkie zmiany są w gałęzi `native_modes_installed`; test Unicorna sprawdza, że bez `nativemodes` nic nie jest publikowane).

### Przyczyna (pewność: umiarkowana do wysokiej, potwierdzenie tylko na telefonie)

Dowody z `phone/B4.*` i z kodu:

1. Strona sensora poprawna: `NATIVEMODES_TABLE dcc=12 slot=8 output=2496x1872 bin=2 pix_dt=0x30`, `sensor_set_resolution New Res ID 8`, w CSID `cid[0]=0 dt=0x30 df=5` (DPCM 10→8→10), `cid[1]=1 dt=0x36 df=2`. Geometria CAMIF (0..2495 × 0..1871) jest spójna z deskryptorem, więc to **nie** niezgodność wymiarów, stride ani flagi binningu.
2. Dekoder DPCM po stronie CSID/VFE działa: przednia kamera (`sensors/ducati/ducati_lib.c`) używa tego samego `{cid 0, dt 0x30, df 5}` i działa na telefonie. Błąd jest więc po stronie tego, co sensor naprawdę wysyła.
3. Natywne sloty DCC 11/12 kopiowały z bloku Windows tylko „bezpieczny podzbiór” rejestrów i **pomijały `0x0309` (OPPXCK_DIV)**. Tabela slotu 8 miała `0x0112=0x0a08` (wyjście DPCM 8 bit), ale `0x0309=0x0a` (dzielnik wyjściowy RAW10 z programu Clark), czyli sensor miał niespójny stopień wyjściowy. We wszystkich 18 blokach okna w `0AEACA05.dcc` zachodzi `0x0309 == młodszy bajt 0x0112` (10 dla RAW10, 8 dla DPCM, 14 dla RAW14); Windows nigdy nie łączy formatu 8-bitowego z dzielnikiem 10. Zegar pikseli wyjścia to `lanes × szybkość_toru / 0x0309`, więc linie DPCM są generowane z błędną liczbą bitów na piksel i dekoder CSID widzi pocięty strumień (fioletowe pionowe pasy w `B4-viewfinder.png`).
4. Kolejność zdarzeń w `B4.dmesg.txt` pasuje do tego: `msm_vfe44_process_error_status: violation` / `camif violation` (VFE44 irq1 bit 7, `VIOLATION_STATUS` bit 0; „camif error” 0x31C nie wystąpił), a około sekundę (29 klatek) później `Unexpected IOMMU page fault` na buforze statystyk strumienia 80010008. Page fault jest skutkiem, nie przyczyną; po nim demon się przewraca i kamera jest bezużyteczna aż do zmiany właściwości.
5. `pkts=0` w `WYNIK-v26.md` po `CFG` nie jest dowodem na brak transportu: licznik jest zawsze 0 zaraz po CFG także w sesjach działających. Brak zrzutów CSID po starcie strumienia w B4 (patrz procedura poniżej).

Czego nie wiemy: nie ma logu z działającego DCC 11/12 na telefonie (`winmodes_binned` z RE13 nigdy nie był potwierdzony; w logach 12L nie ma `WINMODES_DPCM_PICK`), więc 0x0309 jest najlepszym znalezionym rozbieżnym rejestrem, ale nie jedynym możliwym czynnikiem (np. szybkość toru, settle PHY).

### Poprawka (tylko przy `nativemodes=1`)

* `0x0309` jest teraz scalane z bloku DCC i weryfikowane: `0x0309 == (0x0112 & 0xff)`, w przeciwnym razie `NATIVEMODES_REJECT` i zero zmian w tabelach Clark.
* Nowa właściwość `persist.camera.talkman.nativepreview` (prefiks `persist.camera.talkman.` jest już w `property_contexts`, brak nowych wpisów):
  * `dpcm` (domyślna): DCC 11/12 jak w Windows, czyli `0x0112=0x0a08`, `0x0309=8`, CSID dt 0x30/df 5, oraz punkt OP Windows na zegarze 24 MHz: `0x030e/f=380` (760 Mbit/s na tor), `0x0820/21=3040`. Zegar pikseli wyjścia: 24 MHz/12 × 380 × 4 / 8 = 380 Mpix/s (Windows 379,2 MHz; link 3033 Mbit/s w DCC 11/12). Bez tego `0x0309=8` zostawiłoby Clark 1420 Mbit/s na tor, czyli 710 Mpix/s, prawie dwa razy więcej niż Windows. Donor musi mieć znany plan OP (`0x030d=12`, `0x030b=1`), inaczej odrzucenie.
  * `dpcm_clark`: tylko `0x0309=8`, PLL Clark bez zmian (710 Mpix/s). Do rozróżnienia, czy winny był dzielnik czy tempo.
  * `raw10`: odstępstwo od Windows. To samo okno i ten sam binning, ale zwykły RAW10 (`0x0112=0x0a0a`, `0x0309=10`, dt 0x2b/df 2) z bloków Windows DCC 4 (dla 11, 2672×1504) i DCC 5 (dla 12, 2496×1872); okna 0x344–0x34f, 0x408–0x40f i binning 0x900–0x902 są identyczne w parach DCC 4/11 i DCC 5/12 (test porównuje je z blokami). Mod jest nadal natywny (te same okna i binning, tę parę DCC Windows 10 Mobile faktycznie używała do wizjera RAW10), ale PLL pozostaje Clark (VT 600 MHz, a nie 460,8 MHz z DCC) i strumień jest o 25% większy niż DPCM. Nie ma dowodu, że Windows używa DCC 4/5 w wizjerze tego telefonu, dlatego to wariant awaryjny.
  * `off`: brak slotów binned (7 i 8 to nieużywane duplikaty slotu 2), wizjer przez tryb legacy. Nieznana wartość działa jak `off`.
* Dziennik: `NATIVEMODES_SENSOR dcc=… fmt=0x0a08 oppxck=8 op_pre=12 op_mpy=380 … link=3040 csid_df=5 variant=dpcm` oraz `NATIVEMODES_PICK … preview=dpcm`.

### Zabezpieczenie (fail-safe)

`sensors/imx230_long_exposure/native_guard.h`. Biblioteka sensora nie widzi błędu ISP, ale widzi własną śmierć:

1. Wybór slotu 7 lub 8 zapisuje `/data/vendor/camera/talkman-native-preview.pending` (treść = wariant) i uruchamia odłączony wątek, który po 15 s kasuje ten plik (sesja przetrwała).
2. Przy następnym starcie demona, jeśli `pending` istnieje (demon padł w oknie 15 s), powstaje `talkman-native-preview.failed` z nazwą wariantu, a wizjer binned jest wyłączony: wybór wraca do trybu legacy (sloty 7/8 zostają nieużywane), aparat działa na starym wizjerze. Logi: `NATIVEMODES_PREVIEW variant=dpcm active=0 tripped=1 previous_crash=1`.
3. Odblokowanie: zmiana `nativepreview` na inny wariant (rekord jest wtedy kasowany przy starcie) albo `rm /data/vendor/camera/talkman-native-preview.failed`.

Ograniczenia: (a) fałszywy alarm, gdy demon jest celowo zatrzymany w ciągu 15 s od wyboru trybu (restart usługi, ubicie procesu, reboot); wystarczy wtedy skasować `.failed`; (b) pierwszy start po błędzie i tak kończy się „Nie można uruchomić aparatu” (zabezpieczenie działa od następnego startu demona, nie ratuje bieżącej sesji); (c) zabezpieczenie nie wykryje błędu, który objawia się po 15 s; (d) pliki w `/data/vendor/camera` mają `create_file_perms` dla domeny `camera` (jak lock gotowości), czego nie da się sprawdzić bez telefonu; przy odmowie sesja idzie bez zabezpieczenia (`NATIVEMODES_GUARD unarmed`), nic się nie psuje. HAL nie potrzebuje zmian: mapper cropu bierze rzeczywiste wymiary wyjścia sensora z backendu, a dla trybu legacy nie dopasowuje natywnych okien.

### Stille DCC 3 i DCC 2 (ta sama klasa błędu)

Sprawdzone w tabelach Unicorna na ELF Clark: `0x0112=0x0a0a`, `0x0113=0x0a`, `0x0309=10` (Clark i DCC zgodne), bin 1, `0x0342=6024`, FLL jak donor, okno/wyjście jak w bloku (4992×3744 x176/y136 i 5344×3008 y504), CSID `{0, 0x2b, 2}` plus ścieżka `{1, 0x36, 2}`, crop zerowy. Nie znaleziono rozbieżności tej klasy. Zostają nieprzetestowane na telefonie: jakość obrazu i wydajność (DCC 3 ma 0x3013=0 z bloku Windows), współdzielenie slotu 2 z wideo oraz ścieżka PDAF.

### Procedura testu na telefonie

```
adb shell setprop persist.camera.talkman.nativemodes 1
adb shell setprop persist.camera.talkman.nativepdaf 0
adb shell setprop persist.camera.talkman.nativepreview dpcm   # potem: dpcm_clark, raw10
adb shell 'echo 1 > /sys/module/msm_sensor/parameters/talkman_sensor_trace'
adb shell 'echo 1 > /sys/module/msm_sensor/parameters/talkman_winmodes_trace'
adb shell rm -f /data/vendor/camera/talkman-native-preview.failed /data/vendor/camera/talkman-native-preview.pending
adb shell stop; adb shell start    # lub kill mm-qcamera-daemon i cameraserver
adb logcat -c; adb shell dmesg -c >/dev/null
```

Otwórz aplikację (wizjer 1440×1080), po 30 s zapisz `adb logcat -d` i `adb shell dmesg`. Oczekiwane wiersze:

* logcat: `NATIVEMODES_INIT installed=1`; `NATIVEMODES_PREVIEW variant=dpcm active=1 tripped=0 previous_crash=0`; `NATIVEMODES_SENSOR dcc=12 slot=8 fmt=0x0a08 oppxck=8 op_pre=12 op_mpy=380 opsy=1 … link=3040 csid_df=5 variant=dpcm`; `NATIVEMODES_PICK req=1440x1080 … slot=8 dcc=12 preview=dpcm`; `sensor_set_resolution New Res ID 8`; `WINMODES_I2C` z `0x0112=0x0a08` i `0x0309=0x08`.
* dmesg: `CSID0 cid[0]=0 dt=0x30 df=5`, `cid[1]=1 dt=0x36 df=2`; w zrzucie `after_stream_on` liczniki CSID `pkts` rosną między kolejnymi zrzutami, `ecc=0 crc=0`; brak `camif violation` i `msm_vfe44_process_error_status: violation`; brak `Unexpected IOMMU page fault`; z `ERR_` dopuszczalne tylko łagodne `EOT_SYNC_HS` tuż po starcie.
* Kamera działa dłużej niż 15 s, a plik `talkman-native-preview.pending` znika po tym czasie.

Jeśli nadal `camif violation`: demon padnie, a po restarcie `NATIVEMODES_PREVIEW … tripped=1 previous_crash=1` i aparat działa na wizjerze legacy. Następnie ustaw kolejny wariant (`dpcm_clark`, potem `raw10`), zrestartuj demona i powtórz. Jeśli `pkts` rośnie, ale `ecc`/`crc` > 0, problemem jest szybkość toru/PHY, nie dzielnik. Wynik każdego wariantu (logcat, dmesg, zrzut ekranu) dopisz do `phone/`. Powrót do stanu wyjściowego: `setprop persist.camera.talkman.nativemodes 0`, `setprop persist.camera.talkman.nativepreview ""`, restart usług, wyłączenie parametrów `talkman_*_trace`.

Testy offline: Unicorn na ELF Clark sprawdza `0x0309 == bity wyjścia` dla czterech slotów i wszystkich wariantów, punkt OP 380 Mpix/s, porównanie okien RAW10 z blokami DCC 4/5, CSID `03003005013602` (DPCM) i `03002b02013602` (reszta), sloty zastępcze dla `off`/nieznanego wariantu, uzbrojenie markera tylko przy wyborze slotu binned, werdykt po „awarii”, ponowną próbę innym wariantem oraz zdezaktualizowany licznik czasu; test hosta (`test_policy.c`) sprawdza `native_guard.h` na prawdziwych plikach.

## Weryfikacja offline

`bash camera-re14-20261210/tests/offline.sh` uruchamia test selektora i geometrii, ARM32 w Unicornie na lokalnym ELF Clark, porównanie programów do rzeczywistych bloków DCC, testy dekodera na pięciu prefiksach RDI z logów oraz `clang -fsyntax-only` z parametrami kompilatora zapisanymi w drzewie Androida. Logi v25 zawierają metadane divertu, a użyte prefiksy bajtów pochodzą z wcześniejszych pomiarów. Pełna walidacja zawartości 965 B w nowych trybach wymaga pomiaru z telefonu. Łańcuch łat: `01-native-imx230-v26.patch` + `02-review-fixes.patch` + `03-camif-fix.patch`. [Wyniki offline](verification.txt) · [Łaty](patches/)
