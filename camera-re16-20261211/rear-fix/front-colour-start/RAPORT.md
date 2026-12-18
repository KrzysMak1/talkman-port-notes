# Lumia 950 · start podglądu przedniego aparatu

Przy starcie przodu port najpierw programuje **128 linii przy 1× (~2,10 ms)**, po czym przyjmuje z Windows AEC **4032 linie przy 16× (66 ms)** na podstawie jeszcze bardzo ciemnych statystyk. Statystyki pozostają ciemne przez kilka obiegów po potwierdzonym zapisie. W tym czasie solver utrzymuje maksimum, a pierwsze wyniki AWB trafiają do ISP podczas zmiany ekspozycji. Tylny aparat w tej próbie ma inny tor przejęcia AE i zaczyna od wyniku natywnego około **20 ms przy 1,15×**.

Poprawka jest za `persist.vendor.camera.talkman.re16.frontstart=1` (domyślnie `0`). Włącza start ekspozycji z inicjalizatora Windows, zabezpieczenie przed wczesnym skokiem i ponowne użycie świeżego WB przodu. Build i testy offline przeszły. Efekt od pierwszej widocznej klatki wymaga pomiaru na telefonie.

## Nagranie i kolejność zdarzeń

W próbkach co 0,1 s **f022–f027** są prześwietlone (ok. 0,6 s). Na **f028–f031** ekspozycja wraca, a zafarb przechodzi od ciepłego przez chłodniejszy. Od **f032** odcień zbliża się do ustalonego. Dla kontroli policzyłem średnie RGB w prostokącie 23–66% szerokości i 50–65% wysokości ekranu. Wynik **f022 = (254, 254, 254)**, **f028 = (167, 151, 112)**, **f032 = (131, 136, 128)** w skali 0–255. To pomiar skompresowanego podglądu. Numery f oznaczają próbki ekranu, a SOF i statsFrame oznaczają klatki wewnętrzne kamery. [Film](frontswitch.mp4) · [Montaż](montage-front-start.png)

| Zdarzenie | Linie w logu | Odczyt |
| --- | --- | --- |
| Przełączenie na przód | 2819, 3998, 4256, 4259 | Marker 20:29:25.029. Sesja `00020000`, 2592×1944. O 26.212 stary hook get10 zwrócił 128 linii i 1×, przed `STREAM ON` o 26.219. |
| Start LSC i brak wejścia AWB | 4222–4224, 4349 | RGB z natywnego zdarzenia daje w zaokrągleniu Q8 `G/R=158`, `G/B=114`, czyli RGB względem G około **1,62/1/2,25**. LSC z tego wyznacza **3945 K**, Q8 gain **2048**, strength **0,85**, mapę **601025a3**. `reason=2` oznacza brak dopasowanego, potwierdzonego programu, niespójny snapshot albo niedopasowanie linii z natywnym AEC. Sam kod powodu nie rozróżnia tych przypadków. |
| Pierwszy natywny SOF i pierwsze wejście solvera | 4372–4374, 4390–4391, 4421 | SOF4 żąda 611 linii i 1,884095×. Dla stats5 dopasowano program po bajtach z ACK `341/172`, 611 linii, FLL 2037, 10001 µs, AG/DG **455/271 Q8** i średnią luma **1**. |
| Skok Windows AEC | 4409, 4420, 4435–4436, 4450 | Stats5 → SOF5 o 26.405, **66000 µs**, AG/DG **2048/512 Q8**, **4032 linie**, 16×, natywne ISO 800, fabryczne ISO 1760. Kolejny ACK `341/173` potwierdza dopasowanie programu. Ślad stats6 pokazuje FLL **4041** i rzeczywiste **2048/511 Q8** (limit pola Ducati). |
| Opóźniona odpowiedź ekspozycji | 4450, 4481, 4490, 4514, 4601, 4621–4628, 4645, 4664, 4708 | Przy zgłoszonym programie 66 ms średnia luma stats6–8 nadal wynosi **1/4/4**, rośnie do **200** na stats9 i zostaje wysoka. Solver żąda maksimum do stats13, mimo bitu `converged=1` od stats6. SOF14 schodzi do 3780 linii/11,84×, SOF15 do 2988/6,56×, SOF16 do 2198/4,55× i SOF19 do 1370/4×. |
| Pierwszy Windows WB i przejście LSC | 4434, 4438, 4447, 4468, 4497, 4504–4505, 4523, 4589, 4858, 5579 | Pierwszy WB o 26.431 ma **2880 K, 256/275/400 Q8**. Przez pierwsze wyniki gain pozostaje taki sam przy CCT 2880 → 2875 → 2667. LSC po raz pierwszy używa bezpośrednio Windows CCT o 26.540 (**2875 K**). Późniejsze próbki WB mają **2935 K, 256/281/698** i **2810 K, 256/301/741**. LSC dochodzi do 2568 K, a WB klatki 106 do **2505 K, 256/331/901**. |
| Tył od otwarcia aplikacji | 1493–1496, 1597, 1622–1624, 1687, 1717 | LSC zaczyna od **3695 K**, Q8 `G/R=171`, `G/B=130`, gain 2048, strength 0,70. Także występuje `reason=2`. SOF3 żąda **1987 linii, 1,154645×**, a `route=native reason=6` wskazuje aktywny natywny pomiar flash/AUTO. Oryginalny WB kl. 4 daje **5406 K i 383/256/493 Q8**. |
| Powrót na tył | 6094, 7141–7143, 7287–7288, 7349, 7353 | Marker 20:29:32.112. Ponownie LSC start 3695 K, natywne **1987/1,154645×** i powód 6. Pierwszy Windows WB kl. 4 daje **5430 K, 383/256/493 Q8**. |

[Logcat z 20:29](switch.logcat.txt)

Replay oryginalnego LSC z frontowym DCC/NVM, wejściem 158/114 i Q8 gain 2048 odtworzył **całą mapę metadanych 17×13 × 4** z linii 4224, łącznie z FNV **601025a3**. Zakresy mnożników to **R 1,0006–3,7496**, **Gr 1,0086–3,6120**, **Gb 1,0000–3,4060**, **B 1,0023–3,3302**. Mapa opublikowana w metadanych obejmuje aktywne RAW 2592×1944. Most osobno skaluje siatkę do zapisu ISP, którego pełnych bajtów log nie zawiera. [Replay mapy](test-windows-start.py) · [Wynik](tests.log)

`startup=verified-front-init-registers` w linii 733 opisuje instalację tablicy callbacków. Linia 4256 potwierdza użycie hooka. Wartość 128 pochodzi z dopisku `initial_controls` Androida. Odpowiada `0x0202/03=00/80`, `0x0204/05=00/00` i DG `0x0100` dla każdego kanału. Dla programu 66 ms ślad ACK i tone odpowiada CIT `0x0FC0`, FLL `0x0FC9`, AG code `0xE0`, DG `0x01FF`. `WIN_FRONT_COLOUR_WINDOWS` w linii 4471 dodatkowo pokazuje AG/DG 2048/511, AWB 256/275/400 i CCT 2880 na wejściu obliczeń kolorów. Log rozdziela obliczenie, wysłanie i potwierdzony zapis. Brakuje powiązania ACK z fizyczną klatką, co widać w `physical_frame_bound=false`. Samo dopasowanie bajtów nie gwarantuje, że odebrane BG/BHIST powstały z tą nastawą. [Sterownik Ducati](../../../android-19/device/msft/talkman/camera/sensors/ducati/ducati_lib.c) · [Logcat](switch.logcat.txt)

Przejęcie zwiększa iloczyn czas × gain ok. **56×** względem pierwszej potwierdzonej nastawy 10 ms × 1,88. Wczesny, rzeczywisty kontrast sceny jest słabo widoczny w BG, a solver reaguje na obieg regulacji z opóźnieniem. AWB pracuje w legacy `{1,0,0,0}` (linia 4434), z pomijaniem pomiarów i bez zwykłego IIR. To wyjaśnia utrzymanie starych gainów nawet przy zmianie CCT. LSC stosuje potem inne mapy wraz z kolejnymi publikacjami. Z tego zapisu nie da się przypisać konkretnej części zafarbu do AWB, CCM i LSC osobno. [Logcat](switch.logcat.txt) · [RE16 AWB i LSC](../../v2/specs/awb-lsc-color-gamma-ltm.md)

Port zeruje sesyjne wyniki AE/WB i wymaga aktualnego ACK. WB z tyłu nie jest przenoszony na przód. Przed pierwszym oryginalnym WB log udostępnia tylko proporcje użyte przez LSC, więc bezwzględnych gainów i natywnego pola CCT w tym zdarzeniu nie można odtworzyć z tego logu. Wartość 3945 K jest CCT wyznaczonym przez LSC z tych proporcji i kalibracji frontu. Pierwsze LSC używa skalaru gainu z biblioteki sensora lub wartości natywnej w ISP. Odczyt z biblioteki jest last-program bez powiązania z sesją w tym miejscu. **2048 nie dowodzi 8× fizycznej ekspozycji pierwszej klatki ani pochodzenia z poprzedniej sesji.** Do nowej próby dodałem log natywnych gainów i CCT z początkowych zdarzeń WB. [Logcat](switch.logcat.txt)

## Inicjalizacja w kodzie Windows

