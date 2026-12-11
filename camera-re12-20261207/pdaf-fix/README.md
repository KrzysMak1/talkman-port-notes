# PDAF IMX230 na ROM v22

Łatka podłącza metadane fazy z RDI do oryginalnego Windows AF. Domyślna konfiguracja v22 ma PDAF wyłączone. Do próby z ruchem użyj `persist.camera.talkman.pdafrdi=1` i `persist.camera.talkman.pdafmotor=1` wraz z ustawieniami toru sensora poniżej. Kierunek ruchu i poprawę ostrości na dali sprawdzi Claude na telefonie.

## Format RDI

Źródło to ukończony divert metadanych Clark, CID 1, DT `0x36`, w kolejce opisanej jako 5344×2 z płaszczyzną 21376 B. Pomiar pokazuje ten sam początek danych dla cfg `0x23` i `0x22`. Do A/B używamy cfg `0x23`. Zestawienie obejmuje 344 rekordy z 6–7 grudnia. Wszystkie mają nagłówek `00 15 55 55 55`. W sprawdzalnych powtórzeniach co 960 B porównano 190920 grup po 5 B, z zerem różnic. [Zestawienie rekordów](evidence/rdi-spans.txt) · [Pomiary v22](../../camera-12l-20261129/measure-v22/RAPORT.md)

| Bajty w płaszczyźnie, zakres półotwarty | Interpretacja |
| --- | --- |
| `[0,5)` | Nagłówek. Clark odczytuje pierwsze dwa bajty. |
| `[5,965)` | 192 grupy po 5 B. Grupa komórki `i` zaczyna się przy `5 + 5*i`. Parser Clark indeksuje ją jako `i = 16*wiersz + kolumna`. |
| `[965,6755)` | W widocznych fragmentach powtarzają się komórki z okresem 960 B. Ostatni widoczny fragment powtórzeń startuje przy 5790. |
| `[6755,6784)` | Te same 29 B w każdym rekordzie, początek `19 28 06 17 10 89 06 79 19 89 …`. Przeznaczenie nieustalone. |
| `[6784,21376)` | W dostępnych wycinkach same zera, także w ostatnim wycinku kończącym się przy 21376. |

