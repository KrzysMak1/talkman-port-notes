# Lumia 950 RM-1104 · temperatura IMX230 dla ARC bez zmiany jądra

Próba dla ROM v20 przygotowana na bieżącym drzewie v19. Włącza ją `persist.camera.talkman.sensortemp=1`. Brak właściwości i wartość `0` zostawiają odczyt wyłączony. Przy starcie usługi ARC z wyłączoną próbą uruchamia się prebuilt v19 zgodny bajtowo. Zmiana flagi podczas pracy wymaga zamknięcia sesji aparatu i restartu usługi `talkman-icarosd`.

## PROVEN

- **Sensor Windows.** `qccamrearsensor_primarySMIApp8992.sys` ma `013A` w mapie linii embedded pod offsetem `0x107C6`. Kod pliku `0x58FA–0x5934` pobiera bajt i traktuje go jako signed int8. Powtórzony Unicorn z istniejącego harnessu RE5 wykonał oryginalne sekwencje zapisu `0100=01 → 0138=01` i `0138=00` przy zatrzymaniu, odpowiednio pod offsetami `0x11248`, `0x11254`, `0x10EB6`, z atrapą transportu. Porównanie 8/8 lokalnych tylnych DNG dało tę samą wartość w bajcie `013A` i makernote, 35–44°C. 2/2 przednich JPEG miały sentinel `−128`. R02 odnotował 30/30 dopasowań. [Replay i porównanie](evidence/windows-temperature.json) · [Pierwotna analiza RE5](../../camera-re5-20261130/sections/sensor.md)
- **Wejście Windows ARC.** `LumiaDeviceMFT.dll` przy `0x1F3A0` ustawia sentinel `−128`, a przy `0x1F3EE` przekazuje ostatnią temperaturę jako S32 w stashu obrazu pod `NIPA.SensorTemperature`. `Icaros.dll` czyta klucz przy `0x14FEE4` i ma gałąź domyślną 20°C. T20 w parze badawczej R02 wymusza 20°C, TREF podaje wartość z makernote tej samej klatki. Tutaj odpowiednikiem TREF jest świeża próbka IMX230, a brak próbki pozostawia ARC na domyślnym T20. Zmiana wejścia obejmuje stash obrazu używany przez Icaros. [R02](../../camera-parity-20261113/full-plan/r02-sensor-temp-20261121/README.md) · [ABI Icaros](../../camera-parity-20261113/gamma/icaros-detail-input-ABI.json)
- **ABI Androida.** Clark zapisuje `0100=01` i `0100=00`, odpowiednio offsety ELF `0x6908` i `0x6910`. Istniejący odczyt rewizji `reg=0x18 use=0x20 dt=1` używa tego samego transportu compat, który zawiera odczyt `CFG_SLAVE_READ_I2C=1`. To ARM32 `0xC09056C1`, konfiguracja 144 B, wskaźnik pod `+4`, payload odczytu 12 B, wynik U16 pod `+8`. Kod jądra może włączyć zasilanie sensora przed dodatkowym ioctl, więc kolejność i własność fd mają znaczenie. [Dowody ABI i kod kernel compat](../../camera-re5-20261130/sections/sensor.md)
- **Artefakty v19.** Przypięty moduł Clark zawierał import `tlio0`. Przygotowany ELF zmienia go na `tlit0` i zmienia import `close` na `tlcl0`. Porównanie wykazało zgodne adresy i bajty kodu, PLT, relokacji, GOT, rodata, danych i unwind. Oryginalny moduł z samym `tlio0` pozostaje biernym obserwatorem nawet po ustawieniu flagi. [Wynik weryfikacji ELF](evidence/native.log)

## INFERRED · implementacja i granice

