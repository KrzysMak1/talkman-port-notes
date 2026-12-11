# Temperatura IMX230 w ROM v22

## PROVEN · v21

Pełny `camera-12l-20261129/smoke-v21/logcat.txt` zawiera 16 włączeń i 193 odczyty z `status=ok`. `dmesg.txt` zawiera 197 próbek jądra. Końcowe −128 oznacza brak aktywnej, świeżej wartości w chwili odczytu sysfs. Odczyty wystąpiły wcześniej.

| Linia logcat ARC | Próbka przed najstarszym RAW | Wiek względem RAW | Upływ do decyzji ARC według logcat |
| --- | --- | ---: | ---: |
| 3747, T20 | 3188, 38°C | 394 ms | 2262 ms |
| 9433, T20 | 8951, 39°C | 196 ms | 2068 ms |
| 16192, T20 | 15554, 39°C | 1055 ms | 2956 ms |
| 21140, HDR T20 | 20362, 40°C | 62 ms | 5018 ms |
| 22443, HDR T20 | 20362, 40°C | 62 ms | 19 308 ms |
| 28604, 41°C | 28245, 41°C | 60 ms | 1944 ms |

Filtr v21 sprawdzał wiek w chwili decyzji ARC i przechowywał trzy próbki. W obu wywołaniach tego samego HDR cała trójka była już późniejsza niż najstarszy RAW. Dla pozostałych trzech odrzuconych żądań w historii była odpowiednia próbka, lecz miała ponad 2 s w chwili decyzji. Jedyny sukces zmieścił się w tym limicie.

Wiek względem RAW to różnica znaczników monotonicznych. Czas decyzji odtworzono z dwóch znaczników logcat, z dokładnością zapisu do ms. Wartości przed RAW pasują do tej samej generacji 1, 3, 5, 7 lub 9. Dwa wywołania HDR użyły tych samych granic RAW, `144450874–144583166 µs`, i odpowiadają przebiegom Natural i Artistic. Replay sprawdza ostatnie trzy linie producenta przed decyzją. [Rekonstrukcja z pełnego logu](evidence/replay-v21.txt) · [skrypt](tools/replay-v21.py)

- **Producent i zegary.** Kod v21 w `sensor_temperature.inc` wywołuje odczyt dopiero po zakończonym natywnym zapisie, poza group hold, i ogranicza próby do 1 Hz. W smoke kolejne tablice dochodziły regularnie. Długie ręczne AE bez tablic mogło jednak zatrzymać odświeżanie. Konsument w `sensor_temperature.h` wymagał `sample ≤ first_RAW`, `now − sample ≤ 2 s` i blokady żywego inode. Stop usuwał cały plik `/data/vendor/camera/imx230-temperature`. Oba źródła pakietów zapisują timestamp w bajtach 40–47 (`LumiaWindowsArc.java`, `talkman_arc_hal.cpp`). ZSL może dostarczyć RAW z wcześniejszej części podglądu, a ARC odczytuje rekord dopiero po dostarczeniu RAW, przygotowaniu pakietu i uruchomieniu procesu roboczego. Ten odstęp wynosił ok. 1,94–19,25 s w sześciu decyzjach smoke.
- **Jądro.** `smoke-v21/dmesg.txt:4360,4370,4404` zawiera włączenie i wyniki 36–37°C. Stary sampler wymaga zweryfikowanego `mot_imx230`, ID `0x0230`, adresu `0x20`, zasilonego sensora, poprawnego zapisu stream-on i kolejnych ukończonych tablic. `talkman_sensor_temp_get` zwraca −128 po stopie, zwolnieniu, power-down albo mniej więcej 2 s od ostatniej próbki. Przy `sensortemp=1` ARC v21 szedł przez plik użytkownika i pomijał sysfs. Dwa źródła wykonywały równoległe próby na tym samym rejestrze. Stan końcowy sysfs nie jest pomiarem używanym w powyższej tabeli. Siedem bardzo wczesnych odczytów userspace dało `c=0` 3–8 ms po starcie, np. linie 1613/1632 i 26716/26735.
- **Windows.** Własny RE7 ma `0x013A` w mapie linii embedded `qccamrearsensor_primarySMIApp8992.sys` pod offsetem `0x107C6`, a offsety `0x58FA–0x5934` pokazują dekodowanie signed byte. Istniejący Unicorn odtworzył `0100=01 → 0138=01` i `0138=00` na stopie. Osiem tylnych DNG było zgodnych bajtowo z makernote, dwa przednie JPEG miały sentinel −128. `LumiaDeviceMFT.dll` przekazuje `NIPA.SensorTemperature` z danymi obrazu (offsety `0x1F3A0`, `0x1F3EE`). Icaros ma domyślne 20°C. [Dowody RE7](../../camera-re7-20261203/temp/README.md) · [Unicorn i porównanie obrazów](../../camera-re7-20261203/temp/evidence/windows-temperature.json)
- **Trop thermal ESP.** Lokalny `camera-re2-20261129/driver/evidence/icaros_cam_esp_thermal.sys` zawiera UTF-16 `\??\Icaros_KMD_ESP_Thermal` pod offsetem `0x1D68`. Raporty ET wymieniają `IOCTL_THERMAL_READ_TEMPERATURE`, `IOCTL_CAM_ESP_TZ_SET_TEMPERATURE` i strefę ACPI `TZ70/MSHW1011`. Z lokalnych śladów da się wskazać tor obrazu w punkcie powyżej. Powiązanie strefy ACPI z wartością stashu pozostaje hipotezą. [Źródła lokalne §2.6](../../camera-parity-20261113/full-plan/ZRODLA-ZEWNETRZNE-APARAT-20261204.md) · [offset stringu](evidence/windows-thermal-strings.txt)

