# Hill — osobny obraz testowy ROM v22

Propozycja obejmuje osobny boot v22 i dopasowany vendor dla RM-1104. Hill startuje na etapie 0, który pozwala na próbę identyfikacji bez zapisów do układu. Użytkownik stanowiska odblokowuje kolejne poziomy po pomiarze poprzedniego etapu. Warunkiem HIGH jest potwierdzenie, że opuszczenie GPIO12 gasi lampę niezależnie od zapisu I²C.

## Ustalenia i integracja

- [OWN-PROVEN] v21 ładuje Sky81296 po wykryciu subdev 0 (`smoke-v21/logcat.txt:30852–30853`). Sterownik przekierowuje żądany przez Clarka I²C na triggery DT (`dmesg.txt:2621`). LOW i HIGH w obecnym `msm_flash.c` sterują tym samym GPIO. START nastąpił o 08:13:10.957, timeout aplikacji o 08:13:20.958, a AIS zalogował `Starting PreFlash` dopiero o 08:13:21.047 (wiersze 33096, 34129, 34159). Aplikacja anulowała żądanie przed still. Bez guarda v19 zapisał JPEG z EXIF Flash=16, więc bit FIRED pozostawał wyzerowany. [Log i analiza flash2](../../camera-re9-20261204/flash2/README.md)
- [OWN-PROVEN] Startowy DTB v21, wycięty z `boot.img` przy `0x80840b`, odpowiada bajt w bajt `arch/arm64/boot/dts/mmo/compat/talkman-camera-duke.dtb` (SHA-256 `bb6122e18049da843e2209ef6dfd2794bf6db4009e056d8638b5f55a4cdb9b4f`). Aktywna kompilacja `TALKMAN_COMPAT_DTBS=1` dopina przypięty DTB i w tej konfiguracji omija źródłowy DTS. W przypiętym DTB tylny sensor wskazuje lampę o indeksie 0, GPIO 12 posiada `/leds/flashlight`. Patch wyprowadza osobny DTB z tej dokładnej bazy i przekazuje pin jednemu sterownikowi.
- [INFERRED] Zły tor aktuacji tłumaczy brak osobnych poziomów, lecz log v21 nie wiąże go przyczynowo z odzyskaniem AE=5. Potrzeba porównania optycznego i korelacji żądania START z kolejnymi wynikami AE przy tych samych ustawieniach flash2.

| Patch | Włączenie |
|---|---|
| [01 kernel i DT, oddzielny boot](patches/01-kernel-dt-hill-oddzielny-boot.patch) | `TALKMAN_HILL_FLASH := true` przed warunkiem o tej nazwie w BoardConfig obrazu. Domyślnie budowa używa przypiętej pary DTB v21. Wymaga narzędzi hosta `fdtget` i `fdtput`. |
| [02 vendor](patches/02-vendor-hill-clark.patch) | Flaga budowy pakuje ARM32 `libflash_hill.so`. W `vendor.prop` obrazu Hill właściciel ustawia `persist.camera.talkman.hillflash=1`. Kod domyślnie używa 0. IMX230 wybiera Hill przy pierwszym załadowaniu wrappera po sprawdzeniu węzła Hill. Zmiana właściwości wymaga restartu procesów kamery lub rebootu. Standardowy boot i standardowy vendor są parą do rollbacku. |

## Rejestry, ABI i kalibracja