- **AEC.** Replay ARM32 `qccamcore8992.sys` z lokalnym DCC i NVM wykonuje konstruktor `CResults` **0x48e878 → 0x48ec0c → 0x43f794 → 0x43f284**. `0x43f7e0` ładuje `0x3a98` (**15000 µs**), następnie kod ogranicza czas i Q8 gain do zakresu możliwości. Dla obu profili replay odczytał 15000/15000 przy `CResults+0x14/+0x18` oraz Q8 256 w slotach gain. To domyślny stan wyników 3A i udokumentowany punkt startu dla portu. Pierwszy fizyczny zapis w seryjnym Windows wymaga osobnego śladu sterownika na urządzeniu.
- **AWB.** Konstruktor adaptera **0x497048** z frontowym DCC/NVM daje RGB **256/256/256 Q8** i CCT **`0xffffffff`**, czyli jeszcze bez estymaty sceny. **0x496768** inicjalizuje bufor lokalnego wyniku, a **0x4977b8** rozwiązuje AWB z bieżących statystyk i kalibracji. Normalna ścieżka `control0=0` używa IIR **0x4b99d8**. Windows łączy decyzje z `Run3A` **0x452100** i oznacza `LastExposurePending` na podstawie porównania nastawy z danymi z klatki (**0x539028**). Port ma asynchroniczne mosty AEC i AWB oraz dopasowanie ostatniego zapisu, które nie dostarcza tej samej gwarancji.
- **DCC.** `0A214000.dcc` zawiera fabryczne tabele init/trybów Ducati oraz blok `0006` z LSC `03` (offset `0x01480`, 7 siatek 41×31), AWB `04` (offset `0x09fdf`, 28 punktów i kalibracja NVM) i AEC `05` (offset `0x0a5a6`, m.in. waga twarzy 60). Przysłona to f/2,40, bazowe ISO algorytmu 110. AEC ogranicza VF do 66 ms, przy AG do 8× i DG do 2× według obserwowanego wyniku. 133 ms dla `0006/05` i 200 ms dla `FE9B/05` dotyczą stilla. Przeniesienie 133/200 ms do startu VF zwiększyłoby ryzyko prześwietlenia. `windows_lsc` używa **0x4d5420** i CCT z bieżącego toru WB lub z projekcji odpowiedzi, z siatką dopasowaną do rzeczywistej geometrii sensora.

[Replay konstruktorów](test-windows-start.py) · [DCC przodu i DNG](../../specs/front-camera-and-dng.md) · [AEC i pending](../../specs/aec-gain-flicker-face.md) · [Run3A](../../decomp/qccamcore8992.sys/00452100_nips_run3a.c) · [Poprzedni raport przodu](../front/RAPORT.md) · [Raport frontstill](../codex-p2/RAPORT.md)

## Poprawka

| Miejsce | Zmiana |
| --- | --- |
| `windows_aec/{aec_startup.h,native_controls.c,front_start.h}` | Przy `windowsae=2` i `frontstart=1` pierwszy zakwalifikowany get10 podaje zwykłej ścieżce programowania **15 ms i gain 1×**, czyli **916 linii** w trybie z nagrania (2750/168 MHz), z ograniczeniem do aktywnego FLL minus margines. Warunki istniejącego hooka nadal wymagają przodu, zweryfikowanych tabel, pustego wyniku natywnego i pierwszej konfiguracji przed SOF. |
| `windows_aec/aec_live.c` | Przez **750 ms od pierwszego kwalifikowanego SOF** zachowuje natywną nastawę, jeśli ważny wynik Windows proponuje więcej niż **2× iloczyn linii i gainu** natywnego AEC. Solver nadal dostaje próbki. Gdy nastawa mieści się w progu albo okno minie, zwykła publikacja wraca. Z tego okna nie jest publikowana próbka niezależnego solvera `frontstill`. |
| `windows_awb/windows_awb_bridge.c` | Przy `windowsawb=1` zapamiętuje wyłącznie faktycznie przekazany wynik AUTO z przodu, po pierwszej sekundzie konfiguracji, z pełną 113-bajtową odpowiedzią i `skip=0`. Cache jest w RAM procesu, obowiązuje do **10 s** przed nową sesją i do **750 ms od konfiguracji** nowej sesji. Pierwszy świeży wynik lub ręczne sterowanie, lock albo flash kończą użycie cache. Wartość startowa zmienia pola RGB/CCT w zwykłym zdarzeniu MCT, bez publikacji rekordu pomiarowego do ARC lub CCM. |
| `windows_awb/original_awb_worker.c` | Samodzielny frontowy AWB włącza ustawienia **`{0,1,0,0}`** i pozostawia dobór przysłony frontowemu DCC. Tył zachowuje własną wartość `re16.awb`, a AWB wewnątrz AEC zachowuje `re16.aecawb`. |
| `windows_lsc/lsc_isp_bridge.c` | Podczas pierwszych przeliczeń, jeśli dostępny jest cache jedynej skonfigurowanej sesji frontu, używa jego CCT w tym samym żądaniu do oryginalnego LSC. Wpis startowy nie dostaje flagi `originalAWB=1` ani metadanych lux z innej sesji. Gain LSC nadal pochodzi z dotychczasowego źródła. |

Domyślnie działają tylko maksymalnie cztery nowe logi natywnego WB na przednią konfigurację. Dobór **750 ms**, **2×**, **10 s** i czasu dojrzewania cache **1 s** jest polityką portu do próby A/B. Pierwszy zimny WB pozostaje natywny do pierwszego wyniku live, bo stan inicjalny Windows nie podaje CCT sceny. Nie zmieniałem DCC, sterownika sensora, opóźnień pipeline ani formatów IPC. Kopie sprzed edycji są w [orig](orig/) z [sumami SHA-256](orig.sha256). Odczytałem snapshoty `neon-p3/orig` i `codex-p2/orig`, a bieżące zmiany tonu, `re16.aecawb`, parowania LSC lux/gain i `frontstill` pozostały w drzewie. Zapytania do `graphify-out-src/graph.json` z katalogu projektu wskazały głównie węzły systemowe. Ślad mostów odtworzyłem z lokalnych źródeł.

## Testy i moduły

- **Test nowego kodu.** `bash camera-re16-20261211/rear-fix/front-colour-start/run-checks.sh` sprawdza get10 i wynikowe rejestry dla ośmiu rzeczywistych tabel trybów Ducati, próg na wejściu z logu, wygaśnięcie osłony oraz granice czasu i danych cache. Replay PE potwierdza parametry inicjalizacji Windows dla przodu i tyłu. Test hosta sprawdza logikę C. Układ ARM32 sprawdza build Androida. [Log](tests.log)
- **Regresje.** `neon-p3/run-checks.sh` przeszło z `regression_exit=0` razem z testami codex-p2 i v2, w tym parserem `frontstill` i kontrolami IIR/skip, LSC oraz tone index. [Log](regression.log)
- **Build.** Żądane `m -j12 libtalkman_windows_af libtalkman_windows_awb libtalkman_windows_lsc talkman-stock-awbd` przez `build-host/run-ubuntu` zatrzymało się na `out/.path_interposer_log`, `setsockopt: operation not permitted`. Bezpośrednie Kati z istniejącymi danymi Soong i Ninja `-j12` pod `out/.lock` w tym samym Ubuntu zainstalowały wszystkie cztery cele, **24/24**, `kati_ninja_exit=0`. Instalowane ELF-y są ARM32. [m](build-m.log) · [Kati i Ninja](build-kati-ninja.log)

Artefakty z `android-19/out/target/product/talkman/vendor/`, do wgrania w późniejszej próbie jako komplet:

| Plik na urządzeniu | SHA-256 |
| --- | --- |
| `/vendor/lib/libtalkman_windows_af.so` | `62f0b093db628b57ebedd7e33bb20cd041568f9cd0a0f0879e88b450576796c3` |
| `/vendor/lib/libtalkman_windows_awb.so` | `d2ab66a1fd9d0a6c40ab6ea87e3b031693aa8fb6286e73111b96f9587449c5a1` |
| `/vendor/lib/libtalkman_windows_lsc.so` | `66916c4143ce993be6ebc2a1d053cb133ff6aa41087ff2bd6d44e89db5a92931` |
| `/vendor/bin/talkman-stock-awbd` | `07e4b61bc7ec7283294f2f22dad7d8b87e071e5b4d6760ad30176a249028b4f9` |

## Próba A/B na telefonie