## v22 · zmiany i granice

1. **Userspace jest jedynym producentem w v22.** Po udanym starcie potwierdzonego tylnego sensora shim zapisuje `0138=1`, odczekuje 120 ms i odczytuje `013A` w osobnym wątku przy aktywnym strumieniu. Zegar monotoniczny wyznacza następną próbę co najmniej 1 s po zakończeniu poprzedniej, również po błędzie, zmianie trybu i ponownym starcie w tym samym procesie. `temp_guard` serializuje odczyt z natywnym ioctl, release i `tlcl0`. Walidacja właściciela fd jest ponawiana przed odczytem. Group hold blokuje próby. Przód pomija ten tor. Kernelowa osłona na ścieżce compat odrzuca późny odczyt bez zasilania oraz próbę userspace przy aktywnej fladze starego samplera. Ścieżka odczytu rewizji sensora zachowuje dotychczasowe włączanie zasilania.
2. **ARC dobiera osobną wartość do każdego RAW.** Atomowo podmieniany rekord v2 przechowuje do 300 próbek, z generacją i ograniczeniem odczytu do ostatnich 300 s. Domknięcie generacji zostawia historię dla RAW sprzed stopu, np. drugiego przebiegu HDR. Blokada inode nadal unieważnia rekord po śmierci producenta. Dla każdej klatki ARC wybiera najnowszą próbkę sprzed RAW do 2 s. Przy braku takiej próbki dopuszcza pierwszy odczyt po RAW, najwyżej 1,5 s później i w granicach tej samej generacji. Szybki pierwszy RAW może odczekać do ok. 1 s w ARC na zwykły odczyt okresowy. Wątek ARC nie zleca transferu I²C. Nowy worker Analyzer/HDR/FnF ustawia `NIPA.SensorTemperature` i loguje setter oddzielnie dla każdej klatki. Brak lub błąd pomiaru dla jednej klatki daje T20 dla tej klatki. LLF/DNG pozostają przy skalarnym wejściu istniejącego harnessu. Starszy `arcpipe=default` wypisuje powód T20.
3. **INFERRED.** Opóźnienie startu powinno usunąć przejściowe zera z v21. Przy normalnej kadencji odczytu i zgodnych zegarach ARC powinien mieć próbkę również przy stałym AE i opóźnionym dostarczeniu RAW. Próbki I²C są przybliżeniem czasowym pomiaru Windows per frame. Brak lokalnego dowodu, że linia embedded DT `0x12` z temperaturą trafia do dostępnego bufora Androida z wiarygodnym numerem klatki. Dokładność doboru wymaga testu zwłaszcza dla pierwszego RAW, ZSL, długiego czasu ekspozycji i po uśpieniu. Krótki strumień przed pierwszym slotem, przeciążenie wątku, długi hold, błąd I²C, restart demona lub rozbieżny zegar nadal mogą dać jawny T20. Publikacja ~9,6 kB na odczyt zwiększa obciążenie I/O demona. Test ma wykryć opóźnienia wizjera lub CCI. Zmiana workera w trybie `arc_inputs=1` wymaga kontroli wyniku i czasu ARC w trzech trybach.
4. **Sprawdzenie offline.** Natywny harness RE7 sprawdził rozgrzewkę, kadencję 1 Hz i jej zachowanie przy restarcie, podpisane wartości i sentinel, stop oraz historię dla spóźnionego HDR, po zmianie generacji i śmierci producenta. Osobny test uruchomił prawdziwy pthread i odczekał dwa odczyty bez żadnej kolejnej tablicy, następnie zweryfikował zatrzymanie po close. Test settera sprawdził różne temperatury w klatkach jednego żądania i pominięcie sentinela. Zlinkowano pojedyncze jednostki ARM32 oraz skompilowano `msm_sensor.c` AArch64 bazowy i zmieniony z lokalnymi nagłówkami. Clark z v21 ma sparowane importy `tlit0` i `tlcl0` i zgadza się bajtowo z overlayem RE7. [Testy i sumy](evidence/native.log) · [kompilacja jądra](evidence/kernel-compile.log) · [sprawdzenie łat](evidence/patch-check.log)