- **[OWN-PROVEN]** `qccamflash8992.sys` pod `VA 0x40631C–0x406340` (plik `0x571C–0x5740`) odczytuje rejestr 0 spod 8-bitowego adresu `0x60`, a przy braku ID próbuje `0x50`. Binder `0x4063B0–0x4063D8` (plik `0x57B0–0x57D8`) wybiera Hill dla `0x16`. Windows inicjuje `02=C0 03=C0 04=C0 05=19 06=00 07=00 08=06` w `0x409A78–0x409AC4` (plik `0x8E78–0x8EC4`). W `0x409C8C–0x409D82` (plik `0x908C–0x9182`) programuje wyliczane `02/03/04`, `05=19/D9/99`, parametry `06/07` i wybiera `08=E7/07`. Ścieżka dla mocy 0 w `0x409B3C–0x409B46` (plik `0x8F3C–0x8F46`) wysyła `08=03`. [Własna analiza flash2](../../camera-re9-20261204/flash2/HILL.md)
- **[OWN-PROVEN]** `0x40859C` (plik `0x799C`) wybiera ścieżki wyliczania prądów osobno dla kanałów. Jedna używa stanu z `+0x98/+0x9C/+0xA0`, druga czyta też rejestry układu i przelicza wartości. Kod ma wyjątek `0x409BF8–0x409C08` z trzema bajtami `0A` dla konkretnej kombinacji trybów. W `0x409CD0–0x409D14` używa sumy trzech kodów razy 50 do wyboru parametru rejestru 06. Replay DFC dał plik identyczny bajt w bajt z re9. W `06002000.dfc+0x4EE` rekordy to `(1,10,100,80000)/(2,14,100,40000)`, w `FE000700.dfc+0x1B5` to `(1,10,100,70000)/(0,14,0,0)`. Są to ustawienia logiczne z czasem w µs. Z tych danych nie udało się odzyskać jednej pary końcowych kodów Hill, punktu bieli ani proporcji strumieni dla konfiguracji RM-1104. [Disassembly Windows](evidence/windows-hill-disasm.txt) · [Replay](evidence/windows-dfc-replay.json)
- **[OWN-PROVEN]** Windows rozróżnia NVM lampy i profil DCC sensora. `qccamflash8992.sys` pod `VA 0x409F44` (plik `0x9344`) próbuje odczytać NVM funkcją `0x408878` (plik `0x7C78`), wybiera dane zapasowe przez `0x408DEC` przy błędzie i dekoduje przez `0x4089F4`. Replay z podmienionym transportem potwierdził cztery strony po 16 B. Odczyt używa osobnego trybu kontrolera z zapisami przed transmisją. `0x408FD4` (plik `0x83D4`) formatuje nazwę DFC z danych modułu, a `0x409E9C` (plik `0x929C`) ma ścieżkę zapasową do `06002000`. Replay nazwy rozróżnia dwa podstawione identyfikatory. Te próby nie odzyskują NVM konkretnej lampy. [Disassembly NVM](evidence/windows-hill-nvm-disasm.txt) · [Replay NVM](evidence/windows-hill-nvm-replay.txt)
- **[EXTERNAL-ONLY]** Pomiary Himanshu Raja wskazują CCI0, GPIO12, poziomy 2/7 i tryb torch `08=06` z poziomem w bitach `[7:5]` rejestrów `02–04`. Raportuje `E0/19/06` przy świetle i `03` po standby, a także płaską odpowiedź na zmianę samych dolnych bitów w trybie torch. Własny DT i v21 potwierdzają GPIO12 starej latarki, a własny Windows potwierdza rejestry i ID układu. Kodowanie górnych bitów wymaga potwierdzenia na tym telefonie. `a44648b956e`, `b3338725837` i `9332bd6100d` opisano w lokalnym indeksie commitów. [Zestawienie źródeł](../../camera-parity-20261113/full-plan/ZRODLA-ZEWNETRZNE-APARAT-20261204.md) · [Indeks kopii lokalnych](../../camera-community-refs-20261204/README.md)
- **[INFERRED]** Sekwencja próbna stosuje `20/40/E0` w każdym z rejestrów `02–04`, odpowiednio dla latarki 1, LOW 2 i HIGH 7. Dalej zapisuje `05=19 06=00 07=00 08=06`. Tabela INIT biblioteki zachowuje bajty Windows jako dane przekazywane Clarkowi. Kernel rozpoczyna własną sekwencję od `08=03`, zeruje prądy w standby i sprawdza odczyt przed aktywacją. Aktywny readback sprawdza bity prądu latarki, tryb i enable. Wpis `1500` przekazywany przez ABI zachowuje metadane jednego źródła z lokalnej biblioteki Sky i nie steruje prądem Hill. Limity próbne od zbocza GPIO to 20 ms dla ID, 200 ms dla latarki, 500 ms dla LOW i 40 ms dla HIGH, z odstępem 10 s między próbami HIGH. `40 ms` oparto na krótszym z niezerowych czasów w parze DFC. Są to granice eksperymentu wymagające pomiaru, w tym zbieżności z oknem ekspozycji.
- **[OWN-PROVEN]** Clark próbuje własnej kalibracji lampy przez `/sys/devices/w1_bus_master1/w1_master_slaves` i `/pds/camera/ledcal/rear`. Na v21 obie próby kończą się ENOENT (`smoke-v21/logcat.txt:30848–30851`). Bridge AWB wstrzymuje nadpisywanie w fazie flash (`windows_awb_bridge.c`, warunki `s->flash`). W dostępnych danych RM-1104 nie potwierdzono kalibracji lampy ani offsetu konsumenta odpowiednich pól w używanej parze chromatix/AIS. Patch zachowuje bieżącą konfigurację AWB i AEC.
- **[EXTERNAL-ONLY]** Wzmocnienia punktu bieli LED (R, G, B) to `(1.9231, 1.0, 1.6750)`. `aec_flash_flux_ratio = 7.0` to wartość strojenia u dawcy. Opublikowany pomiar fizyczny LOW 2 → HIGH 7 wynosi około `6.33`, liczony z luminancji skorygowanej o ekspozycję. Wyniki są punktami odniesienia do etapu 5, poza aktywną konfiguracją v22 Hill. [Opis strojenia i pomiarów w kodzie społeczności](../../camera-community-refs-20261204/giannoccarol_android_device_msft_cityman/camera-sensors/hill-flash/flash_lib_hill.c)

