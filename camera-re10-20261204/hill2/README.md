# Hill flash, etap 2 — Lumia 950 / ROM v22

## Przyczyna i zakres dowodów

- **[OWN-PROVEN]** v21 ładuje `libflash_sky81296.so` dla tylnej kamery. Kernel przekierowuje deklarowany przez Clarka sterownik I²C na triggery DT i używa GPIO12 tak samo dla LOW i HIGH. Własny DTB z boot v21 odpowiada bajt w bajt przypiętemu `talkman-camera-duke.dtb`. Tylny IMX230 wskazuje subdev lampy 0, GPIO12 należy do `/leds/flashlight`. [v21 logcat, w. 30848–30853](../../camera-12l-20261129/smoke-v21/logcat.txt) · [v21 dmesg, w. 2371 i 2621](../../camera-12l-20261129/smoke-v21/dmesg.txt) · [Dowód DTB z etapu 1](../hill/README.md)
- **[OWN-PROVEN]** Na v21 START wystąpił o 08:13:10.957, timeout aplikacji o 08:13:20.958, `AIS_LED: Starting PreFlash` o 08:13:21.047 (wiersze 33096, 34129, 34159). Smoke AUTO nie zapisał JPEG. W próbie v19 bez guarda JPEG się zapisał, ale EXIF Flash=16, czyli FIRED=0. **[INFERRED]** brak osobnych poziomów jest usterką toru lampy. Związek z brakiem terminowego AE=5 i z opóźnieniem AIS trzeba sprawdzić w A/B przy identycznym AE i fallbacku. [v21 smoke](../../camera-12l-20261129/smoke-v21/smoke.md) · [v19](../../camera-12l-20261129/all-fixes-v19-20261203/README.md) · [flash2](../../camera-re9-20261204/flash2/README.md)
- **[EXTERNAL-ONLY]** Hraj9258 zmierzył Hill na 950, w tym działanie torch przy obu stanach GPIO12 i wyraźnie późniejszą ekspozycję niż ioctl HIGH. Giannoccarol wprowadził w cityman DT dwa węzły z tym samym GPIO12, osobno dla subdev 16 i dla latarki. Na naszym RM-1104 potrzebny jest wspólny pomiar fotodiody, CCI i GPIO12. [Indeks źródeł lokalnych](../../camera-community-refs-20261204/README.md) · [Zestawienie wiedzy](../../camera-parity-20261113/full-plan/ZRODLA-ZEWNETRZNE-APARAT-20261204.md)

## Co weszło z GPL-2.0

| Obszar | Etap 1 i źródła społeczności | Hill2 |
|---|---|---|
| Identyfikacja | Etap 1 podnosił GPIO przed odczytem i zatrzymywał się na innym niezerowym ID przy `0x60`. `b3338725837` wprowadza sprawdzenie ID przed zapisem i zachowuje sesję kamery. | Adaptacja zasady z `b3338725837`. Rejestr 0 odczytywany przy GPIO12=0 przed każdym pulsem. Drugi SID sprawdzany po NACK, zerze lub niezgodnym ID na pierwszym. Wymagane ID `0x16`. Akceptacja obu SID nie oznacza akceptacji innego układu. Po dwóch nieudanych odczytach na etapie 0 działa tor GPIO. Utrata ID podczas uzbrojonej próby blokuje zapis i wymaga powrotu do 0 przed kolejną sesją. |
| GPIO i latarka | `bb9466cbe5d` ma latarkę przez klasę LED w osobnym `hill.c`, z osobnym stanem CCI. `9332bd6100d` łączy ją z torem kamery na tym samym pinie. | Zachowany jeden właściciel w `msm_flash`. Z kodu GPL zaczerpnięto klasę LED jako mechanizm toru awaryjnego. Stage 0 używa ścieżki CAF/triggery i starej nazwy `led:flash_torch`. Na stage 1–3 callback LED nie zmienia pinu. HAL używa ograniczonego `hill_torch` dopiero przy `hill_ready=1`. |
| Watchdog i OFF | U dawcy delayed work i mutex, limit HIGH 1500 ms, opcjonalne powtarzanie. Etap 1 ma hrtimer oraz OFF w kolejce. | Hrtimer opuszcza pin bez mutexu. OFF/RELEASE, błąd programu, close, shutdown i suspend opuszczają pin i, po zapisie do zweryfikowanego układu, próbują `08=03` z readbackiem. Błąd OFF albo zwolnienia CCI daje `TALKMAN_HILL_OFF_FAULT` i blokadę do rebootu. Kolejka z OFF nadal potrzebuje działającego CCI. Na wariancie Hill zawieszenie gasi też latarkę awaryjną. |
| Budżet | `bb9466cbe5d` adaptuje upływający budżet Windows, lecz odmowa może pozostawić pojedynczy strob. Etap 1 ogranicza odstęp tylko po HIGH. | Zaadaptowano `msm_flash_load_charge()` na stan per urządzenie. 800 ms budżetu, 1600 ms kary po odmowie. Rozliczana jest pełna rezerwacja dla każdego trybu, także jeśli próba włączenia po rezerwacji się nie uda. Upływ rozliczany od końca rezerwacji. Odmowa blokuje aktywację w całości. Zachowano przerwę 10 s po próbie HIGH i granice 200/500/40 ms od zbocza GPIO. To limit czasu, bez pomiaru temperatury diod. |
| Prąd i synchronizacja | Dawca ma poziomy 2/7 oraz alternatywną sekwencję strob z precharge, wartościami `0x10`, `0x5E` i powtórkami. Etap 1 kompilował 2/7. | LOW i HIGH nie mają domyślnego kodu prądu. Operator ustala dwa kody stanowiskowe w `hill_levels` na stage 0, od 0 do 7, ze wzrostem LOW→HIGH. Kod 0 blokuje odpowiedni etap. Jedyny domyślny impuls diagnostyczny TORCH to minimalny niezerowy kod 1. Stage 3 nadal jest próbą ograniczonego TORCH używanego jako HIGH. |