## Pakowanie v22

| Łata | Zakres |
| --- | --- |
| [01-temp-periodic-arc.patch](patches/01-temp-periodic-arc.patch) | Shim, historia IPC, konsument i wejście per klatka w workerze |
| [02-temp-kernel-guard.patch](patches/02-temp-kernel-guard.patch) | Ochrona odczytu compat i arbitraż z samplerem R02 |
| [03-temp-init-primary.patch](patches/03-temp-init-primary.patch) | Usunięcie wymuszenia starego samplera podczas boot |

Właściciel ustawia w bloku ROM v22 **`persist.camera.talkman.sensortemp=1`**. Domyślna wartość w kodzie jest wyłączona. Przy `0` lub braku flagi usługa uruchamia przypięty stock, a shim pozostaje biernym obserwatorem. Oczekiwane ustawienie alternatywnej ścieżki jądra na v22 to `talkman_sensor_temp=N`. Nałożyć wszystkie trzy łaty od katalogu `work` przez `patch -p1 --fuzz=0`. Dry-run sprawdzono na bieżącym drzewie. Sprawdzono również kolejność re8 → temp2 na kopii roboczej, włącznie ze zmianami init EIS.

Zachować obecny overlay Clark v21 z `tlit0`/ `tlcl0`. Włączyć nowe `libtalkman_sensor_ack.so` i `talkman-icarosd` oraz **podmienić** `camera/windows_arc/rom/talkman-icaros-temp-gpu` binarną wersją z [lokalnego overlayu](build/rom-overlay/vendor/), z której `Android.mk` tworzy symlinki `-temp-analyzer`, `-temp-hdr` i `-temp-fnf`. Alternatywnie użyć trzech binariów i istniejących wymaganych symlinków z overlayu na etapie stagingu v22. Stary worker v21 zna jedynie `TALKMAN_SENSOR_TEMP`. Nowy odbiera również `TALKMAN_SENSOR_TEMP_FRAMES`. Sumy artefaktów w `native.log` pozwalają sprawdzić, czy zestaw trafił do obrazu. Źródła zmian są w [src](src/). Reprodukcja bez pełnej kompilacji od katalogu `work`:

```bash
T=camera-re9-20261204/temp2
bash "$T/tests/native.sh"
python3 -B "$T/tests/kernel.py"
bash "$T/tools/verify-patches.sh"
python3 -B "$T/tools/replay-v21.py"
```

## Plan telefonu dla Claude po flashu v22

### Przygotowanie i pełny zapis

Na ekranie odblokuj telefon, zamknij pozostałych klientów kamery. W Aparacie Lumia sprawdź Camera2, Windows ARC oraz folder zapisu **DCIM/LumiaCameraTest** w UI (dla SAF wskaż ten sam folder). Dopiero wtedy wykonuj ujęcia. JPEG/DNG i klipy zapisuj wyłącznie w tym folderze. Użyj statywu, zoomu 1× i tej samej pozycji szarej karty we wszystkich parach. Używaj aplikacji do zmiany trybów i wyzwalania zdjęć. W ścieżce Androida diagnostyczny dump obrazów pozostaje wyłączony.

