# Lumia 950 RM-1104 · podział wzmocnienia a statystyki NIPS AEC

`01-wingainstats.patch` jest próbą laboratoryjną dla drzewa ROM v21. Przy `persist.camera.talkman.wingainstats=1` oryginalny Windows AEC z tylnego IMX230 dostaje wspólny DG w Q8, obejmujący zmienną składową Demux40. Bufory BG i BHIST zachowują zmierzone wartości. Kod ma domyślną wartość 0. Konfiguracja wydania v22 może ustawić `wingainstats=1` razem z `wingainsplit=1`, `ispgaincap=1` i istniejącym `windowsae=2`. Na telefonie z v21 `ispgaincap` było zapisane jako 0. Potrzebny jest wariant `TALKMAN_WINGAINSPLIT_LAB := true` i aktywna nakładka `longexp=1`, która publikuje historię pełnych nastaw sensora.

## PROVEN · Clark VFE40

- Replay oryginalnego Demux40 wykonuje programowanie 28 B od `0x424`. Dla 8× → 32× → 64× → 8×, przy AG 8× i sensor DG 1×, dynamiczny mnożnik Demux wynosi 1/4/8/1, reszta jest 1, a kody czterech kanałów Q7 to 141/563/1126/141. Zawierają bazowy mnożnik Chromatix 1,1. Wartości dynamiczne Q8, użyte przez łatę, to 256/1024/2048/256. [Replay Demux40](evidence/clark-demux.json)
- W `libmmcamera_isp_bg_stats44.so` (`0x16D4`), `libmmcamera_isp_bhist_stats44.so` (`0x14BC`) i `libmmcamera_isp_be_stats44.so` (`0x179A`) osobne konfiguratory kolejkują nastawy sprzętowe. Odpowiadające im funkcje `isp_pipeline40_parser_bg_stats` (`0x179C4`), `isp_pipeline40_parser_bhist_stats` (`0x18184`) i `isp_pipeline40_parser_be_stats` (`0x17C1C`) w `libmmcamera2_isp_modules.so` rozpakowują sprzętowe sumy, liczniki lub histogram. Brak w tych parserach przeliczenia przez bieżący gain Demux. Adresy są również offsetami pliku w segmentach tych ELF. MCT podaje mostowi AEC parę BG/BHIST z nagłówka typu 26, maska `0x480`, numer pod `+8`. BE ma własny strumień i nie należy do tej pary. [Odczyt ELF](build/isp.asm)
- W jądrze `msm_vfe40_get_stats_idx` mapuje BE/BG/BHIST na kanały 0/1/7. `msm_isp_stats_buf_divert` i zdarzenie stats biorą bieżący licznik `VFE_PIX_0.frame_id`. `msm_vfe40_reg_update` zapamiętuje licznik w chwili żądania i zapisuje maskę do `0x378`. IRQ bit 4 publikuje `ISP_EVENT_REG_UPDATE` dla PIX, po obsłużeniu stats IRQ w tym samym obiegu taskletu. Zdarzenie opisuje interfejs. Samo nie identyfikuje nowej wartości Demux ani próbki w BG, BHIST lub BE. Clark ma osobne wywołania listy nastaw (ELF `0x11C16`) i żądania register update (`0x11A9A`). [Wcześniejszy pomiar zdarzeń](../../camera-parity-20261113/full-plan/isp-frame-events-20261116/integrated/final-notes.md) · [Wcześniejsze łączenie RAW z metadanymi](../../camera-parity-20261113/full-plan/isp-prestats-20261116/frame-map/verification.json)

## PROVEN · Windows

