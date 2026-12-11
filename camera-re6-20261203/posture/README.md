# Lumia 950 RM-1104 · postawa tylnego obiektywu w NIPS

Oryginalny NIPS z DCC i NVM właściciela przesuwa kotwicę AF o maksymalnie **±110 DAC**. Łata dla v17 doprowadza próbkę akcelerometru do workera przez istniejące pola ruchu. `persist.camera.talkman.afposture` domyślnie wynosi 0 w interpretacji kodu. Wartość `shadow` pozwala sprawdzić dane na telefonie, a `1` podaje je do NIPS. Znak względem fizycznego obiektywu i częstotliwość nadawcy Windows pozostają niepotwierdzone. [Łata](patches/01-nips-af-posture.patch) · [Kopie źródeł](src/) · [Replay](evidence/posture-replay.json)

## PROVEN · rekord Windows i częstotliwość konsumenta

| Offset rekordu LE | Zawartość | Dowód |
| --- | --- | --- |
| `0x00` | U32, ważność akcelerometru | WinCore sprawdza cały DWORD i zapisuje 0/1 w `plugin+0x1B4`. |
| `0x04/08/0C` | F32, kolejno X/Y/Z akcelerometru | WinCore kopiuje słowa do `plugin+0x1B8/1BC/1C0`. |
| `0x10` | U32, ważność żyroskopu | Ten sam test DWORD, wynik w `plugin+0x1C4`. |
| `0x14/18/1C` | F32, kolejno X/Y/Z żyroskopu | Kopia do `plugin+0x1C8/1CC/1D0`. |
| `0x20` | U32, osobne pole termiczne ESP | ESP dopisuje je z `0x404344`. Wtyczka wywołuje slot `+0x7A0`. |

- **Zapis.** `icaros_cam_esp.sys`, IOCTL `0x22240C`, gałąź VA `0x402574` / plik `0x1974`. Po sprawdzeniu długości 32 B kod przy `0x4025AE / 0x19AE` wywołuje `0x401BA8 / 0x0FA8`, które kopiuje 32 B do `0x404314`. Licznik przy `0x404340` rośnie przy próbie zapisu przez `0x4018E8 / 0x0CE8` i jest zerowany przez odczyt. Próg 1800 w `0x402582 / 0x1982` dotyczy liczby zapisów między odczytami. W kopiowanych 32 B brak znacznika czasu, transformacji osi i przeliczenia skali. [Dyspozytor i kopie](../afbranches/evidence/esp-frame.asm) · [Licznik](evidence/esp-update-counter.asm)
- **Odczyt.** IOCTL `0x22241C` przechodzi przez `0x40261E / 0x1A1E → 0x401EB8 / 0x12B8`. Funkcja dostaje 4 B temperatury i zwraca 36 B przez `0x401C10 / 0x1010` i `0x401D38 / 0x1138`. Unicorn wykonał zapis `0x401BA8` dla siedmiu rekordów i po dwa kolejne odczyty każdego. Zgodne bajtowo było całe 36 B we wszystkich 14 odpowiedziach. Wywołanie termiczne `0x401F50` przechwycono na granicy wywołania. [Replay ESP](tools/replay.py)
- **Konsument na klatce.** Dyspozytor `qccamcore8992.sys` VA `0x422F3C / 0x2233C` woła NokiaElfsPlugIn na przetwarzanej klatce. Przy dostępnym obiekcie ESP wtyczka czyta jeden rekord w `0x53C6D0 / 0x13BAD0`. Kod `0x53C74C–0x53C780` mnoży wartości przez 100 do logu, ze stałą F32 `100.0` pod `0x53C7C0 / 0x13BBC0`. Dane przekazywane do `0x452100 / 0x51500` zachowują surowe F32. Zapis do `CSettings+0x358…0x364` przy `0x45214A–0x452166` i kopia `0x48D610 / 0x8CA10` wypełniają `AFSettings+0x54…0x60`. `0x48B522 / 0x8A922` pakuje grupę, a `0x4B5D5C / 0xB515C` wywołuje korekcję. Jej tempo odpowiada przetwarzanym klatkom NIPS, dając około 30 odczytów/s przy 30 takich klatkach/s. Kolejne odczyty mogą zwrócić dokładnie te same dane. [Odczyt wtyczki](../afbranches/evidence/nokia-motion.asm) · [Kopia ustawień](../afbranches/evidence/nips-af-settings-copy.asm)

## PROVEN · korekta NIPS