```bash
D=camera-re9-20261204/temp2/phone
mkdir -p "$D"
a() { adb -s <SERIAL> "$@"; }
mark() { a shell log -t Temp2Test "$1"; }
open_cam() { a shell am start -W -n org.lineageos.lumiacamera/net.sourceforge.opencamera.MainActivity; }
close_cam() { a shell am force-stop org.lineageos.lumiacamera; }

a root
a wait-for-device
a shell 'getprop ro.product.device; id -u; getenforce'
a shell 'test ! -L /sdcard/DCIM && test ! -L /sdcard/DCIM/LumiaCameraTest && mkdir -p /sdcard/DCIM/LumiaCameraTest' || exit 1
a shell 'cat /sys/module/msm_sensor/parameters/talkman_sensor_temp; cat /sys/module/msm_sensor/parameters/talkman_sensor_temperature'
a shell 'sha256sum /vendor/lib/libmmcamera2_sensor_modules.so /vendor/lib/libtalkman_sensor_ack.so /vendor/bin/talkman-icarosd /vendor/bin/talkman-icaros-temp-gpu' > "$D/artifacts.txt"
a shell 'ls -lZ /vendor/bin/talkman-icaros-temp-* /data/vendor/camera' > "$D/labels.txt"
a shell getprop > "$D/before.props"
a shell 'ls -1 /sdcard/DCIM/LumiaCameraTest' > "$D/before.files"
a shell dmesg > "$D/dmesg-before.txt"
a logcat -b all -T 1 -v threadtime > "$D/logcat.txt" &
LOGPID=$!

keys=(persist.camera.talkman.sensortemp persist.camera.talkman.arcpipe
      persist.camera.talkman.arc_inputs persist.camera.talkman.arcdump
      persist.camera.talkman.windowsarc persist.camera.talkman.winflash
      persist.debug.lumia.flash_guard persist.debug.lumia.hdr_artistic
      persist.debug.lumia.llf)
saved=()
for k in "${keys[@]}"; do saved+=("$(a shell getprop "$k" | tr -d '\r')"); done
restore() {
  close_cam
  for i in "${!keys[@]}"; do
    a shell "setprop ${keys[i]} '${saved[i]}'"
  done
  a shell setprop ctl.restart talkman-icarosd
}
a shell setprop persist.camera.talkman.arcpipe analyzer
a shell setprop persist.camera.talkman.arc_inputs 1
a shell setprop persist.camera.talkman.windowsarc 1
a shell setprop persist.camera.talkman.arcdump 0
```

Wymagany wynik preflight to `talkman`, UID 0, `N` i `-128` dla sysfs i zainstalowany worker z sumą z `native.log` przy użyciu dostarczonego overlayu. Własny build zweryfikuj względem własnego stagingu. Wariant RE7 `ab_kit.py run temp` przełącza stary sampler jądra i służył ścieżce R02. Poniższe A/B zmienia flagę userspace.

### A/B i przejścia

1. **A, T20.** Wykonaj polecenia poniżej. Standardowy JPEG 4:3 bez lampy. Słabe stałe światło, szara karta i ciemne faktury, ręczny ISO 1600 i 1/15 s. Pozostaw stabilny wizjer przez 15 s, zrób jedno zdjęcie, poczekaj na zapis, zamknij aparat. Oczekuj `ARC_REQUEST camera=0 pipe=Analyzer frames=1 status=0`. Od markera A brak odczytów użytkownika i jądra.

```bash
close_cam
a shell setprop persist.camera.talkman.sensortemp 0
a shell setprop ctl.restart talkman-icarosd
a shell 'getprop init.svc.talkman-icarosd; p=$(getprop init.svc_debug_pid.talkman-icarosd); readlink /proc/$p/exe'
mark A_T20
open_cam
```

