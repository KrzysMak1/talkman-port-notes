# Auto-flash w ROM v22

Aparat v21 porzuca zdjęcie przed wysłaniem żądania still. AIS uruchomił programowy przedbłysk już po timeoutcie. Pakiet v22 zawiera diagnostykę, możliwość utrzymania jednego toru AE w Auto/On oraz warunkowe wysłanie natywnego still w Aparacie 9657. Fizyczne impulsy i zapis w uszkodzonym scenariuszu v21 wymagają poniższej próby na telefonie.

## PROVEN — przyczyna braku pliku

- v21, `smoke-v21/logcat.txt:33096,34129`: START o 08:13:10.957, timeout o 08:13:20.958. `smoke.md` potwierdza brak JPEG. Aplikacja zeruje callback zdjęcia w `abortLumiaPrecapture()`, zanim wyśle still. Warunek guard wymaga wyniku samego START, co najmniej jednego PRECAPTURE i potem trzech rosnących numerów klatek z poprawnym AE. Dotychczasowy log agregował wszystkie te warunki w jeden timeout.
- v21, ten sam log `32781–33042,34159–34305`: AF asystowany LED ukończył się o 08:13:10.677. AIS rozpoczął programowy przedbłysk o 08:13:21.047, ok. 90 ms po timeoutcie. Sekwencja obejmowała statystyki przy włączonej i zgaszonej diodzie, `PreFlash Done!`, a potem `Starting Strobe`. To zdarzenia programowe. Log nie zawiera pomiaru optycznego.
- v21, pięć `camera error: 3` nastąpiło 2–4 ms po `ActivityManager: Force stopping` tego pakietu, poza procesem 8725 realizującym ujęcie auto. Taki rozkład wskazuje na teardown w regresji. Wszystkie pary są w dowodach.
- HAL3 zapisuje `CAM_INTF_META_AEC_STATE` do `ANDROID_CONTROL_AE_STATE` w metadanych urgent bez remapowania. Obie enum mają PRECAPTURE=5. Brak lub niedopasowanie metadanych urgent oznacza brak tej próbki w Camera2. v21 ma już syntetyczny ID dla START bez ID i przekazuje go w `CAM_INTF_META_AEC_PRECAPTURE_TRIGGER`. Lokalna definicja starego ABI ma tylko IDLE i START, podczas gdy v21 przepuszcza również Androidowe CANCEL=2. Związek CANCEL z opóźnionym przedbłyskiem pozostaje hipotezą do rozdzielenia na telefonie.
- `out+0x90` jest bieżącą decyzją trybu błysku AIS. Clark ARM32 `libmmcamera2_q3a_core.so` VA `0x28da8–0x28dbc` zapisuje wynik `ais_aec_get_flash_mode` do `ctx+0x8640`, a `0x27484–0x2748a` przenosi go do wyjścia. Funkcja `0x2c040–0x2c092` dla zwykłego AUTO (`ctx+0x1254=1`) sprawdza `ais_aec_process_strobe_needed`, dla ON (=2) zwraca 1, dla OFF (=0) zwraca 0. Aktywna faza LED ma oddzielne flagi kontekstu. W `aec_live.c` pojedyncze `out90=1` wystarcza do `reason=4`. Gdy 90 przełącza się 0/1 i pozostałe warunki są stałe, AEC przełącza native/original. To wyjaśnia flapping v19. W nieudanym oknie v21 sam flapping nie jest warunkiem koniecznym.
- W porównanym oknie v19 jest po 31 przełączeń `reason=4/0` i po 31 zmian `out90=1/0` przy nieaktywnych fazach LED. Zapisane zdjęcia z Auto w v19 bez guarda (`smoke-noguard`, `smoke-final`) mają EXIF Flash=16, bit FIRED=0. Dowodzą zapisu pliku w starej ścieżce. Nie potwierdzają fizycznego błysku. W oknie timeoutu v21 brak zmian trasy, choć w całej próbie Auto smoke zliczył cztery. [Wyciąg logów](evidence/log-summary.txt) · [Porównanie bajtów ELF portu](evidence/clark-bytecheck.txt)