- **Wybór transportu.** Górny embedded DT `0x12` (CID 3 w sprawdzonym mode 2) byłby preferowany po potwierdzeniu dostępnego bufora, jego zakresu i przypisania do klatki. Zebrane ślady dla Androida potwierdzają ścieżkę dolnych statystyk PDAF. Sam deskryptor CSI nie dowodzi dostarczenia górnej linii do tej kolejki w daemonie. Wariant v20 używa zatem sprawdzonego ABI I²C. [Porównanie CSI](../../camera-re5-20261130/sections/sensor.md) · [Tor statystyk PDAF](../../camera-re3-20261130/README.md)
- **Producent.** Po sukcesie natywnego zapisu bajtu `0100=1` dla zweryfikowanego `mot_imx230` na aktualnym fd zapisuje jednokrotnie `0138=1`. Dopiero następne ukończone tablice zapisów sensora mogą pobrać `013A`, z odstępem co najmniej 1 s między próbami, także po szybkiej zmianie strumienia. Obsługuje zwykłe i sekwencyjne tablice, w tym `0100` wewnątrz wpisu sekwencji. Grupowy hold wstrzymuje próbkowanie. Dodatkowe ioctl są synchroniczne na fd sesji wraz z natywnymi ioctl i `close` tego modułu. Stop, release/shutdown, zmiana właściciela, błąd natywnego transferu i wyłączenie flagi kończą obserwację. Błąd odczytu i `−128` kasują próbki, pozostawiając możliwość kolejnej próby w tym samym strumieniu. Zatrzymanie korzysta z istniejącego stopu i zarządzania zasilaniem. Nie dodano zapisu `0138=0` po stopie.
- **ARC.** Daemon zapisuje trzy ostatnie próbki generacji pod `/data/vendor/camera/imx230-temperature`. Atomowa podmiana i blokada inode pozwalają odrzucić rekord po wyjściu producenta. Istniejące etykiety plików i uprawnienia obu procesów w domenie `camera` obejmują ten katalog i blokady. ARC przyjmuje próbkę z aktywnego strumienia sprzed wszystkich RAW-ów z żądania, najwyżej 2 s przed odczytem rekordu. Temperatura idzie przez `TALKMAN_SENSOR_TEMP` do podpisanego settera `NIPA.SensorTemperature` pod VA `0x100BFE0C`. Jedna próbka jest wspólna dla paczki HDR/FnF zgodnie z interfejsem harnessu. W Analyzer/HDR/FnF z `arc_inputs=0` używany jest wariant harnessu z samym wejściem temperatury. Przy `arc_inputs=1` korzysta z istniejącego settera przypiętego harnessu. Stary wariant `arcpipe=default` nie ma tego wejścia. Opcjonalne LLF i DNG korzystają z temperatury tylko gdy ich istniejący harness jest zainstalowany i obsługuje ten klucz.
- **Ryzyka do zmierzenia.** Dodatkowy transfer CCI i atomowy zapis małego rekordu wydłużają obsługę natywnego zapisu. Globalne wyłączenie sensora z innego klienta kernela może ominąć importy modułu; próba została zbudowana dla normalnego, pojedynczego właściciela kamery. Kernelowy sukces zapisu nie jest optycznym dowodem aktywnej klatki. Zegar RAW ma w Camera2 deklarację `UNKNOWN`; filtr czasu zakłada zgodność z monotonicznym zegarem demona i odrzuca rozbieżne znaczniki. Długi ręczny tryb bez kolejnych zapisów, ZSL, restart aparatu między RAW i ARC albo długi bracket mogą dać T20. Czas odczytu jest obserwacją I²C, więc próbka nie ma numeru fizycznej klatki. Wariant GPU z niezależnym wejściem jest zbudowany z archiwalnego źródła przez Clang v19, a efekt optyczny i opóźnienie wymagają próby sprzętowej.

## Łaty i składanie ROM v20

| Plik | Zakres |
| --- | --- |
| [01-sensor-temperature.patch](patches/01-sensor-temperature.patch) | `sensor_ack/`, sparowane hooki, stan strumienia i przekaz próbki |
| [02-arc-temperature.patch](patches/02-arc-temperature.patch) | `windows_arc/`, wybór źródła temperatury, setter i pakowanie usługi |