**Dobór sprzętu.** [OWN-PROVEN] W bieżącej ścieżce sensorowi musi przejść standardowy probe IMX230 (`smoke-v21/dmesg.txt:2371`), a wrapper sprawdza ABI Clarka, nazwę `mot_imx230` i adres `0x20`. DT wiąże Hill wyłącznie z tyłem. Każda próba zapisu wymaga odczytanego ID Hill `0x16`. Rozpoznanie samego kontrolera nie wystarcza do ustalenia rewizji LED ani modułu matrycy. Ten obraz należy testować na RM-1104 z przypiętym DTB v21. Dopuszczenie RM-1105, RM-1118 lub innej rewizji wymaga dopasowania ich DT i własnej próby od etapu 0. Zmiana kalibracji pozostaje zablokowana do odczytu danych konkretnego modułu oraz potwierdzenia wyboru DFC i DCC. Tor v22 GPIO jest bezpiecznym powrotem dla niepasujących urządzeń.

**[OWN-PROVEN] ABI Clarka.** Plik z ROM i jego kopia w drzewie mają SHA-256 `9533f9d8aaa7f858b218710b6afc627b9d77571046e099b019430d2f238be321`. Unicorn wykonuje rzeczywiste funkcje ARM32, rejestrując wywołanie ioctl (`tlit0`) na granicy procesu. Adresy poniżej są VA ELF przed relokacją.

| Miejsce w Clarku | Sprawdzone pole |
|---|---|
| `0x241F4–0x24284` | `libflash_%s.so`, `dlsym("flash_driver_open_lib")` i wywołanie bez argumentów. Osobno wykonano eksport z obu ELF-ów, Sky81296 i Hill. |
| `0x2429C–0x24340` | typ `+0x24`, 8-bitowy adres zapisany w U32 `+0x578`, zasilanie `+0x28`, INIT `+0x584`, po trzy wartości `+0x748` i `+0x760`. Oba ELF-y przekazują `1500,0,0` w pierwszej tablicy. |
| `0x12ACA–0x12B5E` | Dwie części konfiguracji zasilania od `+0/+0x2A8`, rekord o kroku 56 i pola `+0/+4/+8/+12`, liczniki U16 `+0x2A4/+0x54C`. Produkcyjny Hill zwraca pustą konfigurację, bo GPIO należy do jądra. |
| `0x24D1A/0x24D2C/0x24E00` | Zdarzenia 121/122/124 i tabele `+0x5F4/+0x664/+0x6D4`. `0x12A74–0x12AC8` tłumaczy pola tabeli `+0x60/+0x64/+0x68/+0x6C`, a wpisy `+0/+2/+4` z krokiem 8. |
| `sensor_open_lib()` z lokalnego `libmmcamera_mot_imx230_clark.so` | Zwraca `base+0x6008`. `sky81296` jest w 32-bajtowym polu `+0x80`. |
| `libflash_sky81296.so:0x8F6–0x902/0x9D0–0x9FE` | Procedury, które może wywołać Clark przez DT_NEEDED, modyfikują wartości wpisów LOW/HIGH w pamięci. Mieszczą się w ABI. Jądro korzysta wyłącznie z własnych sekwencji. |
| `include/media/msmb_camera.h:57` i `msm_flash_platform_probe` | Grupa 16 i subdev nr 0 z DT. Własny log v21 potwierdza wykrycie tej grupy i subdev przez Clarka. |

Weryfikacja obejmuje aktywne pola i padding wynikający z ich położeń. Rezerwowanych bajtów nie traktuję jako odzyskanego formatu danych. [Test ABI i wyniki](evidence/clark-abi.txt)

## Próba dla Claude

Wgrać zgodną parę boot Hill + vendor Hill z tym samym APK i flash2 01–03 co kontrolny v22 GPIO. Przed pierwszym impulsem skierować lampę w matowy dyfuzor. Rejestrować fotodiodę, zbocze GPIO12 i transakcje CCI0 na wspólnej osi czasu. Do oceny jasności wystarczy 2 kHz na fotodiodzie. Do rozdzielenia zbocza GPIO od zapisu `08=03` potrzeba oscyloskopu lub analizatora z szybszym próbkowaniem i dekodowaniem CCI. Ustalić limit poboru na stanowisku i mieć możliwość odcięcia zasilania. Do prób AE użyć tej samej sceny, pozycji karty, ostrości i APK. Zdjęcia wykonywać wyłącznie w `DCIM/LumiaCameraTest`, pojedynczo.