## PROVEN — sprzęt i sekwencja Windows

- v21 `logcat.txt:30852–30853`: daemon wykrył tylny `flash subdev id = 0` i załadował `libflash_sky81296.so`. `dmesg.txt:2621` pokazuje przekierowanie I2C żądanego przez Clark na triggery DT. LOW i HIGH w obecnym `msm_flash.c` oba włączają wyjście Talkman. Polecenia sterownika LED są osobną warstwą od programowych znaczników AIS. W logu brak dosłownych `Has a flash unit` i `supported flash modes cnt`. Tryb Auto i kod aplikacji zależą od `FLASH_INFO_AVAILABLE`, ale liczba trybów w surowym capability wymaga odczytu. Błąd `flash_process:479invalid event 126` występuje także w sesjach zapisujących JPEG, np. `logcat.txt:1751,1801`, oraz przed i podczas opóźnionego przedbłysku `33116,34165`. Samo wystąpienie nie rozstrzyga przyczyny.
- Zachowany Unicorn z re4 powtórzono bajt w bajt. `06002000.dfc` sekcja 7, offset `0x4EE`: `(1,10,100,80000)/(2,14,100,40000)`. `FE000700.dfc` offset `0x1B5`: `(1,10,100,70000)/(0,14,0,0)`. `qccamcore8992.sys` VA `0x5399BA–0x539A1C`, plik `0x138DBA–0x138E1C`, przekazuje 16 B przez slot `0x6E8`, m.in. stan, moc 0–100, czas w µs z wartownikiem `-1` i indeks U8. `qccamavs8992.sys` VA `0x4A7630`, plik `0x08BC30`, sygnalizuje zakończenie tylko przy ustawionym in-progress. VA `0x41DB2E`, plik `0x01CF2E`, odrzuca odpowiednie klatki w trakcie, a `0x4024C2` i `0x4A98F0` sprawdzają zakończenie i wznawiają still. To rozdziela przedbłysk, jego pomiar i ekspozycję zdjęcia. Poziomy 2/7 z prób Hill i czasy DFC nie są wzajemną kalibracją. [Wynik replay](evidence/flash-replay.json) · [Analiza re4](../../camera-re4-20261130/flashhdr/README.md)
- Własny `qccamflash8992.sys` potwierdza ID Hill `0x16` z rejestru `0x00` przy `0x60` oraz zapis do `0x02–0x08`. Szczegóły, oddzielny plan DT/sterownika/vendor, bramka i ryzyka są w [HILL.md](HILL.md).

## INFERRED — co rozstrzyga eksperyment

Jedną przyczyną oczekiwania może być przekazanie START po stronie starego adaptera 3A w stanie, w którym pomiar LED nie rozpoczyna się od razu. Drugą jest prawidłowy przebieg części logiki AIS bez odpowiadającej mu próbki urgent AE albo total dla START. Log v21 widzi późny start AIS i czyszczenie starych flag `out60`; nie mierzy odebrania START przez port AEC. Przyczyna opóźnienia sprzętowego, tożsamość ostatniego triggera użytego przez AIS i znaczenie błędu 126 dla aktualnego toru nadal wymagają korelacji. Rollback do jednego toru pozwala osobno przetestować wpływ actuation Windows. Kontrolę optyczną trzeba zestawić z metadanymi, bo nawet FIRED i EXIF zależą od sterownika. Lokalny klon hraj9258 opisuje inny daemon i przypadek API1, w którym anulowanie AF zwalnia blokadę estymacji LED (wpis S171). To trop do pomiaru `afTrigger` i próby z ręcznym focusem przy Auto AE, bez przenoszenia sztucznego stanu PRECAPTURE z tamtego portu.

## Łaty i właściwości v22