**[OWN-PROVEN]** W `qccamflash8992.sys` funkcja od VA `0x406B1C` (plik `0x5F1C`) odejmuje upływ czasu i czyści latch w `0x406B58–0x406B84`. Skala `0x2710` jest w `0x406BB2`, literały `8000000` i `16000000` są przy `0x406C8C` i `0x406C80` (plik `0x608C`, `0x6080`). Windows porównuje load z limitem zależnym od argumentu i zna osobną blokadę temperaturową. Adaptacja celowo odmawia przed przekroczeniem 800 ms, po czym czeka do wyzerowania obciążenia wraz z karą. [Disassembly](evidence/windows-heat-disasm.txt) · [Status Hill w Windows](../../camera-re9-20261204/flash2/evidence/hill-registers.txt)

### Bajty rejestrów i kalibracja

| Pozycja | Własny Windows | Hill2 |
|---|---|---|
| ID | **[OWN-PROVEN]** `0x40631C–0x406340` (plik `0x571C–0x5740`), odczyt `00` pod 8-bit `60`, alternatywnie `50`, przy braku ID. Binder `0x4063B0–0x4063D8` potwierdza `16`. | SID `30` i `28`. Drugi odczyt również po innym niezerowym ID. |
| INIT | **[OWN-PROVEN]** `0x409A78–0x409AC4` (plik `0x8E78–0x8EC4`), `02=C0 03=C0 04=C0 05=19 06=00 07=00 08=06`. | Biblioteka zachowuje te dane ABI. Kernel najpierw daje `08=03`, zeruje `02–04` i ustawia `05=19 06=00 07=00`, przed zboczem GPIO. |
| OFF | **[OWN-PROVEN]** `0x409B3C–0x409B46` (plik `0x8F3C–0x8F46`), `08=03` dla mocy 0. | `08=03` i odczyt. Sekwencja cityman z dodatkowym `05=04` pozostała poza tą próbą. |
| LOW/HIGH | **[OWN-PROVEN]** `0x409C36–0x409D82` (plik `0x9036–0x9182`), opcjonalnie `1E/1F/20` z kodu razy 5, wyliczone `02/03/04`, `05=19/D9/99`, wyliczone `06/07`, końcowe `08=E7/07`. `0x40859C` wyprowadza osobne kody kanałów. | **[EXTERNAL-ONLY]** bity 7:5 `02–04` kodują jasność TORCH według pomiarów dawcy. **[INFERRED]** próbka używa na każdym kanale `kod << 5`, `05=19 06=00 07=00 08=06`. Jest to odtwarzalna próba TORCH. Różni się od natywnej sekwencji błysku Windows. |
| Zasilanie i timing | **[OWN-PROVEN]** DFC `06002000.dfc+0x4EE`: `(1,10,100,80000)/(2,14,100,40000)`, `FE000700.dfc+0x1B5`: `(1,10,100,70000)/(0,14,0,0)`. Są to ustawienia logiczne z czasami w µs. | **[INFERRED]** 40 ms to eksperymentalna granica HIGH, zainspirowana krótszym z niezerowych czasów pary DFC. Ani droop `5E` dawcy, ani domniemane auto-OFF układu, ani okno ekspozycji nie są zweryfikowane dla tego toru. |