```bash
adb root
adb wait-for-device
pkg=org.lineageos.lumiacamera
activity="$pkg/net.sourceforge.opencamera.MainActivity"
phone=/sdcard/DCIM/LumiaCameraTest
hill=/sys/devices/virtual/talkman_hill/flash0
variant=hill  # Do próby kontrolnej ustawić gpio przed uruchomieniem bloku.
capture="camera-re10-20261204/hill/capture/$variant"
mkdir -p "$capture"
adb shell getprop ro.product.device
adb shell dumpsys package "$pkg" | rg 'versionCode=|versionName='
props=(persist.camera.talkman.hillflash persist.camera.talkman.winflash
       persist.debug.lumia.flash_guard persist.camera.talkman.flashtrace
       persist.debug.lumia.flash_trace persist.camera.talkman.flashnative
       persist.debug.lumia.flash_fallback persist.camera.talkman.windowsae)
for k in "${props[@]}"; do
  printf '%s\t%s\n' "$k" "$(adb shell getprop "$k" | tr -d '\r')"
done > "$capture/props-before.tsv"
adb shell 'date +%s; cat /proc/uptime' > "$capture/clock-start.txt"
adb shell dmesg > "$capture/dmesg-boot.txt"
adb logcat -b main -b system -b crash -v threadtime -T 1 > "$capture/logcat.txt" &
logger=$!

put() {
  adb shell setprop "$1" "$2" &&
    test "$(adb shell getprop "$1" | tr -d '\r')" = "$2"
}
klog() {
  adb shell dmesg | rg 'TALKMAN_HILL_|msm_cci'
}
stage() {
  adb shell "echo '$1' > '$hill/hill_stage' && cat '$hill/hill_stage'"
}
bench_stop() {
  adb shell am force-stop "$pkg"
  adb shell 'stop cameraserver; stop qcamerasvr'
  adb shell 'getprop init.svc.cameraserver; getprop init.svc.qcamerasvr'
}
```

1. **Boot i ID.** Wynik `getprop ro.product.device` ma być `talkman`. Sprawdzić `TALKMAN_HILL_BOUND master=0 gpio=12 stage=0 group=16` i wpis `mot_imx230 probe succeeded`. W obrazie Hill na GPIO12 ma być wyłącznie właściciel `talkman-hill`, a `/sys/class/leds/led:flash_torch` ma zniknąć. Przed próbką `bench_stop` ma zwrócić dwa razy `stopped`. W osobnej konsoli obserwować `adb shell dmesg -w` i pomiar światła.

   ```bash
   adb shell "ls -l '$hill'; cat '$hill/hill_stage'; cat '$hill/hill_torch'; test ! -e /sys/class/leds/led:flash_torch"
   adb shell 'cat /sys/kernel/debug/gpio' | rg 'talkman-hill|gpio-12'
   bench_stop
   stage 0
   adb shell log -t HillTest ID
   adb shell "echo 1 > '$hill/hill_identify'"
   klog | tail -25
   ```

   Oczekiwane `TALKMAN_HILL_ID master=0 addr=0x60 reg=0 id=0x16 rc=0`, następnie `TALKMAN_HILL_OFF reason=init … gpio=0` i `TALKMAN_HILL_RUN phase=INIT level=0 limit_ms=20 stage=0 rc=0`. W razie NACK lub zera na `0x60` dopuszczalny jest drugi odczyt `0x50`. Na tym etapie nie może być `READBACK` ani programowania rejestrów. Jeżeli odpowiedział tylko `0x50`, przerwać przed etapem 1 i uzgodnić mapowanie adresu dla tej płyty.