| Łata | Właściwość do ustawienia przez właściciela | Zachowanie |
|---|---|---|
| [01 Aparat 9657](patches/01-aparat-9657.patch) | `persist.debug.lumia.flash_fallback=1` | Pod dotychczasowym guardem/winflash, dla tylnego pojedynczego still, po 10 s może wysłać jedno świeże żądanie bez ZSL. Wymaga total dla START, trzech odrębnych świeżych wyników w tym samym trybie AE, `FLASH_STATE_READY` i braku wcześniejszego PRECAPTURE. Przy Auto wszystkie trzy muszą mieć FLASH_REQUIRED. Pozostawia natywny tryb AE Auto/On i istniejącą ścieżkę FnF, bez przełączania na latarkę i bez podnoszenia prądu. Przy braku warunków nadal obowiązuje abort. Fallback daje fizycznemu torowi możliwość zrobienia zdjęcia. Impuls i jego synchronizacja pozostają do pomiaru. |
| [01 Aparat 9657](patches/01-aparat-9657.patch) | `persist.debug.lumia.flash_trace=1` | `LUMIA_FLASH_START`, `LUMIA_FLASH_RESULT`, `LUMIA_FLASH_START_FAILED`. Widać, czy START ma total oraz ile wyników widzi aplikacja. |
| [02 diagnostyka HAL3](patches/02-hal-flash-trace.patch) | `persist.camera.talkman.flashtrace=1` | `TALKMAN_FLASH_CAP` publikuje dostępność, liczbę trybów i poziomów. `TALKMAN_FLASH_SUBMIT` podaje klatkę, trigger, ID, tryb LED, trigger AF z własnym ID i zwrot transportu. `TALKMAN_FLASH_URGENT` podaje surowe pola, z `-1` dla nieobecnych tagów. Widoczny jest submit zarówno START=1, jak i CANCEL=2. |
| [03 natywny AE lampy](patches/03-aec-native-flash.patch) | `persist.camera.talkman.flashnative=1` | Dla tyłu i natywnych trybów AIS Auto/On przy `windowsae=2` nie nadpisuje ekspozycji natywnej oryginalnym AEC. `reason=6` oznacza stałe oddanie toru, więc zmiana samego `out90` nie przełącza aktuacji. W trybie OFF nadal obowiązują zwykłe warunki routingu. |

Nowe właściwości domyślnie wyłączone w kodzie. Do ROM v22 dodać wartości 1 w istniejących blokach prop, zachowując `winflash=1`, `flash_guard=1` i `fnf_order=1`. Zmiany trafiają do Aparatu (`versionName=1.56.2-lumia.41`), modułu HAL3 i bibliotekowego celu `libtalkman_windows_af` (zawiera `aec_live.c`). Włączenie `flashnative` zmienia też jasny podgląd w trybie Auto, bo AIS przejmuje pomiar od początku. Zapis awaryjny może mieć gorszą ekspozycję, a `FLASH_STATE_READY` jest metadanym gotowości. FnF nadal stosuje dotychczasowe sprawdzenie RAW i FIRED, w przeciwnym wypadku zachowa dostępny zwykły JPEG. Gdy stan AE jest brakujący albo stale 5, fallback zachowuje abort. Diagnostyka zwiększa objętość logów także podczas podglądu.

Weryfikacja offline obejmuje 163 testy przez oryginalny `run_unit_tests.py` i osobną metrykę ostrości. Dwie jednostki ARM32 skompilowano osobno na v21 oraz z zastosowanymi re8. Łaty przeszły `patch -p1 --dry-run --fuzz=0` na aktualnym drzewie. Oba porządki nałożenia wszystkich wskazanych łat re8 dają identyczne drzewo wynikowe. [JUnit](evidence/unit-green.txt) · [ARM32](evidence/native-build.txt) · [Sprawdzenie łat](evidence/patch-check.txt)

Sprawdzenie z katalogu `work`:

```bash
o=camera-re9-20261204/flash2
bash "$o/tests/patches.sh"
bash "$o/tests/native.sh"
FLASH2_SRC=$(cat "$o/build/re8-combined-path.txt") bash "$o/tests/native.sh"
bash "$o/tests/java_offline.sh"
```

## Próba na telefonie dla Claude