[Mapa i pliki dowodowe re9](../../camera-re9-20261204/flash2/HILL.md) · [Własny replay DFC](evidence/nvm.txt) · [Dane DFC](evidence/windows-dfc-replay.json)

**[OWN-PROVEN]** Windows rozróżnia NVM lampy i identyfikację modułu do wyboru DFC. Replay wejścia `0x408878` (plik `0x7C78`) potwierdza cztery strony po 16 B i zapisy sterujące przed odczytem. Replay `0x408FD4` (plik `0x83D4`) daje różne nazwy DFC po zmianie bajtów identyfikatora. Clark w v21 szuka kalibracji flash przez magistralę w1 i `/pds/camera/ledcal/rear`, obie kończą się ENOENT. Dane nie dają zweryfikowanej rewizji LED i mapy prądu/NVM dla naszego egzemplarza. Patch zachowuje istniejący dobór sensor library/DCC Clarka (sprawdzenie IMX230 i ABI), bez zastępowania kalibracji dawcy. RM-1105, RM-1118 i inne rewizje dostają domyślny tor swojego bootu. Próba Hill wymaga DT tej płyty, pozytywnego ID, sprawdzenia modułu oraz per-unit pomiaru od poziomu 1 przed ustawieniem kodów próbnych. Na cityman zachowano binarny DTB z konfiguracji bazowej. Płyta, na której CCI odpowiada dopiero po podniesieniu GPIO12, pozostaje w trybie GPIO. [Disassembly i replay NVM etapu 1](../hill/evidence/windows-hill-nvm-disasm.txt) · [v21 logcat, w. 30848–30853](../../camera-12l-20261129/smoke-v21/logcat.txt)

### ABI Clarka

**[OWN-PROVEN]** Zachowana lokalna `libflash_hill.so` z etapu 1. Replay kopii Clarka tożsamej z v21 weryfikuje ładowanie w `0x241F4–0x24284`, typ przy `+0x24`, adres przy `+0x578`, zasilanie przy `+0x28`, INIT przy `+0x584`, tablice `+0x748/+0x760` i OFF/LOW/HIGH `+0x5F4/+0x664/+0x6D4` dla zdarzeń 121/122/124. Otworzyłem także skompilowany ELF hraj9258 w Unicorn. Jego układ pasuje do tych offsetów, lecz ma jeden rekord sterujący GPIO w każdej części zasilania oraz `1000/1280` dla każdego z trzech kanałów. W naszej bibliotece konfiguracja zasilania jest pusta, a `1500,0,0` odpowiada metadanym referencyjnej Sky z Clarka. Pole adresu w ABI jest deklaracją, rzeczywisty SID pochodzi z odczytu ID wyłącznie w jądrze. Jądro w torze Hill używa lokalnej sekwencji i nie wykonuje tablic ani zasilania przesłanego z userspace. [Replay ELF i ioctl](evidence/clark-abi.txt) · [Szczegóły ABI](../hill/README.md)

## Nałożenie i włączenie