1. Obie łaty zastosować od katalogu `work` przez `patch -p1 --fuzz=0`. Przepis budowania łatek i weryfikacja działają tylko na kopii roboczej. Dwa dry-runy przeszły na aktualnych źródłach v19, a pliki po nałożeniu na kopię są zgodne bajtowo z `src/`.
2. Odłożyć lokalny `build/rom-overlay/vendor/bin/talkman-icaros-temp-gpu` pod `android-19/device/msft/talkman/camera/windows_arc/rom/talkman-icaros-temp-gpu` przed pakowaniem, aby warunek w `Android.mk` dołączył program i trzy symlinki. `Android.mk` buduje usługę i dołącza jej przypięty odpowiednik jako `talkman-icaros-stock`. Alternatywnie gotowy lokalny overlay zawiera usługę, stock, obie biblioteki i komplet plików GPU do docelowego `vendor/`. Zachować symlinki i prawidłowe etykiety podczas montażu obrazu, np. przy kopiowaniu z `cp -a`.
3. Obowiązkowo włączyć do etapu pakowania `vendor/lib/libmmcamera2_sensor_modules.so` z overlayu jako zamiennik kopii z `PRODUCT_COPY_FILES`. Zestawić go z nowym `libtalkman_sensor_ack.so` w tym samym obrazie. Wbudowany w v19 moduł bez obu importów nie uruchomi próbnika. Sprawdzić sumy plików w stagingu przed zamknięciem obrazu. [Gotowe pliki](build/rom-overlay/) · [SHA-256](evidence/overlay-sha256.txt)

```bash
bash camera-re7-20261203/temp/tests/native.sh
bash camera-re7-20261203/temp/tools/verify-patches.sh
```

Testy natywne sprawdziły brak dodatkowego I/O przy fladze wyłączonej lub nieustawionej, przód, stary import, zwykłe i sekwencyjne start/stop, hold, zachowanie `errno`, 1 Hz, signed/sentinel, błędy transportu, release, wymianę fd, wygaśnięcie próbki, awarię producenta i wywołanie settera S32 bez `ARC_INPUTS`. Clang skompilował i zlinkował osobno bibliotekę i oba programy ARM32. [Testy](evidence/native.log) · [Weryfikacja łatek](evidence/patch-check.log)

## Próba na telefonie po wgraniu ROM v20

Polecenia poniżej są planem na osobną sesję po zakończeniu flashowania. Zebrać logi przez cały test na komputerze. Zdjęcia testowe zapisywać wyłącznie w `DCIM/LumiaCameraTest`. W ustawieniach Aparatu 9655 wybrać ten folder, a przed pierwszą klatką sprawdzić ścieżkę z poziomu aplikacji. Jeśli ustawienie korzysta z SAF, wskazać ten sam katalog. Wyłączyć dump ARC, lampę i HDR na pierwszym przebiegu.

```bash
D=camera-re7-20261203/temp
mkdir -p "$D/phone"
adb root
adb wait-for-device
adb shell getprop ro.product.device
adb shell 'getprop | sort' > "$D/phone/props-before.txt"
adb shell ls -lZ /vendor/bin/talkman-icarosd /vendor/bin/talkman-icaros-stock /vendor/bin/talkman-icaros-temp-analyzer /vendor/lib/libmmcamera2_sensor_modules.so /vendor/lib/libtalkman_sensor_ack.so
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
adb logcat -b all -T 1 -v threadtime -s TalkmanSensorTemp TalkmanWindowsARC TalkmanSensorACK libc auditd > "$D/phone/temperature.log"
```

W drugim terminalu ustawić warunki A. Na poziomie aplikacji włączyć istniejący Windows ARC, zachować ten sam profil 4:3 i zoom 1×. W obu wariantach użyć tej samej aplikacji i wyłączyć pozostałe eksperymenty obrazu, w szczególności LLF i `winflash`.

```bash
adb shell setprop persist.camera.talkman.windowsarc 1
adb shell setprop persist.camera.talkman.arcpipe analyzer
adb shell setprop persist.camera.talkman.arc_inputs 0
adb shell setprop persist.camera.talkman.arcdump 0
adb shell setprop persist.camera.talkman.winflash 0
adb shell setprop persist.debug.lumia.llf 0
adb shell setprop persist.camera.talkman.sensortemp 0
adb shell setprop ctl.restart talkman-icarosd
adb shell getprop init.svc.talkman-icarosd
adb shell 'p=$(getprop init.svc_debug_pid.talkman-icarosd); readlink /proc/$p/exe'
```

