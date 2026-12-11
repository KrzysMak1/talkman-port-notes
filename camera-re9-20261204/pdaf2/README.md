# Lumia 950 RM-1104 — PDAF w v21 i diagnostyka dla v22

Na v21 Clark uruchamia tor PDAF podczas nagrywania w trybie 2. Obserwator odrzuca jego bufory, ponieważ IFACE przekazuje deskryptor kolejki z `bytesused=0`. Z tego pola nie można ustalić, czy bufor zawiera fazę. Tylne zdjęcia w smoke używały trybu 0, dla którego eksperyment re5 nie ustawia `0x3123=1` ani flagi obsługi PDAF. Dostarczam diagnostykę v22, która rejestruje program tablicy, wynik zapisu do sensora i zawartość RDI w tej samej sesji.

## PROVEN — tryby, właściwości i transport v21

| Przebieg smoke | Clark, faktycznie wybrany `New Res ID` | Wynik / linie logcat |
| --- | --- | --- |
| Tył JPEG 4:3 | 0 → 0 | JPEG 4992×3744, 1355 i 5053 |
| Tył JPEG+DNG | 0 → 0 | JPEG 4992×3744, DNG 5344×3744, 6433 i 11758 |
| Tył JPEG 16:9 | 0 → 0 | JPEG 5344×3008 powstał w torze zdjęciowym z mode 0, 13281 i 17379 |
| Tył HDR | 0 → 0 | JPEG 4320×2432, 18847 i 25006 |
| Tył flash off | 0 → 0 | JPEG 4992×3744, 26464 i 29864 |
| Tył flash auto | 0 → 0 | Bez pliku, 31320 i 37813 |
| Przód JPEG | 4 → 4 | JPEG 2592×1944, 39314 i 41730. To indeks biblioteki przedniego sensora |
| Tył wideo 1920×1080 | 0 → **2** → 0 | MP4. Przy nagrywaniu żądanie sensora 3840×2160 wybiera 2, po zatrzymaniu wraca 0. Linie 43056, 45162, 48851 i 50314 |

[Logcat smoke v21](../../camera-12l-20261129/smoke-v21/logcat.txt) · [Pliki i rozmiary](../../camera-12l-20261129/smoke-v21/smoke.md) · [Regresja v21](../../android-19-port/regress-results/v21-20261204/result.md)