1. Na v21 nałożyć `hill/01` i `hill/02`, potem oba patche Hill2. Na stosie v22 procedura jest taka sama dla `hill/01`. Dla `hill/02` zastąpić dwa hunki wrappera i Android.mk gotowym rebase `hill-02-wrapper-mk-po-stosie.patch`, potem nałożyć oba Hill2. [Integracja v22](../../android-19-port/v22-integracja/README.md)
2. [01 kernel i DT — oddzielny boot](patches/01-kernel-dt-hill2-oddzielny-boot.patch). Ustawić `TALKMAN_HILL_FLASH := true` **przed** warunkiem o tej nazwie w `BoardConfig.mk`. Pod `TALKMAN_COMPAT_DTBS=1` wybierze to przerobiony Talkman DTB. Węzeł `/soc/qcom,camera-flash` ma `compatible = "mmo,talkman-hill-flash"`, CCI0 i GPIO12. Tę płytę wybiera osobny boot.
3. [02 vendor — gotowość i fallback](patches/02-vendor-hill2-gotowosc.patch). W vendor.prop testowego v22 ustawić `persist.camera.talkman.hillflash=1`. Domyślne `0` wybiera GPIO i rozbraja staged Hill przez `init.talkman.rc`. Włączenie przez init otwiera próbę ID, pozostawiając stage 0 i tor v21. Po zgodnym ID oraz świadomym przejściu do stage 1+ `hill_ready` przyjmuje 1. Po zmianie etapu routingu zrestartować procesy kamery, bo Clark wybiera nazwę raz na załadowanie biblioteki.
4. Zestaw przetestowano z gainstats, pdaf2, pdafall, temp2 02/03 i modes. Współdzielony plik vendor to `imx230_longexp_wrapper.c`. Pdafall i modes wymagają wskazanego rebase pierwszego etapu. Kernel Hill2 nie dzieli pliku z ich patchami ani z temp2. temp2/03 nadal usuwa włączenie samplera jądra. Pozostałe wskazane patche re8/re9 mają rozłączne pliki. [Wynik stosu](evidence/patch-stack.txt)

## Próba dla Claude

Wgrać zgodną parę boot+vendor v22 Hill2. Kontrola to v22 GPIO z tym samym APK i flash2 01–03. Rejestrować GPIO12, CCI0 i fotodiodę na wspólnej osi. Dodać prąd zasilania oraz temperaturę obudowy przed i po każdej serii. Skierować lampę w matowy dyfuzor, ustawić limit zasilacza i zapewnić odcięcie zasilania. Do kształtu impulsu co najmniej 2 kHz dla fotodiody, a do rozróżnienia GPIO i `08=03` szybki przebieg zsynchronizowany z dekoderem CCI. Limity programowe liczy się od zbocza GPIO. Zdjęcia wyłącznie w `DCIM/LumiaCameraTest`.

~~~bash
adb root
adb wait-for-device
pkg=org.lineageos.lumiacamera
activity="$pkg/net.sourceforge.opencamera.MainActivity"
phone=/sdcard/DCIM/LumiaCameraTest
hill=/sys/devices/virtual/talkman_hill/flash0
run=camera-re10-20261204/hill2/capture/hill2
mkdir -p "$run"
adb shell getprop ro.product.device
adb shell getprop ro.product.model
adb shell dumpsys package "$pkg" | rg 'versionCode=|versionName='
props=(persist.camera.talkman.hillflash persist.camera.talkman.winflash
       persist.debug.lumia.flash_guard persist.camera.talkman.flashtrace
       persist.debug.lumia.flash_trace persist.camera.talkman.flashnative
       persist.debug.lumia.flash_fallback persist.camera.talkman.windowsae)
for k in "${props[@]}"; do
  printf '%s\t%s\n' "$k" "$(adb shell getprop "$k" | tr -d '\r')"
done > "$run/props-before.tsv"
adb shell 'date +%s; cat /proc/uptime' > "$run/clock-start.txt"
adb shell dmesg > "$run/dmesg-boot.txt"
adb logcat -b main -b system -b crash -v threadtime -T 1 > "$run/logcat.txt" &
logger=$!
put() {
  adb shell setprop "$1" "$2" &&
    test "$(adb shell getprop "$1" | tr -d '\r')" = "$2"
}
klog() { adb shell dmesg | rg 'TALKMAN_HILL_|msm_cci|PM: suspend' ; }
stage() { adb shell "echo '$1' > '$hill/hill_stage' && cat '$hill/hill_stage'" ; }
bench_stop() {
  adb shell am force-stop "$pkg"
  adb shell 'stop cameraserver; stop qcamerasvr'
  adb shell 'getprop init.svc.cameraserver; getprop init.svc.qcamerasvr'
}
camera_start() {
  adb shell 'start qcamerasvr; start cameraserver'
  adb shell am start -W --ei android.intent.extras.CAMERA_FACING 0 -n "$activity"
}
~~~

