# Autofokus Windows i port talkman v17

**Fabryczna ścieżka w badanym `qccamcore8992.sys` wybiera NokiaElfsPlugIn/NIPS.** Kod `af_single_is_needed_fine_scan` należy do osobnej instancji Qualcomm CAFElfs, której tworzenie omija domyślna konfiguracja konstruktora. NIPS ma własną korektę postawy soczewki. Oryginalny kod z DCC i NVM właściciela daje amplitudę **110 DAC**. Dla kompensacji DAC temperaturą nie znalazłem potwierdzonego toru. [Indeks odwołań](evidence/routes.txt) · [Replay](evidence/replay.json)

Zakres obejmuje tylny IMX230/BU24210 w RM-1104, lokalny obraz Windows i bieżące źródła ROM-u v17. Adresy zapisuję jako **VA / offset pliku**. Offset dla analizowanej sekcji `.text` WinCore to `VA − 0x400C00`, a dla `PAGE` to `VA − 0x418000`. Analiza offline, bez łatek, kompilacji, telefonu i zmiany właściwości. [Sumy wejść](evidence/input-sha256.txt) · [Stan v17](../../camera-parity-20261113/full-plan/STAN-APARATU-20261129.md)

## PROVEN · wybór toru AF

| Punkt | Dowód w badanym PE |
| --- | --- |
| Konstrukcja aparatu | `0x41FEBE / 0x1F2BE` wywołuje konstruktor `CCameraEngine` pod `0x41255C / 0x1195C`. Zapisuje `engine[0x167D1]=1` przy `0x4126BE / 0x11ABE` i `engine[0x167D2]=0` przy `0x4126C2 / 0x11AC2`. W indeksie odczytów literału `0x167D2` jedyny bezpośredni zapis to konstruktor. |
| Fabryka Qualcomm | `InitializeELFS` `0x41B854 / 0x1AC54` przy zerze `+0x167D2` skacze spod `0x41B878` do `0x41BAAE`, omijając `CreateAF` pod `0x41B954 / 0x1AD54`. Po włączeniu tej gałęzi potrzebne są jeszcze `GetSensorFixedFocus=0` i `GetSensorHasInternalAF=0`, odczytane przez sloty `+0x348/+0x35C` ustawień sensora. `SelectTuningData` przy `0x41BE4C / 0x1B24C` używa tego samego bajtu do bramkowania `GetChromatixAFData`. |
| Fabryka Nokia | Dalsza część `InitializeELFS` od `0x41BB8A / 0x1AF8A` czyta `+0x167D1`. Przy 1 wywołuje fabrykę Nokia `0x422834 / 0x21C34`, która zapisuje wtyczkę w `ELFS+0x50`. Konstruktor zapisuje vtable `0x5F21C8 / 0x1F13C8`. Jej slot `+0x14` ma wartość `0x53BF5D` z bitem Thumb. |
| Rozdzielenie na klatce | `0x414258 / 0x13658` wywołuje dyspozytor `0x422F3C / 0x2233C`. Qualcomm jest wołany przy `ELFS+0x14 != NULL` i aktywnym bajcie `ELFS+0x18`, przez slot `+0x18` tablicy `0x5F3090 / 0x1F2290` → `0x54B98C`. Nokia jest osobnym wywołaniem przy `ELFS+0x50 != NULL`, przez swój slot `+0x14` → `0x53BF5C`. Dyspozytor dopuszcza wywołanie obu obiektów w tej samej klatce, gdy oba istnieją i oba zwrócą powodzenie. |
| NIPS do wyniku | `0x53BF5C → 0x53C078 → 0x5393F8 → 0x452100` prowadzi przez wywołanie `0x45278C / 0x51B8C` do `0x48B500 / 0x8A900 → 0x4B5BC4 / 0xB4FC4 → 0x4E3FD4 / 0xE33D4`. `0x48B500` uruchamia normalizator BF `0x4B6318`, a `0x48B9D8` oblicza kolejne okno pomiaru. Inicjalizacja `0x451B78` konwertuje DCC/NVM przez `0x482848` i uruchamia adapter przez `0x48B200/0x48B310`. |
| Alternatywny rdzeń Qualcomm | `0x42229C → 0x54BABC` konstruuje CAFElfs z tabelą `0x5F3090`. `0x54B98C / 0x14AD8C` pomija rdzeń przy bajcie MobICaT `CAFElfs+0xC == 1` lub locku pobranym przez slot `+0x11C`. Po walidacji wejść ścieżka `0x54BC40 → 0x64BC8C → 0x658030 → 0x657E34 → 0x650D18 → 0x651494` dochodzi do stanu skanu. `0x651494` wywołuje stan fine `0x652F3C` lub procedurę pre-scan `0x653484` z dwoma wywołaniami selektora fine. Maska logowania `[0x6028BC] & 0x800` steruje wydrukami, w tym trzema adresami z zadania. |