`qccamcore8992.sys` VA `0x48B310 / 0x8A710` liczy `A = trunc_u32(F32(p/100) × (NVM[3] − NVM[2]))`. Dla tylnego `0AEACA05.dcc` pole `iPostureCompensationPercentage` ma wartość 100 (ustawienia AF od offsetu `0x1972`), a konwersja oryginalnego NVM daje 1190 i 1300, zatem `A = 110`. `0x4E6288 / 0xE5688` inicjalizuje cztery zera. `0x4E6348 / 0xE5748` wykorzystuje wyłącznie flagę i Z. Brak ważności zachowuje ostatnią średnią. [Instrukcje korekty](../afbranches/evidence/nips-posture.asm) · [Sumy źródeł](evidence/input-sha256.txt)

```text
meanZ = F32(suma czterech próbek Z / 4)
delta = -trunc_toward_zero(F32(A × clamp(meanZ, -1, +1)))
candidate = referenceDAC - delta
if abs(candidate - previousAdjustedDAC) >= 2:
    previousAdjustedDAC = candidate
adjustedDAC = clamp(previousAdjustedDAC, 0, nearLimitDAC)
```

Dla próbki +1 kotwica rośnie. Dla −1 maleje. Granice skanu w `0x4B5DD8–0x4B5E0C / 0xB51D8–0xB520C` również używają `−delta`. Poniższe DAC po czterech próbkach dotyczą kotwicy 901 z fixtury. Końcowy DAC ostrości zależy od BF i przebiegu skanu. Wartości w kolumnach liczbowych zweryfikowano bajtowo w Unicorn. Pierwsza kolumna jest hipotezą mapowania telefonu na wejście Windows. [Replay](evidence/posture-replay.json)

| Pozycja wg mapowania Androida | XYZ wejścia NIPS | Offset kotwicy w kolejnych klatkach | `delta` po 4 | Kotwica po 4 |
| --- | --- | --- | ---: | ---: |
| Tylny obiektyw w górę | (0, 0, −1) | −27, −55, −82, −110 | +110 | 791 |
| Tylny obiektyw w dół | (0, 0, +1) | +27, +55, +82, +110 | −110 | 1011 |
| Oś optyczna pozioma, portret | (0, +1, 0) | 0, 0, 0, 0 | 0 | 901 |
| Oś optyczna pozioma, krajobraz | (+1, 0, 0) | 0, 0, 0, 0 | 0 | 901 |
| Pozioma, portret/krajobraz obrócone o 180° | (0, −1, 0) / (−1, 0, 0) | 0, 0, 0, 0 | 0 | 901 |
| Tył 30° w górę od poziomu | (0, √3/2, −0,5) | −13, −27, −41, −55 | +55 | 846 |

## INFERRED · fizyczne osie, jednostki i Hz