1. **Boot i tor GPIO.** Wymagane `talkman`, `mot_imx230 probe succeeded`, `TALKMAN_HILL_BOUND master=0 gpio=12 stage=0 group=16 fallback=gpio`. W sysfs oczekiwane `hill_ready=0` i klasa `led:flash_torch` podpięta do tego samego sterownika. W debugfs wymagać jednego właściciela GPIO12. Przy property 0 wykonać jeden test on/off kafelka przy zgaszonej aplikacji. Wymagać światła przy zmianie GPIO oraz zera transakcji z rejestrami Hill.

   ~~~bash
   adb shell "cat '$hill/hill_enable' '$hill/hill_stage' '$hill/hill_ready'"
   adb shell 'readlink -f /sys/class/leds/led:flash_torch; cat /sys/kernel/debug/gpio' |
       rg 'flash_torch|talkman-hill|gpio-12'
   put persist.camera.talkman.hillflash 0
   adb shell "cat '$hill/hill_enable' '$hill/hill_stage' '$hill/hill_ready'"
   adb shell log -t HillTest LEGACY-TILE
   # Włączyć i wyłączyć kafelek. Potwierdzić zgaszenie.
   ~~~

2. **ID bez impulsu.** `bench_stop` ma zwrócić dwa razy `stopped`. Po włączeniu prop oraz odczycie `hill_enable=1` wykonać jedną próbę. GPIO12 cały czas nisko, zero światła i zapisów do rejestrów układu. Oczekiwane `TALKMAN_HILL_ID master=0 addr=0x60 reg=0 id=0x16 rc=0` albo odpowiedni wpis `0x50` po niezgodnym wyniku `0x60`. Sukces daje `RUN phase=INIT level=0 limit_ms=0 stage=0 rc=0 current=0`. Po dwóch chybieniach wymagać `TALKMAN_HILL_FALLBACK reason=id gpio-only=1`, odmowy `stage 1` i sprawnego podglądu GPIO po restarcie usług. Zakończyć wtedy test Hill. Jeżeli odpowiedział `0x50`, przed etapem 1 potwierdzić na analizatorze SID 0x28 i przypisanie do lampy.

   ~~~bash
   bench_stop
   put persist.camera.talkman.hillflash 1
   test "$(adb shell cat "$hill/hill_enable" | tr -d '\r')" = 1
   stage 0
   adb shell log -t HillTest ID
   adb shell "echo 1 > '$hill/hill_identify'"
   klog | tail -35
   ~~~

3. **Minimum i odcięcie.** Przy usługach zatrzymanych wykonać jeden TORCH. Oczekiwane `READBACK phase=INIT ... reg=08 sent=03 value=03 rc=0` przed zboczem GPIO, `02–04 & E0=20`, `05=19`, `06=00`, `07=00`, `08=06` w TORCH, `RUN phase=TORCH level=1 limit_ms=200 stage=1 rc=0 current=1`, `WATCHDOG level=1 gpio=0`, `OFF reason=watchdog` z poprawnym readbackiem `08=03`. Światło ma pojawić się po aktywnym zapisie i zgasnąć natychmiast po zboczu GPIO, przed zapisem OFF. Jeśli gaśnie dopiero po zapisie, pali się już przed aktywacją lub nie da się rozdzielić zdarzeń, zakończyć etap. Po zaliczeniu odczekać 3 s, wykonać pojedynczy TORCH i natychmiastowy OFF. Wymagać `OFF reason=torch-off`. Osobno po odpoczynku wykonać suspend w trakcie poziomu 1 i zebrać rzeczywiste `PM: suspend` oraz `STOP reason=suspend gpio=0`. Po wznowieniu światło ma pozostać zgaszone.

   ~~~bash
   stage 1
   adb shell log -t HillTest TORCH1-WATCHDOG
   adb shell "echo 1 > '$hill/hill_torch'; sleep 1; cat '$hill/hill_torch'"
   klog | tail -45
   # Po ocenie przebiegu i przerwie 3 s:
   adb shell log -t HillTest TORCH1-OFF
   adb shell "echo 1 > '$hill/hill_torch' && echo 0 > '$hill/hill_torch'"
   # Po przerwie, z pomiarem optycznym:
   adb shell "echo 1 > '$hill/hill_torch' && input keyevent KEYCODE_SLEEP"
   klog | tail -45
   adb shell input keyevent KEYCODE_WAKEUP
   ~~~

