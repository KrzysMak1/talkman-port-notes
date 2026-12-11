# Lumia 950 RM-1104 · aparat · runda 5

Punktem odniesienia jest Talkman z LineageOS 19.1 / Android 12L, źródła ROM-u v17 i Aparat 9653. Analiza i testy odbyły się lokalnie i offline. Cztery łaty źródłowe oraz dwie osobne propozycje jądra przeszły `patch -p1 --dry-run --fuzz=0` względem aktualnego `work`. [Stan przed rundą](../camera-parity-20261113/full-plan/STAN-APARATU-20261129.md) · [Weryfikacja łat](evidence/patch-check.txt)

## PROVEN

1. **Stabilizacja.** DCC `0AEACA05`, bloki **21/22/23 dziesiętnie** (`0x0015/0x0016/0x0017`), wybiera BU24210 dla wizjera/wideo/still. Port już stosuje `0525=E0`, `0521=02/06/02` i te same cztery zapisy profilu. Oryginał przed zmianą aktywnego profilu dodaje standby i kontrolę gotowości. DCC ma też odrębny tryb pomiaru gain margin, podczas którego zmienia współczynniki serwa pitch/yaw. AVStream w zbadanej gałęzi EIS wybiera wejście o 10% większe w obu wymiarach dla 720p i 1080p. WinCore zużywa próbki żyroskopu z ADSP do cyfrowej korekty rolling shutter i 3D. [Sekwencje, offsety i EIS](sections/stabilizacja.md)
2. **Czerń, DPC i LSC.** Windows dla czerni ISP interpoluje po AG/DG, a temperaturę podaje osobno do pedestału i NIPA. Wyniki BLC dla zbadanych kroków tyłu to 64–65 RAW10. v17 ma włączoną oryginalną liniaryzację dla rozpoznanych profili. Progi i offsety BPC Clark różnią się w słabym świetle, a zbadane płaszczyzny programowego DPC 20/40/60°C są bajtowo identyczne. W LSC oryginalny kod interpoluje wybrane siatki w kelwinach i siłę korekcji z lux albo gain. Replay porównał wzór gain na 1385 żądaniach. Zmiana kodu w 119 przypadkach dała identyczne siatki przy 4085 K. [Dane, offsety i replay obrazu](sections/obraz.md)
3. **Temperatura.** Windows włącza `0138=1`, odczytuje signed `013A` w danych embedded i przekazuje go do ARC, przestrzennego pedestału oraz do ESP. Zgodność z makernote powtórzono na 8/8 lokalnych DNG, oprócz wcześniejszych 30/30 w R02. Port ma legacy ioctl odczytu sensora w daemonie, używane m.in. dla rewizji, oraz odbiorcę sysfs w ścieżce ARC Analyzer. Pierwotna propozycja R02 szuka niewłaściwej nazwy sensora. [Przepływ i korekta R02](sections/sensor.md)
4. **PDAF.** W Windows `3123=1` włącza opisaną w trybie dolną linię. Zmiana jednego bajtu w DCC `ff01` w replayu zmieniła liczbę dolnych linii 0→1 i rezerwację 0→772 B. `3123` brakuje w tablicach Clark. Mode 2 ma już `31B0=0`, `3121=1`, ROI `112/224/320/320` oraz deklarację `CID 1, DT 0x36`. Zwykłe embedded `DT 0x12` ma w **bieżącym** pliku CID 3. [Diff rejestrów i zgodność wrappera](sections/sensor.md#proven--pdaf-różnica-programów-rejestrów)
5. **Przód.** Układ frontowy to fixed-focus Ducati SMIA `0x2140`. Nazwa `ov5693` należy do profili dawcy ISP/CPP. Oryginalny parser i serializatory potwierdziły nastawy AEC, AWB/CCM, LSC, gamma, ASF, NR i DPC z profili `0006` oraz `FE9B`. Oryginalny sterownik rozróżnia bity mirror/flip w `0101`, a tor Windows przekazuje pola twarzy do automatyki. Replay arytmetyki gain porównał 38 460 B zapisów AG/DG. [Porównanie przodu z offsetami](sections/front.md)

## INFERRED i ryzyko

- Windowsowe sekwencje BU24210 potwierdzają wybór profili, lecz bieżące dowody nie określają współczynników roboczych wewnątrz serwa. Ustawienia trybu pomiarowego dotyczą testu gain margin. Faktyczny crop, opóźnienie i domyślną politykę EIS per profil trzeba zmierzyć. Dodatkowe przejście przez standby może powodować skok kadru albo krótką utratę kompensacji.
- Przestrzenny pedestał i progi BPC wymagają potwierdzenia odpowiedniej domeny przetwarzania. Do porównań siły LSC nadal potrzebny jest pomiar gain i CCT dla odpowiadającej klatki. Płaskie pole i ciemna klatka rozdzielą efekty od zwykłego szumu i winietowania.
- Dane embedded lub odczyt przez ten sam fd demona mogą dostarczyć temperaturę bez nowego kernela. Obserwator `sensor_ack` dziś jedynie rejestruje zakończenie ioctl. Własny odczyt wymaga kolejki i aktualnej sesji, ponieważ istniejący ioctl może zasilić zamknięty sensor. Bezpośrednie zależności temperatury od DAC AF i od CCM/LSC pozostają niepotwierdzone. Propozycja jądra daje ostatnią próbkę, której czas może odbiegać od klatki RAW.
- Wyjście PDAF na fizycznym IMX230 przy `3123=1`, długość i znak fazy z bufora Androida oraz dopasowanie do BF wymagają próby. Nowa linia może wywołać błąd CSI/CAMIF/IOMMU. Wtedy należy wrócić do ustawień B0.
- Frontowy gain może przesunąć kod AG/DG na granicy kroków i zmienić warunki konsumpcji gamma/LSC. Rzeczywiste odbicie wizjera, klipu i zdjęcia zależy od dalszych transformacji. Odrębny efekt beauty i przełożenie skal ASF/NR na Clark CPP pozostają bez potwierdzenia.

## Łaty i przełączniki

| Łata | Włączenie i zakres |
|---|---|
| [01 · OIS](patches/01-windows-ois.patch) | `persist.camera.talkman.winois=1`. Most AF żąda 4/5/6 dla wizjera/wideo/still wyłącznie po rozpoznaniu BU24210. Standardowy kernel odrzuca te kody i most wraca do 1/2/1. HAL loguje wybraną politykę EIS i typ stabilizacji przy pierwszym żądaniu. |
| [02 · LSC](patches/02-lsc-wzmocnienie.patch) | `persist.camera.talkman.winlscgain=1`. Oryginalny iloczyn Q8 we wczesnym wejściu tylnego mostu LSC. Próba wymaga istniejącego `winlsc=1`. |
| [04 · PDAF](patches/04-pdaf-bottom.patch) | `persist.camera.talkman.pdafbottom=1` w osobnym wariancie `TALKMAN_PDAF_SENSOR_LAB=true` i przy istniejącym `pdafprobe=1`. Dopisuje `3123=1` w mode 2 i `3123=0` w pozostałych trybach. |
| [05 · gain frontu](patches/05-front-smia-gain.patch) | `persist.camera.talkman.winfrontgain=1`. Kwantyzacja SMIA Q8 przy 1–16×, z dotychczasowym podziałem AG/DG i sufitem DG `0x01FF`. |
| [01 · przejścia OIS w jądrze](proposals/01-ois-transitions-kernel.patch) | Opcjonalna propozycja. Przyjmuje rozszerzone 4/5/6 wysyłane przez `winois=1`, żeby odtworzyć preambułę standby i gotowości dla sprawdzonych przejść. |
| [03 · temperatura w jądrze](proposals/03-sensor-temperature-kernel.patch) | Opcjonalna propozycja R02, parametr modułu `talkman_sensor_temp=1`. Włącza pomiar w strumieniu tylnego IMX230, próbkuje najwyżej raz na sekundę przy natywnych zapisach i wystawia ostatni aktualny wynik w sysfs. |

Każdy nowy przełącznik ma wartość domyślną 0. Kopie pod `src/` odpowiadają łatom względnym wobec `work`. Cztery łaty można sprawdzać z obecnym kernelem. Faktyczna preambuła standby w eksperymencie OIS i eksport temperatury z sysfs wymagają odpowiednich propozycji w obrazie laboratoryjnym. Ścieżki RE4 `flashhdr` są rozłączne z celami tych sześciu plików patch. [Porównanie kopii i ścieżek](evidence/patch-check.txt)

## Powtórzenie testów offline

W katalogu `work`, z aktualnymi lokalnymi nagłówkami i regułami z `out/`:

```bash
o=camera-re5-20261130
python3 -B "$o/tests/check_patches.py"
bash "$o/tests/ois.sh"
bash "$o/tests/imaging.sh"
python3 -B "$o/tools/replay_imaging.py" > "$o/build/imaging-replay.json"
cmp "$o/build/imaging-replay.json" "$o/evidence/imaging-replay.json"
python3 -B "$o/tests/sensor-offline.py"
bash "$o/tests/front_offline.sh"
```

Skompilowano pojedyncze jednostki ARM32 dla mostu AF, HAL3, LSC i obu sensorów oraz ARM64 dla obu propozycji. Harness OIS porównał transakcje mock I²C z wywołaniami oryginału, test LSC sprawdził wybór i fallback, a test PDAF wykonał ARM32 wrapper na deskryptorze Clark i porównał wszystkie siedem tablic. Przód sprawdzono na oryginalnym ARM i dwóch wersjach C, w tym 3848 identycznych wynikach przy wyłączonej właściwości. [OIS i HAL](evidence/recheck-ois.txt) · [LSC](evidence/recheck-imaging.txt) · [Sensor](evidence/recheck-sensor.txt) · [Przód](evidence/recheck-front.txt)

## Plan prób na telefonie

Polecenia poniżej są przeznaczone do późniejszej sesji właściciela na ROM-ie userdebug z właściwymi modułami. Testuj po jednej zmianie. W Aparacie 9653 ustaw Camera2, wyłącz zapisy źródeł i Living Images oraz wskaż **`DCIM/LumiaCameraTest`** jako jedyny folder zapisu JPEG, DNG i klipów. W trybie bez SAF wpisz nazwę `LumiaCameraTest`, a w SAF wskaż dokładnie folder pod DCIM. Przed wyzwoleniem sprawdź ścieżkę w ustawieniach. Zachowuj tę samą odległość, zoom, kadr, temperaturę początkową, światło i ustawienia ręczne w A/B.

```bash
o=camera-re5-20261130
pkg=org.lineageos.lumiacamera
mkdir -p "$o/phone"
adb root
adb wait-for-device
adb shell getprop ro.product.device
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
adb shell ls -ld /sdcard/DCIM/LumiaCameraTest
adb shell getprop > "$o/phone/properties-before.txt"
adb shell dumpsys media.camera > "$o/phone/camera-before.txt"

close_camera() { adb shell am force-stop "$pkg"; }
open_camera() { adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p "$pkg"; }
restart_camera() {
    local old now
    old=$(adb shell pidof mm-qcamera-daemon | tr -d '\r')
    adb shell setprop ctl.restart qcamerasvr || return 1
    for attempt in {1..15}; do
        now=$(adb shell pidof mm-qcamera-daemon | tr -d '\r')
        if [[ -n $now && $now != "$old" ]] &&
            [[ $(adb shell getprop init.svc.qcamerasvr | tr -d '\r') == running ]]; then
            return 0
        fi
        sleep 1
    done
    return 1
}
close_camera
for key in winois winlscgain pdafbottom winfrontgain; do
    adb shell setprop "persist.camera.talkman.$key" 0
done
restart_camera && open_camera
```

Zamknij Aparat przed zmianą fazy. W każdym przebiegu rozpocznij logowanie przed otwarciem wizjera. Zmień nazwę `FAZA` między blokami, np. `OA`, `OB`, `LSCA`, `LSCB`, `TB` lub `P2b`. W drugim terminalu można równolegle zapisać `adb shell dmesg -w` do osobnego pliku.

```bash
o=camera-re5-20261130
FAZA=OA
adb logcat -b main -b system -b crash -v threadtime -T 1 |
    tee "$o/phone/log-$FAZA.txt" |
    grep --line-buffered -Ei 'WINOIS_|WINDOWS_OIS_RUNMODE|LSC_GAIN_INPUT|LSC_CCT_SOURCE|CONSUMED_STOCK_LSC|CONSUMED_STOCK_LINEAR|WIN_FRONT_GAIN|KERNEL_WRITE_SUCCESS|PDAF_(BOTTOM_LINE|PROBE|DIVERT|SHADOW|CAPTURE|NIPS)|ORIGINAL_AF|ARC_REQUEST|ARC_APPLIED|ARC_FALLBACK|avc: denied|CSID|CAMIF|IOMMU|Fatal signal'
```

### OIS i EIS

- **OA/OB.** Ustaw `persist.camera.talkman.winois` kolejno na 0 i 1 oraz `persist.camera.eis.enable=0` w obu przebiegach. Użyj aktywnego OIS (`persist.camera.talkman.ois=1`) i istniejącego oryginalnego AF (`persist.camera.talkman.windowsaf=1`). Otwórz wizjer tyłu, wykonaj zdjęcia przy 1/15 i 1/30 s na skośnej krawędzi i wykonaj wizjer → film → stop → zdjęcie. Powtórz trzy razy dla 720p, 1080p i 4K. Zarejestruj statyw oraz tę samą powolną sinusoidalną panoramę przed nieruchomą kratką z punktami do krawędzi kadru. Zmierz pole widzenia, przesunięcie środka kadru po przejściu, odsetek ostrych zdjęć, RMS ruchu i opóźnienie obrazu względem ruchu.
- W OB `WINOIS_REQUEST` ma pokazać rozpoznane role, a w obecnym jądrze `WINOIS_RUNTIME command=4/5/6 result=-22` i drugie żądanie 1/2. Na egzemplarzu z opcjonalną propozycją spodziewany jest sukces 4/5/6 oraz odczyt jądra `Talkman EACA OIS mode=… verified: state=02 selection=02/06 limit=e0` (wartość `06` w wideo). Sam sukces sysfs nie wystarcza do potwierdzenia I²C. Przy utracie obrazu, błędach ready lub powtarzalnym dużym skoku zakończ serię i przywróć `winois=0`.
- **OE.** Zostaw `winois=1` dla markera HAL i porównaj `persist.camera.eis.enable=0` oraz 1 po ponownym otwarciu z tym samym statywowym i ruchomym ujęciem. Dodatkowa kontrola fizycznego standby używa `persist.camera.talkman.ois=0` po zamknięciu i ponownym otwarciu. Odczytaj `WINOIS_HAL` dla rekordu wideo w każdej rozdzielczości. Gdy `eis_policy=0` albo `dis=0`, taki przebieg mierzy faktyczny brak aktywacji automatycznego EIS. Porównuj 720p→1280×720 i 1080p→1920×1080 ze wzorcem Windows przy tej samej optyce. 10% zapasu ze ścieżki Windows oznacza centralne okno 1280×720 w 1408×792 albo 1920×1080 w 2112×1188 przed stabilizacją.

```bash
close_camera
adb shell setprop persist.camera.talkman.ois 1
adb shell setprop persist.camera.talkman.windowsaf 1
adb shell setprop persist.camera.eis.enable 0
adb shell setprop persist.camera.talkman.winois 1
restart_camera && open_camera
# Osobna próba OE. Zmień wartość na 0 w fazie porównawczej.
close_camera
adb shell setprop persist.camera.eis.enable 1
restart_camera && open_camera
```

### IMX230 · czerń i LSC

```bash
close_camera
adb shell setprop persist.camera.talkman.winois 0
adb shell setprop persist.camera.eis.enable 0
adb shell setprop persist.camera.talkman.winlsc 1
adb shell setprop persist.camera.talkman.winlinear 1
adb shell setprop persist.camera.talkman.lscdiag 1
adb shell setprop persist.camera.talkman.ackdiag 1
adb shell setprop persist.camera.talkman.winlscgain 1
restart_camera && open_camera
```

Faza LSCA używa `winlscgain=0`, LSCB używa 1. W trybie tylnym 4:3 i 16:9 zmierz płaskie pole przy oświetleniu około 2856, 4500 i 6500 K. Dla każdego źródła zrób po pięć RAW+JPEG przy niskim i wyższym ISO (np. 50/400/800), z ręcznym WB i stałym czasem w parze, a następnie jedną serię Auto podczas wolnej zmiany światła. Porównaj profile R/Gr/Gb/B, środek do narożników, winietowanie i stabilność. Zapisz `KERNEL_WRITE_SUCCESS` i `CONSUMED_STOCK_LSC`, w B dodatkowo `LSC_GAIN_INPUT`. Po zmianie gain sprawdź wybrane kody i związek czasowy. Pomiar RAW i krzywej `CONSUMED_STOCK_LINEAR` traktuj osobno.

Dla BLC i DPC wykonaj po pięć ciemnych klatek z zaślepką przy ISO 50/200/400/800 oraz 1/30 i 1/4 s, raz po schłodzeniu aparatu w spoczynku, drugi raz po dwóch minutach wizjera. Bez ruszania kadru użyj też płaskiej szarości i ukośnej krawędzi. Porównaj medianę RAW per CFA, rozkład odchyleń i powtarzalne gorące piksele. JPEG natywny i JPEG ARC oceniaj osobno, ustalając aktywną drogę z logów.

### Temperatura · tylko egzemplarz z propozycją jądra

Najpierw odczytaj wartości węzłów i zapisz stan początkowy. Jeżeli węzłów brak, ten blok jest ograniczony do pomiarów offline z zachowanymi klatkami Windows. Użyj ścieżki Analyzer w obu fazach i ustaw `arc_inputs=1` w obu, aby porównać sam transport temperatury.

```bash
t=/sys/module/msm_sensor/parameters
adb shell "ls -lZ $t/talkman_sensor_temp $t/talkman_sensor_temperature"
adb shell "cat $t/talkman_sensor_temp $t/talkman_sensor_temperature"
close_camera
adb shell setprop persist.camera.talkman.winlscgain 0
adb shell setprop persist.camera.talkman.arc_inputs 1
adb shell setprop persist.camera.talkman.arcpipe analyzer
adb shell "echo 1 > $t/talkman_sensor_temp"
restart_camera && open_camera
for i in {0..18}; do
    printf '%s ' "$(date -Iseconds)"
    adb shell "cat $t/talkman_sensor_temperature; echo"
    if (( i < 18 )); then sleep 10; fi
done | tee "$o/phone/temperature-TB.txt"
adb shell dmesg | grep -E 'TALKMAN_SENSOR_TEMP|avc: denied'
```

W TA użyj `echo 0`, w TB `echo 1` przed otwarciem sesji. Zbierz trzy minuty tylnego wizjera Auto. Co 10 s zapisz odczyt sysfs z czasem i obserwuj `TALKMAN_SENSOR_TEMP stream=1 enable_rc=0` oraz `sample=… read_rc=0`. Sprawdź rozsądne zmiany względem otoczenia i rozgrzewania. Zmień scenę, by wymusić wpisy AEC. Przy zamkniętej sesji po zatrzymaniu usługi i przy samym przodzie oczekuj `−128`. Przy nieruchomym AE brak aktualnej próbki może być skutkiem braku zapisów. Zbierz logi błędów SELinux i wyniki `ARC_REQUEST pipe=Analyzer`. Dla efektu ARC porównaj tę samą zachowaną klatkę RAW w dwóch lokalnych przebiegach z domyślną temperaturą i odczytaną temperaturą, przy identycznym gain. Na telefonie ciemna klatka i szara karta uzupełniają pomiar o wiarygodność odczytu w czasie. Na koniec zamknij Aparat, wyłącz parametr i potwierdź `−128`. Dostęp przez root potwierdza węzeł, a udany odczyt procesu ARC wymaga osobnego sprawdzenia.

### PDAF · najpierw obserwacja

Użyj obrazu laboratoryjnego, tyłu 16:9, bez HDR/HFR i z tym samym ustawieniem `windowsgeometry` przez całą próbę. Zacznij przy poprawnym obrazie, krótkiej ekspozycji i soczewce ustawionej ręcznie. Zrób trzy cykle celu 25–35 cm → ≥5 m → blisko. Przed każdym nowym przebiegiem zamknij Aparat i wywołaj `restart_camera`. Opcjonalne binarne zapisy diagnostyczne PDAF to próbki techniczne z `/data/vendor/camera`. Testowe JPEG/DNG pozostają w `DCIM/LumiaCameraTest`.

```bash
close_camera
adb shell setprop persist.camera.talkman.pdaf 1
adb shell setprop persist.camera.talkman.pdafmotor 0
adb shell setprop persist.camera.pdaf.enable 0
adb shell setprop persist.camera.talkman.pdafprobe 1
adb shell setprop persist.camera.talkman.pdafbottom 1
adb shell setprop persist.camera.talkman.pdafcap RE5B2b
restart_camera && open_camera
```

- **B0** używa `pdafprobe=0 pdafbottom=0`. **B1** używa `pdafprobe=1 pdafbottom=0`. **B2b** używa poleceń powyżej, a wszystkie trzy fazy startują z globalnym `persist.camera.pdaf.enable=0`. Oczekuj `PDAF_BOTTOM_LINE table_result=0` tylko w B2b. Zapisz FPS, błędy CSID/CAMIF i obecność statystyk BF/BHIST. Zweryfikuj, że przejście 16:9→4:3→16:9 zachowuje obraz. Gdy obraz jest stabilny i brak dostarczonych danych, osobną krótką próbę powtórz z `persist.camera.pdaf.enable=1` i nowym tokenem.
- Obserwator wymaga co najmniej 965 ważnych bajtów RAW10 (`PDAF_DIVERT usable=1`) i kompaktuje je do 772 B. Jeżeli IFACE dostarczy bezpośrednio 772 B, istniejący obserwator odrzuci taki bufor. `PDAF_SHADOW` ma mieć numer klatki i tożsamość tej samej sesji co BF. Potwierdź kierunek fazy i `DAC − mftDefocus` przez ręczny sweep na skośnej krawędzi. Sterowanie `pdafmotor=1` rozważ dopiero po tych pomiarach, zgodnie z RE3. Przy błędach ISP, utracie obrazu lub statystyk przerwij próbę i wykonaj poniższy powrót. [Protokół B3](../camera-re3-20261130/telefon-AB.md#b3--ruch-od-pdaf-po-sprawdzeniu-bufora)

```bash
close_camera
adb shell setprop persist.camera.pdaf.enable 0
for key in pdafbottom pdafprobe pdafcap pdafmotor pdaf; do
    adb shell setprop "persist.camera.talkman.$key" 0
done
restart_camera && open_camera
```

### Przód

Porównaj `persist.camera.talkman.winfrontgain=0` i 1, zmieniając wartość przy zamkniętym Aparacie i restartując `qcamerasvr`. Oczekuj `WIN_FRONT_GAIN` w B i `KERNEL_WRITE_SUCCESS profile=1` przy zmianach gain. Wykonaj szarą kartę przy stałym czasie ok. 8 ms dla ISO 50/100/200/400/800 i wolną rampę światła. Sprawdź `DG≤0x01FF`, brak czarnego RAW i ciągłość konsumpcji gamma/LSC. ColorChecker, płaskie pole przy trzech CCT, tablica `LEWA 123 PRAWA` przy 0° oraz 90° i scena twarz/faktura w 1080p oraz 720p pozwolą ocenić pozostałe luki. Szczegóły metryk, markerów i komendy dla frontu są w jego sekcji. [Próba frontu](sections/front.md#łatka-05-i-próba-na-telefonie)

Po każdej serii odczytaj kontrolnie zawartość `/sdcard/DCIM/LumiaCameraTest`. Po zebraniu plików zamknij Aparat. Przywróć zmienione właściwości według `properties-before.txt`. Dla nowych, wcześniej pustych flag ustaw 0. Jeżeli `persist.camera.talkman.ois` było puste, jego stan roboczy po starcie wynosi 1. W razie ustawiania temperatury przywróć początkowy parametr modułu. Na koniec zrestartuj daemon, sprawdź po jednym otwarciu przód/tył i przywróć wyjściowy katalog zapisu w UI.

```bash
adb shell ls -lt /sdcard/DCIM/LumiaCameraTest
adb pull /sdcard/DCIM/LumiaCameraTest "$o/phone/"
adb shell dumpsys media.camera > "$o/phone/camera-after.txt"
```