Emulator wykonał osiem kombinacji wskaźników i bajtu aktywności dyspozytora z oryginalnymi vtable. Punkty wejścia wtyczek w tym teście rejestrowały wywołanie i zwracały 0. Osobny replay NIPS z oryginalnym tuningiem sprawdził punkt wejścia, korektę postawy i rdzeń wyszukiwania. Ślad objął `0x48B500`, `0x4B5BC4`, `0x4E6348` i `0x4E3FD4`. Kontrastowy przebieg BF zgadza się z poprzednim replayem dla każdej z 24 klatek i kończy kodem 4 z celem DAC 1213 na syntetycznej krzywej o piku 1200. [Konstruktor](evidence/core-constructor.asm) · [Inicjalizacja ELFS](evidence/elfs-setup.asm) · [Dyspozytor](evidence/elfs-dispatch.asm) · [Replay](evidence/replay.json) · [Punkt odniesienia](../../camera-re3-20261130/evidence/nips-replay.json)

## PROVEN · fine scan w kodzie Qualcomm i porównanie z portem

- **Wejście do fine scan.** `0x65206C / 0x23A06C` bierze `MaxPos` z tablicy pozycji `SAF+0x74` pod indeksem maksimum `**(SAF+0x28)`. Próg to U16 z tablicy od `SAF+0x1298`, indeksowany przez U16 pod `SAF+0x1526`. Gdy `mode==1` i flaga wideo jest równa 1, funkcja zwraca 0 przed sprawdzeniem twarzy. W pozostałych przypadkach wynik to OR z warunków `(firstSearch==1 && roiType!=2)`, `MaxPos >= próg`, `roiType==1` (twarz). Punkty `0x6520CE / 0x23A0CE` i `0x6521B0 / 0x23A1B0` ładują tekst logu w odpowiednich gałęziach. Wszystkie 72 kombinacje w macierzy Unicorn przeszły, w tym równość z syntetycznym progiem 700. Wartość 700 pochodzi z fixtury. [Instrukcje](evidence/qualcomm-fine-decision.asm) · [Wektory](replay.py)
- **Przejście oraz koniec skanu.** Po kwalifikacji piku `0x653912 / 0x23B912` i po spadku w odwróconym skanie `0x653A1C / 0x23BA1C` decyzja 1 kieruje do ustawienia fine. Decyzja 0 prowadzi do dopasowania piku lub, dla płaskiej krzywej w odpowiedniej gałęzi, do pozycji zastępczej. Płaskość korzysta z `FVmin/FVmax` i progu zwracanego przez `0x651D5C`. W stanie fine pierwsza iteracja przechodzi przez start `0x65336C`. Kolejne kończą po liczniku HW `peakDown >= 1` albo, przy polach `SAF+0x11BC==3` i `SAF+0x1534==2`, po `SW peakDown >= 1`. `0x652FCE / 0x23AFCE` loguje zakończenie, potem `0x655C64` dopasowuje pozycję maksimum, a `0x652908` przechodzi do jej osiągnięcia. [Fine i koniec](evidence/qualcomm-fine-complete.asm) · [Kryterium zakończenia](evidence/qualcomm-fine-stop.asm)
- **Liczby dotyczące FV i czasu.** W pre-scan kod rozróżnia przypadek pierwszych trzech próbek i sprawdza wzrost/spadek po ilorazach FV. W `0x654714 / 0x23C714` odrzuca `peakDown<3`, sprawdza silny spadek przy liczniku >4 lub >6 (tryb 1 i `roiType!=2`), a gałęzie stosują `FV/FVref` i próg tabeli BV zależny od trybu oraz liczby spadków. W `0x652BF0 / 0x23ABF0` długość ruchu powyżej połowy zakresu ustawia 1 klatkę zwłoki, a powyżej obciętych 2/3 zakresu ustawia 2. To progi w określonych stanach alternatywnego rdzenia, bez przypisania tabel BV do aktywnego profilu Lumii. [Pre-scan](evidence/qualcomm-prescan.asm) · [Spadek](evidence/qualcomm-fv-decrease.asm) · [Zwłoka](evidence/qualcomm-move-delay.asm)
- **Moto Clark.** Aktywny ELF v17 `libmmcamera2_q3a_core.so` przy pliku `0x175A8` ma osobne wywołania `af_continuous_search` i `af_single_search`. `af_single_is_needed_fine_scan` przy `0x2177C` również pomija fine w video CAF, dodatkowo pomija po dostępnej i pewnej fazie, a dla reszty zwraca `MaxPos >= próg || roiType==1`. W tym selektorze nie występuje warunek pierwszego skanu znany z WinCore. CAF Moto ma osobny monitor `0x14D2C` i wejście wyzwalania przez nową twarz `0x167D0`. Faza w stockowej konfiguracji Clark dla IMX230 pozostaje wyłączona. [ELF v17, selektor](evidence/moto-fine-decision.asm) · [Wywołania](evidence/moto-select-af.asm) · [Konfiguracja IMX230](../../camera-re3-20261130/README.md)
- **NIPS v17.** Worker wywołuje rzeczywiste `0x48B500/0x48B9D8`, a most używa `mode=0, controls=1` dla AUTO oraz `mode=1, controls=0/4` dla CAF wizjera/wideo. Wtyczka NIPS używa osobnego strojenia DCC dla światła i kroku, między innymi progów safe/unsafe 50/2 dla still i 50/6 dla wideo oraz czasu ustalania 20 ms i przetwarzania 8 ms. `afvideocaf=1` w v17 przekazuje wideo już przy inicjalizacji i odtwarza stan przy przejściu trybu. `afregions=1` obsługuje ROI i crop według reguł mostu, z wyborem największego ważnego pola. NIPS może po skoku PDAF zweryfikować pik kontrastem, co pokazuje wcześniejsze 24→8 klatek w kontrolowanym replayu. [Worker](../../android-19/device/msft/talkman/camera/windows_af/original_af_worker.c#L107) · [Most](../../android-19/device/msft/talkman/camera/windows_af/af_live_bridge.c#L314) · [Tuning](../../camera-re2-20261129/driver/AF.md) · [PDAF](../../camera-re3-20261130/evidence/nips-replay.json)

## PROVEN · postawa i temperatura

**Wejście postawy NIPS.** NokiaElfsPlugIn przy `0x53C6D0 / 0x13BAD0` odbiera z ESP przez IOCTL `0x22241C` rekord 36 B. Flaga akcelerometru i trzy floaty idą do `plugin+0x1B4/+0x1B8…+0x1C0`, żyroskop ma kolejne pole. `RunNips3AAndNokiaAnalyzer` podaje strukturę od `plugin+0x38` do `0x452100`, gdzie kod `0x45214A–0x452166 / 0x5154A–0x51566` zapisuje ją do `CSettings+0x358…0x364`. `0x48D610 / 0x8CA10` kopiuje tę grupę do `AFSettings+0x54/+0x58/+0x5C/+0x60`. `0x48B522 / 0x8A922` pakuje ją na stos i `0x4B5D5C / 0xB515C` woła korekcję `0x4E6348 / 0xE5748`. Używa ważności i trzeciej składowej, czyli Z. [Odczyt ESP](evidence/nokia-motion.asm) · [Przekazanie do NIPS](evidence/nips-run.asm) · [Kopia AFSettings](evidence/nips-af-settings-copy.asm)

W `icaros_cam_esp.sys` tablica IOCTL wskazuje `0x40261E / 0x1A1E` dla `0x22241C`. Funkcja `0x401EB8 / 0x12B8` woła `0x401F50` dla wejściowej temperatury i kopiuje 32 B ruchu z bufora przez `0x401C10 / 0x1010`. Osobno `0x401D38 / 0x1138` wpisuje pole termiczne spod `0x404344` do wyjścia `+0x20`. Bufor ruchu uzupełnia `0x401BA8 / 0x0FA8`, kopiując 32 B przekazane przez IOCTL `0x22240C`. W tych kopiach ESP zachowuje osie i jednostki nadawcy. W replayu do oryginalnego `0x401EB8` podano trzy wartości temperatury. Uchwyt termiczny przechwytywał argument i zwracał powodzenie. Wszystkie 36 bajtów wyjścia zgadzało się z wpisanymi do fixtury danymi ruchu i stanem termicznym. [Tablica IOCTL](evidence/esp-ioctl.txt) · [Przekazywanie danych ESP](evidence/esp-frame.asm)

**Wzór NIPS.** `0x48B310 / 0x8A710` liczy amplitudę `A = trunc_u32(float32(p/100) * (NVM[3] − NVM[2]))`, gdzie `p` to `iPostureCompensationPercentage` z tylnych ustawień AF `0AEACA05.dcc` od pliku `0x1972`. W replayu odczytane bezpośrednio z adaptera wartości to `p=100`, `NVM[2]=1190`, `NVM[3]=1300`. Zatem `A=110 DAC`. `0x4E6288 / 0xE5688` inicjalizuje cztery próbki zerami. Przy ważnej próbce `0x4E6348` dopisuje tylko Z i liczy średnią F32. Brak ważności zachowuje ostatnią średnią. [Konstrukcja adaptera](evidence/nips-init.asm) · [Korekcja](evidence/nips-posture.asm) · [Dekod DCC](../../camera-feature-restore/autofocus-windows-oct28/stock-settings.json)

```text
delta = -trunc_toward_zero(float32(A * clamp(meanZ, -1, 1)))
candidate = referenceDAC - delta
if abs(candidate - previousAdjustedDAC) >= 2:
    previousAdjustedDAC = candidate
adjustedDAC = clamp(previousAdjustedDAC, 0, nearLimitDAC)
```

Dla referencji 901 cztery ważne próbki Z=+1 od zera dały po kolei DAC 928, 956, 983 i 1011. Ustalone Z=−1 daje 791. Wektor z obliczoną zmianą o 1 DAC pozostawił 901. Sprawdziłem bajtowo pola `adjustedDAC`, `meanZ` i `delta` w 26 klatkach. `0x4B5DD8–0x4B5E0C / 0xB51D8–0xB520C` przesuwa kotwice i granice skanu o `−delta`, a logika ruchu uwzględnia też bieżący stan i wynik BF. Przesunięcie kotwicy o 110 DAC nie oznacza identycznego przesunięcia końcowego piku w każdej scenie. [Replay](evidence/replay.json) · [Użycie wewnątrz kontrolera](evidence/nips-controller-output.asm)

**Alternatywna korekta Qualcomm.** `af_util_get_lens_sag_compensation` pod `0x64E6B8 / 0x2366B8` wymaga obydwu flag, `tuning+0x474` i `core+0x4888`. Czyta Z z `core+0x4894` i liczy `g=Z/9.81f`. Dla `g>0` zwraca `−trunc((FF−FU)*g)`, dla pozostałych `−trunc((FD−FF)*g)`. W kolejności w pamięci kalibracja ma `FF/FU/FD` od `tuning+0x478/+0x47C/+0x480`. Dwadzieścia wektorów Unicorn potwierdza znaki, zerową odpowiedź przy braku flagi i przelicznik. To osobny ABI i osobna kalibracja od NIPS. [Instrukcje](evidence/qualcomm-gravity.asm) · [Replay](evidence/replay.json)

**Temperatura.** Sensor wystawia `0x013A`, a Windows używa temperatury do przetwarzania obrazu. WinCore `0x53C688–0x53C6D0 / 0x13BA88–0x13BAD0` podaje do ESP `(T+273)×10`, a dla `−128` wysyła 0. W tym samym rekordzie wyjściowym jest oznaczone pole `thermal`, przekazywane osobno do ustawień przez slot `+0x7A0`. W tylnym sterowniku sensora `0x415040 / 0x14440` dekoduje opcjonalny przelicznik odczytu temperatury, a `0x416450 / 0x15850` sprawdza temperaturę dla opcjonalnych bloków rejestrów warunkowych. Fabryczny `0AEACA05.dcc` ma blok SW `0x000C` od `0x2E4` bez podparametru 8 i bez kryteriów 9–14. W katalogu brak bloków warunkowych `0x001A–0x001F`. ESP przekazuje temperaturę do modułu `icaros_cam_esp_thermal.sys` przez IOCTL `0x222400`. Tam `0x40120E / 0x60E` odkłada ją do stanu i porównuje z progami powiadomienia termicznego. W prześledzonym NIPS przelicznik DAC bierze kalibrację NVM oraz akcelerometr. Dostępne ślady pokazują użycie temperatury sensora, lecz nie dają wzoru `T → DAC`. [R02](../../camera-parity-20261113/full-plan/r02-sensor-temp-20261121/README.md) · [ESP](../../camera-re5-20261130/sections/sensor.md) · [Katalog DCC](evidence/dcc-af-selection.txt) · [Warunki sensora](evidence/sensor-conditional.asm) · [Odbiorca termiczny ESP](evidence/esp-thermal.asm)

## INFERRED · granica dowodu i propozycja

Najmocniejszy wniosek dla fabrycznej Lumii to **NIPS w wizjerze, still i wideo**. Wynika z wartości konstruktora, bramki fabryki, odbiorcy statystyk i zgodności z oknami oraz stanami `AF.Results` w nagranym materiale Windows. Zachowane makernote nie rejestrują adresu funkcji na klatkę, a katalog ETL sesji jest pusty. Nie potwierdziłem, że w żadnej konfiguracji serwisowej nie da się ustawić `engine+0x167D2` inną drogą. Wniosek nie uzasadnia przeniesienia selektora Qualcomm do workera NIPS. Wzór postawy zakłada jednostkę liczbową Z używaną przez Windows, z nasyceniem przy ±1. Znak i orientacja osi na fizycznym egzemplarzu oraz wpływ ESP i firmware modułu na pozycję optyczną wymagają pomiaru. [Makernote R03/R04](../../camera-parity-20261113/full-plan/r03-af-20261122/README.md) · [Indeks bezpośrednich odwołań](evidence/routes.txt)

Późniejszy eksperyment może dostarczyć próbkowanie postawy do istniejącej ścieżki NIPS. Proponowana właściwość `persist.camera.talkman.afposture` ma domyślne `0`. Tryb `shadow` loguje przewidywaną korektę, a `1` podaje potwierdzoną próbkę do oryginalnego kodu. W `windows_af/af_live_bridge.c` próbka z usługi sensorów powinna być związana z orientacją fizycznego modułu i czasem monotonicznym klatki BF. Protokół `af_protocol.h` ma już `flags & 8` i `motion[0][3]`. `original_af_worker.c` kopiuje tę grupę do `AFSettings+0x54…+0x60`. Przy obecnych żądaniach mostu grupa pozostaje nieważna. W kolejnym etapie worker może logować odczyt stanu postawy po `0x48B500`, sprawdzając zgodność z hashem PE. [Most](../../android-19/device/msft/talkman/camera/windows_af/af_live_bridge.c) · [Protokół](../../android-19/device/msft/talkman/camera/windows_af/af_protocol.h) · [Worker](../../android-19/device/msft/talkman/camera/windows_af/original_af_worker.c#L111)

```text
przy zaakceptowanym BF z sesji NIPS dla tylnego IMX230:
    sample = świeża próbka akcelerometru przypisana do klatki
    if afposture in {shadow, 1} and sample.valid and axes_verified:
        xyz = przeliczenie z jednostek Androida na skalę i osie ESP
        loguj AF_POSTURE(frame, sample_timestamp, xyz, przewidywane_delta)
        if afposture == 1:
            request.flags |= 8
            request.motion[0] = xyz
    wykonaj zwykłe żądanie NIPS i obsłuż istniejące ACK ruchu
```

Konwersję i warunek świeżości należy ustalić na danych urządzenia. Ryzyka to odwrócony znak, obrót UI pomylony z orientacją sensora, ruch translacyjny zakłócający pomiar, skok przy wznowieniu i utrzymanie starej średniej po utracie próbek. Wariant aktywny powinien wrócić do zwykłego NIPS przez ponowną inicjalizację sesji przy trwałym braku danych. Zakres propozycji obejmuje dostarczenie danych postawy. [Pakowanie danych ruchu](evidence/nips-adapter.asm) · [Wektory brzegowe](evidence/replay.json)

## Plan prób na telefonie po tej analizie

Użyj tyłu, 16:9, 1×, filmu 1080p30, wyłącz HDR, lampę i HFR. W ustawieniach zapisu aplikacji wybierz **`DCIM/LumiaCameraTest`** i sprawdź ten katalog przed pierwszą klatką. Zmieniaj właściwości przy zamkniętym Aparacie. Każdy blok wykonaj przy tej samej pozie i oświetleniu, z pięcioma powtórzeniami każdego kierunku zmiany odległości. Poniższe polecenia są na późniejszą sesję userdebug.

```bash
D=camera-re6-20261203/afbranches/phone
P=org.lineageos.lumiacamera
mkdir -p "$D"
adb root
adb wait-for-device
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
adb shell ls -ld /sdcard/DCIM/LumiaCameraTest

props=(windowsaf windowscaf afvideocaf afregions afdiag afframe afhpf pdaf pdafmotor)
for k in "${props[@]}"; do
  adb shell getprop "persist.camera.talkman.$k" | tr -d '\r' > "$D/before-$k.txt"
done
adb shell getprop persist.camera.pdaf.enable | tr -d '\r' > "$D/before-native-pdaf.txt"
adb shell dumpsys media.camera > "$D/camera-before.txt"

adb shell am force-stop "$P"
for k in afvideocaf afregions afframe afhpf pdaf pdafmotor; do
  adb shell setprop "persist.camera.talkman.$k" 0
done
adb shell setprop persist.camera.pdaf.enable 0
adb shell setprop persist.camera.talkman.windowscaf 1
adb shell setprop persist.camera.talkman.afdiag 1

run_af () {
  adb shell am force-stop "$P"
  adb shell setprop persist.camera.talkman.windowsaf "$2"
  adb shell setprop persist.camera.talkman.afvideocaf "$3"
  adb shell setprop persist.camera.talkman.afregions "$4"
  adb shell log -t AFBRANCH "start $1"
  adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p "$P"
}
run_af A-Moto 0 0 0
# Po zakończeniu każdej serii uruchom następną.
# run_af B-NIPS 1 0 0
# run_af C-Video 1 1 0
# run_af D-Face 1 0 1
```

Log zbieraj w osobnym terminalu przed `run_af`, podmieniając nazwę bloku. Dla Moto zaznacz dotyk, start REC i zmianę celu w logu poleceniem `adb shell log -t AFBRANCH dotyk` lub odpowiednim znacznikiem. Stan Camera2 w A zapisuje klient testowy z `CONTROL_AF_STATE`, `SENSOR_TIMESTAMP` i ID klatki. Sam stockowy log mostu nie obejmuje pełnej telemetrii Moto.

```bash
D=camera-re6-20261203/afbranches/phone
FAZA=A-Moto
adb logcat -b main -b system -b crash -v threadtime |
  tee "$D/log-$FAZA.txt" |
  rg --line-buffered -i 'AFBRANCH|AF_DIAG_SET|ORIGINAL_AF_(BEGIN|STATE|WINDOW|EXTENDED_ROI|SETTLED)|ORIGINAL_LENS_ACK|ORIGINAL_CAF_(RUNMODE|LOCK)|RESTORE_NATIVE|WAIT_ORIGINAL_WINDOW|PDAF_NIPS|AF_POSTURE|Watchdog|Fatal signal'
```

| Blok | Scena i kryterium |
| --- | --- |
| A i B | Ukośna krawędź i drobny tekst przy 30 cm, drugi cel przy 2–5 m. Dotyk blisko→daleko i odwrotnie, potem jednolite tło i powtórka przy słabym świetle. Porównaj czas do blokady, liczbę ruchów, wynik i MTF50 w tym samym ROI. W B oczekuj `ORIGINAL_AF_BEGIN`, `ORIGINAL_LENS_ACK` i `ORIGINAL_AF_STATE`. Zaobserwowany `RESTORE_NATIVE` oznacz w zapisie serii. |
| B i C | W każdej serii trzy cykle wizjer→REC→pauza→wznów→stop z tą samą zmianą celu podczas nagrania i z blokadą CAF. W C sprawdź `ORIGINAL_CAF_RUNMODE`, kolejny start CAF z `controls=4`, czas do stabilizacji i liczbę zmian DAC po uspokojeniu sceny. Porównaj pierwszą klatkę po przejściu i FPS. |
| B i D | Twarz centralna, twarz boczna, dwie twarze na różnych odległościach, ten sam tor ruchu przy 1× i 2×. Zestaw `ORIGINAL_AF_EXTENDED_ROI`, okno BF i potwierdzony DAC z MTF w obszarze wybranej twarzy. |
| Postawa, osobno | Zamocuj tablicę i telefon we wspólnym uchwycie o stałej odległości około 2 m. Zmierz układy o osi poziomej, obiektywem pionowo ku górze i ku dołowi. W każdej pozie odczekaj 2 s po obrocie. Zrób serię w B i ręczny sweep Pro wokół ostrego ustawienia. Przy późniejszym buildzie porównaj te same pozycje z `adb shell setprop persist.camera.talkman.afposture shadow`, po zamknięciu sesji, i sprawdź znak zmierzonego maksimum wobec `AF_POSTURE`. Dopiero zgodność osi i kierunku pozwala porównać tryb `1`. |
| Temperatura, osobno | W stałej pozie i oświetleniu porównaj odczyt bezpośredni `0x013A` przy zimnym starcie oraz po rozgrzaniu w wizjerze. Jeśli sesja udostępnia już kanał R02, odczytuj `adb shell cat /sys/module/msm_sensor/parameters/talkman_sensor_temperature`. Zmierz maksimum MTF50 ręcznym sweepem i końcowy DAC AF. Bez prawidłowego odczytu temperatury sensora wynik jest porównaniem czasu pracy, bez interpretacji w °C. |

Po próbach skopiuj pliki z katalogu testowego i odtwórz zapisane wartości właściwości, zachowując ewentualne puste wartości. W razie testu dodatkowego buildu ustaw `afposture=0` przed zamknięciem próby.

```bash
adb shell am force-stop "$P"
adb pull /sdcard/DCIM/LumiaCameraTest "$D/"
adb shell dumpsys media.camera > "$D/camera-after.txt"
for k in "${props[@]}"; do
  adb shell "setprop persist.camera.talkman.$k '$(cat "$D/before-$k.txt")'"
done
adb shell "setprop persist.camera.pdaf.enable '$(cat "$D/before-native-pdaf.txt")'"
```

Na sesji Windows, jeśli jest dostępny ślad ETW lub debugger, rozstrzygające jest zapisanie wartości `engine+0x167D1/+0x167D2` po `InitializeELFS` i śladu slotów per klatka przy still, dotyku twarzy oraz 1080p. Punkty obserwacji to `0x422FBA` (CAFElfs), `0x4230F0` (Nokia) i `0x45278C` (NIPS). Przy braku śladu adresów użyteczne będą logi `RunNips3AAndNokiaAnalyzer` i `CAFElfs::RunViewFinderStats()`, z zapisem ustawienia masek logowania.

## Odtworzenie offline

```bash
O=camera-re6-20261203/afbranches
CORE=local-resources/extracted/windows-camera-audio/qccamcore8992.sys
python3 -B "$O/index.py" "$CORE" 167d1 167d2 41b854 5f3090 5f21c8 65206c 652f3c 48b500 4e6348
python3 -B "$O/replay.py"
```

Indeks używa istniejącego parsera PE i skanuje zakresy `.pdata` także w `PAGE`. Uwzględnia bezpośrednie gałęzie, referencje literałów i wyrównane wskaźniki. Wirtualne wywołania są rozpisane według konkretnych vtable. Replay używa istniejącego środowiska emulacji NIPS i pozostawia wyniki w tym katalogu. Dekoder R01 `parse_dcc` posłużył do odczytu katalogu DCC i bloku konfiguracyjnego sensora. [Kod replayu](replay.py) · [Dane](evidence/replay.json)