4. **LOW i budżet.** Po zaliczeniu odcięcia wybrać kod próbny LOW. 2 pochodzi z pomiaru dawcy. Zacząć z HIGH=0. Wymagać `RUN phase=LOW level=2 limit_ms=500 stage=2 rc=0 current=<low>`, `02–04 & E0 = low << 5`, `WATCHDOG` i zgaszenia na zboczu GPIO. Dopiero po zaliczeniu powtórzyć po 3 s dwa natychmiastowe LOW. Pierwsze rezerwuje 500 ms, drugie ma dać `TALKMAN_HILL_COOLDOWN`, `rc=-11` i zero drugiego impulsu. Czekać co najmniej 3 s przed następną próbą.

   ~~~bash
   low=2
   stage 0
   adb shell "echo '$low 0' > '$hill/hill_levels'"
   stage 1
   stage 2
   adb shell log -t HillTest BENCH-LOW
   adb shell "echo 2 > '$hill/hill_pulse'"
   klog | tail -50
   # Dopiero po sprawdzeniu optycznym i 3 s przerwy:
   adb shell log -t HillTest BUDGET
   adb shell "echo 2 > '$hill/hill_pulse'; echo 2 > '$hill/hill_pulse'"
   ~~~

5. **AE bez HIGH.** Tylna kamera, 4:3, pojedynczy JPEG, Auto ISO/czas/WB, bez HDR/FnF, katalog `LumiaCameraTest` i SAF wyłączone. Szara karta z polami barwnymi na statywie ok. 1 m. Jasna scena ok. 500 lx w OFF, potem ta sama scena w 5–10 lx w ON. Dla ON wymagać `TALKMAN_HILL_VENDOR flash_name=hill`, ładowania `libflash_hill.so`, `TALKMAN_HILL_ARM stage=2 tables=1` i optycznego LOW. `BLOCK cfg=4 stage=2` jest oczekiwane, jeśli dotrze żądanie HIGH. W osobnej próbie zamknąć apk w trakcie LOW. Wymagać `OFF reason=release/request` lub `STOP reason=close/subdev-shutdown` i zgaszenia. Jeśli LOW brak, powtórzyć stage 2 z `flashnative=1` i fallback 0.

   ~~~bash
   put persist.camera.talkman.winflash 1
   put persist.debug.lumia.flash_guard 1
   put persist.camera.talkman.flashtrace 1
   put persist.debug.lumia.flash_trace 1
   put persist.camera.talkman.flashnative 0
   put persist.debug.lumia.flash_fallback 0
   put persist.camera.talkman.windowsae 2
   adb shell "test ! -L /sdcard/DCIM && mkdir -p '$phone' && test ! -L '$phone'"
   test "$(adb shell cat "$hill/hill_ready" | tr -d '\r')" = 1
   camera_start
   adb shell dumpsys media.camera > "$run/camera-stage2.txt"
   shot() {
     local id=$1 prefs="/data/data/$pkg/shared_prefs/${pkg}_preferences.xml"
     adb shell "test ! -L /sdcard/DCIM && test -d '$phone' && test ! -L '$phone'" || return 1
     adb shell cat "$prefs" | rg -q '<string name="preference_save_location">LumiaCameraTest</string>' || return 1
     adb shell cat "$prefs" | rg -q '<boolean name="preference_using_saf" value="false"' || return 1
     adb shell dumpsys window | rg -m1 'mCurrentFocus=' | rg -q "$pkg" || return 1
     adb shell "ls -1 '$phone'" | tr -d '\r' | sort > "$run/$id.before"
     adb shell log -t HillTest "$id-SHUTTER"
     adb shell input keyevent KEYCODE_CAMERA
     sleep 25
     adb shell log -t HillTest "$id-END"
     adb shell "ls -1 '$phone'" | tr -d '\r' | sort > "$run/$id.after"
     comm -13 "$run/$id.before" "$run/$id.after" | tee "$run/$id.files"
   }
   shot H2-J-OFF
   # W UI lampa ON, scena ciemna. Odczekać 3 s.
   shot H2-D-ON
   ~~~