1. **A, T20.** Uruchomić tył, przez 45 s zostawić Auto w kadrze z szarą kartą, ciemnym polem i drobną fakturą. Zrobić 3 zdjęcia w słabym, stałym świetle przy ISO 400, 1600 i 3200, z ręcznym czasem dobranym do każdej wartości i zapisanym dla późniejszej pary. Dodać zdjęcie z przodu. Sprawdzić w `ARC_REQUEST` pola `camera=0 pipe=Analyzer frames=1 status=0`, brak `SENSOR_TEMP_ENABLE/READ` oraz docelową ścieżkę `talkman-icaros-stock`. Zamknąć aparat.
2. **B, odczyt.** Włączyć flagę i zrestartować usługę poleceniami poniżej. Otworzyć tył i powtórzyć kadr. Przez 45 s w Auto zmieniać co kilka sekund oświetlenie szarej karty, żeby wymusić aktywność AEC. Sprawdzić `SENSOR_TEMP_ENABLE rc=0`, `SENSOR_TEMP_START`, `SENSOR_TEMP_READ status=ok` i odstępy `time_us` ≥1 000 000. Przy ustabilizowanej scenie powtórzyć ustawienia i klatki A. Po ustawieniu każdego ISO wyzwolić zdjęcie w ciągu 2 s od świeżej próbki. Gdy ręczne AE nie generuje zapisu, ponownie zastosować nastawę ekspozycji przed zdjęciem. Sprawdzić `ARC_SENSOR_TEMP source=imx230`, warunek `sample_us ≤ first_us ≤ last_us`, zgodny `ARC_SENSOR_TEMP_STASH frame=0 c=…` i sukces `ARC_REQUEST`. W razie `source=T20` zapisać powód i porównać zegary, czas RAW i moment żywego odczytu. Zdjęcia A/B z osobnych RAW służą ocenie regresji. Izolację samej temperatury zapewnia para T20/TREF R02 na identycznym RAW.
3. **Przejścia.** Przełączyć tył → przód → tył, zamknąć aplikację na 10 s i otworzyć ponownie. Potem na 15 s przejść do filmu i wrócić do zdjęć. Poczekać 5 s w stabilnym ręcznym AE i zanotować ewentualne wygaśnięcie do T20. Po `SENSOR_TEMP_STOP` nie może być kolejnego odczytu tej generacji. Przedni aparat nie może mieć markerów termicznych. Przy ponownym starcie musi pojawić się nowa generacja. Osobno zrobić HDR z oknem i FnF z lampą, sprawdzając `frames=3` i `frames=2` oraz dopuszczalny T20 po wygaśnięciu próbki bracketingu.
4. **Ocena i wyjście.** Porównać czas `elapsed_ms`, szum na szarej karcie, różowe/zielone zabarwienie cieni i gorące piksele. W logach szukać `status=invalid`, `ipc_error`, `worker-unavailable`, `avc: denied`, awarii daemona i błędów CCI/CAMIF. Przy błędach przerwać próby, zamknąć aparat, wrócić do A i na końcu odtworzyć zapisane wartości właściwości. Test powrotu uruchomić przed przywróceniem pierwotnych ustawień.

```bash
# Przed B, przy zamkniętym aparacie
adb shell setprop persist.camera.talkman.sensortemp 1
adb shell setprop ctl.restart talkman-icarosd
adb shell getprop init.svc.talkman-icarosd

# Po testach B, przy zamkniętym aparacie
adb shell setprop persist.camera.talkman.sensortemp 0
adb shell setprop ctl.restart talkman-icarosd
adb logcat -b crash -d > camera-re7-20261203/temp/phone/crash.log
adb shell dmesg > camera-re7-20261203/temp/phone/kernel.log
adb pull /sdcard/DCIM/LumiaCameraTest camera-re7-20261203/temp/phone/
```

W tej sesji wykonano wyłącznie pracę offline. Nie budowano całego obrazu ROM. Odczyt sprzętowy, dostęp SELinux na uruchomionym obrazie i wpływ na zdjęcia pozostają do sprawdzenia.