Użyć jednego RM-1104, ROM v22 z trzema łatami i podpisanym Aparatem 9657. W Aparacie wybrać tył, tryb Standard, Camera2, pojedynczy JPEG, Auto ISO i EV 0, bez HDR, timera, serii, trybu fake flash i zapisu źródłowych ekspozycji. Wyłączyć SAF i ustawić nazwę folderu `LumiaCameraTest` w ustawieniach zapisu. Sprawdzić ścieżkę w UI przed pierwszym zdjęciem. Zdjęcia telefonu zapisują się wyłącznie w `/sdcard/DCIM/LumiaCameraTest`. Dla próby F włączyć Dynamic Flash i Windows ARC zgodnie z normalną konfiguracją FnF. Próba wymaga dostępności RAW dla ARC. W oknie ujęcia pozostawić aplikację na pierwszym planie.

Ustawić telefon na statywie i matową kartę z kontrastowym tekstem w odległości 0,8–1 m. Scena D to pomieszczenie bez zastanego światła poza słabym, stałym oświetleniem wystarczającym do ostrości. Dla Auto oczekiwać FLASH_REQUIRED. Scena J to ten sam cel jasno i równomiernie oświetlony, z AE CONVERGED. Zewnętrzny fotodetektor albo druga kamera w 240 fps ma widzieć odbicie od karty i start ujęcia. Zanotować osobno światło AF, przedbłysk, odstęp bez światła i impuls pokrywający się z ekspozycją zdjęcia. Nie uznawać samego wzrostu jasności JPEG lub logu AIS za pomiar impulsu.

Poniższy blok uruchomić w Bash z katalogu `work`. Rejestrację rozpocząć po wgraniu ROM i przed otwarciem Aparatu do tej serii. `adb root` służy do odczytu pełnego dmesg i preferencji testowych. Jeśli stan capability został pobrany przed włączeniem śladu HAL, włączyć `flashtrace=1` w prop ROM przed startem albo ponownie uruchomić telefon przed rozpoczęciem właściwej serii.

```bash
pkg=org.lineageos.lumiacamera
activity="$pkg/net.sourceforge.opencamera.MainActivity"
phone=/sdcard/DCIM/LumiaCameraTest
capture=camera-re9-20261204/flash2/phone
mkdir -p "$capture"

adb root
adb wait-for-device
adb shell getprop ro.product.device
adb shell dumpsys package "$pkg" | rg 'versionCode=|versionName='
props=(
  persist.camera.talkman.winflash persist.debug.lumia.flash_guard
  persist.debug.lumia.fnf_order persist.camera.talkman.windowsae
  persist.camera.talkman.flashtrace persist.debug.lumia.flash_trace
  persist.camera.talkman.flashnative persist.debug.lumia.flash_fallback
)
: > "$capture/props-before.tsv"
for k in "${props[@]}"; do
  v=$(adb shell getprop "$k" | tr -d '\r')
  printf '%s\t%s\n' "$k" "$v" >> "$capture/props-before.tsv"
done
adb shell "mkdir -p '$phone'; test ! -L /sdcard/DCIM && test ! -L '$phone'"
adb shell 'date +%s; cat /proc/uptime' > "$capture/clock-start.txt"
adb shell dmesg > "$capture/dmesg-before.txt"
adb logcat -b main -b system -b crash -v threadtime -T 1 > "$capture/logcat.txt" &
logger=$!

put() {
  adb shell setprop "$1" "$2" &&
    test "$(adb shell getprop "$1" | tr -d '\r')" = "$2"
}
profile() {
  # $1 etykieta, $2 flashnative, $3 fallback, $4 windowsae.
  adb shell log -t Flash2 "$1-TEARDOWN"
  adb shell am force-stop "$pkg"
  put persist.camera.talkman.winflash 1 &&
  put persist.debug.lumia.flash_guard 1 &&
  put persist.debug.lumia.fnf_order 1 &&
  put persist.camera.talkman.flashtrace 1 &&
  put persist.debug.lumia.flash_trace 1 &&
  put persist.camera.talkman.flashnative "$2" &&
  put persist.debug.lumia.flash_fallback "$3" &&
  put persist.camera.talkman.windowsae "$4" || return 1
  adb shell log -t Flash2 "$1-OPEN"
  adb shell am start -W --ei android.intent.extras.CAMERA_FACING 0 -n "$activity"
}
shot() {
  # ID w postaci B-D-AUTO-01. Ustawić tryb w UI przed wywołaniem.
  local id=$1
  local prefs="/data/data/$pkg/shared_prefs/${pkg}_preferences.xml"
  adb shell "test ! -L '$phone' && test -d '$phone'" || return 1
  adb shell cat "$prefs" | rg -q '<string name="preference_save_location">LumiaCameraTest</string>' || return 1
  adb shell cat "$prefs" | rg -q '<boolean name="preference_using_saf" value="false"' || return 1
  adb shell dumpsys window | rg -m1 'mCurrentFocus=' | rg -q "$pkg" || return 1
  adb shell "ls -1 '$phone'" | tr -d '\r' | sort > "$capture/$id.before"
  adb shell log -t Flash2 "$id-SHUTTER"
  adb shell input keyevent KEYCODE_CAMERA
  sleep 25
  adb shell log -t Flash2 "$id-END"
  adb shell "ls -1 '$phone'" | tr -d '\r' | sort > "$capture/$id.after"
  comm -13 "$capture/$id.before" "$capture/$id.after" | tee "$capture/$id.files"
}
```