| Etap | qccamcore8992.sys, VA / offset pliku | Wynik |
| --- | --- | --- |
| Program ChannelGain | 0x52074A / 0x11FB4A, 0x520C42 / 0x120042 | Kod rozdziela mnożnik kanałów i pozostałe DG. Replay wejścia 40× przy limicie 16× daje 16× w kanałach i resztę 2,5×. Następna ścieżka wysyła osiem bajtów w komendzie 0x59. Raport społeczności wskazał komendę do sprawdzenia. Jej odbiorca w qccamisp8992.sys, VA 0x41766A / plik 0x16A6A, pakuje cztery kody 12-bitowe i zapisuje je pod 0x428/0x42C. To te same adresy rejestrów kanałów co w sprawdzonym Clark Demux40. |
| Statystyki i gain | 0x53C3FA / 0x13B7FA, 0x53C41E / 0x13B81E | Ten sam odbiorca buduje deskryptor statystyk i uzupełnia jego ekspozycję oraz gain. Kod 0x539046–0x539052 pobiera parametry sensora przez metodę wirtualną +0x6AC. Pole ISP jest już w deskryptorze pod +0x130. |
| Wspólny DG dla 3A | 0x53906A / 0x13846A, 0x539074 / 0x138474, 0x539126 / 0x138526 | W deskryptorze +0x128 ląduje (sensorDG_Q8 × ispDG_Q8) » 8. Pola +0x12C/+0x130 zachowują składniki. Gałąź ze stanem zapisanym dla typu 4 (0x539326 / 0x138726) liczy ten sam iloczyn. Unicorn potwierdza oba warianty, w tym 383·513 po przesunięciu = 767. |
| Wejście do AEC | 0x493368 / 0x92768, 0x493A2C / 0x92E2C, 0x494104 / 0x93504, 0x494532 / 0x93932 | Istniejący port podaje oryginalnym normalizatorom BG/BHIST i wpisuje ET/AG/DG do CStatistics pod +0x48/+0x4C/+0x50. Replay potwierdza obliczenie efektywnej ekspozycji ET × AG × DG do +0x8A8 i reakcję oryginalnego solvera. |

[Wyciąg kodu ARM](evidence/windows-gain-stats.asm) · [Wynik replay PE](evidence/replay.json)

## INFERRED · punkt poboru, dopasowanie i ryzyko

- Hipoteza dla Clark VFE40 zakłada BG/BHIST po zmiennym wzmocnieniu Demux. W tej domenie trzeba przekazać NIPS właściwe DG. Zachowanie sum, liczników i histogramu unika błędów przy skalowaniu pomiarów z nasyceniem. Zgodność adresów rejestrów Windows z Clarkiem wzmacnia tę hipotezę. Źródła sterownika i ELF potwierdzają transport oraz rozpakowanie danych. Fizyczne połączenie wejść BG, BHIST i BE z wyjściem Demux pozostaje do pomiaru dla każdego bloku osobno. Port czyta wyłącznie BG i BHIST.
- Windows rozdziela sprzętowy ChannelGain i resztę, po czym konsumuje pole ISP w ekspozycji opisującej pakiet statystyk. To przesłanka dla domeny po ChannelGain. Fizyczny punkt poboru i liczba klatek od zapisu do zmiany próbki pozostają nieustalone również w Windows.
- Łata używa istniejącego dopasowania pełnej tabeli sensora do udanego zapisu I²C. Przy split skoki 8× ↔ 32× ↔ 64× mogą mieć te same rejestry AG i sensor DG, więc osobno sprawdza program Demux. Kod bierze obserwację dla tej samej sesji i profilu, sprawdza jedność sensor DG i brak reszty ISP, porównuje AG × DG z żądaniem i wymaga trzech kolejnych zdarzeń ze stabilnym kluczem programu. Dwie pominięte próbki na początku stabilnego odcinka wynikają z filtra w kodzie. Dotychczasowy czas ekspozycji nadal pochodzi z dopasowania tablicy rejestrów.
- Przy braku lub niezgodności programu kolejny pakiet nie trafia do solvera. Nadal obowiązują natywne ograniczenia wieku poprzedniej odpowiedzi i zachowanie AE lock. Po wygaśnięciu odpowiedzi zwykłe Auto wraca do AEC Clark. Szybkie zmiany światła, powtarzane programy ISP, brak znanego profilu, niejednoznaczna sesja lub długie przerwy mogą wydłużyć powrót do NIPS. Dodatkowe różnice wynikają z zaokrąglenia Clark float→Q8, kodów Q7, stałego gainu Chromatix i progów clippingu. Tryb OFF zachowuje dotychczasowe wejście AEC.
- Opcjonalne `persist.camera.talkman.wingainstatsdiag=1` loguje próbki BG/BHIST także w fazie A z kompensacją OFF i przy przejściach odrzuconych przez filtr. Domyślna wartość 0. Pomiary wchodzą po dotychczasowych bramkach Auto, bez lampy i z dostępną tabelą ekspozycji. Koszt sumowania siatki i logowania dotyczy fazy diagnostycznej.

## Weryfikacja offline