- `/vendor/lib/libmmcamera_mot_imx230.so` w obrazie v21 wskazuje na `libmmcamera_mot_imx230_longexp.so`. Odczytane z `reference/vendor.raw.img` wrapper, Clark, IFACE i sensor module są bajtowo identyczne z egzemplarzami w `out/`. Wrapper ma `WIN_GAIN_SPLIT`, `PDAF_PROBE` i `PDAF_BOTTOM_LINE`. Odczytany Clark ma flagi PDAF wyzerowane w trybach 0–6. W logu gain split działa, a AF port raportuje `supported 1 pdaf_ptr 0x0` po wybraniu mode 2 i `supported 0` w mode 0. To potwierdza wystawienie i wybór deskryptora laboratoryjnego trybu 2. [SHA obrazu](evidence/v21-vendor-sha256.txt) · [Deskryptor Clark RE3](../../camera-re3-20261130/evidence/clark-modes.json) · [Logcat 45162–45182](../../camera-12l-20261129/smoke-v21/logcat.txt#L45162)
- W v21 wrapper odczytuje `pdafprobe` podczas pierwszego `sensor_open_lib()` przez `pthread_once`. Po przejściu sprawdzenia ABI i deskryptora mode 2 odczytuje `pdafbottom`. W trybie longexp dzieje się to po `windowsgeometry`. Kod dopisuje `3123=1` do tablicy mode 2 i `3123=0` do sześciu pozostałych tablic, a następnie ustawia flagę PDAF w mode 2. `PDAF_BOTTOM_LINE` informuje o przygotowaniu tablicy w procesie, więc pojawia się raz, przed wyborem trybu i fizycznym I²C. Przy 0 właściwości mogą zostać w pamięci procesu aż do restartu `qcamerasvr`. `pdaf` obserwator sprawdza na zdarzeniach. Bramka `pdafmotor` jest zapamiętywana przy inicjalizacji AF. [Wrapper v21, linie 248–375](../../android-19/device/msft/talkman/camera/sensors/imx230_long_exposure/imx230_longexp_wrapper.c#L248) · [Stan AF](../../android-19/device/msft/talkman/camera/windows_af/af_live_bridge.c#L254)
- `after-flash-props.sh` ustawia obie właściwości przed ponownym uruchomieniem demona. Dmesg potwierdza start `qcamerasvr` przy uptime 52,186783 s. Zestawienie czasu monotonicznego z logu `SENSOR_TEMP_READ` przy 08:11:25,439 z początkiem logcat o 08:10:47,537 daje początek zrzutu około uptime 73,41 s. To ok. 21 s po starcie demona. Właściwości odczytane po flashu są 1, ale log nie obejmuje próbki z początku procesu. Brak markera nie rozstrzyga fizycznego zapisu w wideo. We wcześniejszych logach v19 widać podobne wybory trybów, lecz opis v19 wskazuje na brak wariantu lab w zwykłym obrazie. [Skrypt v21](../../rom-current-20261124/ROM-12L-v21/after-flash-props.sh) · [Dmesg startu](../../camera-12l-20261129/smoke-v21/dmesg.txt#L3611) · [Zegar w logcat](../../camera-12l-20261129/smoke-v21/logcat.txt#L9918) · [Właściwości v21](../../rom-current-20261124/ROM-12L-v21/properties-after-flash.txt) · [v19](../../camera-12l-20261129/all-fixes-v19-20261203/README.md)
- Przy mode 2 Clark zgłasza `sensor meta RDI with user stream id 15`, `RDI 0 ... type 1 (METADATA)` i `rdi_cid 1, fmt = 77, W = 5344, H = 2, stride = 5344`. IFACE dostarcza do AF zdarzenie MCT `0x3D` z podtypem 2. `type=9` w `PDAF_DIVERT` to **`V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE`**. Numer 9 przy `stats type 9` oznacza BE w osobnej ścieżce ISP. Własny parser Clark zgłasza `missing configuration: cal:0 settings:0`. To oddzielna bramka od toru obserwatora korzystającego z kalibracji właściciela. Zmiana HAL3 ani deklaracji strumienia aplikacji nie jest potrzebna do uzyskania tego divertu. [Logcat 45162–45530](../../camera-12l-20261129/smoke-v21/logcat.txt#L45162) · [AF port 0x21D70](../../camera-re3-20261130/evidence/clark-pd-route.asm) · [Ścieżka IFACE](evidence/clark-divert.asm)
- IFACE `iface_init_native_buffer`, VA `0x4F74–0x4F78`, zeruje 820 B rekordu. Przy `0x5018–0x5034` wypełnia długość płaszczyzny, pole uchwytu i offset. `bytesused` w płaszczyźnie pozostaje zero. `iface_util_buf_divert_notify` przy `0x14F50–0x14F6E` kopiuje 68 B wrappera `v4l2_buffer`, zachowuje wskaźnik do płaszczyzny i wstawia numer klatki z ISP. Zdarzenie `ISP_EVENT_BUF_DIVERT` nie niesie długości użytecznej. Stąd `used=0 capacity=21376 usable=0` w obserwatorze. Odrzucenie bufora następuje przed przepakowaniem 965→772 B i dopasowaniem do BF, także wtedy, gdy pod adresem kolejki są dane. Brak `PDAF_SHADOW` wynika już z tej bramki. [Alokacja natywna](evidence/clark-native-buf-init.asm) · [Divert](evidence/clark-divert.asm) · [Zdarzenie jądra](../../android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/isp/msm_isp_axi_util.c#L1493) · [Pierwszy divert w v21](../../camera-12l-20261129/smoke-v21/logcat.txt#L45529)
- CSID wypisał RAW10 CID 0/DT `0x2b`, CID 1/DT `0x36`, CID 3/DT `0x12`. `pkts=0` pochodzi z `after CFG` przy 286,701 s, a uruchomienie tylnego strumienia widać przy 286,788 s. Licznik jest sumaryczny i został odczytany przed startem. Konfiguracja LUT i historyczny błąd CAMIF `0xa28` nie rozstrzygają treści dolnych pakietów. [Dmesg v21](../../camera-12l-20261129/smoke-v21/dmesg.txt#L6924) · [Konfiguracja CSID](../../android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/csid/msm_csid.c#L122)

## PROVEN — Windows EACA i delta Clark

- Lokalny `0AEACA05.dcc` to format `0x1f`, 35 wpisów katalogu. Układ katalogu i trójek rejestrów sprawdziłem dekoderem projektu po porównaniu z opisem ET-dev-ops. Blok `0000` ma `3121=01` pod `0x8D8` i `3123=01` pod `0x8DE`. Wszystkie 18 tablic `ff00…ff11` zapisują `3123=01`. `ff01` zapisuje to pod `0xB86` dla 5344×3008, `ff02` pod `0xC64` dla 4992×3744, `ff0A` pod `0x1354` dla 2672×1504 i `ff0B` pod `0x1432` dla 2496×1872. Lokalny katalog nie ma tagów conditional `0x1A…0x1F` ani bloków `0x01…0x04`. Dla tego egzemplarza nie ma dodatkowego bloku tego typu, który trzeba włączyć, aby uzyskać wpis `3123=1`. Zawartość tablicy nie dowodzi wyboru każdego trybu w żywej sesji. [Porównanie DCC/Clark](evidence/dcc-and-clark-tables.txt) · [Dekoder projektu](../../camera-re-20261129/r01/decode.py) · [Lokalne źródła zewnętrzne §2.2 i §2.3](../../camera-parity-20261113/full-plan/ZRODLA-ZEWNETRZNE-APARAT-20261204.md)
- Windows RAW10 EACA używa `3123` pod VA `0x412186` / plik `0x11586` w `qccamrearsensor_primarySMIApp8992.sys`. W Unicornie zmiana jednego bajtu `31 23 00 ↔ 31 23 01` w `ff01` przełącza licznik dolnych linii 0↔1 i rezerwację 0↔772 B. Funkcja od VA `0x40EC80` umie przepakować 965 B do 772 B lub skopiować gotowe 772 B zależnie od flagi. Oba wyniki zgadzają się z replay RE3. 965 B dotyczy danych fazy, a `5344×5/4=6680` dotyczy szerokości jednej linii przy pełnym pakowaniu RAW10. [Replay rejestru](evidence/sensor-register-replay.json) · [Replay fazy](evidence/pdaf-replay.json) · [Opis RE3](../../camera-re3-20261130/README.md)
- Clark 2 ma okno fizyczne jak `ff01`, `3121=01` w ELF pod `0x7D20` i `3013=01` pod `0x7CD8`. W Windows `ff01` jest `3013=00` pod `0xB89`. Dwie tablice init Clark i siedem tablic trybów nie zawierają `3123`. `windowsgeometry=1` już dopasowuje wysokość i offset Clark 2 do 5344×3008. Windows osobno programuje ROI przez `31B0/3150…3157`. Wartości ROI z replay RE3 pochodzą z wektora testowego. [RE5 porównanie trybu 2](../../camera-re5-20261130/sections/sensor.md#proven--pdaf-różnica-programów-rejestrów) · [Tablice geometrii](../../android-19/device/msft/talkman/camera/sensors/imx230_long_exposure/windows_geometry.c)
- Opis ET dla Windows wskazuje CID 1/DT `0x12` i CID 2/DT `0x36` z cfg `0x22`. Własne dane potwierdzają włączenie dolnej linii w DCC i gałąź EACA w sterowniku Windows. Nie ma tu przechwycenia rejestrów CSID z Windows na tym RM-1104. Clark ma inne indeksy CID i sterownik zapisuje cfg `(decode << 4)|3`, czyli mode 2/DT `0x36` daje `0x23`. Zgodność numerów DT nie dowodzi identycznego formatu po VFE. [Raport ET, lokalna kopia](../../camera-community-refs-20261204/ET-dev-ops_Lumia950XL-Camera/reverse-engineering/reports/CSI_RECEIVER_REGISTER_SPEC.md) · [Kod CSID](../../android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/csid/msm_csid.c#L105)

## INFERRED — gdzie pozostaje niewiadoma

W mode 2 zapis `0x3123=1` jest prawdopodobny. Obraz zawiera odpowiednią ścieżkę, flaga w mode 2 jest widoczna, skrypt ustawia właściwości przed restartem, a RE5 odtwarza poprawne utworzenie tablicy. W v21 brakuje zapisu rzeczywistej tablicy z wynikiem I²C. Zwykłe zdjęcia w mode 0 i wariant wideo w mode 2 trzeba ocenić osobno.

Jeśli próbki B2 ujawnią prawidłowe komórki fazowe, najbliższa naprawa to przyjęcie **zmierzonego offsetu i formatu** w ukończonej kolejce Clark dla mode 2, przy potwierdzonym kontrakcie RDI i z zachowaniem dopasowania numeru klatki do BF. Sama pojemność `21376` nie jest warunkiem wystarczającym. Jeśli po udanym zapisie nie pojawią się sensowne dane, nadal możliwe są brak dolnego pakietu, jego inny układ, problem widoczności DMA lub różnica konfiguracji sensora. `3013` jest kandydatem do następnego izolowanego porównania po sprawdzeniu przechwycenia, a nie ustaloną przyczyną. Rozszerzenie PDAF na mode 0 wymaga osobnego sprawdzenia ROI, geometrii i odbioru.

## Łatki v22 i ryzyko

| Łatka | Włączenie i efekt |
| --- | --- |
| [01 · Wrapper i obserwator](patches/01-pdaf-v22-diag.patch) | Ustaw w propach v22 **`persist.camera.talkman.pdafdiag=1`**. Domyślna wartość kodu to 0. `PDAF2_INIT` loguje rzeczywiście odczytane właściwości procesu. `PDAF2_TABLE` pokazuje tablicę po wyborze geometrii i próbie PDAF. `PDAF2_DIVERT` loguje ograniczoną liczbę zdarzeń procesora ISP. `PDAF2_RDI` zapisuje maks. dwa bufory na serię zdarzeń między resetami cache AF, po 21376 B w 23 liniach hex. Pozostałe property jak w v21. |
| [02 · Jądro, potwierdzenie istniejącej tablicy I²C](patches/02-kernel-pdaf-i2c-trace.patch) | Osobna łatka. `talkman_pdaf_trace=1` w sysfs włącza `PDAF2_I2C`, kod domyślnie wyłączony. Log obejmuje `mot_imx230`, tablice word-addr/byte-data i wynik obecnego `i2c_write_table`. `reg3123=-1` oznacza brak wpisu, `rc=0` sukces transportu całej tablicy. Łatka nie wykonuje dodatkowych transakcji I²C. |

Bramka `usable` i ścieżka AF pozostają takie jak w v21. Gdy obserwator odrzuca próbkę, istniejący AF kontrastowy pracuje dalej. Diagnostyczny odczyt jest synchroniczny w trakcie divertu, tylko dla oczekiwanego mapowania MPLANE z offsetem 0 i pojemnością 21376 B. Odczyt ogranicza się do pełnego obszaru dwóch zasygnalizowanych buforów. Taka próbka może zawierać dopełnienie, zera lub poprzednią treść kolejki. Ocena wymaga kontroli A/B i reakcji na scenę. W razie `mapped=0` należy zachować metadane zdarzenia, ponieważ bramka celowo blokuje odczyt z nieznanego układu.

Pełny zrzut dwóch buforów dodaje około 86 kB logu i może zmienić czas kilku pierwszych klatek. Przechwytuj logcat na żywo przed restartem demona. Właściwość `pdafbottom=1` już w v21 zmienia tablicę trybu 2, z ryzykiem błędu CSI/CAMIF, utraty statystyk lub IOMMU. Podczas diagnostyki odłącz ruch fazowy. Zamknij aplikację i przerwij B2, jeśli zanika podgląd, plik MP4 jest pusty, powtarza się restart demona lub pojawia się nowa seria błędów CAMIF/IOMMU. Zachowaj wtedy oba logi.

## Plan przechwycenia na telefonie dla Claude

Obie łatki w obrazie v22, ARM32 wrapper z lab i zgodny IFACE Clarka. Polecenia poniżej wykonaj z hosta po flashu. Przed każdą serią ustaw i sprawdź w aplikacji **DCIM/LumiaCameraTest**, zapis bez SAF, Camera2, zoom 1×, lampa i doświetlanie AF wyłączone. Zostaw `windowsgeometry=1`, `fullraw=1` i pozostałe opcje v22 takie same między wariantami. Użyj statywu. Umieść w centrum ukośną krawędź i drobny druk w dobrym świetle, przy czasie krótszym niż 1/30 s. Dwa cele umieść kolejno w odległości 0,30 m i 5 m.

W terminalu hosta przygotuj katalog. Uruchom funkcje w tej samej powłoce. Włącz debug jądra przed startem sesji. Na ROM-ie userdebug `adb root` zapewnia dostęp do logu i sysfs.

```bash
adb root
adb wait-for-device
D=camera-re9-20261204/pdaf2/phone
mkdir -p "$D"
P=org.lineageos.lumiacamera
C="$P/net.sourceforge.opencamera.MainActivity"
adb shell getprop > "$D/props-before.txt"
adb shell dmesg > "$D/dmesg-before.txt"
adb shell 'mkdir -p /sdcard/DCIM/LumiaCameraTest &&
  test ! -L /sdcard/DCIM/LumiaCameraTest &&
  echo 1 > /sys/module/msm_sensor/parameters/talkman_pdaf_trace &&
  cat /sys/module/msm_sensor/parameters/talkman_pdaf_trace'
adb shell 'sha256sum /vendor/lib/libmmcamera_mot_imx230_longexp.so /vendor/lib/libmmcamera2_iface_modules.so /vendor/lib/libtalkman_windows_af.so' \
  > "$D/vendor-sha256.txt"

start_pass() {
  local name=$1 probe=$2 bottom=$3 native=$4 diag=$5
  adb shell am force-stop "$P"
  adb logcat -b main -b system -b crash -v threadtime -T 1 > "$D/$name.logcat.txt" &
  CAPTURE_PID=$!
  adb shell "log -t PDAF2_TEST START_$name
    setprop persist.camera.talkman.pdaf 1
    setprop persist.camera.talkman.pdafdiag $diag
    setprop persist.camera.talkman.pdafmotor 0
    setprop persist.camera.talkman.pdafprobe $probe
    setprop persist.camera.talkman.pdafbottom $bottom
    setprop persist.camera.pdaf.enable $native
    stop cameraserver
    stop qcamerasvr
    sleep 1
    start qcamerasvr
    sleep 2
    start cameraserver"
  adb shell getprop > "$D/$name.props.txt"
  adb shell 'pidof mm-qcamera-daemon; date +%s; cat /proc/uptime' > "$D/$name.clock.txt"
  adb shell input keyevent KEYCODE_WAKEUP
  adb shell wm dismiss-keyguard
  adb shell am start -W --ei android.intent.extras.CAMERA_FACING 0 -n "$C"
}

end_pass() {
  local name=$1
  adb shell am force-stop "$P"
  adb shell log -t PDAF2_TEST "END_$name"
  adb shell dmesg > "$D/$name.dmesg.txt"
  adb shell 'ls -lt /sdcard/DCIM/LumiaCameraTest' > "$D/$name.files.txt"
  kill "$CAPTURE_PID"
  wait "$CAPTURE_PID" 2>/dev/null || true
  rg -n 'PDAF2_|PDAF_PROBE|PDAF_BOTTOM_LINE|PDAF_DIVERT|PDAF_SHADOW|PDAF_NIPS|PDAF_MOTOR|New Res ID|pdaf_ptr|sensor meta RDI|rdi_cid 1|missing configuration|Fatal signal' \
    "$D/$name.logcat.txt" > "$D/$name.markers.txt"
  rg -n 'PDAF2_I2C|CSID0.*(cid|after CFG)|SENSOR_TEMP stream=1|camif error|IOMMU|page fault' \
    "$D/$name.dmesg.txt" > "$D/$name.kernel-markers.txt"
}
```

W każdym przebiegu filmu w trybie wideo ustaw 1080p i domyślne FPS jak w smoke. Uruchom nagrywanie przyciskiem, poczekaj 5 s i zatrzymaj. Samo otwarcie wizjera może pozostawić mode 0. Za dowód próby uznaj dopiero `New Res ID 2` i RDI CID 1. Jeśli 1080p wybierze 0, powtórz z 4K30 i utrzymaj tę samą konfigurację w parze B1/B2/B3. Odtworzenie wszystkich scen smoke jest dostępne w `windows-ref-tools/android_ab_series.py --series smoke`. Sceny ostrości 0,30 m / 5 m, obrót 0°/90° i kontrolę zdjęć można przygotować z `python3 -B camera-re7-20261203/abkit/ab_kit.py plan pdaf-bottom`. Do tego porównania film jest wymagany, bo zdjęcia 16:9 z zestawu A/B mogą wybrać mode 0.

| Kolejność i polecenie | Scena | Oczekiwane markery |
| --- | --- | --- |
| `start_pass B0 0 0 1 1` | JPEG 4:3, JPEG 16:9 i film, tył, cel 0,30 m | `PDAF2_INIT probe=0 bottom=0`, mode 2 `supported=0 reg3123=-1`. JPG zwykle mode 0, film mode 2. Użyj jako kontroli braku aktywacji PDAF. Po cyklu `end_pass B0`. |
| `start_pass B1 1 0 1 1` | Film 0,30 m i odrębna sesja przy 5 m. Po zmianie sceny zamknij/otwórz aplikację, użyj nazwy `B1far` dla powtórzenia polecenia | `PDAF_PROBE ... register_program=clark`, mode 2 `supported=1 reg3123=-1`, kernel `reg3121=1 reg3123=-1 rc=0`. `PDAF2_DIVERT` wraz z logami `PDAF2_RDI` daje kontrolę zawartości przed włączeniem przełącznika. Po każdym cyklu właściwe `end_pass`. |
| `start_pass B2 1 1 1 1` | Identyczna para filmów `B2` i `B2far`. Po filmie powrót do zdjęcia 4:3, jeden JPEG i ponowne nagranie | `PDAF_BOTTOM_LINE ... table_result=0`, `PDAF2_TABLE mode=2 ... supported=1 reg3121=1 reg3123=1`, `PDAF2_I2C ... reg3121=1 reg3123=1 rc=0` przy wejściu w tryb 2. Po powrocie do 0 oczekuj `reg3123=0`. Porównaj `PDAF2_RDI` do odpowiednich prób B1. |
| `start_pass B3 1 1 0 1` | Ten sam film 0,30 m z wyłączonym stock PDAF, `end_pass B3` | Sprawdź, czy RDI i zdarzenie nadal dochodzą. Jeżeli znikną, własność `persist.camera.pdaf.enable` warunkuje dany etap Clarka. Marker I²C powinien zostać taki jak w B2. |
| `start_pass B4 1 1 1 0` | Kontrola filmu i JPEG 4:3, `end_pass B4` | Normalne logi v21 i sprzętowa telemetria I²C, bez znaczników wrappera/obserwatora `PDAF2_INIT/TABLE/DIVERT/RDI`. Porównaj stabilność z B2. |

Jeżeli potrzeba powtórzyć B1 po B2, zamknij aparat i pozwól na pełne wyłączenie sensora. W razie niepewności co do stanu rejestru powtórz B1 po restarcie telefonu z `pdafbottom=0`. Normalne zatrzymanie/włączenie demona służy do ponownego odczytu właściwości. W powtórzeniu 0,30 m i 5 m cel powinien być ustawiony przed rozpoczęciem nagrania, bo zrzut obejmuje pierwsze zdarzenia przez VFE. Zachowaj testowe pliki obrazu tylko w `DCIM/LumiaCameraTest`.

### Odczyt wyniku

- `PDAF2_INIT` inne niż wartości serii lub brak markera przy włączonej diagnostyce oznacza niespójny proces, właściwości lub obraz. Porównaj PID z plikiem zegara, ścieżkę biblioteki z mapowaniem i SHA obrazu. Jeżeli `PDAF2_TABLE` ma `reg3123=1`, a w jądrze nie ma tablicy przy faktycznym przejściu do 2, sprawdź wybór i przekazanie tablicy przez moduł sensor. `PDAF2_I2C rc<0` wskazuje błąd transferu.
- Przy `rc=0` i braku RDI sprawdź `supported`, `rdi_cid`, ustawienie native i błędy CSID/CAMIF. `PDAF2_DIVERT mapped=0` daje powód do sprawdzenia struktury i pola `memory/planes/flags/capacity` przed dalszym odczytem.
- Złóż bufory B1/B2 według `id, frame, idx` i offsetów od 0 do 21230 co 965 B. Pierwsze 22 rekordy mają po 1930 cyfr hex, ostatni 292. Porównaj pełne bufory i sprawdź przede wszystkim początki linii od 0, 5344 i 6680. Testuj obie interpretacje z RE3, 965 B z usunięciem co piątego bajtu i pierwsze 772 B bez przepakowania. Szukaj spójnego nagłówka i 192 komórek oraz powtarzalnej zmiany rozkładu fazy/confidence przy zmianie sceny. Odrzuć stałe wypełnienie, wzorce z pojedynczego indeksu i pozornie losową interpretację z innego formatu. Jeżeli prawidłowe dane pojawiają się przy `used=0`, jest to bezpośredni dowód wadliwego kryterium długości dla tej kolejki. Jeśli są takie same w B1/B2, sam `3123` nie wyjaśnia ich obecności.
- `rc=0`, ukończone RDI i same zera w całej płaszczyźnie wskazują na problem po stronie sensora, transportu lub widoczności DMA. Do odróżnienia tych przypadków posłuży pomiar DT `0x36` w czasie streamingu. Zera w pamięci CPU nie dowodzą braku pakietu na przewodzie. W razie `usable=1` w zwykłym torze oczekuj `PDAF_SHADOW` dopiero dla tej samej klatki i sesji z BF. W całej serii `pdafmotor=0` nie powinno być `PDAF_MOTOR` ani `PDAF_NIPS`.

Wyłącz ślad po przechwyceniu. Poniżej bezpieczne ustawienie na czas oceny, z powrotem do kontrastowego AF i bez dolnej linii z eksperymentu.

```bash
adb shell am force-stop "$P"
adb shell 'echo 0 > /sys/module/msm_sensor/parameters/talkman_pdaf_trace
  setprop persist.camera.talkman.pdafdiag 0
  setprop persist.camera.talkman.pdafmotor 0
  setprop persist.camera.talkman.pdafbottom 0
  setprop persist.camera.talkman.pdafprobe 0
  setprop persist.camera.pdaf.enable 0
  stop cameraserver
  stop qcamerasvr
  sleep 1
  start qcamerasvr
  sleep 2
  start cameraserver'
```

## Weryfikacja offline

- `patch -p1 --dry-run --fuzz=0` dla obu łat na aktualnym drzewie. Jedyny wspólny plik z re8 to wrapper z `gainstats`, gdzie re8 dodaje getter przy funkcjach wzmocnienia. Na kopiach zastosowałem obie kolejności przy fuzz 0 i otrzymałem identyczny wrapper. [Spis plików re8](evidence/re8-patch-paths.txt)
- Kompilacja osobnych jednostek `imx230_longexp_wrapper.c` i `af_live_bridge.c` w ARM32 Android z `-Wall -Wextra -Werror`. `msm_sensor.c` skompilowany osobno GCC AArch64 z istniejącą linią kompilacji odczytaną z `.msm_sensor.o.cmd`.
- Harness RE5 bada obie bramki, odrzucenie niezgodnego LUT, odrzucenie duplikatu oraz wszystkie siedem tablic i końcowy bajt 0x3123. Harness RE3 sprawdził dekoder 1024 faz, granice pakietu, kalibrację i replay Windows. Oba raporty replay są identyczne bajtowo z zachowanymi z re3/re5. Lokalny test diagnostyki sprawdza kompletność zrzutu hex, ostatnią krótszą linię oraz identyfikatory bufora. [Test zrzutu](tests/check-diag.py)

[Zapis kompilacji, testów i dry-run](evidence/offline-verification.txt)