2. **Najniższy torch i readback.** Wciąż przy zatrzymanym demonie wykonać tylko jeden impuls, potem sprawdzić ślad. Wywołanie z `echo 1` działa synchronicznie, więc weryfikować czas przebiegu na fotodiodzie.

   ```bash
   stage 1
   adb shell log -t HillTest TORCH1
   adb shell "echo 1 > '$hill/hill_torch' && sleep 1 && cat '$hill/hill_torch'"
   klog | tail -60
   ```

   Wymagane `ID id=0x16`, siedem `READBACK phase=INIT` ze standby `08=03`, siedem `READBACK phase=TORCH`, `RUN phase=TORCH level=1 limit_ms=200 stage=1 rc=0`, `WATCHDOG level=1 gpio=0` i `OFF reason=watchdog`. Odczyt sysfs po sekundzie ma dać 0. W fazie TORCH wymagać `rc=0`, `02–04 & E0 = 20`, `05=19` i `08=06`. Światło powinno pojawić się dopiero po ostatnim zapisie fazy TORCH. Zmierzyć moment zgaszenia względem zbocza GPIO i zapisu OFF. Jeżeli `08` da się odczytać po zboczu GPIO, oczekiwane jest `03`. NACK po odcięciu zasilania interpretować tylko z przebiegiem optycznym. Jeśli światło gaśnie dopiero po zapisie OFF, albo ślad nie rozróżnia obu zdarzeń, zakończyć próbę na poziomie 1. GPIO pozostaje wówczas niezweryfikowane jako awaryjne odcięcie. Po potwierdzeniu watchdog powtórzyć raz `adb shell "echo 1 > '$hill/hill_torch'; echo 0 > '$hill/hill_torch'"` i porównać wcześniejsze zgaszenie z `reason=torch-off`. Torch systemowy w tym obrazie jest krótką próbą do 200 ms. Stan w kafelku może wymagać ręcznego wyłączenia po watchdogu.

3. **Przedbłysk bez HIGH.** Włączyć etap 2. Przy zatrzymanych procesach wykonać jedno `echo 2` do `hill_pulse`. Oczekiwane `RUN phase=LOW level=2 limit_ms=500 stage=2 rc=0`, `02–04 & E0 = 40`, `05=19`, `08=06`, `WATCHDOG level=2 gpio=0` i optyczne zgaszenie przy GPIO. Zachować ślad dla pomiaru strumienia. Po zaliczeniu pomiaru uruchomić aparat. Sesja ma ładować Hill dla ID 0, a nadal pokazywać osobno przednią kamerę bez lampy. W jasnej scenie najpierw sprawdzić start podglądu i zdjęcie w OFF.

   ```bash
   stage 2
   adb shell log -t HillTest BENCH-LOW
   adb shell "echo 2 > '$hill/hill_pulse'"
   klog | tail -50
   # Uruchamiać dalsze polecenia dopiero po ocenie powyższego przebiegu.
   put persist.camera.talkman.hillflash 1
   put persist.camera.talkman.winflash 1
   put persist.debug.lumia.flash_guard 1
   put persist.camera.talkman.flashtrace 1
   put persist.debug.lumia.flash_trace 1
   put persist.camera.talkman.flashnative 0
   put persist.debug.lumia.flash_fallback 0
   put persist.camera.talkman.windowsae 2
   adb shell 'start qcamerasvr; start cameraserver'
   adb shell "test ! -L /sdcard/DCIM && mkdir -p '$phone' && test ! -L '$phone'"
   adb shell am start -W --ei android.intent.extras.CAMERA_FACING 0 -n "$activity"
   adb shell dumpsys media.camera > "$capture/camera-stage2.txt"
   rg -in -A3 'flash.info.available|aeAvailableModes|torch' "$capture/camera-stage2.txt"
   ```

   W UI wybrać tył, tryb zdjęcia 4:3, pojedynczy JPEG, Auto ISO/czas/WB, HDR i FnF wyłączone, lokalizacja `LumiaCameraTest` i SAF wyłączone. Wybrać kolejno OFF w jasnej scenie i ON w ciemnej. Nazwać próbę i wywołać migawkę funkcją poniżej. Ciemna scena to szara karta i kilka kolorowych pól na ok. 1 m przy stałym oświetleniu około 5–10 lx. Jasna scena to ta sama karta przy około 500 lx.

   ```bash
   shot() {
     local id=$1 prefs="/data/data/$pkg/shared_prefs/${pkg}_preferences.xml"
     adb shell "test ! -L /sdcard/DCIM && test -d '$phone' && test ! -L '$phone'" || return 1
     adb shell cat "$prefs" | rg -q '<string name="preference_save_location">LumiaCameraTest</string>' || return 1
     adb shell cat "$prefs" | rg -q '<boolean name="preference_using_saf" value="false"' || return 1
     adb shell dumpsys window | rg -m1 'mCurrentFocus=' | rg -q "$pkg" || return 1
     adb shell "ls -1 '$phone'" | tr -d '\r' | sort > "$capture/$id.before"
     adb shell log -t HillTest "$id-SHUTTER"
     adb shell input keyevent KEYCODE_CAMERA
     sleep 25
     adb shell log -t HillTest "$id-END"
     adb shell "ls -1 '$phone'" | tr -d '\r' | sort > "$capture/$id.after"
     comm -13 "$capture/$id.before" "$capture/$id.after" | tee "$capture/$id.files"
   }
   shot H2-J-OFF
   # Zmienić scenę na ciemną i lampę na ON, odczekać 3 s.
   shot H2-D-ON
   klog | tail -90
   ```

   Wymagane `TALKMAN_HILL_VENDOR flash_name=hill`, `Loading library libflash_hill.so`, `TALKMAN_HILL_ARM stage=2 tables=1`. Przy przedbłysku musi pojawić się `RUN phase=LOW level=2 … rc=0` i słabszy impuls optyczny. `TALKMAN_HILL_BLOCK cfg=4 stage=2` jest oczekiwane tylko jeżeli AEC dojdzie do żądania głównego błysku. Jeżeli AEC nie dochodzi nawet do LOW, zachować ślady i powtórzyć krok na etapie 2 z `flashnative=1`, nadal z fallbackiem 0. Poczekać z etapem 3 do uzyskania poprawnej optycznej próby LOW. Zamknąć APK podczas przedbłysku w osobnej próbie. Sprawdzić `OFF reason=release/request` lub `STOP reason=close/subdev-shutdown` i zgaszenie. Bez aktywnej sesji sprawdzić `adb shell input keyevent KEYCODE_SLEEP`, poczekać na wpis PM suspend i `STOP reason=suspend gpio=0`. Jeżeli PM nie weszło w suspend, oznaczyć próbę jako niewykonaną. Obudzić przez `adb shell input keyevent KEYCODE_WAKEUP`.