Z katalogu `work` uruchom `bash camera-re8-20261203/gainstats/tests/offline.sh`. Test kompiluje dwie jednostki ARM32, wykonuje test C i replay PE, sprawdza `patch -p1 --dry-run --fuzz=0` względem aktualnego v21 i porównuje wynik zastosowania w katalogu roboczym bajt po bajcie z kopiami w `src/`. NIPS dostaje dwa obszary o różnych poziomach CFA i histogramy z tych samych sztucznych siatek, przy 8333 µs. Dwie instancje z tym samym stanem początkowym dostają DG wyliczone przez PE i kod C. Trzecia używa dawnego DG=256. Na rampie są 24 zgodne odpowiedzi po 244 B, razem 5856 B. Wariant z DG=256 różni się w 18 odpowiedziach AE po 116 B, w tym po powrocie do 8× na skutek historii. Osobna próba sprzężenia zwrotnego przelicza luminancję jednolitej sceny z ostatniego ET/AG/DG i w obu instancjach daje flagę zbieżności na drugiej próbce przy ET 19 467 µs, AG Q8 2048 i DG Q8 558. Dla tej próby porównanie obejmuje dodatkowe 488 B odpowiedzi. Kolejne próbki modelu są podawane po przejściu filtra, więc dwie próbki solvera nie odpowiadają dwóm fizycznym klatkom. Sekwencja odrzuceń i opóźnienie dostarczenia programu są osobnymi testami C. [Wynik kompilacji i łaty](evidence/offline.txt) · [Wektory i hasze odpowiedzi](evidence/replay.json)

## Próba na telefonie po wgraniu v22

Polecenia są przeznaczone dla właściciela. W Aparacie 9656 lub nowszym wybierz Camera2, folder **`DCIM/LumiaCameraTest`**, zapis JPEG lub RAW+JPEG według fazy i wyłącz Living Images, zapis źródeł, lampę, HDR i Rich Capture. Ustaw statyw, neutralną kartę, klin szarości, ciemny druk i jasną łatę na skraju nasycenia. Ustaw 1×, stały WB i stałą ostrość. Użyj światła bez PWM. Powtórz tę samą geometrię i program oświetlenia w obu fazach.

Do oceny łaty porównaj **GB z GB** przy `wingainsplit=1`. Zestaw gain w AB Kit potwierdza ścieżkę zapisu i przywraca swoje właściwości. W obu uruchomieniach dodaje wariant A bez split jako kontrolę. Surowe logi fazy zawierają nowe markery, których zbiorczy licznik AB Kit jeszcze nie rozpoznaje. [Plan AB Kit](evidence/ab-plan.json)

```bash
o=camera-re8-20261203/gainstats
mkdir -p "$o/phone"
adb -s <SERIAL> root
adb -s <SERIAL> wait-for-device
phone() { adb -s <SERIAL> "$@"; }
phone shell getprop ro.product.device
phone shell mkdir -p /sdcard/DCIM/LumiaCameraTest
keys=(wingainstats wingainstatsdiag ispackdiag)
for k in "${keys[@]}"; do
    phone shell getprop "persist.camera.talkman.$k" | tr -d '\r' > "$o/phone/$k.before"
done
phase() {
    phone shell am force-stop org.lineageos.lumiacamera || return
    phone shell setprop persist.camera.talkman.wingainstats "$1" || return
    phone shell setprop persist.camera.talkman.wingainstatsdiag 1 || return
    phone shell setprop persist.camera.talkman.ispackdiag 1
}
phase 0
python3 -B camera-re7-20261203/abkit/ab_kit.py run gain --variant GB --case auto --case gain-film --count 3
phase 1
python3 -B camera-re7-20261203/abkit/ab_kit.py run gain --variant GB --case auto --case gain-film --count 3
```

W osobnym terminalu przed każdą fazą lub krótką próbą ustaw `FAZA=A`/`B` i przechwytuj od restartu kamery. AB Kit restartuje `qcamerasvr` dla zestawu gain. Ograniczony budżet logów `ISP_FRAME_EVENT` i `ISP_PROGRAM` uzasadnia powtórzenie pojedynczych przejść od świeżego procesu.