6. **Jeden HIGH i para A/B.** Dopiero przy zaliczonym odcięciu TORCH i LOW zatrzymać usługi. Na stage 0 podać wybrany kod HIGH wyższy od LOW. Użyć jednego stanowiskowego impulsu, potem ocenić `RUN phase=HIGH level=7 limit_ms=40 stage=3 rc=0 current=<high>`, oczekiwane bity `high << 5`, `05=19`, `08=06`, `WATCHDOG level=7 gpio=0`, bez drugiego impulsu. Po poprawnym przebiegu odczekać 15 s i wykonać pojedyncze ciemne ON. Wymagać silniejszego optycznego impulsu podczas ekspozycji. Zapisać czasy GPIO/CCI/fotodiody, trigger, SOF, czas ekspozycji, ewentualny jasny pas na JPEG. Gdy impuls nie pokrywa ekspozycji, zachować ślady i zakończyć test HIGH.

   ~~~bash
   bench_stop
   high=7   # Kod dawcy. Tylko po zatwierdzeniu obciążenia dla egzemplarza.
   stage 0
   adb shell "echo '$low $high' > '$hill/hill_levels'"
   stage 1
   stage 2
   stage 3
   adb shell log -t HillTest BENCH-HIGH
   adb shell "echo 7 > '$hill/hill_pulse'"
   klog | tail -55
   # Po ocenie i przerwie 15 s:
   camera_start
   # W UI lampa ON, scena ciemna. Odczekać 3 s.
   shot H3-D-ON-01
   ~~~

   Po zaliczeniu porównać ciemne ON i AUTO po 3 razy, jasne AUTO i OFF po 1, odstęp min. 15 s. Powtórzyć je na parze v22 GPIO z `hillflash=0`, osobnym katalogiem `capture/gpio` i prefiksem `G-`. Zachować ten sam APK i ustawienia flash2. Dla obu wariantów wykonać osobno serie `flashnative=1,flash_fallback=0` i `flashnative=1,flash_fallback=1` przy `windowsae=2`. Kontrolny restart usług z property 0 na boot Hill2 ma dać `hill_enable=0`, `hill_stage=0`, `hill_ready=0`, ładowanie Sky i działanie GPIO. [Harness A/B](../../camera-re7-20261203/abkit/ab_kit.py) · [Znaczniki i sceny flash2](../../camera-re9-20261204/flash2/README.md)

   ~~~bash
   adb shell dmesg > "$run/dmesg-after.txt"
   adb shell 'date +%s; cat /proc/uptime' > "$run/clock-end.txt"
   rg 'HillTest|TALKMAN_HILL_|TALKMAN_FLASH_|LUMIA_FLASH_|AIS_LED|ORIGINAL_AEC_ROUTE|libflash_'        "$run/logcat.txt" > "$run/timeline.txt"
   ~~~

**Rozstrzygnięcie AE.** Przy fallback=0 znaleźć `TALKMAN_FLASH_SUBMIT trigger=1 rc=0`, wynik START, fizyczny LOW, `TALKMAN_FLASH_URGENT ae=5` i `LUMIA_FLASH_RESULT ae=5`, trzy kolejne poprawne klatki, `LUMIA_FLASH_PRECAPTURE_READY`, impuls HIGH podczas ekspozycji, `LUMIA_FLASH_STILL flash=3` i niepusty JPEG. START bez terminowego AIS wskazuje ścieżkę przed sterownikiem. Terminowy AIS i fizyczny LOW bez propagacji AE=5 kierują do transportu metadanych. Zapis JPEG tylko z fallbackiem i bit FIRED są osobnymi metrykami. Po potwierdzeniu HIGH można zebrać RAW/DNG+JPEG z neutralną kartą, ambient i co najmniej trzy forced ON. Obliczyć przyrost liniowych median CFA po odjęciu czerni i ambientu przeskalowanego ekspozycją, odrzucić saturację i pasy. Z fotodiody podać osobno stosunek plateau HIGH/LOW i całki. [Protokół koloru](../hill/README.md)

**Przerwanie i rollback.** Przerwać przy błędzie OFF, niezgaszeniu, złym readbacku, impulsie poza żądaniem, poborze ponad limit, spadku zasilania lub wzroście obudowy o ponad 5°C względem startu serii. Przy utrzymującym się świetle odciąć zasilanie. Zapisać ślad. Żadnych dalszych impulsów po `TALKMAN_HILL_OFF_FAULT`. Powrót do porównania bazowego to pasujący boot+vendor GPIO, przywrócenie właściwości z `props-before.tsv` i reboot.

~~~bash
put persist.camera.talkman.hillflash 0
adb shell "cat '$hill/hill_enable' '$hill/hill_stage' '$hill/hill_ready'"
bench_stop
adb shell dmesg > "$run/dmesg-final.txt"
kill "$logger"
~~~

## Weryfikacja offline

~~~bash
d=camera-re10-20261204/hill2
export PYTHONPATH="$PWD/windows-rear-camera-20261030/pythonlib"
bash "$d/tests/native.sh"
bash "$d/tests/runtime.sh"
python3 -B "$d/tests/clark_abi.py"
python3 -B "$d/tests/windows_nvm.py"
python3 -B "$d/tests/windows_heat.py"
python3 -B "$d/tests/kernel.py"
bash "$d/tests/dtb.sh"
python3 -B "$d/tests/patch_stack.py"
~~~