2. **B, stałe AE i ZSL.** Włącz flagę i powtórz nastawy A. Pozostaw nieruchomy wizjer przez 45 s, nie dotykając ostrości ani AE. Po 10 s zapisz rekord poleceniem `a exec-out cat /data/vendor/camera/imx230-temperature > "$D/history-preview.bin"`. Bez ponownego ustawiania AE zrób trzy zdjęcia w odstępie 5 s i po każdym poczekaj na zapis. Powtórz jedno JPEG w 16:9 i jedno JPEG+DNG w 4:3. Potem wykonaj `close_cam; sleep 15; open_cam` i natychmiast wyzwól pierwsze zdjęcie. Zapisz osobno wynik pierwszego strzału. Dodatkowo ustaw, jeśli aplikacja oferuje, czas 1 s i wykonaj zdjęcie na statywie. Oczekuj odczytów okresowych również podczas statycznego wizjera, `source=imx230 frame=0`, `ARC_SENSOR_TEMP_STASH frame=0` i udanego Analyzer. Wczesny RAW może mieć ujemny `raw_minus_sample_us`.

```bash
close_cam
a shell setprop persist.camera.talkman.sensortemp 1
a shell setprop ctl.restart talkman-icarosd
a shell getprop init.svc.talkman-icarosd
mark B_STATIC
open_cam
```

3. **HDR i retry.** W jasnym oknie ustaw szarą kartę i ciemną tkaninę tak, by oba obszary mieściły się w 4:3. Ustaw HDR i lampę wyłączoną w UI. Wykonaj `close_cam; a shell setprop persist.debug.lumia.hdr_artistic 1; open_cam` i poczekaj 10 s. Oznacz `mark B_HDR`, zrób dwa ujęcia, odczekaj do końca obu przebiegów każdego (do 90 s na ujęcie). Oczekuj `ARC_REQUEST camera=0 pipe=MultiFrame_HDR frames=3 status=0`, `ARC_ARTISTIC status=0` oraz `HDR_APPLIED`. Natural i Artistic powinny pokazać tę samą trójkę timestampów RAW i próbki dla ramek 0, 1 i 2. Czas `now_us − raw_us` dla Artistic może przekroczyć 2 s. Decyduje `raw_minus_sample_us`.
4. **FnF.** Wykonaj `close_cam; a shell setprop persist.debug.lumia.llf 0; open_cam`. Wybierz Standard i włącz Dynamic Flash. Umieść twarz lub matowy przedmiot 1 m od telefonu na ciemnym tle. Oznacz `mark B_FNF_ROM_FLASH`. Zrób po jednym zdjęciu przy wymuszonej lampie i Auto w słabym świetle. Oczekuj `FNF_AMBIENT_REQUEST`, `FNF_NOFLASH_QUEUED ... ok=true`, dwóch markerów settera i `ARC_REQUEST camera=0 pipe=MultiFrame_FnF frames=2 status=0`. Klatka 0 jest bez lampy, klatka 1 z lampą. Jeśli nie powstanie para, zachowaj wynik v22 z obiema flagami. Na v21 Auto nie dało pliku, a v19 zarejestrował błąd PRECAPTURE. Izoluj temperaturę przez powtórkę poniżej. Jeśli nadal brak `frames=2`, zapisz FnF jako niewykonany przez tor lampy i zachowaj zdarzenia ekspozycji i flash. Ujęcie Analyzer z lampą ma `frames=1`.

```bash
close_cam
a shell setprop persist.debug.lumia.flash_guard 0
a shell setprop persist.camera.talkman.winflash 0
mark B_FNF_FLASH_ISOLATED
open_cam
# Powtórz Standard + Dynamic Flash + lampa wymuszona w tym samym kadrze.
close_cam
a shell "setprop persist.camera.talkman.winflash '${saved[5]}'"
a shell "setprop persist.debug.lumia.flash_guard '${saved[6]}'"
a shell "setprop persist.debug.lumia.llf '${saved[8]}'"
```