1. Użyj tego samego kadru, aplikacji i oświetlenia. Zachowaj `persist.camera.talkman.windowsae=2`, `persist.camera.talkman.windowsawb=1` oraz dotychczasowe propy LSC/geometrii (`winlsc`, `winfrontlsc`, `windowsgeometry`). Porównaj `persist.vendor.camera.talkman.re16.frontstart=0` i `1`. Zmieniaj wartość przy zamkniętym aparacie i otwieraj nową sesję.
2. Nagraj ekran i logcat z markerami `RE16MARK app_start/switch_to_front/switch_to_rear`. Powtórz tył → przód → tył z zimnym procesem kamery. Potem trzymaj przód przez kilka sekund, przełącz na tył i wróć na przód w mniej niż 10 s bez restartu procesu, żeby zmierzyć cache WB. Zrób po kilka powtórzeń w tym samym ciepłym świetle i w jasnej dziennej scenie.
3. Porównaj od **pierwszego widocznego obrazu przodu** liczbę próbek 0,1 s z clippingiem na tej samej ścianie i czas do stabilnego CCT/gainów oraz wyglądu neutralnej planszy. Oddzielnie zmierz odstęp marker → obraz, żeby łączny czas startu aplikacji nie maskował skoku ekspozycji. Dla klatki fizycznej potrzebny jest pomiar z timestampowanym RAW lub osiągalna korelacja sensora z SOF.
4. Przy `0` oczekuj `NATIVE_AEC_STARTUP_PROGRAM … lines=128`. Przy `1` oczekuj `RE16_FRONT_START_AE_INIT source=Windows-CResults targetUs=15000 lines=916 gain=1.000000` w trybie z nagrania. Jeśli duży skok nadal zostanie obliczony, oczekuj `RE16_FRONT_START_AE_DEFER … nativeLines=… windowsLines=…`, `route=native reason=7`, a następnie `route=original reason=0` i `ORIGINAL_AEC_APPLIED`. W obu wariantach `RE16_FRONT_START_WB_NATIVE` mierzy natywny RGB/CCT przed pierwszą podmianą.
5. Przy `1` sprawdź `RE16_AWB_CONTROLS profile=1 enabled=1 control0=0 control1=1`. Przy ciepłym powrocie szukaj `RE16_FRONT_START_WB_SEED source=previous-front` i `RE16_FRONT_START_LSC source=previous-front`. Potem `ORIGINAL_AWB_APPLIED` i `LSC_CCT_SOURCE sensor=1 originalAWB=1` powinny pokazać bieżącą scenę. W bardzo jasnej i ciemnej scenie zmierz, czy seed daje krótkie przesterowanie lub niedoświetlenie. Sprawdź również ręczny AE/WB, lock, wideo i zdjęcie po ustabilizowaniu.

Ryzyko dotyczy głównie odmiennej sceny po szybkim powrocie. Cache może mieć chwilowo zły odcień, IIR może spowolnić duży skok temperatury, a natywne AEC może reagować inaczej w głębokim cieniu. Po 750 ms solver może nadal zażądać 66 ms, jeśli wynika to z meteringu. Próg nie ogranicza zwykłych nastaw po oknie startowym. Wyłączenie propa przywraca poprzednią politykę od kolejnego otwarcia. W tej rundzie wszystkie prace wykonano offline, bez ADB, flashowania i commitów.

## Runda 2

### Dowód z A/B 12.12 o 21:08

Porównałem oba przełączenia tył → przód. W środkowym wycinku 45–55% szerokości i wysokości, w skali 0–255, `fs0` daje na f028 **247/245/231**, a `fs1` **219/195/27**. Przy drugim przełączeniu f140 daje odpowiednio **245/249/241** i **151/128/1**. W tym wycinku `fs1` kończy przy 127/140/129 na f046 i 128/140/130 na f160. Liczby zależą od wycinka, więc do porównania z celem 127/123/126 należy użyć tego samego obszaru, co w pomiarze bazowym. Numery f oznaczają próbki ekranu co 0,1 s. [Montaż](ab-montage.png) · [Pomiar](measure-ab.log) · [Skrypt](measure-ab.py)

| Hipoteza | Wynik w logu i w replayu |
| --- | --- |
| Zamiana R/B lub błędna skala Q8 | `fs1:11498` zapisał 256/330/918, a `fs1:11514` odczytał na wejściu CCM w ISP **1,000000/1,289062/3,585938** i CCT 2483. To kolejność RGB i skala 1/256 używana także w zwykłych zdarzeniach AWB. W `fs1:11797` pierwszy bieżący wynik zastąpił go przez **256/275/400**, a `fs1:11828` pokazuje na wejściu CCM **1,000000/1,074219/1,562500**. Log potwierdza ABI do konsumenta ISP. Odczytu fizycznych rejestrów WB w tym materiale brak. |
| CCT i moment zapisu cache | Cache aktualizował się przy każdej późnej publikacji pełnego, niepominiętego AUTO z przodu. `fs1:7238` potwierdza 2483 K i 256/330/918 ze źródłowej klatki **109** pod koniec pierwszej sesji. `fs1:7640–7641` pochodzi z wygaszania tej sesji po markerze **rear1**, gdzie natywny CCT wynosił 2423 K. Przy właściwym drugim starcie `fs1:11497–11498` natywny stan inicjalny ma 4666 K, a cache przekazuje 2483 K. W tym samym świetle seed był blisko późnego WB (2491 K i 256/330/928 po drugim przełączeniu). |
| LSC z poprzedniej sesji | Pierwszy zimny start `fs1` ma już żółty obraz, choć LSC działa z bieżących proporcji i startuje przy **3945 K** (`fs1:5364`). Warm start rzeczywiście użył **2483 K** przy gain Q8 2048 (`fs1:11555`). W replayu PE zmiana 2483 → 2590 K przy tym samym gainie daje poniżej **0,2%** różnicy w środku każdego kanału siatki metadanych i maksymalnie **1,57%** w dowolnym węźle B. |
| IIR przy starcie WB | Po zimnym starcie, bez cache, `fs1:5449` publikuje 2590 K i **256/275/400**, a `fs1:5723` nadal ma B **408**. Warm start przechodzi z B=918 do B=400 przy pierwszej publikacji live i ma B=406 jeszcze na klatce źródłowej 17. B=400 to **44%** późnej korekcji B. W `fs0` przy legacy pierwsza publikacja live też ma 400, lecz już następna ma B=763 (`fs0:5440,5477`). Kontrolowany replay tej samej sekwencji BG/BHIST potwierdza mechanizm filtra niezależnie od różnicy AE pomiędzy nagraniami. |
| Prześwietlenie mimo defer | Zimny tor dopuścił **3765 linii × 11,65625** (`fs1:5588`) ok. 366 ms po pierwszym SOF. Warm dopuścił **3675 × 10,6875** o 21:08:30.490. W jednostkach czasu równoważnego przy 1× daje to **718 i 643 ms** wobec **280 i 284 ms** po ustaleniu. Warunek `>2× native` przestał blokować wynik, gdy rósł natywny iloczyn. Natywny fallback **2037 × 9,614852** o 21:08:30.698 sam dawał około **321 ms**. Zimny BG doszedł z luma **32** na stats14 do **83–91** na stats19–21 i wrócił do **39** na stats34–36. ACK nie przypina programu do fizycznej klatki BG. |

[Log fs0](ab/fs0.logcat.txt) · [Log fs1](ab/fs1.logcat.txt)

W replayu `0x4977b8` obie konfiguracje dostają te same trzy ciemne próbki (skalowanie zarejestrowanego frontowego BG/BHIST z wcześniejszej sesji) oraz potem identyczne poprawnie eksponowane próbki. Ich światło ma inny CCT niż A/B. Z `{0,1,0,0}` pierwsza dobra próbka zmienia CCT z 6398 na 6394 K i zostawia **256/275/400**. Z `{1,1,0,0}` ta sama próbka od razu daje **5352 K i 263/256/312**, czyli wynik, przy którym następne identyczne próbki pozostają, ze `skip=0`. To izoluje wpływ IIR na utrzymanie wczesnego WB. Nie ma surowych BG/BHIST z próby o 21:08, więc replay nie przewiduje dokładnego RGB ekranu ani udziału dalszego przetwarzania. [Replay AWB i LSC](test-awb-start-replay.py) · [Wynik](awb-lsc-replay-round2.log)

**Windows.** Inicjalizator `0x497048` z frontowym DCC/NVM daje RGB **256/256/256 Q8** i CCT **0xffffffff**. Normalny solver `0x4977b8 → 0x4b9570 → 0x4b99d8` używa statystyk z bieżącej sesji i IIR. Brak estymaty sceny w konstruktorze i osobny `LastExposurePending` w Run3A odróżniają ten start od przeniesienia 2483 K oraz od asynchronicznych publikacji w porcie. [Replay inicjalizatora](test-windows-start.py) · [Run3A](../../decomp/qccamcore8992.sys/00452100_nips_run3a.c)

### Zmiana za `frontstart=1`

- **AWB.** W samodzielnym AUTO przodu `{1,1,0,0}` działa przez **750 ms od pierwszego żądania danego połączenia solvera**. Solver potem przechodzi na `{0,1,0,0}` z zachowaniem historii bieżącego adaptera. W obu fazach `control1=1` wyłącza pomijanie próbek. Usunięty cache między sesjami oznacza natywny WB do pierwszej publikacji live. Ten sam ABI Q8 → RGB float i CCT obsługuje bieżące wyniki. Wewnętrzny AWB AEC nadal podlega `re16.aecawb`.
- **LSC.** Bierze proporcje z bieżącego zdarzenia WB, a po skojarzeniu oryginalnego wyniku używa bieżącego CCT i, tam gdzie był dostępny, jego gain/lux. Usunięto osobny odczyt CCT z poprzedniego przodu.
- **AE.** Pozostaje inicjalizacja **15 ms × 1** przed SOF. Od pierwszego aktywnego SOF, w AUTO z EV=0, limit **280 000 µs × gain** działa przez **1 s** i rośnie liniowo do maksimum trybu przez kolejną sekundę. Ogranicza czas w liniach przy zachowanym gainie zarówno dla wyniku Windows, jak i dla natywnego fallbacku przy braku świeżej odpowiedzi. Skrócona nastawa jest oznaczana jako nieustalona i nie publikuje powiązanej krzywej gamma z nieskróconego wyniku AE. AE lock może zachować rzeczywiście wysłaną nastawę. Okno publikacji pomocniczego `frontstill` zaczyna się po zakończeniu osłony. Tryb manual, EV różne od zera, blokada i flash omijają osłonę. Limit jest dobrany do tej próby, więc w dużo ciemniejszej scenie może przez chwilę ograniczyć jasność.