Nasycenie dokładnie przy `±1.0` jest zgodne z interpretacją **g**, ale ESP przepisuje liczby dostarczone przez nadawcę bez zmian. Skan 2973 PE z MainOS, również kompresji WOF, sprawdził literał `0x22240C`, bliskie pary Thumb `movw/movt` oraz nazwy interfejsu i zdarzenia. W tym zakresie nie zidentyfikowałem nadawcy. Nie udało się potwierdzić jego fizycznej osi Z i znaku, transformacji X/Y, skali jednostki ani Hz publikacji. Osobny algorytm Qualcomm w WinCore dzieli własne Z przez `9.81f`. Przypisanie jego ABI do toru Nokia nie ma oparcia w analizie. [Skan nadawcy](evidence/esp-writer-scan.txt) · [Tory Qualcomm i Nokia](../afbranches/README.md#proven--postawa-i-temperatura)

Android używa w tej próbie układu urządzenia bez transformacji obrotu interfejsu. Hipoteza konwersji to `XYZ_NIPS = a_android / 9.80665`, bez normalizacji długości. Przykład to `Z_Android ≈ +9.81 m/s²` przy ekranie do góry i tylnym obiektywie w dół. Znak w Windows wymaga próbki zapisanej po stronie nadawcy przy znanej pozie lub równoważnego dowodu. Test Androida może zweryfikować działanie korekty optycznej na egzemplarzu. Dla samego NIPS X/Y pozostają bez wpływu przy ustalonym Z. [Kod HAL i kalibracja](../../android-19/device/msft/talkman/sensors/README.md) · [Konwersja](src/android-19/device/msft/talkman/camera/windows_af/af_posture.h)

## Łata v17 i ryzyka

- **Źródło.** `talkman-stock-afd` pobiera standardowy akcelerometr przez `android.frameworks.sensorservice@1.0::ISensorManager/default` z żądaniem 20 ms i zerową latencją batchingu. To 50 Hz żądane przez port. Rzeczywista częstotliwość zależy od HAL. `libtalkman_sensor_compat` jest systemową nakładką na stary symbol C++ `createEventQueue` dla `slim_daemon` i `libmot_sensorlistener`. Nowa ścieżka używa istniejącego HIDL z macierzy talkman i nie wymaga prywatnego `libsensor`, nowego dostępu do I²C ani otwierania HAL sensora drugi raz. Dwie reguły w `camera.te` pokrywają wyszukanie usługi i zwrotne wywołanie Binder. Obraz v17 raportuje `ro.treble.enabled=false`. Zweryfikowałem link ARM32 z jego lokalnymi bibliotekami. Ładowanie na urządzeniu, transakcje HIDL i egzekwowanie polityki wymagają próby telefonu. [Shim](../../android-19/device/msft/talkman/libshims/libsensor/SensorManagerCompat.cpp) · [Macierz](../../android-19/device/msft/talkman/compatibility_matrix.xml) · [Test kompilacji](evidence/native-tests.txt)
- **Punkt podania.** Dotyczy sesji NIPS tylnego BU24210, po przyjęciu BF w moście. Worker używa najnowszej próbki w domenie `CLOCK_BOOTTIME`, z wiekiem do 150 ms przy obsłudze klatki. To skojarzenie z obsługą BF, bez zmierzonej synchronizacji z chwilą ekspozycji. Wektor przechodzi przez `flags & 8` i `motion[0]` w lokalnej kopii żądania, bez zmiany rozmiaru protokołu. Istotna poprawka to zapis **źródłowych** pól `CSettings+0x358/+0x35C`. W v17 bezpośredni zapis do `AFSettings+0x54/+0x58` był nadpisywany przez `0x48D610`. Test przekazuje oryginałowi dokładnie 16 bajtów wytworzonych przez C i kontroluje wynik kopii. Postawę liczy oryginalna funkcja. [Worker](src/android-19/device/msft/talkman/camera/windows_af/original_af_worker.c) · [Test](tests/test_conversion.c)
- **Tryby.** Brak wartości, `0` i wartości inne niż `shadow` i `1` nie uruchamiają subskrypcji. `shadow` loguje próbkę i przeliczone wejście. `1` ustawia flagę tylko dla świeżej, skończonej próbki o normie 0,8–1,2 g. Subskrypcja jest utrzymywana podczas żądań AF i wygasa do ok. 1,5 s po ostatnim żądaniu, z odpięciem po zamknięciu połączenia. Wywołania HIDL odbywają się na osobnym wątku. Jeśli pomiar jeszcze się nie pojawił, sesja działa z domyślnym wejściem NIPS. Po wcześniejszym użyciu postawy przekroczenie 250 ms od ostatniego użycia ważnej próbki lub przełączenie z `1` powoduje `RESTORE_NATIVE reason=posture-source-lost` przy kolejnym żądaniu BF. Przy krótkim braku próbki NIPS zachowuje średnią. [Łata](patches/01-nips-af-posture.patch)
- **Ryzyka.** Zły znak może przesunąć początek skanu w niewłaściwą stronę. Przy przyspieszeniu translacyjnym norma bliska 1 g nadal może przejść walidację, a średnia NIPS startuje z czterech zer. Offset HAL w poziomie może dać Z różne od zera. Pierwsze klatki mogą przyjść przed odczytem sensora, a w słabym świetle kolejne ważne BF są rzadsze. Zanik próbek w trakcie skanu może przerwać bieżący dotyk i wymagać powtórzenia. Oryginalne zabezpieczenia aktuatora nadal ograniczają żądanie ruchu do 621–1481 DAC. W `shadow` oraz `1` proces utrzymuje dodatkową subskrypcję sensora podczas AF. [Kod mostu](src/android-19/device/msft/talkman/camera/windows_af/af_live_bridge.c)

## Weryfikacja offline

Z katalogu `work` uruchom poniższe polecenia. Test skompiluje trzy pojedyncze źródła ARM32, sprawdzi link workera na bibliotekach v17 i wykona hostowy test konwersji, reprezentacji bajtowej i reguł świeżości/zaniku. Replay porównuje siedem wektorów po czterech wejściach, z dodatkowym wywołaniem z BF, regresję 26 klatek postawy i stare 24 klatki BF. Łata przeszła `--dry-run --fuzz=0` względem aktualnego drzewa oraz porównanie kopii po zastosowaniu.

```bash
D=camera-re6-20261203/posture
bash "$D/tests/native.sh"
python3 -B "$D/tools/replay.py" > "$D/evidence/posture-replay.json"
patch -p1 --dry-run --fuzz=0 < "$D/patches/01-nips-af-posture.patch"
```

[Raport testów](evidence/native-tests.txt) · [Weryfikacja łaty](evidence/patch-check.txt)

## Plan próby na telefonie

Poniższe polecenia są na osobną sesję userdebug z obrazem zawierającym łatę. Zacznij od tylnego IMX230, 16:9, 1×, pojedynczego AF w trybie Auto, z wyłączoną lampą, doświetlaniem AF, HDR i wykrywaniem twarzy. Ustaw tę samą ekspozycję w porównywanych ujęciach i zachowaj wybrane ustawienie OIS. Użyj sztywnego uchwytu obracającego telefon razem z tablicą. Tablica zawiera ukośną krawędź i drobny tekst w środku, a oddzielny wymienny cel pozwala rozpocząć skan z przeciwnej strony zakresu. Dla każdej pozycji utrzymuj tę samą odległość od obiektywu i proporcje w kadrze. Najpierw zmierz 2,00 m, następnie 0,30 m. Odczekaj co najmniej 2 s po zmianie pozycji.

```bash
D=camera-re6-20261203/posture/phone
P=org.lineageos.lumiacamera
mkdir -p "$D"
adb root
adb wait-for-device
adb shell am force-stop "$P"
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
adb shell ls -ld /sdcard/DCIM/LumiaCameraTest
adb shell getenforce > "$D/selinux.txt"
adb shell lshal > "$D/hidl.txt"
adb shell dumpsys sensorservice > "$D/sensors-before.txt"
adb shell ls -l /data/vendor/camera/windows-owner-parsed-nvm.bin

keys=(windowsaf windowscaf afposture afframe afdiag afregions afhpf afvideocaf pdaf pdafmotor)
for k in "${keys[@]}"; do
  adb shell getprop "persist.camera.talkman.$k" | tr -d '\r' > "$D/before-$k.txt"
done
adb shell getprop persist.camera.pdaf.enable | tr -d '\r' > "$D/before-native-pdaf.txt"

for k in windowscaf afframe afregions afhpf afvideocaf pdaf pdafmotor; do
  adb shell setprop "persist.camera.talkman.$k" 0
done
adb shell setprop persist.camera.pdaf.enable 0
adb shell setprop persist.camera.talkman.afdiag 1
adb shell setprop persist.camera.talkman.windowsaf 1
adb shell setprop persist.camera.talkman.afposture 0
adb shell getprop init.svc.talkman-stock-af
adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p "$P"
```

W aplikacji wybierz **Miejsce zapisu → `LumiaCameraTest` pod `DCIM`**. Przy zapisie przez SAF wybierz dosłownie `DCIM/LumiaCameraTest`. Przed pierwszym zdjęciem odczytaj ustawioną ścieżkę w aplikacji. Jeśli wskazuje inny folder, wstrzymaj wyzwalanie. Wszystkie pliki zdjęć z prób zapisuj do `DCIM/LumiaCameraTest`.

Dla każdej serii ustaw w obu terminalach ten sam identyfikator, np. `0-2m-up`. Zacznij log w terminalu 1 przed zmianą właściwości i uruchomieniem aparatu w terminalu 2. Przerwij log po dziesiątym pomiarze i nadaj kolejny identyfikator.

```bash
# Terminal 1
D=camera-re6-20261203/posture/phone
SERIA=0-2m-up
adb logcat -T 1 -b main -b system -b crash -v threadtime |
  tee "$D/$SERIA.log" |
  rg --line-buffered 'AFPOSE|AF_POSTURE|ORIGINAL_AF_BEGIN|ORIGINAL_LENS_ACK|ORIGINAL_AF_STATE|ORIGINAL_AF_SETTLED|RESTORE_NATIVE|NATIVE_AF_REQUEST|avc: denied|CANNOT LINK EXECUTABLE|Fatal signal'
```

```bash
# Terminal 2, przykład pierwszej serii
P=org.lineageos.lumiacamera
SERIA=0-2m-up
MODE=0                             # następnie shadow, 1 i kontrola 0
adb shell am force-stop "$P"
adb shell setprop persist.camera.talkman.afposture "$MODE"
adb shell getprop persist.camera.talkman.afposture
adb shell log -t AFPOSE "start-$SERIA"
adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p "$P"

# Przed każdym dotknięciem celu. Zmieniaj numer i kierunek.
N=01
adb shell log -t AFPOSE "$SERIA-$N-from-near"
# Przed zdjęciem po blokadzie, gdy robisz pomiar optyczny.
adb shell log -t AFPOSE "$SERIA-$N-shot"
adb shell ls -lt /sdcard/DCIM/LumiaCameraTest
```

1. **0, pomiar odniesienia.** Po pięć powtórzeń startu od bliższego i dalszego ustawienia dla każdej kombinacji odległości i pozycji. Ustaw cel pomocniczy pośrodku, zablokuj na nim ostrość i usuń go bez obracania uchwytu, po czym dotknij tego samego centralnego pola tablicy. Testuj obiektyw w górę, w dół, poziomo w portrecie i poziomo w krajobrazie. Zapisz zdjęcie po blokadzie i powiąż jego nazwę z markerem `shot`. Oczekuj `ORIGINAL_AF_BEGIN mode=single`, `ORIGINAL_LENS_ACK` dla ruchów oraz terminalnego `ORIGINAL_AF_STATE`: 4 dla sukcesu, 5 dla niepowodzenia. Przy `NATIVE_AF_REQUEST` bez startu NIPS sprawdź Auto AF, tył, niekadrowany widok i ROI.
2. **shadow, sprawdzenie danych.** Oczekuj `AF_POSTURE_SENSOR enabled=1 periodUs=20000` i `AF_POSTURE valid=1`. Zestaw surowe `ms2`, `sampleUs`, `ageUs` i `input` dla każdej pozycji. Hipoteza daje Z bliskie −1 w górę, +1 w dół i 0 w obu poziomych. Obrót portret/krajobraz powinien zmienić X/Y przy zbliżonym Z. Zestaw czas między kolejnymi obserwowanymi próbkami z tempem BF. Log raportuje wybrane klatki i może pominąć zdarzenia HAL, więc nie wyznacza pełnej częstotliwości sensora. Przy `enabled=0`, starych próbkach albo rozbieżnych osiach zatrzymaj przejście do `1`. Dopasuj kierunek hipotezy do ręcznego przemiatania ostrości w Pro wokół ostrego ustawienia przy każdej pozycji. Zapisz wartości nastawy i zdjęcie maksymalnego MTF50 w tym samym ROI.
3. **1, próba korekty.** Powtórz macierz AF przy tych samych warunkach i danych z `shadow` zgodnych z hipotezą. Porównaj `AF_POSTURE` i `AF_POSTURE_NIPS` po `frame` oraz `seq`. Po co najmniej czterech ważnych wejściach oczekuj znaku `delta` z tabeli, z wartością wynikającą z rzeczywistego `meanZ`. Porównaj również finalny DAC z `ORIGINAL_AF_STATE` i MTF50 z odpowiadającym mu zdjęciem. Zmiana osi poziomej z portretu na krajobraz powinna dać podobną korektę. Zapisz każdy `RESTORE_NATIVE` wraz z powodem. Po optycznej próbie możesz sprawdzić w wizjerze CAF z `windowscaf=1` i `afposture=1` reakcję na zmianę `afposture` na `0` podczas aktywnego śledzenia. Przy następnym ważnym BF oczekuj `RESTORE_NATIVE reason=posture-source-lost`, jeśli wcześniej była użyta ważna próbka postawy. Powtórz serię kontrolną z `0` po zamknięciu aplikacji.
4. **Ocena.** Porównaj A/B osobno dla każdej odległości, pozycji i kierunku startu. Policz odsetek sukcesów, niepowodzeń i przerwań, medianę czasu do blokady, liczbę ACK oraz rozrzut końcowego DAC i MTF50. Przy tej samej odległości różnica median DAC między pozycjami może wynikać z mechaniki. O powtarzalności świadczą odchylenia wewnątrz pozycji oraz utrzymanie ostrości mierzonej na tablicy.

```bash
D=camera-re6-20261203/posture/phone
for log in "$D"/*.log; do
  python3 -B windows-ref-tools/af_timing.py "$log" --json "${log%.log}.json"
done
adb pull /sdcard/DCIM/LumiaCameraTest "$D/"
adb shell am force-stop org.lineageos.lumiacamera
keys=(windowsaf windowscaf afposture afframe afdiag afregions afhpf afvideocaf pdaf pdafmotor)
for k in "${keys[@]}"; do
  adb shell "setprop persist.camera.talkman.$k '$(cat "$D/before-$k.txt")'"
done
adb shell "setprop persist.camera.pdaf.enable '$(cat "$D/before-native-pdaf.txt")'"
```

Po zebraniu plików przywróć wcześniejsze miejsce zapisu w aplikacji. `af_timing.py` wiąże skany po PID/TID i oznacza brak pełnego zakończenia jako `truncated`. W sprawdzeniu pojedynczego skanu użyj także linii surowych wokół `AFPOSE`. [Parser czasu](../../windows-ref-tools/af_timing.py)