**[OWN-PROVEN]** Zweryfikowane aarch64 `msm_flash.o` z oryginalnymi flagami kompilacji, ARM32 libflash/otoczka/HAL, testy sekwencji i wywołań Clarka, DTB i oba stosy z `patch -p1 --dry-run --fuzz=0`. Test hosta wykonuje kod Hill z podstawionymi granicami CCI, GPIO i czasu. Obejmuje oba adresy, odrzucenie obcego ID, brak zapisu przed ID, legacy GPIO, watchdog, fail-closed OFF, budżet, kody per unit, odmowę uzbrojenia i INIT/OFF przez ABI. Test hosta HAL obejmuje domyślną właściwość, brak gotowego backendu, Hill on/off i odmowę przy niedostępnym Hill. Materiały w `android-19/out/` były wejściem tylko do odczytu. [Obiekt jądra](evidence/kernel.txt) · [Testy ARM32 i HAL](evidence/native.txt) · [Stan Hill](evidence/runtime.txt) · [DTB](evidence/dtb.txt) · [Stosy](evidence/patch-stack.txt)

**[INFERRED]** Do pomiaru na telefonie pozostają samodzielna skuteczność GPIO12 jako odcięcia, czas OFF przez CCI przy usterce, zachowanie SELinux i własność linii po boot, timing HIGH względem ekspozycji oraz związek z timeoutem AE. Rzeczywisty prąd i temperatura diod nie są wyprowadzone z budżetu czasowego. Stage 1 pozostaje granicą testu do potwierdzenia optycznego odcięcia. Produkcyjne kody błysku per sztuka wymagają odzyskania NVM i interpretacji przez własny profil DFC/DCC.

## Pochodzenie, licencje i autorzy

| Plik delty (pod `src/`) | Pochodzenie i licencja |
|---|---|
| `Documentation/arm64/talkman-credits.txt` | Nowy wpis w dokumentacji jądra, wzór wpisów Lorenzo Giannoccaro z `9332bd6100d` i `3efa8fbada4`. GPL-2.0. |
| `arch/arm64/boot/dts/mmo/compat/make-talkman-hill-dtb.sh` | Skrypt etap 1 oparty na własnym v21 DTB, GPL-2.0, zachowany nagłówek. |
| `sensor/flash/msm_flash.c` | Qualcomm CAF / The Linux Foundation, lokalny port Talkman i etap 1. GPL-2.0, zachowany nagłówek. |
| `sensor/flash/talkman_hill.inc` | Etap 1 i adaptacja GPL-2.0. Himanshu Raj (`hraj9258/android_kernel_mmo_msm8994`, `bb9466cbe5d`) za budżet, timeout i latarkę przez klasę LED. Lorenzo Giannoccaro (`giannoccarol/android_kernel_mmo_msm8994`, `b3338725837`) za sprawdzanie ID i kontynuację sesji podglądu. Kredyty w nagłówku i dokumentacji jądra. |
| `sensor/flash/talkman_hill_regs.h` | Etap 1, własne disassembly Windows i kodowanie TORCH udokumentowane przez Himanshu Raja. GPL-2.0, zachowany nagłówek. |
| `camera/QCamera2/util/QCameraTorch.cpp` | Kod archienz, zachowana licencja BSD-2-Clause z nagłówka. |
| `camera/sensors/imx230_long_exposure/imx230_longexp_wrapper.c` | Wrapper Talkman, etap 1 i integracja Claude. Istniejący nagłówek, bez dodatkowej deklaracji licencji w pliku źródłowym. |
| `rootdir/etc/init.talkman.rc` | Własna konfiguracja Talkman z v21 i etapu 1, istniejące nagłówki zachowane. |

Kopie wspierające testy mają pochodzenie z etapu 1 (`msm_flash.h` GPL-2.0, `hill_flash.c` Apache-2.0) albo z istniejącej poprawki modes (`winmodes.c`, `winmodes_policy.h`). Userspace hraj9258 sprawdzono w porównaniu offline. Źródła Windows i kopie binariów użyte przez harness pozostają lokalne. [Indeks kopii lokalnych](../../camera-community-refs-20261204/README.md) · [Kredyty jądra](src/android-19/kernel/mmo/msm8994/Documentation/arm64/talkman-credits.txt)