### Oczekiwane linie logu w kolejnej próbie

```text
RE16_FRONT_START_AE_INIT source=Windows-CResults targetUs=15000 lines=916 gain=1.000000
RE16_FRONT_START_WB_NATIVE CCT=... gains=.../.../...
RE16_AWB_CONTROLS profile=1 enabled=1 control0=1 control1=1 aperture=profile-tuning
RE16_FRONT_START_WB phase=fast frame=... control0=1 control1=1
ORIGINAL_AWB_APPLIED profile=1 source_frame=... CCT=... gainsQ8=.../.../...
LSC_CCT_SOURCE sensor=1 originalAWB=1 sourceCCT=... consumedCCT=...
RE16_FRONT_START_WB phase=steady frame=... control0=0 control1=1
```

Dla powtórzonych żądań AE z próby obowiązuje poniższy limit. W nowej próbie numery i wartości żądań wynikną z zamkniętej pętli z nowymi nastawami. Przy redukcji w natywnym fallbacku linia ma `route=native`, a `statsFrame=0` oznacza brak świeżego wyniku.

```text
RE16_FRONT_START_AE_LIMIT route=original nativeFrame=... statsFrame=... budgetUsGain=280000 requestedLines=3765 appliedLines=1467 gain=11.656250
ORIGINAL_AEC_APPLIED profile=1 ... lines=1467 gain=11.656250 ... converged=0 lock=0 source=startup-limited
RE16_FRONT_START_AE_LIMIT route=original nativeFrame=... statsFrame=... budgetUsGain=280000 requestedLines=3675 appliedLines=1600 gain=10.687500
```

Po przejęciu z wynikiem pod limitem lub po wygaśnięciu osłony źródło to `original-116-byte-result`. Na starcie A/B sprawdzić brak `source=previous-front` i `AE_DEFER`, przyrost B po pierwszych użytecznych statystykach oraz RGB i clipping w tym samym wycinku każdego nagrania. Dla `frontstart=0` start AE pozostaje przy 128 liniach, a ustawienia AWB zależą od `re16.awb` jak wcześniej. Runda 2 była offline. Docelowe RGB i brak prześwietlenia po zmianie wymagają jeszcze pomiaru na telefonie.

### Weryfikacja i artefakty

Test hosta potwierdza oba limity z okna A/B, ograniczenie natywnego 2037 × 9,614852 do 1779 linii, pozostawienie ustalonego 2833 × 6,035156 oraz granice czasowe i programowanie w ośmiu tabelach Ducati. Przeszła też pełna regresja neon-p3, codex-p2 i v2. Pierwsze uruchomienie regresji wykryło zmianę zapisu stałej bazowej `{0,1,0,0}` w teście `test_source_wiring_and_gating`. Przywróciłem jawny zapis ścieżki bazowej, dodając osobny wyjątek dla startu. Po tym pełna regresja przeszła. [Host i inicjalizacja](tests-round2.log) · [Regresja](regression-round2.log)

Kati i Ninja w Ubuntu zainstalowały cztery cele, a końcowa inkrementacja skompilowała finalnego workera. Sprawdziłem typ ELF ARM32 i spakowałem kopie z tego builda w `round2/vendor/`. [Build 24/24](build-kati-ninja-round2.log) · [Końcowy build 5/5](build-kati-ninja-round2-final.log) · [Skrypt](build-round2.sh) · [SHA-256 modułów](round2/SHA256SUMS)

Kopie ośmiu edytowanych plików są w [orig2](orig2/) z [sumami SHA-256](orig2.sha256). Zmiany źródłowe obejmują tylko `windows_aec/`, `windows_awb/` i `windows_lsc/`. Praca bez ADB, flashowania i commitów.

## Runda 3

### Pomiar 12.12 i rozpoznanie

Średnie RGB policzyłem w środkowych 10% szerokości i wysokości, co 0,1 s. Wartości właściciela z jego wycinka są podane w opisie próby. Numer `f` poniżej oznacza próbkę nagrania ekranu. `statsFrame` i `aecSof` oznaczają klatki kamery. Nagranie nie ma wspólnego znacznika z fizycznym SOF, więc porównanie czasu od pierwszego obrazu z czasem od pierwszego SOF wyznacza okno zdarzenia. ACK potwierdza program rejestrów i ma w logu `physical_frame_bound=false`. [Próbki RGB](measure-round3.csv) · [Skrypt](measure-round3.py) · [Montaż tyłu](rear-start/rear-montage.png) · [Montaż przodu](ab2-montage.png)

| Przebieg tyłu | Pierwszy obraz w wycinku i zmiana jasności | Pierwszy natywny SOF i zmiana potwierdzonego programu po plateau |
| --- | --- | --- |
| [v0r1](rear-start/v0r1.logcat.txt) | f030 **79/64/0**, f031 **120/109/17**, f035 **129/136/118**. R na f056–062 **130 → 146 → 130 → 125 → 145 → 133 → 129**. | l. 1329 **21:33:27.227**. Od l. 1816 hash `46471732`, l. 3163 **21:33:30.210** → `924c0c60`, l. 3210 **30.336** → `9853060a`, l. 3225 **30.377** → `46471732`, l. 3275 **30.502** → `924c0c60`. |
| [v0r2](rear-start/v0r2.logcat.txt) | f028–031 **61/47/0 → 98/85/4 → 132/118/19 → 128/127/109**. R na f055–058 **133 → 116 → 148 → 135**. | l. 1315 **21:33:39.349**. Od l. 1753 `46471732`, l. 2666 **21:33:42.209** → `924c0c60`, l. 2711 **42.335** → `9853060a`, l. 2732 **42.376** → `46471732`, l. 2777 **42.502** → `924c0c60`. |
| [v1r1](rear-start/v1r1.logcat.txt) | f033–035 **52/41/0 → 109/109/50 → 124/128/109**. Ten przebieg ma przede wszystkim spadek R na f056 **135 → 127 → 135**. | l. 1332 **21:33:57.806**. Od l. 1852 `46471732`, l. 3006 **21:34:00.416** → `4e343760`. |
| [v1r2](rear-start/v1r2.logcat.txt) | f030 **103/88/2**, f031 **116/114/94**, f035 **139/139/118**. R na f058–062 **130 → 146 → 135 → 133 → 130**. | l. 1305 **21:34:09.946**. Od l. 1747 `46471732`, l. 2700 **21:34:12.891** → `924c0c60`, l. 2746 **13.017** → `46471732`, l. 2791 **13.141** → `924c0c60`. |