4. **Jeden HIGH na stanowisku i para A/B.** Po potwierdzeniu odcięcia GPIO na TORCH i LOW zatrzymać procesy kamery, włączyć etap 3 i wykonać jeden impuls `echo 7` do `hill_pulse`. Sprawdzić `RUN phase=HIGH level=7 limit_ms=40 stage=3 rc=0`, `02–04 & E0 = E0`, `05=19`, `08=06`, `WATCHDOG level=7 gpio=0` i pełne zgaszenie. Przebieg stanowiskowy pozostaje wynikiem pomiarowym także wtedy, gdy później guard AE blokuje still. Po zaliczeniu i odczekaniu co najmniej 15 s otworzyć apk, wybrać ON i wykonać `shot H3-D-ON-01`. Potwierdzić optycznie silniejszy impuls podczas ekspozycji still. Własny znacznik sprzętowy jest niezależny od bitu `FIRED` w metadanych. Dopiero po akceptacji powtórzyć ciemne ON i AUTO po trzy razy pojedynczo, z odstępem co najmniej 15 s, jasne AUTO i OFF po jednym. Na obrazie GPIO powtórzyć te same sceny i właściwości flash2, z `persist.camera.talkman.hillflash=0`. Sprawdzić brak `TALKMAN_HILL_BOUND` i załadowanie `libflash_sky81296.so`. W odrębnych oznakowanych seriach porównać `flashnative=1,fallback=0` i `flashnative=1,fallback=1` przy `windowsae=2` na obu obrazach. Dla wszystkich prób zapisać EV, scenę, temperaturę początkową, czasy i amplitudy impulsów, znaczniki aplikacji/HAL/CCI i nowe nazwy plików.

   ```bash
   bench_stop
   stage 3
   adb shell log -t HillTest BENCH-HIGH
   adb shell "echo 7 > '$hill/hill_pulse'"
   klog | tail -50
   # Dopiero po zaliczeniu i przerwie 15 s.
   adb shell 'start qcamerasvr; start cameraserver'
   adb shell am start -W --ei android.intent.extras.CAMERA_FACING 0 -n "$activity"
   # W UI lampa ON, scena ciemna. Odczekać 3 s.
   shot H3-D-ON-01
   adb shell dmesg > "$capture/dmesg-after.txt"
   adb shell 'date +%s; cat /proc/uptime' > "$capture/clock-end.txt"
   rg 'HillTest|TALKMAN_HILL_|TALKMAN_FLASH_|LUMIA_FLASH_|AIS_LED|ORIGINAL_AEC_ROUTE|libflash_' \
      "$capture/logcat.txt" > "$capture/timeline.txt"
   ```

   Dla v22 GPIO wykonać ponownie blok rejestracji z `variant=gpio`, `bench_stop`, polecenia `put` z etapu 3 z Hill ustawionym na 0, uruchomienie usług i komendy `shot` z prefiksem `G-`. Do wariantów AE użyć tych samych ustawień i nazw scen w obu katalogach. Aby związać poprawę z Hill, przy fallback=0 znaleźć `TALKMAN_FLASH_SUBMIT trigger=1 rc=0`, wynik total dla START, fizyczny LOW, `TALKMAN_FLASH_URGENT ae=5` i odpowiedni `LUMIA_FLASH_RESULT ae=5`, trzy poprawne rosnące klatki, `LUMIA_FLASH_PRECAPTURE_READY`, impuls HIGH podczas ekspozycji, `LUMIA_FLASH_STILL flash=3` i niepusty JPEG. Powrót AE=5 tylko przy innym meteringu lub udany JPEG z fallbackiem to osobne wyniki. START i wynik bez terminowego AIS wskazują problem przed wywołaniem sterownika. Terminowe AIS i LOW ze światłem bez AE=5 kierują do transportu metadanych. [Protokół flash2](../../camera-re9-20261204/flash2/README.md) · [Wspólny harness A/B](../../camera-re7-20261203/abkit/ab_kit.py)