5. **Cykl życia.** Oznacz `mark B_TRANSITIONS`. Otwórz tył na 10 s, przełącz przód na 10 s i zrób zdjęcie. Wróć na tył i zrób zdjęcie po 3 s. Przełącz wideo 1080p na 10 s i wróć do zdjęć. Uśpij ekran na 15 s, odblokuj i zrób tylne zdjęcie. Zamknij aplikację i odczekaj 10 s. Oczekuj `SENSOR_TEMP_STOP` przy końcu starej generacji i znowu `START`/ `READ` po włączeniu tyłu. Zatrzymana generacja nie może dawać nowych odczytów. Klatka z przodu nie może dostać wpisu temperatury tylnego sensora. Plik historii może pozostać po zamknięciu wizjera, ze znacznikiem stopu. Na koniec wykonaj `close_cam; a shell setprop persist.camera.talkman.arc_inputs 0; open_cam`, powtórz jedno standardowe ujęcie z tyłu i potwierdź setter przy nadal aktywnym `sensortemp=1`.

### Odczyt wyniku

```bash
close_cam
mark DONE
a shell dmesg > "$D/dmesg-after.txt"
a logcat -b crash -d > "$D/crash.txt"
a shell 'ls -1 /sdcard/DCIM/LumiaCameraTest' > "$D/after.files"
a shell 'ls -lZ /data/vendor/camera/imx230-temperature; cat /sys/module/msm_sensor/parameters/talkman_sensor_temperature' > "$D/end.txt"
restore
kill "$LOGPID"
rg -n 'Temp2Test|SENSOR_TEMP_|ARC_REQUEST|ARC_ARTISTIC|HDR_APPLIED|ARC_APPLIED|FNF_|PRECAPTURE|avc: denied' "$D/logcat.txt" > "$D/markers.txt"
rg -n 'TALKMAN_SENSOR_TEMP|reg=0x13a|CCI|CAMIF|CSID|IOMMU' "$D/dmesg-after.txt" > "$D/kernel-markers.txt"
```

- **Akceptuj** `SENSOR_TEMP_START mode=periodic`, `SENSOR_TEMP_READ rc=0 status=ok` i odstęp ≥1 000 000 µs od poprzedniego `time_us` do następnego `start_us` w tym samym PID, również przez zmianę generacji. W dmesg oczekuj istniejącego śladu `CFG_SLAVE_READ_I2C ... reg=0x13a dt=1`, bez nowych `TALKMAN_SENSOR_TEMP sample=` ze starej ścieżki. Porównaj z zapisem bazowym dmesg.
- **Dla każdej klatki** połącz `ARC_SENSOR_TEMP source=imx230` i `ARC_SENSOR_TEMP_STASH` po PID oraz `frame`. Porównaj `c`, `sample_us` i generację z linią producenta. `raw_minus_sample_us` ma należeć do `[-1500000,2000000]`, a `raw_us` mieścić się w granicach generacji. Oczekuj 1, 3 lub 2 setterów na przebieg odpowiednio Analyzer, HDR i FnF. Sprawdź JPEG/DNG, widoczne artefakty w cieniach i `elapsed_ms` względem A. Licz brak dopasowania w osobnej kolumnie dla każdego trybu. `ARC_FALLBACK no same-frame RAW` z HAL może wystąpić równolegle z udanym ARC aplikacji, więc uwzględnij też `ARC_APPLIED`, `HDR_APPLIED` i zapis pliku.
- **Jeżeli wypadnie T20**, zachowaj całe okno `START/READ/STOP`, `raw_us/now_us/wait_us`, logcat z UID/PID i stan inode. `record-open errno=2` oznacza brak publikacji lub wczesny start, `errno=13` problem dostępu, `record-invalid` zły rozmiar/ABI, a `producer-unlocked` brak żywej blokady. `no-matching-stream` każe zestawić czasy przejścia z RAW, `no-near-sample` obejrzeć `SENSOR_TEMP_PAUSE reason=group-hold`, `SENSOR_TEMP_RESUME` i transfery, `raw-clock` porównać zegary po uśpieniu, a `worker-unavailable` sprawdzić symlinki i SHA. W razie `IPC_ERROR` zbierz `ls -lZ` i AVC. Jeśli sesja używała tylko starych binariów v21 albo osłony kernel/init zabrakło przy flashu, oznacz konfigurację i powtórz po poprawce. Jeśli po A/B pojawią się nowe błędy CCI, CAMIF, czarny wizjer lub crash, zakończ scenę i przywróć ustawienia poleceniem `restore`.

Testy i weryfikacja łat zostały wykonane offline. Dostarczenie próbek przez sprzęt, etykiety SELinux w v22 i wynik optyczny pozostają do potwierdzenia na telefonie.