Jeśli preferencja SAF nigdy nie została zapisana, w UI jawnie zapisać ustawienia lokalizacji z wyłączonym SAF i sprawdzić XML. Kontrole folderu, pierwszego planu i migawki pochodzą z wcześniejszego harnessu. Na każdym wierszu zmienić tryb w UI, dać co najmniej 3 s na ustalenie ekspozycji i odpalić `shot`. Każde D-Auto oraz D-On powtórzyć trzy razy (`01/02/03`) bez force-stop w środku. Wiersze J-Auto i OFF wykonać po jednym razie w wybranym profilu. W F wykonać ujęcie nieruchome i jedno z obiektem w ruchu.

| Profil i polecenie | Wywołania | Porównanie |
|---|---|---|
| A · `profile A 0 0 2` | `shot A-D-AUTO-01`, `shot A-D-ON-01` | Diagnoza zachowania v21 z guardem. Log ma objąć także 15 s po spodziewanym timeoutcie. |
| B · `profile B 1 0 2` | `shot B-D-AUTO-01`, `shot B-D-ON-01` | Sam natywny metering w trybie lampy. Oczekiwane `reason=6` przed START i brak flappingu 4/0 podczas stałego Auto/On, jeśli aktywny jest tor stosujący Windows. |
| C · `profile C 0 1 2` | `shot C-D-AUTO-01`, `shot C-D-ON-01` | Sam awaryjny still. Jeżeli nie ma AE=5 i ostatnie trzy wyniki są gotowe, po 10 s ma być pojedyncze `LUMIA_FLASH_NATIVE_STILL`. |
| D · `profile D 1 1 2` | `shot D-D-AUTO-01`, `shot D-D-ON-01`, `shot D-J-AUTO-01`, `shot D-D-OFF-01`, `shot D-J-OFF-01` | Docelowa konfiguracja v22. J-Auto i OFF mają zapisać JPEG bez fizycznego błysku. Po D-On przejście na OFF ma zgasić diodę i przywrócić zwykłe AE. |
| E · `profile E 0 0 1` | `shot E-D-AUTO-01`, `shot E-D-ON-01` | Oryginalny Windows AEC liczy bez aktuacji na obu sensorach. Jeżeli opóźnienie pozostaje również tu, odróżnia problem od nadpisywania kontroli przez Windows. |
| G · `profile G 0 0 1` | `shot G-D-ON-01` | Ta sama scena i ekspozycja Auto, ręczny focus ustawiony wcześniej na kartę. Potwierdzić brak nowego `afTrigger=1` i fazy `Starting Focus`. Różnica względem E lokalizuje zależność od asysty AF. Przy braku ręcznego focusu użyć zablokowanego AF przed wejściem w tryb On i sprawdzić w logu, czy nowy trigger się nie pojawił. |
| F · `profile F 1 1 2` | `shot F-D-FNF-01`, `shot F-D-FNF-02` | Lampa ON i Dynamic Flash. Ambient powinien trafić do RAW przed START (`FNF_NOFLASH_QUEUED ... ok=true`). Przy potwierdzonym FIRED ma nastąpić `ARC_REQUEST ... pipe=MultiFrame_FnF frames=2 status=0` i `FNF_APPLIED`. `FNF_FALLBACK` lub `ARC_FALLBACK` opisać wraz z JPEG i śladem RAW. |