5. **Pomiar dla chromatix/AWB.** W tej samej geometrii i temperaturze użyć neutralnej karty na statywie. W głębokim cieniu wykonać RAW/DNG z wyłączoną lampą oraz trzy pary RAW/DNG+JPEG z forced ON i potwierdzonym fizycznym HIGH, jeśli aktualna ścieżka RAW dostarcza klatkę z impulsem. Zablokować lub zapisać dla każdej klatki czas, ISO i rzeczywisty gain. Na tej samej centralnej plamie policzyć mediany R, Gr, Gb i B z liniowej mozaiki po odjęciu czerni, bez WB i bez renderowania DNG. Odrzucić klatki niedoświetlone, przepalone, z pasami i bez zbieżności impulsu z ekspozycją. Odjąć ambient przeskalowany według ekspozycji i gainu. Kandydat WB to `(średnia Gr/Gb ÷ R, 1, średnia Gr/Gb ÷ B)` z przyrostu od LED. Dla strumienia zmierzyć poziomy plateau LOW i HIGH po odjęciu ambientu i podać `HIGH/LOW` oraz oddzielnie całki po czasie; dla zbyt krótkiego plateau użyć całki podzielonej przez zmierzony czas emisji. Porównać rozrzut i kalibrację z wartościami zewnętrznymi. Zachować pliki w tej samej lokalizacji i zapisać użyty ROI, metadane DNG, odczyt czerni, ślad fotodiody i odczyty rejestrów. Bez klatki od HIGH i potwierdzenia konsumenta ABI nie stosować współczynników w chromatix.

**Przerwanie próby.** Wrócić do etapu 0 przy złym lub niestabilnym ID, błędzie CCI w fazie aktywnej, niezgodnym readbacku, `TALKMAN_HILL_OFF_MISMATCH`, niespodziewanym świetle przy GPIO-only, ponownym impulsie poza żądaniem, przekroczeniu limitu emisji, braku zgaszenia, poborze ponad limit stanowiska, spadku zasilania, wzroście temperatury obudowy o ponad 5°C względem startu serii lub alarmie termicznym. Przerwać także przy jasności albo liczbie aktywnych kanałów spoza oczekiwanego przebiegu. Przy utrzymującym się świetle odciąć zasilanie urządzenia. Dochłodzić przed kolejną próbą. Po `OFF_MISMATCH` sterownik blokuje nowe impulsy do restartu. Powrót do stanu bez emisji i zapis śladu:

```bash
adb shell "echo 0 > '$hill/hill_stage'; echo 0 > '$hill/hill_torch'"
adb shell am force-stop "$pkg"
adb shell 'stop cameraserver; stop qcamerasvr'
adb shell dmesg > "$capture/dmesg-final.txt"
kill "$logger"
```

Pełny rollback to powrót do dopasowanych boot+vendor GPIO, oryginalnych wartości z `props-before.tsv` i reboot. W obrazie Hill właściwość 0 zachowuje nazwę Sky w IMX230, ale sterownik Hill odrzuca jego adres w INIT. Sama właściwość 0 przy boot Hill nie przywraca światła GPIO.

## Weryfikacja offline i zakres integracji