W grupie `b0 b1 b2 b3 b4` confidence to `b0`. Znakowaną różnicę fazy tworzą `b1:b2[7:6]`, czyli `u = (b1 << 2) | (b2 >> 6)` i `phase = u >= 512 ? u - 1024 : u`. `−512` sygnalizuje brak prawidłowej fazy. Bajt `b2[5:0]` ma wartość `0x15`, a `b3 b4` to `55 55` we wszystkich 230824 widocznych grupach komórek. Przy zwijaniu formatu transportowego 4+1 kod zachowuje `b0…b3`, a `b4` pomija, tak jak sterownik EACA. To gotowa różnica faz L/R dla okna, obliczona w sensorze. W tych danych oba obrazy źrenicowe L/R są już zredukowane do fazy i confidence. [Parser Clark 0x1C10–0x1C34](../../camera-re3-20261130/evidence/clark-sensor-pd.asm) · [Przepakowanie EACA](../../camera-re3-20261130/README.md#proven--windows)

Archiwalny log obejmuje tylko 480–483 B z każdej porcji 965 B. Pierwsza porcja każdego rekordu daje 95 kompletnych okien. Początek, krok, nagłówek, stałe bity, powtórzenia i kodowanie fazy są zgodne w dostępnych danych. Łączna długość 965 B dla pierwszej siatki wynika też z pętli parsera Clark i kodu Windows. Bajty w lukach loggera i dokładny koniec powtórzeń pozostają do pomiaru. Nowy `pdafdiag=1` loguje porcje po 400 B, obejmuje całą płaszczyznę i pozwala uzupełnić mapę bez imputacji.

## Pętla ostrości

1. Obserwator przejmuje bufor tylko w trakcie divertu. Ścieżka `pdafrdi=1` sprawdza typ MPLANE, jedną płaszczyznę USERPTR, offset 0, pojemność 21376 B, wyrównanie adresu, uchwyt IFACE i flagę błędu. Sprawdza nagłówek i stałe bity całej pierwszej siatki. `used=965` oznacza liczbę bajtów przyjętą przez konsumenta, a `bytesused=0` pokazuje wartość deskryptora IFACE.
2. Bufor jest kopiowany do cache sesji. Most dopasowuje dokładny numer klatki BF, z limitem wieku 200 ms i oczekiwaniem na RDI do 12 ms. Po zmianie epoki strumienia próbka odpada. Przy braku próbki Windows AF biegnie zwykłą ścieżką BF.
3. Worker bierze 48 fabrycznych slope z rekordu OTP typu 1 w istniejącym `windows-owner-parsed-nvm.bin`. Dla okna interpoluje `phase*slope` w siatce 8×6 Sony i wykonuje arytmetyczne `>>13` jak LumiaDeviceMFT. Faza dodatnia obniża proponowany DAC, faza ujemna podnosi. Zakres fabryczny to 621–1481, z dalą po stronie mniejszych DAC i bliżą po stronie większych DAC. Przy przekazaniu do NIPS obowiązuje confidence ≥230, ważna faza i kandydat w zakresie aktuatora.
4. Siatka ma początek X=112 i krok 320 dla trybów 5344 px. Wybór Y wynika z `3152/3153` w tabelach Clark. Dla 5344×3744 lub ×4016 używamy Y=88, dla 5344×3006 lub ×3008 Y=224. Początek wejścia optycznego po zmianie cropu i znak na rzeczywistej scenie trzeba potwierdzić na telefonie. Ścieżka ruchu wykorzystuje istniejący import fazy NIPS i normalny wynik AF. Po ACK obowiązuje dotychczasowe oczekiwanie na świeżą klatkę po ruchu. NIPS może dalej używać BF i wybrać ruch inny niż diagnostyczne `minDefocusTarget`. [Tryby i rejestry](../../camera-re3-20261130/evidence/clark-modes.json) · [Konwersja MFT](../../camera-re3-20261130/evidence/mft-pdaf-convert.asm) · [Selekcja NIPS](../../camera-re3-20261130/evidence/nips-pdaf-consumer.asm)
5. Zrzuty z 7.12 zawierają `RESTORE_NATIVE reason=crop-change` po włączeniu widoku w tej samej sesji. Natywny CAF po takim przełączeniu nie dostanie wektora od workera Windows. W teście sprawdź, czy Windows AF wraca po ustaleniu kadru, i raportuj osobno awarię tego przejścia oraz brak fizycznego efektu fazy. [Log 7.12](../../camera-12l-20261129/af-diag-20261207/pdafinit.txt#L2825)

Przykłady z rzeczywistych prefiksów. DAC 901 jest pozycją odniesienia w teście jednostkowym przeliczenia. Odległość sceny i DAC w chwili przechwycenia tych okien nie ustalają wyniku optycznego.

| Zrzut i indeks komórki | Confidence | Faza | Defocus NIPS | Kandydat przy DAC 901 |
| --- | ---: | ---: | ---: | ---: |
| A, klatka 3, komórka 15 | 255 | +79 | +124 | 777 |
| A, klatka 3, komórka 42 | 239 | −292 | −318 | 1219 |
| 7.12, klatka 1136, komórka 15 | 255 | +140 | +221 | 680 |
| 7.12, klatka 1136, komórka 58 | 255 | −370 | −403 | 1304 |

## Stock `cal:0 settings:0`

Dwie flagi ustawia się przez callbacki sensora, przed parsowaniem klatki. Kod statystyk sprawdza flagę zdolności `+0x20C`, przekazuje 96 B spod `+0x210` do `imx230_update_PDAF_calibration` i cztery U16 spod `+0x204…+0x20A` do `imx230_update_PDAF_settings`. Pierwszy callback przyjmuje 48 wartości U16 little-endian. Drugi przyjmuje dwa przesunięcia siatki i indeksy początkowe X/Y, z granicami indeksów 15/11. `pdaf_ptr 0x0` w logu pokazuje brak danych fazy ze strony możliwości sensora. [Konfiguracja AF port](../../camera-re3-20261130/evidence/clark-pd-config.asm) · [Callbacki sensora](../../camera-re3-20261130/evidence/clark-sensor-pd.asm)

Fabryczne OTP Lumii ma rekord `[0x277,0x2D7)` typu 1, który Windows zachowuje jako `[0x72C,0x78C)` po parsowaniu. Dla wejścia Clark trzeba przekonwertować te 48 słów big-endian na little-endian i dostarczyć ustawienia zgodne z bieżącą tabelą ROI. Konfiguracja modułu Talkman nie deklaruje tylnego `EepromName`. Dostępny formater `sony_imx230` pochodzi z Clark, czyta strukturę EEPROM 8192 B i sprawdza sumę spod `0x1FFE/0x1FFF`. To inny kontrakt niż 768 B OTP Lumii. XML chromatix wybiera profile obrazowe, a przegląd lokalnego ABI nie wykazał ładowania pliku fazy lub ustawień przez ten XML. Sam plik z przeliczonymi 96 B nie uruchomi ścieżki stock. Wariant stock wymagałby zasilenia obiektu możliwości lub osobnego adaptera wywołującego oba callbacki przy zmianach trybu i potwierdzenia ich konfiguracji. Ta łatka korzysta z istniejącego OTP w workerze i własnej konsumpcji RDI. [Rekord NVM](../../camera-re3-20261130/evidence/windows-nvm-type1.asm) · [Formater EEPROM](../../camera-re3-20261130/evidence/clark-eeprom.asm) · [Lista profili](../../android-19/device/msft/talkman/configs/mot_imx230_chromatix.xml)

## Nałożenie i weryfikacja offline

Stosuj z katalogu `work` po stosie v22. Katalog `android-19-port/fixes-20261129-orig/v22` zawiera kopie sprzed nałożenia stosu. Skrypt testowy odtwarza dla trzech plików AF łatki re9, re10 i re11, porównuje wynik z drzewem v22, a potem sprawdza i nakłada nowe łatki w katalogu tymczasowym.

```bash
P=camera-re12-20261207/pdaf-fix
bash "$P/tests/offline.sh"
patch -p1 --fuzz=0 < "$P/patches/01-pdaf-rdi-v22.patch"
patch -p1 --fuzz=0 < "$P/patches/02-pdaf-default-off-v22.patch"
```

Skrypt testuje pięć prefiksów z telefonu oraz starszy test dekodera. Kompiluje obie jednostki Windows AF jako obiekty ARM32 Android i przenośny dekoder z testem jako AArch64 Android. Biblioteka i demon korzystają z zamrożonego ABI Clark/NIPS, więc moduły v22 w `Android.mk` są 32-bitowe. Kompilacja używa nagłówków Bionic i Clanga z drzewa, zapisy trafiają do `/tmp`. [Łatka AF](patches/01-pdaf-rdi-v22.patch) · [Domyślne propy](patches/02-pdaf-default-off-v22.patch) · [Wynik testów](evidence/offline.txt)

## Próba na telefonie dla Claude

Użyj obrazu v22 z oboma łatkami i zbudowanymi `/vendor/lib/libtalkman_windows_af.so` oraz `/vendor/bin/talkman-stock-afd`. Ustaw tylny aparat, Camera2, 1×, zwykłe zdjęcie JPEG 4:3 i wyłącz lampę. Zapisuj do `DCIM/LumiaCameraTest`. Postaw telefon na statywie. W dobrym świetle ustaw w centrum drobny druk lub ukośną krawędź w 30–40 cm. Za nim przygotuj drugi cel w co najmniej 5 m. Zmieniaj scenę przez zasłonięcie lub usunięcie bliskiego celu, bez zmiany zoomu, formatu i kadru w UI.

Z hosta po `adb root` i `adb wait-for-device` wykonaj trzy próby. Każda zaczyna się od restartu usług, ponieważ wrapper zapamiętuje program sensora. B mierzy fazę bez sterowania. C dodaje ruch fazowy. A/B/C używają `pdafdiag=0`. Osobną próbę D przeznacz na zrzut pełnej płaszczyzny z `pdafdiag=1`, który może opóźniać obsługę pierwszych klatek.

```bash
D=camera-re12-20261207/pdaf-fix/phone
mkdir -p "$D"
P=org.lineageos.lumiacamera
C="$P/net.sourceforge.opencamera.MainActivity"

start_pass() {
  local name=$1 transport=$2 motor=$3 diag=$4
  adb shell am force-stop "$P"
  adb logcat -b main -b system -b crash -v threadtime -T 1 > "$D/$name.logcat.txt" &
  LOG_PID=$!
  adb shell "
    log -t PDAF_AB BEGIN_$name
    setprop persist.camera.talkman.windowsaf 1
    setprop persist.camera.talkman.windowscaf 1
    setprop persist.camera.talkman.afframe 1
    setprop persist.camera.talkman.afregions 1
    setprop persist.camera.talkman.pdaf $transport
    setprop persist.camera.talkman.pdafrdi $transport
    setprop persist.camera.talkman.pdafall $transport
    setprop persist.camera.talkman.pdafprobe $transport
    setprop persist.camera.talkman.pdafbottom $transport
    setprop persist.camera.pdaf.enable $transport
    setprop persist.camera.talkman.pdafmotor $motor
    setprop persist.camera.talkman.pdafdiag $diag
    stop cameraserver
    stop qcamerasvr
    stop talkman-stock-af
    echo 0 > /sys/module/msm_csid/parameters/talkman_pdaf_csid_cfg22
    start talkman-stock-af
    start qcamerasvr
    sleep 2
    start cameraserver
    mkdir -p /sdcard/DCIM/LumiaCameraTest"
  adb shell 'getprop | grep -E "persist.camera.(talkman.(pdaf|windowsaf|windowscaf|afframe)|pdaf.enable)"' \
    > "$D/$name.props.txt"
  adb shell am start -W --ei android.intent.extras.CAMERA_FACING 0 -n "$C"
}

end_pass() {
  local name=$1
  adb shell log -t PDAF_AB "END_$name"
  adb shell am force-stop "$P"
  adb shell dmesg > "$D/$name.dmesg.txt"
  kill "$LOG_PID"
  wait "$LOG_PID" 2>/dev/null || true
  rg 'PDAFALL_TABLE|PDAF_DIVERT|PDAF_SHADOW|PDAF_NIPS|ORIGINAL_LENS_ACK|ORIGINAL_AF_STATE|RESTORE_NATIVE|New Res ID|missing configuration' \
    "$D/$name.logcat.txt" > "$D/$name.markers.txt"
}

# Wywołuj kolejno, z pomiarem opisanym poniżej pomiędzy start_pass i end_pass.
# start_pass A 0 0 0
# start_pass B 1 0 0
# start_pass C 1 1 0
```

W każdym przebiegu wykonaj trzy zmiany blisko→daleko i z powrotem. Przed każdą zmianą poczekaj na ustalenie ostrości. Oznacz moment zmiany `adb shell log -t PDAF_AB NEAR_TO_FAR_1`, następnie analogicznie `FAR_TO_NEAR_1` i kolejne numery. Najpierw obserwuj ciągły AF przez 5 s bez dotykania. Potem przy tej samej scenie sprawdź osobną próbę dotknięcia celu i zrób JPEG po ustaleniu ostrości. Zapisz czas do ostrego obrazu, liczbę wyraźnych przemiatów i ocenę tego samego fragmentu druku. Po każdej serii wywołaj `end_pass A`, `end_pass B` lub `end_pass C`. Jeżeli `crop-change` przerywa CAF, sprawdź, czy w stabilnym kadrze pojawia się nowy `ORIGINAL_AF_BEGIN` i zaakceptowany stan Windows AF. Zanotuj ten przypadek także przy powtarzaniu prób w 1080p.

| Próba | Oczekiwane logi i wynik |
| --- | --- |
| A | Windows AF z BF. PDAF wyłączone. To punkt odniesienia czasu i ostrości. |
| B | `PDAFALL_TABLE rc=0 phase_mask=0x6f`; `PDAF_DIVERT … used=965 bytesused=0 capacity=21376 usable=1 rdi=1`; `PDAF_SHADOW … layout=1 motor=0 calType1=1` po dopasowaniu statystyk. W 5344×3008 `layout=2`. |
| C | Na kontrastowym celu po ACK i świeżej klatce `PDAF_NIPS … confidenceCells=…`. Szukaj `action=2`, tego samego numeru klatki i zgodności `resultTarget` z `ORIGINAL_LENS_ACK physical`. Przy przejściu na dal powinien dominować ruch ku mniejszym DAC, a przy powrocie ku większym. Efekt do zaakceptowania to powtarzalna poprawa ostrości dali lub krótszy czas do tej samej ostrości względem A, przy zachowanej ostrości bliży. |

`PDAF_SHADOW` z samym `peak<230` oznacza, że w tej próbce brak komórek z wymaganą pewnością. Spróbuj kontrastowej ukośnej krawędzi w dobrym świetle. `used>0` potwierdza dekodowanie układu, `PDAF_NIPS` potwierdza import fazy, a ACK i ostrość dokumentują ruch optyczny. Stock może nadal zgłaszać `cal:0 settings:0` podczas B/C. Jeżeli C konsekwentnie jedzie w złą stronę, gubi obraz albo degraduje oba dystanse, wróć do A.

Na potrzeby pełnego zrzutu wykonaj `start_pass D 1 0 1` z obiektywem skierowanym na kontrastowy cel, odczekaj 5 s i wykonaj `end_pass D`. Odtwórz klatki z D i sprawdź je tym samym dekoderem. Gdy para początkowych klatek ma wyłącznie nieważną fazę, restartuj sesję D z aparatem skierowanym od razu na każdy z dwóch celów. Zachowaj pełne logi z obu odległości wraz z numerem trybu. Na koniec zastosuj propy A.

```bash
mkdir -p "$D/rdi"
python3 camera-re12-20261207/pdaf-fix/tests/rdi_logs.py --extract-full "$D/rdi" "$D/D.logcat.txt"
bash camera-re12-20261207/pdaf-fix/tests/offline.sh --full "$D/rdi/"*.bin
```