Logi wcześniejszych `r1/r2` zawierają odpowiednio start z **21:32:34.889** i drugi start z **21:32:47.355**. `r2.logcat.txt` zawiera również pierwszy przebieg. Traktowałem je pomocniczo. [r1](rear-start/r1.logcat.txt#L90) · [r2](rear-start/r2.logcat.txt#L5021)

**Tył w chwili skoku.** W czterech próbach AEC ma `route=native reason=6` przy pierwszym SOF i w badanym oknie. W `v0r1` l. 2938–2941, 3159–3170 widać tę samą sesję/epoch/generację, m.in. **21:33:30.175**, SOF74, `route=6`. Natywny pomiar flash AUTO ma pierwszeństwo przy `flashnative=1`. Windows może nadal liczyć AEC w tle na statystykach z potwierdzonymi programami. Przy przejęciu pojawiłby się `route=original reason=0` wraz z `ORIGINAL_AEC_APPLIED`. Przy SOF4 w `v0r1` **21:33:27.277**, l. 1382, jest `out90=1` przy `preflash=0 focus=0 strobe=0`. Przy **30.174**, l. 3154, HAL nadal zgłasza `trigger=0 led=2 flash=2`. To AUTO z decyzją o potrzebie błysku. Zmiana potwierdzonych programów po **2,61–2,98 s od pierwszego SOF** jest powtarzalnym śladem natywnego AE. W `v0r1` l. 3175/3224 produkt zapisanej ekspozycji i gainu wynosi **332608 → 322538 µs×gain**, a w `v1r1` l. 3025 po zmianie wynosi **239432 µs×gain**. Z tych danych można przypisać falowanie nastaw do toru natywnego AE. Dokładna amplituda jego wpływu na RGB i powód wznowienia regulacji po plateau pozostają do ustalenia w zsynchronizowanym śladzie. [v0r1](rear-start/v0r1.logcat.txt#L3122) · [v1r1](rear-start/v1r1.logcat.txt#L3006)

**AF i pozostałe tory.** `CAF_SWEEP_ARMED` jest inicjalizacją strażnika w workerze przy starcie, np. `v0r1` l. 1345 **21:33:27.247**. `ORIGINAL_LENS_ACK` pokazuje rzeczywisty ruch w `v0r1` l. 2891, 2960, 3024 (**29.658 / 29.774 / 29.894**, **1188 → 1208 → 1228**). W `v1r1` ostatni ACK jest o **21:33:59.355**, l. 2468, około sekundy przed zmianą programu ekspozycji, więc ruch AF nie tłumaczy zdarzenia wspólnego dla czterech prób. Brak wpisu o osobnym uruchomieniu PDAF w badanym oknie. Definicje metabloków PDAF są z konfiguracji sesji. `TalkmanWindowsARC BRACKETING_MODE … mode=0` jest przed podglądem, np. `v0r1` l. 645 **21:33:26.685**. `halarcrawguard` występuje w torze zdjęcia HAL3. LTM raportuje `frame_skip=0` w konfiguracji i `disabling IP` przy starcie, np. `v1r1` l. 996–1026, 1174, 1251. W badanym oknie bufory podglądu działają pod tym samym identity `00010002`, bez ponownego stream-on. W `v0r1` gamma ma ten sam hash danych **b5030564** na przełączanych bankach od **29.507** (l. 2814) do **30.131** (l. 3130). Obserwator ogranicza log gamma do 64 wpisów na blok, więc końca zdarzenia nie można tą metodą wykluczyć. Do rozdzielenia reszty skoku potrzebny jest wspólny timestamp bufora z faktyczną ekspozycją, WB/CCM, gamma i LTM. [v0r1](rear-start/v0r1.logcat.txt) · [v1r1](rear-start/v1r1.logcat.txt)

**Tylny start AWB i LSC.** Tył nie wchodzi w frontowy hook get10. Pierwsze natywne SOF3 i SOF4 w `v0r1` mają **1987 linii, deklarowane 20 ms i 1,154645×**, l. 1329/1383. Przy SOF10 dochodzi do **3312 linii / 33,33 ms / 4,60×**, l. 1589 **21:33:27.514**. `ORIGINAL_AWB_INPUT_UNAVAILABLE reason=2` o **27.212**, l. 1297, oznacza brak dopasowanego potwierdzonego programu albo niezgodność linii z natywnym żądaniem. Pierwsze udane dopasowanie to stats4 **27.253**, l. 1349, o **19949 µs** ze zegara trybu **6024/600 MHz** (l. 1353). Wcześniejszy stan natywny na wejściu CCM ma **4085 K** i proporcje **171/130 Q8** (l. 1403, **27.288**). LSC z tych proporcji wyznacza **3695 K** (l. 1406, **27.298**). W pierwszej publikacji Windows WB o **27.314**, l. 1432, jest CCT **2843**, ale RGB **383/256/493 Q8**. Te same gainy są publikowane przy CCT **3000**, a do **328/256/762** dochodzą o **27.552**, l. 1631. W `v0r2` LSC przy tej samej wartości 3695 K wystartował z Q8 gain **2016** o **21:33:39.189** i użył **295** o **39.424** (l. 1168/1382). Pierwsza wartość pochodzi z toru ostatnio programowanego gainu bez powiązania z sesją. Replay jej wpływu daje zmianę siły **0,71 → 0,75** i maks. około **5,63%** w dowolnym węźle siatki metadanych. Środkowy węzeł ma tę samą wartość dla obu gainów, więc to nie tłumaczy dużej utraty B w centrum. [v0r1](rear-start/v0r1.logcat.txt) · [v0r2](rear-start/v0r2.logcat.txt#L1166) · [Replay LSC](lsc-start-round3.log)

**Przód po Rundzie 2.** W pomiarze właściciela `fs1` f026 ma **126/109/46**, a f136 **169/70/68**, z ciepłą próbką f137 **134/107/48**. Po zafarbie następuje podest o R ok. **106–118**, a pierwszy dalszy wzrost jest koło f035 oraz f145–147. W logu first get10 **21:26:39.713**, l. 5144, programuje 15 ms/1×. SOF4 **39.874**, l. 5247, przechodzi na natywne **611 linii / 10 ms / 1,884×**. Przejęcie Windows o **40.019**, l. 5391–5394, daje **24,275 ms × 11,53125** pod sufitem **280 ms×gain**. Statystyki mają wciąż średnią luma **3** na stats9 **40.063** (l. 5435), a na stats11 **34** o **40.109** (l. 5473). Pierwszy AWB live **40.058**, l. 5431, daje **256/275/400**, wczesny natywny ma CCT 4666 i RGB **1,618/1/2,253** (l. 5060). AWB dochodzi do **256/305/831** o **40.149**, l. 5523. Limit nadal obcina **3148 → 2361 linii** przy 7,242× o **40.779**, l. 5973. Po rozpoczęciu zwalniania limitu zapis rośnie do **51,284 ms × 1834/256** i BG dochodzi do **45–49** (l. 6073–6142, **41.003–41.217**). W drugim przełączeniu stały program po wzroście to **48,649 ms × 1668/256**, l. 12389–12450, **21:26:52.182–52.385**. Ta sekwencja wiąże podest z osłoną 280 ms×gain. Bez śladu wyświetlanych klatek nie rozdzielimy natywnego WB, wczesnego WB z Windows i macierzy ISP na pierwszej kolorowej klatce. [Log przodu](ab2/fs1.logcat.txt) · [RGB właściciela](ab2/fs1.rgb)

**Seryjny Windows.** Replay obu konfiguracji DCC/NVM daje w `CResults` **15 ms i AG/DG 256/256 Q8**. Konstruktor AWB **0x497048** daje **256/256/256** i CCT **0xffffffff**. To stan bez estymaty sceny. Adapter per-frame **0x4977b8**, z solverem **0x4b9570**, używa aktualnych próbek i tabel. Na ścieżce bez obliczonych gainów solver wywołuje **0x4ba394**. Różne wczesne CCT przy stałych profilowych RGB w logach portu oraz ciemny replay pokazują, dlaczego samo wyłączenie IIR nie wystarcza do pierwszej klatki. Windows sprawdza `LastExposurePending` w Run3A, podczas gdy port może jedynie dopasować ACK do programu i nie zna fizycznej nastawy użytej przez dany BG. Początkowa fizyczna nastawa sterownika Windows oraz chwila ujawnienia jego podglądu wymagają śladu z Windows na telefonie. [Replay inicjalizatorów](tests-round3.log) · [Run3A](../../decomp/qccamcore8992.sys/00452100_nips_run3a.c) · [Solver AWB](../../decomp/qccamcore8992.sys/004b9570_nips_awb_core_solver.c)

### Poprawka i granice

| Zakres | Kod i decyzja |
| --- | --- |
| Tył, późny skok | `persist.vendor.camera.talkman.re16.rearstart=1` przy `windowsae=2` i natywnym flash AUTO (`route=6`). Od **650 ms do 3,5 s** ograniczam zmianę iloczynu linie × gain w obu kierunkach do współczynnika **1,06 na SOF**, w granicach osiągalnego gainu przy czasie wybranym przez natywny AEC. Tolerancja rośnie do **1,50** do **4 s**, kiedy osłona wygasa. Referencją jest poprzednia wysłana nastawa w tej sesji. Zmiana trybu, trasy lub przerwa ponad 250 ms odświeża referencję. Pierwsze 650 ms zachowuje szybki rozbieg natywnego AE. Przy ograniczeniu aktualizuję gain na zwykłej ścieżce SOF, proporcjonalnie przeliczam natywne ISO i oznaczam pomiar jako nieustalony. Tryb ręczny, AE lock, EV różne od zera, wymuszony błysk i obserwowane aktywne sekwencje LED omijają osłonę. |
| Przód, podest jasności | Za dotychczasowym `frontstart=1` pozostaje get10 **15 ms/1×**. Sufit **280000 µs×gain** obowiązuje do **350 ms**, rośnie do **380000** w **850 ms** i dalej do maksimum trybu w **2 s**. Przejście przy 350 ms i 850 ms jest ciągłe. Próg odpowiada zakresowi programów po podwyższeniu jasności w `ab2` (ok. 317–367 ms×gain). To parametr do A/B. Solver nadal sam wybiera ekspozycję w tym zakresie. Warunki AUTO/EV=0 i reguły gamma oraz `frontstill` pozostają jak w Rundzie 2. |
| Oba sensory, AWB | Przy propie danego sensora i `windowsawb=1` most odracza pierwszą publikację wyłącznie wtedy, gdy jest to AUTO, RGB pokrywa się z profilowym wynikiem z rozbiegu, a średnia Gr/Gb w BHIST jest poniżej **8/255**. Pierwsze **500 ms od zakwalifikowanych stats** jest ograniczeniem czasu użycia tej reguły. Worker dalej dostaje statystyki. Przed poprawną publikacją do konsumentów dochodzi istniejące zdarzenie natywne. Tylny worker jak front używa `{1,1,0,0}` przez **750 ms** od pierwszego żądania, a potem `{0,1,0,0}`. Obie konfiguracje omijają skip. Tryb ustawień poza AUTO nie podlega filtracji startup. Nie ma ponownego użycia WB ani sztywnego CCT z poprzedniej sesji. |
| Oba sensory, gain dla LSC | Za propem startowym przez maks. **750 ms od rejestracji chromatix**, przy braku dopasowanego Windows WB, gain pochodzi z bieżącego pola natywnego ISP. Przed pierwszym ACK ostatni program biblioteki mógł wskazywać inną sesję. LSC nadal używa bieżącego WB do proporcji, a po skojarzeniu live zachowuje drogę oryginalnego CCT i sparowanego lux/gain. |

`rearstart` ma domyślnie **0** i jest objęty istniejącym prefiksem SELinux `persist.vendor.camera.talkman.re16.`. `frontstart` dalej działa od kolejnego otwarcia. Progi i czasy wybrałem do próby w oparciu o te nagrania. Po zmianie sceny podczas pierwszych sekund osłona tyłu może chwilowo spowolnić rzeczywistą adaptację. Limity przy zachowaniu czasu ekspozycji mają fizyczne granice na skrajach gainu. Kody i pozycje AF pozostają takie jak w bazie.

W zimnym starcie sensor dostarcza widoczne klatki przed wiarygodnym pomiarem sceny. Tylny get10/SOF nadal zaczyna od natywnej nastawy, a przedni od 15 ms/1×. Wprowadzona osłona zmniejsza szybkość późnych zmian natywnej ekspozycji i skraca przedni podest. Ocena celu od pierwszej widocznej klatki i potwierdzenie usunięcia migotania wymagają nowej próby. Jeśli pierwsze klatki nadal wypadną przed użytecznym WB i AE, decyzja o ich prezentacji jest poza mostami. Punkty dopasowania w HAL3 to `QCamera3RegularChannel::streamCbRoutine` w `QCamera3Channel.cpp:801` i `handleBufferWithLock` / `handleMetadataWithLock` w `QCamera3HWI.cpp:2296/1965`. Tam można powiązać faktyczny bufor z metadanymi i sprawdzić, czy podgląd pokazuje go przed zbieżnością. Własność buforów i obowiązek zwracania wyników Camera3 wymagają rozwiązania w HAL/aplikacji przy ewentualnym opóźnieniu wyświetlenia.

### Weryfikacja offline i moduły

Test C objął start w ośmiu trybach Ducati, czasy i sufity przodu, ograniczenie tyłu w obu kierunkach, zmianę czasu ekspozycji, przerwę między SOF i wygaszenie, odraczanie AWB oraz wybór gainu LSC. Różnice względem Rundy 2 przeszły hostowe testy i regresje neon-p3, codex-p2 i v2. Wykonałem replay PE inicjalizacji, wczesnego AWB i zmiany wzmocnienia LSC. [Testy](tests-round3.log) · [Regresje](regression-round3-final.log) · [Replay AWB](awb-start-round3-replay.log)

Końcowy build **Kati + Ninja -j12** wykonał **23/23** kroków i zakończył się statusem 0 w lokalnym Ubuntu. Użyłem istniejącego [skryptu](build-round2.sh). Instalowane ELF-y **ARM32** skopiowałem do `round3/vendor/`. [Log budowania](build-kati-ninja-round3-final.log) · [Sumy SHA-256](round3/SHA256SUMS)

| Ścieżka w telefonie | Zawartość |
| --- | --- |
| [`/vendor/lib/libtalkman_windows_af.so`](round3/vendor/lib/libtalkman_windows_af.so) | Most z AEC, w tym obie osłony startowe. |
| [`/vendor/lib/libtalkman_windows_awb.so`](round3/vendor/lib/libtalkman_windows_awb.so) | Most AWB z filtrem publikacji. |
| [`/vendor/bin/talkman-stock-awbd`](round3/vendor/bin/talkman-stock-awbd) | Worker standalone AWB obu profili. |
| [`/vendor/lib/libtalkman_windows_lsc.so`](round3/vendor/lib/libtalkman_windows_lsc.so) | Przejście z gainu ISP na dotychczasowy tor LSC. |

[Kopie plików sprzed edycji](orig3/) · [Sumy kopii](orig3.sha256). `orig/` i `orig2/` zachowują poprzednie wersje. Runda 3 odbyła się offline, bez kontaktu z telefonem, flashowania i commitów.

### Próba na telefonie

1. Po instalacji kompletu zachowaj `persist.camera.talkman.windowsae=2`, `persist.camera.talkman.windowsawb=1`, `flashnative=1`, flash AUTO i te same ustawienia CAF/PDAF, LSC, LTM, gamma i ARC. Przełączaj **`persist.vendor.camera.talkman.re16.rearstart=0/1`** przy zamkniętym aparacie, z **`frontstart=1`**. Zrób po dwa otwarcia aplikacji na tyle dla obu wartości, z restartem procesu kamery w przynajmniej jednej parze. Następnie przy stałym `rearstart` i tym samym świetle zrób po dwa przełączenia tył → przód z **`frontstart=0/1`**, w tym po szybkim powrocie na przód.
2. Zapisz ciągłe nagranie ekranu i logcat z markerami `RE16MARK app_start/switch_to_front/switch_to_rear`. W identycznej scenie przeprowadź też kontrolę w jasnym świetle i w głębokim cieniu. Zmierz od markera czas do pierwszego obrazu. Od pierwszej widocznej klatki policz RGB i przebieg jasności przez ≥4 s, zwłaszcza w oknie 2,3–3,5 s na tyle oraz 0,3–1,5 s na przodzie. Próbki co 0,1 s można przygotować przez `ffmpeg -i capture.mp4 -vf fps=10 capture.fr/f%03d.png`. Uruchom `python3 measure-round3.py capture.fr` albo użyj tego samego wycinka właściciela we wszystkich wariantach.
3. Porównaj pierwszą widoczną próbkę i największy skok między sąsiednimi próbkami z medianą ustalonego podglądu. Jeśli to możliwe, zachowaj równolegle timestamp bufora z HAL, SOF i liniami/gainem faktycznego zapisu. Sprawdź AF/tap, AE lock, ręczny AE/WB, zdjęcie bez błysku i z błyskiem oraz nagranie wideo po starcie.
4. Przy `rearstart=1` oczekuj poniższych linii pod warunkami podanymi w tabeli. `AE_SLEW` jest zapisywany tylko dla faktycznie skróconego kroku gainu. `WB_DEFER` wystąpi tylko przy niskim sygnale i zgodności RGB z wczesnym wynikiem profilowym. `LSC_CCT_SOURCE` powinien przejść na `originalAWB=1` po dopasowaniu bieżącego zdarzenia. Flash AUTO powinien nadal raportować `route=native reason=6`.

```text
NATIVE_AEC_SOF profile=0 frame=... lines=... gain=... flash=...
ORIGINAL_AEC_ROUTE profile=0 route=native reason=6
RE16_REAR_START_AE_SLEW nativeFrame=... route=6 lines=... requestedGain=... appliedGain=... elapsedUs=...
RE16_REAR_START_WB_NATIVE CCT=... gains=.../.../...
RE16_AWB_CONTROLS profile=0 enabled=1 control0=1 control1=1 aperture=profile-tuning
RE16_REAR_START_WB phase=fast frame=... control0=1 control1=1
RE16_START_WB_DEFER profile=0 frame=... CCT=... gainsQ8=383/256/493 source=dark-BHIST
RE16_START_LSC_GAIN sensor=0 source=native-isp gainQ8=...
ORIGINAL_AWB_APPLIED profile=0 source_frame=... CCT=... gainsQ8=.../.../...
RE16_REAR_START_WB phase=steady frame=... control0=0 control1=1
RE16_FRONT_START_AE_INIT source=Windows-CResults targetUs=15000 lines=916 gain=1.000000
RE16_FRONT_START_AE_LIMIT route=original nativeFrame=... statsFrame=... budgetUsGain=...
RE16_START_WB_DEFER profile=1 frame=... CCT=... gainsQ8=256/275/400 source=dark-BHIST
RE16_START_LSC_GAIN sensor=1 source=native-isp gainQ8=...
```

Powtórne obserwacje `46471732 → 924c0c60 → 46471732` zestaw z `AE_SLEW`, zakładając, że wartości hash po modyfikacji zmienią się wraz z rejestrami. Gdy migotanie nadal występuje mimo wyrównanego programu, porównaj ten sam bufor w śladzie AF, WB/CCM, gamma, LTM oraz na wyjściu HAL. W dotychczasowym materiale brak logu fizycznej korelacji między tymi torami.

## Runda 4

Pomiar na telefonie z 13.12 rano (pakiet deploy-1212e, światło dzienne) pokazał, że sztywny sufit z Rundy 2–3 jest zły. `frontstart=1` w dzień startował za ciemno (37/26/20) i rósł przez ok. 1,5 s, a `frontstart=0` w nocy dawało ok. 0,7 s prześwietlenia. Na tyle `rearstart=1` miał więcej klatek odchylonych od ustalonego obrazu niż `rearstart=0`. Runda 4 była offline, bez adb, flashowania i commitów. Zmiany są tylko w `windows_aec/` i `windows_awb/` oraz w tym katalogu. [Testy](tests-round4.log) · [Build](build-m-round4.log) · [Regresje codex-p2](regression-round4-codex-p2.log) · [Regresje neon-p3](regression-round4-neon-p3.log)

### Przód: przyczyna

Pierwsza odpowiedź Windows AEC jest zawsze maksimum, niezależnie od sceny, bo liczy ją z statystyk na poziomie szumu. W `WIN_TONE_SHADOW` średnia BHIST wynosi **1** dla statsFrame 5–8 przy 10 ms (611 linii) w każdym nagraniu, w nocy i w dzień: [ab/fs0 l. 5368–5423](ab/fs0.logcat.txt#L5368), [ab2/fs0 l. 5342–5408](ab2/fs0.logcat.txt#L5342), [ab3/fs0 l. 6197–6285](ab3/fs0.logcat.txt#L6197). Solver odpowiada wtedy **4032 linie × 16 = 1056 ms·gain** (`ORIGINAL_AEC_SOLVER ... timeUs=66000 analogQ8=2048 digitalQ8=512`). Etykieta ekspozycji statystyk (program rejestrów) wyprzedza fizyczną ekspozycję o ok. 3 SOF: po przejęciu o SOF 6 średnia BHIST rośnie dopiero od statsFrame 9 (127 w nocy, 30 w dzień), więc przez kolejne ok. 5 SOF solver widzi nadal „ciemno” i trzyma maksimum.

| Nagranie | Natywne żądanie w tym SOF | Windows | Skutek |
| --- | --- | --- | --- |
| ab/fs0 noc, 21:07:38.792–793 | SOF 6: 1833 linie × 1,28 = **38 ms·gain** ([l. 5370](ab/fs0.logcat.txt#L5370)) | 4032 × 16 = **1056 ms·gain** ([l. 5373](ab/fs0.logcat.txt#L5373)), **27,6×** | średnia BHIST 126–140 od statsFrame 9 do 17 ([l. 5464–5675](ab/fs0.logcat.txt#L5464)), spadek 1056 → 214 ms·gain dopiero do SOF 20 (ok. 0,9 s) |
| ab3/fs0 dzień, 09:10:45.875–876 | SOF 6: **38 ms·gain** ([l. 6227](ab3/fs0.logcat.txt#L6227)) | 4032 × 16 ([l. 6230](ab3/fs0.logcat.txt#L6230)), **27,5×** | w tej scenie 1056 jest właściwe (średnia BHIST 30–33), więc zadziałało |
| ab3/fs1 dzień, 09:09:51.518 | native SOF 10: 4074 × 18,06 = **1204 ms·gain** ([l. 5206](ab3/fs1.logcat.txt#L5206)) | to samo żądanie 4032 × 16 obcięte do 1069 × 16 = **280 ms·gain** (`RE16_FRONT_START_AE_LIMIT budgetUsGain=280000`, [l. 5132](ab3/fs1.logcat.txt#L5132)) | średnia BHIST 6 zamiast 33 ([l. 5251](ab3/fs1.logcat.txt#L5251)), sufit rośnie 280 → 377 w 0,84 s, obraz 37/26/20 i jasność przez ok. 1,5 s |

Jedna scena (dzień w ab3) potrzebuje ok. 1000 ms·gain, druga (noc w ab i ab2) ok. 230–280 ms·gain, więc żaden bezwzględny sufit nie pasuje do obu. Natywny AEC w tych samych logach dochodzi do właściwej ekspozycji w ok. 0,3 s w każdej scenie: noc 19, 19, 30, 62, 91, 134, 204, 262 ms·gain (SOF 4–11, [ab/fs1 l. 5305–5486](ab/fs1.logcat.txt#L5305)), dzień 19, 19, 37, 128, 277, 578, 1204 (SOF 4–10, [ab3/fs1 l. 5065–5206](ab3/fs1.logcat.txt#L5065)). W `ab/fs1` Windows przejmuje o SOF 15 z 718 ms·gain przy natywnym ok. 262, czyli z pamięcią ciemnego startu, i dochodzi do 280 dopiero po ok. 0,9 s.

### Przód: poprawka (za `frontstart=1`)

Zamiast sufitu natywny AEC zachowuje sterowanie, aż Windows ma wiarygodne dane (`front_start.h`, `aec_live.c`):

1. **Brama przejęcia.** Windows może zastąpić natywny wynik dopiero, gdy: (a) natywne żądanie jest stałe (±8 % iloczynu linie × gain) od co najmniej 4 SOF względem źródłowej klatki statystyk (`statsFrame >= początek serii + 4`, bo ekspozycja widoczna jest w statystykach po ok. 3 SOF), (b) żądanie Windows mieści się w 1,5× natywnego. Albo po 900 ms od pierwszego SOF (timeout). Do tego czasu trasa to `route=native reason=7`.
2. **Gładkie przejęcie.** Przez 1,2 s po przejęciu zmiana iloczynu między SOF jest ograniczona do ±10 %. Iloczyn nie rośnie ponad 1,5× bieżące żądanie natywne, więc pamięć ciemnych statystyk nie wypchnie ekspozycji w górę nawet przy przejęciu z timeoutu. Skracane jest tylko `lines`, `gain` zostaje jak w wyniku Windows, a skrócona nastawa jest oznaczana jako nieustalona (jak w Rundach 2–3).
3. Usunięty został sztywny sufit 280/380 ms·gain i funkcje `talkman_front_start_ae_budget` / `_limit_lines`. Nic w kodzie nie zależy od jasności sceny. Stałe: `SETTLE_TOL 0.08`, `SETTLE_LAG 4`, `AGREE 1.5`, `WAIT_US 900000`, `SLEW 1.10`, `SLEW_US 1200000`. Tryb ręczny, EV ≠ 0, blokada AE, flash i natywny AEC z błyskiem omijają bramę jak poprzednio. Init 15 ms × 1 i okno WB 750 ms są bez zmian. `frontstart=0` (domyślne) działa jak przed Rundą 2.

### Przód: wynik symulacji

`test-frontstart-sim.c` to pętla zamknięta (model: ekspozycja widoczna 3 SOF później, średnia BHIST = a·P − 2 z progiem szumu 0,5 i kolanem 135, natywny AEC rampujący do 2,2× na SOF, Windows ze startem od maksimum, etykietą z opóźnieniem, wstrzymaniem 8 SOF i powolnym spadkiem). Parametr sceny `a` dobrany tak, by P* z nagrań wychodziło 230 (noc) i 985 ms·gain (dzień). Model odtwarza pomiar: `frontstart=0` w nocy daje **+2,2 EV i 16 złych klatek**, w dzień 0 złych klatek, sufit z Rundy 3 w dzień **−1,8 EV i 18 złych klatek** (zła klatka = ponad ±0,6 EV od klatki fizycznej 10 do 69).

| P* [ms·gain] | fs=0: nadmiar / złe | Runda 3: niedobór / złe | Runda 4: nadmiar / niedobór / złe |
| --- | --- | --- | --- |
| 40 | +0,79 EV / 8 | −0,32 / 8 | +0,27 / −0,27 / 0 |
| 80 | +1,73 / 13 | −0,68 / 13 | +0,27 / −0,52 / 0 |
| 150 | +2,82 / 17 | −0,52 / 14 | +0,28 / −0,92 / 1 |
| 230 (noc) | +2,20 / 16 | −0,30 / 4 | +0,37 / −1,32 / 2 |
| 400 | +1,40 / 11 | −0,51 / 0 | +0,41 / −2,12 / 2 |
| 985 (dzień) | +0,10 / 0 | −1,81 / 18 | +0,10 / −3,42 / 3 |
| 1500 | −0,51 / 0 | −2,42 / 27 | −0,32 / −4,03 / 4 |

Dla 81 wariantów modelu (opóźnienie 2–4 SOF, rampa natywna, wzmocnienie i wstrzymanie Windows) × 9 scen: najgorszy nadmiar **+0,58 EV**, najwyżej 7 złych klatek, ustalenie do SOF 17, błąd po SOF 24 poniżej 0,58 EV (dla `frontstart=0` do 50 złych klatek). `test-frontstart-replay.c` przepuszcza przez bramę 7 prawdziwych logów (ab, ab2, ab3, fs0/fs1): pierwsze żądanie Windows jest 2,7–27,6× większe od natywnego, a brama trzyma natywny AEC od 7 do 22 żądań i otwiera się dopiero od SOF 14, po 332–955 ms. Replay nie jest kontrfaktyczny, bo log zawiera tylko pierwsze 8 natywnych SOF (dalej trzymana ostatnia wartość).

Cena: w jasnej scenie pierwsze 3 klatki po starcie są ciemniejsze niż przy `frontstart=0` (rampa natywna zamiast skoku do maksimum). W modelu to 3 złe klatki (ok. 0,1 s) przy 0 w `frontstart=0` i 18 w Rundzie 3. W nocy 2 zamiast 16.

### Tył: przyczyna `rearstart=1` gorszego w dzień

W `original_awb_worker.c` było `use_re16 = re16 || fast_start`. Włączenie `rearstart=1` (i `frontstart=1`) zatrzaskiwało więc **na całą sesję** sterowanie AWB `{0,1}` (RE16: bez gałęzi flash i **bez pomijania klatek**), a nie tylko na pierwsze 750 ms. Stock używa `{preview_control=1, 0}`, czyli pomija 2–20 klatek (`controls[1]=0`). Dowód z logów (8 przebiegów, [rear-start4](rear-start4/)):

- `v0*`: `RE16_AWB_CONTROLS profile=0 enabled=0 control0=1 control1=0`. `v1*`: `enabled=1 control0=1 control1=1`, po 750 ms `RE16_REAR_START_WB phase=steady ... control0=0 control1=1`, np. [v1r1 l. 1423–2058](rear-start4/v1r1.logcat.txt#L1423).
- Wynik AWB (`awbHash` w `WIN_SRGB_SOURCE`, srcFrame 20–80) zmienia się przy `rearstart=0` na **25–33 %** próbek, przy `rearstart=1` na **57–77 %** (stock trzyma wynik przez ok. 3 klatki, patrz [v0r1b](rear-start4/v0r1b.logcat.txt), a bez pomijania co klatkę).
- Klatki odchylone od ustalonego obrazu (|ΔR| > 3 lub |ΔB| > 4 po 0,4 s od pierwszej jasnej): `rearstart=0` **4, 8, 6, 10** (średnio 7,0), `rearstart=1` **19, 15, 15, 14** (średnio 15,8). Odchylenie to chwilowy odcień (ok. 108/85/60 zamiast 114/94/74, B −19 %), w `v1` czasem plateau 6–12 klatek.
- Pozostałe elementy `rearstart=1` nic nie dają: `RE16_REAR_START_AE_SLEW` nie wystąpił w żadnym z 8 przebiegów (żądany przyrost gain poniżej 6 % na SOF), a pierwsze 4 widoczne klatki są takie same w obu wariantach (np. v0r1 21/19/15, 58/48/32, 87/68/43, 102/82/55 i v1r1 23/21/16, 59/49/32, 94/69/44, 105/82/59). Test `test-rear-start-evidence.py` pilnuje tych liczb.

**Poprawka:** `use_re16 = re16`. Właściwość startowa (`rearstart` / `frontstart`) obejmuje wyłącznie okno 750 ms ze sterowaniem `{1,1}` (`talkman_awb_start_controls` w `startup_wb.h`, wołane z `original_awb_frame`), potem wraca stock `{preview_control,0}` albo `{0,1}` tylko przy `re16.awb=1`. Silnik AWB nie jest już resetowany po zmianie tych właściwości w trakcie sesji (zmiana działa od następnego otwarcia, jak dotąd). Zmiana dotyczy też `frontstart=1`, który teraz też nie zmienia stanu ustalonego.

**Zalecenie dla tyłu:** `rearstart` zostaje **0**. Po poprawce `rearstart=1` powinien się w stanie ustalonym równać `rearstart=0`, ale nie ma od niego żadnej udokumentowanej korzyści na starcie (pierwsze klatki te same, AE slew nigdy nie zadziałał). Jeśli próba po poprawce tego nie potwierdzi, kod `rearstart` (okno WB, `rear_start.h`, gain LSC) można usunąć.

### Propy po Rundzie 4

| Prop | Domyślnie | Działanie |
| --- | --- | --- |
| `persist.vendor.camera.talkman.re16.frontstart` | 0 | 1: init 15 ms × 1, okno WB 750 ms ze sterowaniem `{1,1}`, brama przejęcia AE i gładkie przejęcie. 0: dotychczasowe zachowanie (w nocy ok. 0,7 s prześwietlenia) |
| `persist.vendor.camera.talkman.re16.rearstart` | 0 | 1: okno WB 750 ms `{1,1}`, odroczenie WB przy ciemnym BHIST, gain LSC z ISP. Bez trwałego `{0,1}`. Zalecane 0 |
| `persist.vendor.camera.talkman.re16.awb` | 0 | bez zmian: `{0,1}` na całą sesję |

### Oczekiwane linie logu w próbie

```text
RE16_AWB_CONTROLS profile=1 enabled=1 control0=1 control1=1 aperture=profile-tuning
RE16_FRONT_START_AE_INIT source=Windows-CResults targetUs=15000 lines=916 gain=1.000000
ORIGINAL_AEC_ROUTE profile=1 route=native reason=5
ORIGINAL_AEC_ROUTE profile=1 route=native reason=7
RE16_FRONT_START_AE_WAIT reason=settling nativeFrame=7 statsFrame=5 runFrame=7 nativeUsGain=... windowsUsGain=1056000
RE16_FRONT_START_AE_WAIT reason=disagree nativeFrame=... statsFrame=... runFrame=... nativeUsGain=... windowsUsGain=...
RE16_FRONT_START_AE_TAKEOVER reason=settled nativeFrame=... statsFrame=... elapsedMs=300..900 nativeUsGain=... windowsUsGain=...
ORIGINAL_AEC_ROUTE profile=1 route=original reason=0
RE16_FRONT_START_AE_LIMIT route=original nativeFrame=... statsFrame=... budgetUsGain=... requestedLines=... appliedLines=... gain=...   (tylko gdy krok > 10 %)
RE16_FRONT_START_WB phase=steady frame=... control0=1 control1=0
```

W nocy oczekuję `reason=timeout` lub `settled` po ok. 0,5–0,9 s z `windowsUsGain` do 1,5× `nativeUsGain`, w dzień `settled` po ok. 0,3–0,4 s. Brak `ORIGINAL_AEC_APPLIED ... source=startup-limited` z `lines=1069 gain=16` w pierwszych klatkach. Dla `rearstart=1`: `RE16_REAR_START_WB phase=steady frame=23 control0=1 control1=0` zamiast `control0=0 control1=1`. Do A/B: RGB w tym samym wycinku, czas do ustalonej jasności, liczba klatek odchylonych na tyle po 0,4 s (cel: jak `rearstart=0`, czyli ok. 4–10).

### Weryfikacja i artefakty

```text
$ bash camera-re16-20261211/rear-fix/front-colour-start/run-checks.sh   (exit=0)
PASS frontstart AEC query and register fill in 8 Ducati modes, cold/warm limits, hand-over gate and slew
PASS replay of 7 recorded front starts (night/day, frontstart 0/1) through the hand-over gate
PASS closed-loop front start simulation, 9 scenes (dim to bright) x 3 policies, 81 model variants
PASS AWB controls: startup property is limited to its window, re16.awb unchanged
PASS AWB worker/engine: rearstart/frontstart no longer latch control1=1 after the startup window
PASS rear start evidence: rearstart=1 only adds AWB variability, no faster first frames
$ bash camera-re16-20261211/rear-fix/codex-p2/run-checks.sh   (exit=0)
$ bash camera-re16-20261211/rear-fix/neon-p3/run-checks.sh    (exit=0)
ALL NEON-P3 + REGRESSION TESTS PASSED (exit=0)
```

Build: `build-host/run-ubuntu -C android-19 /bin/bash -lc 'source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && m -j12 talkman-stock-awbd libtalkman_windows_af libtalkman_windows_awb libtalkman_windows_lsc'` zakończył się `#### build completed successfully (27 seconds) ####`, 251/251 kroków, exit 0, bez ostrzeżeń z plików portu. Instalowane ELF-y ARM32 (SHA-256 w [round4/SHA256SUMS](round4/SHA256SUMS)):

| Ścieżka w telefonie | Zawartość |
| --- | --- |
| [`/vendor/lib/libtalkman_windows_af.so`](round4/vendor/lib/libtalkman_windows_af.so) | AEC: brama przejęcia i gładkie przejęcie przodu (`aec_live.c`, `front_start.h`) |
| [`/vendor/lib/libtalkman_windows_awb.so`](round4/vendor/lib/libtalkman_windows_awb.so) | most AWB (bez zmian w logice, przebudowany z `front_start.h`) |
| [`/vendor/lib/libtalkman_windows_lsc.so`](round4/vendor/lib/libtalkman_windows_lsc.so) | LSC (przebudowany z `front_start.h`) |
| [`/vendor/bin/talkman-stock-awbd`](round4/vendor/bin/talkman-stock-awbd) | worker AWB: sterowanie startowe tylko w oknie 750 ms |

Zmienione pliki źródłowe: `windows_aec/front_start.h`, `windows_aec/aec_live.c`, `windows_awb/original_awb_engine.h`, `windows_awb/original_awb_worker.c`, `windows_awb/startup_wb.h`. Testy: `test-frontstart.c` (przepisany ogon, bramka i slew), nowe `test-frontstart-replay.c`, `test-frontstart-sim.c`, `test-awb-controls.c`, `test-awb-wiring.py`, `test-rear-start-evidence.py`, rozszerzony `run-checks.sh`. Kopie sprzed edycji: [orig4](orig4/) z [sumami SHA-256](orig4.sha256).

### Ryzyka

- Model Windows w symulacji jest dopasowany do trzech scen z nagrań, nie do rzeczywistego solvera. Progi (±8 %, 4 SOF, 1,5×, 900 ms, ±10 %/SOF) wymagają A/B na telefonie, w tym w prawdziwym świetle dziennym i w ciemnym pokoju.
- W jasnej scenie pierwsze ok. 0,1 s jest ciemniejsze niż przy `frontstart=0`. W nocy przejęcie po ok. 0,9 s może dać krok do ok. +0,6 EV (w modelu).
- Zmiana kontroli AWB dotyczy też `frontstart=1` i zmienia stan ustalony tego propa na stockowy. Efektu na kolor tyłu nie zmierzono na telefonie (brak kontrfaktycznego nagrania), tylko korelację z `awbHash`.
- Nie uruchomiłem `graphify update .` (graf leży poza dozwolonymi katalogami).

## UWAGA WŁAŚCICIELA (13.12) – nie jest to 1:1 z Windows
Rundy 2–4 startu aparatów (`frontstart`, `rearstart`: brama natywny AEC -> Windows AEC, limit ±10 %/SOF, okno szybkiego AWB 750 ms, odroczenie WB przy ciemnym BHIST, gain LSC z ISP) to **rozwiązanie własne, heurystyczne**, dobrane do nagrań z 12–13.12, a nie odtworzenie zachowania Windows. Windows przy starcie (replay CResults) daje 15 ms / AG=DG 256 Q8 i WB 256/256/256 bez estymaty sceny, a mimo to nie ma widocznego skoku – mechanizm, który na Windows maskuje pierwsze klatki (np. pomijanie klatek przed zbieżnością w MFT/Icaros, inny moment przejęcia AEC, inne statystyki pierwszego SOF) **nie został zidentyfikowany**. Do przyszłych prac: zdekompilować ścieżkę startu podglądu w Icaros/LumiaDeviceMFT/qccamcore (pierwsze klatki, gating, frame drop) i zastąpić heurystykę odwzorowaniem 1:1.