```bash
o=camera-re8-20261203/gainstats
FAZA=A
adb -s <SERIAL> logcat -b main -b system -b crash -v threadtime -T 1 |
    tee "$o/phone/log-$FAZA.txt" |
    grep --line-buffered -E 'WIN_GAIN_STATS|WIN_GAIN_SPLIT|ISP_(CONTEXT|EVENT|PROGRAM|FRAME_EVENT)|EXACT_SENSOR_PROGRAM|KERNEL_WRITE_SUCCESS|ORIGINAL_AEC_(ROUTE|SOLVER|APPLIED|CONTROL)|NATIVE_AEC_SOF|CAMIF|IOMMU|Fatal signal'
```

1. **Pole poboru i opóźnienie.** Przy stałym świetle i ręcznym czasie 1/120 s przejdź ISO 400 → 1600 → 3200 → 400 na tylnym aparacie, film 1080p30 i osobno podgląd zdjęcia. Jeżeli ISO jest ograniczone, użyj dostępnych plateau i odczytaj gain z logu. `WIN_GAIN_SPLIT` przy gainie 8/32/64 powinien dać AG 8, `analog_reg=0x1c0`, `sensor_dg_reg=0x0100`, ISP DG 1/4/8. Porównaj zmianę jasności wideo i stabilne poziomy RAW po odjęciu czerni. Dla kontroli RAW uruchom w obu fazach ten sam zestaw gain z argumentami `--variant GB --case iso400-16x9 --case iso1600-16x9 --case iso3200-16x9 --count 3`.
2. **BG/BHIST w Auto.** Most AEC pomija manual. Powtórz skoki światła z odcinkami 5 s i poziomami dobranymi tak, by osiągnąć okolice gain 8/32/64. Do wnioskowania o tapie wybierz odcinki ze stałym światłem i ET oraz AG, kiedy zmienia się jeszcze DG. Dla `WIN_GAIN_STATS_SAMPLE` zestaw `bgSum0/bgCount0` i `bhistPeakBin0`. Przy 1→4→8× Demux, stałym sygnale RAW i braku clipu, po odjęciu poziomu czerni oczekuj odpowiednio ok. 1:4:8 dla punktu po Demux albo ok. 1:1:1 przed nim. Oceń BG i BHIST oddzielnie. Zmiana licznika próbki lub nasycenie na którymś plateau wymagają powtórki na ciemniejszej planszy. Przy pojedynczej zmianie programu znajdź pierwszą trwałą zmianę statystyk. Zestaw `submitUs`, `kernelMonoUs`, `sensorProgramUs`, `observedUs`, sesję i tożsamość strumienia. Policz opóźnienie w klatkach tylko dla powtarzalnej, jednoznacznej korelacji także na skoku powrotnym. Zbieżność samych liczników, ruchomy ET lub równoczesna zmiana światła wykluczają takie przypisanie. Niezależne potwierdzenie BE wymaga przechwycenia także jego bufora. Do pomiaru W10M potrzeba osobnej próby śledzącej komendę ChannelGain i sprzętowe statystyki przy stałym świetle i ekspozycji dla tego samego strumienia Windows.
3. **Zbieżność.** Powtórz trzy przebiegi ciemnienie → rozjaśnianie z tym samym sterowaniem oświetleniem i blokadę/odblokowanie AE oraz ±1 EV. Dla typowego profilu w B oczekuj `status=accepted`, DG 256/1024/2048/256 przy odpowiednich plateau, a w przejściu `unsettled` lub `isp-unavailable`. Porównaj czas do stabilnego ET i gainu, medianę i RMS luma ostatnich 2 s każdego odcinka, `ORIGINAL_AEC_APPLIED` i udział powrotu do natywnego AE. Powtarzalne spadki do natywnego AE lub ciągłe oscylacje są podstawą do wyłączenia opcji w v22. Przód, ręczna ekspozycja i lampa są kontrolami bramek.
4. **Przywrócenie.** Po zakończeniu pozwól AB Kit przywrócić własne właściwości i preferencje. Przywróć trzy dodatkowe ustawienia, zakończ przechwytywanie i zrestartuj demon na zamkniętym aparacie. Pozostaw fotografie w katalogu testowym.

```bash
phone shell am force-stop org.lineageos.lumiacamera
for k in "${keys[@]}"; do
    saved=$(cat "$o/phone/$k.before")
    phone shell "setprop persist.camera.talkman.$k '$saved'"
done
phone shell setprop ctl.restart qcamerasvr
phone shell ls -lt /sdcard/DCIM/LumiaCameraTest
```