```bash
adb shell 'date +%s; cat /proc/uptime' > "$capture/clock-end.txt"
adb shell dmesg > "$capture/dmesg-after.txt"
kill "$logger"
wait "$logger" || true
rg -n 'Flash2|TALKMAN_FLASH_|LUMIA_FLASH_|WINFLASH_PRECAPTURE|AIS_LED|ORIGINAL_AEC_ROUTE|flash subdev|libflash_|flash_process|FNF_|ARC_REQUEST|camera error: 3|Force stopping|missed urgent' "$capture/logcat.txt" > "$capture/timeline.txt"
rg -ni 'msm_flash|flash|torch|CCI|I2C' "$capture/dmesg-after.txt" > "$capture/kernel-flash.txt"
while IFS=$'\t' read -r k v; do
  adb shell "setprop '$k' '$v'"
done < "$capture/props-before.tsv"
adb shell am force-stop "$pkg"
```

### Kryteria i odczyt śladu

- **Prawidłowa ścieżka** `TALKMAN_FLASH_SUBMIT trigger=1 rc=0`, total `LUMIA_FLASH_RESULT start=true` dla tej klatki, przedbłysk, `TALKMAN_FLASH_URGENT ae=5` i `LUMIA_FLASH_RESULT ae=5`, następnie trzy poprawne wyniki o rosnących numerach i `LUMIA_FLASH_PRECAPTURE_READY`. Na zdjęciu `LUMIA_FLASH_STILL flash=3`, niepusty JPEG oraz optycznie główny impuls w ekspozycji. `LUMIA_FLASH_NATIVE_STILL` osobno oznacza próbę awaryjną. JPEG bez impulsu oznacza tylko odzyskany zapis.
- **Transport lub mapowanie** brak submit po logu aplikacji albo `rc!=0` kieruje do ustawiania parametrów w HAL. Submit i same `ae=-1`, pominięte numery urgent albo `start=false` przez całą sekwencję kierują do dostarczenia metadanych. Jeżeli HAL widzi 5 a app nie, porównać dokładne numery klatek i status total, w tym `LUMIA_FLASH_START_FAILED`. Jeżeli app widzi 5 bez trzech wyników końcowych, ustalić ostatni stan, liczbę odrębnych klatek i etap AIS.
- **AIS lub sterownik** submit i poprawny total bez `Starting PreFlash` przed timeoutem, zwłaszcza w B/E, kieruje poniżej HAL3 do przetworzenia triggera AIS. Zapisać numer i ID ewentualnego `trigger=2` oraz kolejność znaczników preflash po nim. Jeżeli przedbłysk zaczyna się programowo na czas i brak odpowiadającego impulsu optycznego, sprawdzić `flash_process`, `dmesg` i status capability. W Clark oczekiwany jest dotychczasowy ślad przekierowania typu I2C w `msm_flash_init`; ten komunikat jest jednorazowy. Sygnalizacja bez światła w B i E wraz z wykrytym subdev uzasadnia osobną próbę Hill.
- **Próba kontrolna** nie dopisywać błędów po tagu TEARDOWN do ujęcia. Akceptacja D wymaga zapisu z błyskiem w ciemności dla Auto i On, JPEG bez błysku w jasnym Auto i w OFF oraz braku pozostawionej zapalonej lampy. Akceptacja FnF wymaga udokumentowanej pary w poprawnej kolejności. Porównać pliki przez `files`, bit 0 EXIF Flash wraz z odczytem metadanych Camera2 i zewnętrznym pomiarem. Do zgłoszenia dopisać wersję, tryb, poziom oświetlenia, nazwy plików, oba czasy impulsów i informację o powtarzalności.

[Wcześniejszy harness A/B](../../camera-re7-20261203/abkit/ab_kit.py)