- **[OWN-PROVEN]** Kompilacja ARM32 biblioteki, wrappera i obiektu HAL, kompilacja pojedynczego obiektu jądra aarch64, test sekwencji oraz replay konsumentów i bramki wrappera Clark przeszły. Replay wrappera z faktycznym ELF-em sensora wybiera Hill przy `1`, obecnym backendzie i zgodnym ABI. Przy przypiętym DTB v21 test potwierdza zmianę w węźle lampy powiązanym z tyłem i usunięcie starego właściciela GPIO12. [ARM32](evidence/native-build.txt) · [Clark](evidence/clark-abi.txt) · [Kernel](evidence/kernel-build.txt) · [DTB](evidence/dt-diff.txt)
- **[OWN-PROVEN]** Oba patche przeszły `patch -p1 --dry-run --fuzz=0` względem bieżącego drzewa. W kopiach sprawdzono dwa porządki nałożenia z flash2 01–03 oraz z łatami gainstats, eiswarp 90 i pdaf2 01. Wspólny plik z gainstats i pdaf2 01 to wrapper IMX230, ze zmianami w rozłącznych miejscach. Pozostałe wskazane pending patche nie edytują plików Hill. temp2 03 nadal steruje osobno samplerem temperatury sensora. [Wynik patch](evidence/patch-check.txt) · [Test stosu](evidence/compatibility.txt)
- **[INFERRED]** Do sprawdzenia pozostają zbieżność HIGH z ekspozycją, odcięcie światła przez GPIO12 przy utknięciu CCI i współdzielenie CCI z czujnikami. Sterownik opuszcza pin w hrtimerze niezależnie od blokady CCI i zleca `08=03` w kolejce pracy. **[EXTERNAL-ONLY]** W notatkach hraj9258 lampa w trybie torch świeciła przy obu stanach GPIO. Jeżeli nasz pomiar odtworzy ten wynik, dla HIGH potrzebne będzie niezależne od CCI odcięcie sprzętowe lub zweryfikowany tryb krótkiego impulsu kontrolera. Pozostawić wtedy etap 1 jako granicę próby.

Uruchomienie weryfikacji z katalogu `work`:

```bash
d=camera-re10-20261204/hill
bash "$d/tests/native.sh"
python3 -B "$d/tests/clark_abi.py"
python3 -B "$d/tests/windows_nvm.py"
python3 -B "$d/tests/kernel.py"
bash "$d/tests/dtb.sh"
python3 -B "$d/tests/patches.py"
python3 -B "$d/tests/compatibility.py"
```

## Pochodzenie, licencje i autorzy

Ścieżki w tabeli odpowiadają plikom pod `src/`. Pliki istniejące zachowują nagłówki autorów i warunki licencji z drzewa.

| Plik | Pochodzenie i licencja |
|---|---|
| `BoardConfig.mk` | Konfiguracja urządzenia Talkman z v21. Dopisano flagę osobnej kompilacji. |
| `arch/arm64/boot/Makefile` | Makefile Linux arm64, Will Deacon / ARM Ltd., GPL-2.0. |
| `arch/arm64/boot/dts/mmo/compat/make-talkman-hill-dtb.sh` | Nowy skrypt dla przypiętego DTB v21, GPL-2.0. |
| `sensor/flash/msm_flash.c` | Sterownik CAF z v21, GPL-2.0 z zachowaniem oryginalnego nagłówka. |
| `sensor/flash/msm_flash.h` | Nagłówek CAF z v21, GPL-2.0 z zachowaniem oryginalnego nagłówka. |
| `sensor/flash/talkman_hill.inc` | Nowy backend na bazie lokalnego disassembly Windows i kodu CCI w drzewie, GPL-2.0. |
| `sensor/flash/talkman_hill_regs.h` | Nowa definicja sekwencji z własnej analizy Windows i ustawień poziomów z pomiaru hraj9258. GPL-2.0 dla kopii jądra. |
| `camera/QCamera2/util/QCameraTorch.cpp` | HAL Qualcomm z v21, zachowano oryginalny nagłówek licencyjny. |
| `camera/sensors/hill_flash/Android.mk` | Nowa reguła budowy Android, Apache-2.0. |
| `camera/sensors/hill_flash/hill_flash.c` | Nowa implementacja z ABI własnego Clark ELF oraz własnej analizy Windows. Ustawienia poziomów z pomiaru hraj9258, Apache-2.0 dla nowego kodu. |
| `camera/sensors/imx230_long_exposure/Android.mk` | Reguła budowy wrappera Talkman z v21, zachowano istniejący nagłówek. |
| `camera/sensors/imx230_long_exposure/imx230_longexp_wrapper.c` | Wrapper Talkman z v21, zachowano istniejący nagłówek. |
| `rootdir/etc/init.talkman.rc` | Reguły init z v21, zachowano istniejące nagłówki. |
| `sepolicy/genfs_contexts` | Polityka SELinux Talkman z v21, zachowano istniejące nagłówki. |

Himanshu Raj (`hraj9258/android_device_msft_talkman`) opublikował pomiary poziomów Hill i opis ABI anglera. `giannoccarol/android_device_msft_cityman` dokumentuje przebieg na 950/950 XL oraz odsyła do osobnych zmian `giannoccarol/android_kernel_mmo_msm8994`. Stan lokalnych kopii i ich licencje opisuje indeks. Kod sterownika i ABI Clarka opracowano w tej propozycji. [Kopie lokalne i licencje](../../camera-community-refs-20261204/README.md)
