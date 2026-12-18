# E3 — AF, AWB, LSC i AEC

Praca offline na Talkman RM-1104. Kolejność robocza wynika z zależności: statystyki AEC, wspólny transport twarzy AEC/AWB, przebieg AF, potem sterowanie LSC. Dowody z oryginalnego kodu i replayów dotyczą wskazanych funkcji. Status toru telefonu zależy również od transportu Clark i synchronizacji klatek.

## LUKA 2 — domena gain_stats i długi czas

W `qccamcore:0x539028` (mnożenie w `0x53906a/74`) łączny DG to `(SensorDG * pre-stats ISP DG) >> 8`. `0x48ee84` ogranicza ISP DG do 1× dla stanu flash 2. V02 w. 2847, 3432 i 4532 ma kolejne `status=unsettled` przy SensorDG=256. Poprzedni filtr odrzucał dodatkowo każdy SensorDG różny od 256. Łączenie po samym PROGRAM nadal nie daje znacznika fizycznej klatki.

`re16.gainstatsdg=1` rozszerza istniejące `wingainstats` i opcjonalny `wingainstatswd` o SensorDG > 1×. Trzy kolejne obserwacje muszą zgadzać się również co do SensorDG. Filtr uwzględnia rzeczywisty iloczyn w kontroli gainu żądanego, a do 3A przekazuje całkowity DG Q8 z obcięciem po mnożeniu. Nadal wymagany jest ISP residual 1×. `re16.aeclong=1` dopuszcza do 398407 linii tyłu po weryfikacji aktywnej biblioteki IMX230 z tym limitem, z dotychczasowym ograniczeniem czasu przez FPS. Oba propy domyślnie 0. **NIE 1:1 z Windows** dla kojarzenia statystyk z PROGRAM, bramki residual i routingu lampy. Flash nadal obsługuje natywny AEC. Wzór Q8 i test stanu po 11 odrzuceniach przeszły na hoście. Kati+Ninja zbudowały `libtalkman_windows_af`. Standardowy wrapper `m` zatrzymał się na `out/.path_interposer_log: setsockopt: operation not permitted`; użyłem istniejącego skryptu Kati+Ninja z scene-fixes.

Próba B i C. Zarejestrować ciągły podgląd od 1× do SensorDG > 1×, powtórzyć z lampą OFF/AUTO/ON i z czasem przekraczającym 65515 linii w trybie, który dopuszcza go przy danym FPS. Zrzuty: logcat `WIN_GAIN_STATS`, `RE16_AEC_LONG`, `ORIGINAL_AEC_ROUTE`, pełne rejestry programu (0x3028, coarse i FLL), RAW/JPEG z EXIF. Sprawdzić sumaryczny DG oraz pozostanie przy natywnym AE podczas błysku.

## LUKA 7 — samodzielny AWB

`0x4977b8` rozpoznaje preset 5 i przekazuje go do `0x4b9570`. `re16.awbmode5=1` wywołuje go jako laboratoryjny preset przy ustawieniu AUTO i działającym samodzielnym AWB. Brakuje zweryfikowanego odpowiednika w kontrolkach Camera2, więc nie przypisuję go do SHADE/TWILIGHT/flash. **NIE 1:1 z Windows** dla wyboru trybu przez interfejs portu.

`re16.awbface=1` przekazuje cztery krawędzie BG w protokole 4 do `talkman-stock-awbd`, gdzie oryginalny `0x4977b8 → 0x499478` sam pakuje TROI do 5 bajtów. Przy zaniku ROI wywołanie ze znacznikiem -1 zeruje trwały count. AEC i AWB współdzielą odczyt twarzy z kontrolą profilu, sesji i czasu. Propy domyślnie 0. **NIE 1:1 z Windows** dla detekcji Clark, limitu kandydatów i TTL. Host sprawdził wybór środkowej twarzy, mapowanie do BG, dekodowanie TROI, odrzucenie pustych współrzędnych i wygaszenie. Unicorn potwierdza dispatch 0/5, bajty ROI 63/31/127/63/1 i zerowanie przy liczbie -1. W logach sceny 13.12 nie ma próby z twarzą i znacznikiem tego toru.

Moduły `libtalkman_windows_af`, `libtalkman_windows_awb`, `talkman-stock-awbd`. Próba A/C, tył i przód, włączyć detekcję twarzy w aplikacji. Najpierw porównać AUTO z twarzą, bez twarzy i z blokadą WB, oczekiwane `ORIGINAL_AWB_SOLVER windowsMode=0 face=1`, następnie `face=0`. W osobnej sesji z presetem oczekiwane `windowsMode=5 face=0`. Zebrać CCT/RGB, podgląd, film i neutralne pole obok twarzy.

## LUKA 4 — pomiar twarzy w AEC

`LumiaDeviceMFT:0x1002ac90` wybiera twarz według pola i mnożników 1,5×/2,5×. `0x10025570` przekazuje wybrany TROI do 3A. Oryginalny setter AE `qccamcore:0x48deb4` działa dla obu kamer pod `winrearface` i `winfrontface`. Powtórzony replay ARM wykazał zmianę AE w 8/10 klatek dla tyłu i w 8/10 dla przodu w obu wariantach oświetlenia. Dla tyłu potwierdził też pierwszeństwo blokady dotyku. [Replay ROI](face-replay.log) Op21 Clark ma 0x84 jako pole count, co ogranicza bezpieczny odczyt do siedmiu prostokątów. Pozostawiam TTL 250 ms, bo w zapisach nie ma potwierdzonej kompletnej sekwencji zdarzeń utraty twarzy z Clarka. Zmiana E3 udostępnia te same krawędzie samodzielnemu AWB. **NIE 1:1 z Windows** na poziomie trwałości detekcji i listy ROI. Geometria dodatkowego PP cropu pozostaje otwarta.

Moduły jak przy luce 7. Scena C z twarzą kolejno na środku i przy krawędzi. Włączyć detekcję w aplikacji, osobno przód i tył, naprzemiennie twarz/neutralna plansza, dotyk poza twarzą i AE lock. Zebrać `WIN_FRONT_FACE_INPUT` / `WIN_REAR_FACE_INPUT`, `*_FACE_SOLVER`, `ORIGINAL_AEC_APPLIED`, podgląd oraz EXIF ISO/czas. Sprawdzić reakcję tylko w prawidłowej sesji i wyzerowanie po zniknięciu twarzy.

## LUKA 10 — przywracanie AF

J1 w. 7341 rozpoczyna CAF na siatce dużego odczytu. J2 w. 12907–12908 i 12994 pokazuje przejście mode 3→2, przywrócenie BF i legalne żądanie pojedynczego AF. Ustawienie 2 pochodzi z Clarka i może oznaczać świadomy AUTO, więc adapter go nie podmienia. Dotychczasowy restore emitował terminalne niepowodzenie z force=1 także przy zmianie konfiguracji. To mogło zakończyć nowy trigger rezultatem starego CAF. `re16.afresume=1` (domyślnie 0) oddaje konfigurację bez fałszywego completion, zachowuje oczekiwanie na echo BF, usuwa hold po powrocie do CAF i kasuje stary viewport przy zmianie odczytu. `0x452d70/0x48d610` opisują oddzielny stan CAF/NIPS, a kolejność sterowania Clark stanowi adapter. **NIE 1:1 z Windows** dla kolejności zdarzeń Clark, bez podstaw do zmiany progu PD lub DCC w tym etapie.

Test `test-af.c` wywołuje rzeczywiste entry pointy mostu. Przed zmianą fałszywie zgłaszał completion przy przejściu 3→2. Po zmianie sprawdza powrót 2→3 bez hold i ignorowanie BF ze starym ID do echa. Uruchomienie hostowe 64-bit ograniczono do logiki stanów i sztucznej struktury BF pod niskim adresem. Build ARM32 sprawdził layout. Moduł `libtalkman_windows_af`. Scena D, seria still → tap → still i wideo → zdjęcie, ze zmianą bliskiego/dalekiego planu. Zebrać logcat z `afdiag=1`, `RE16_CAF_RESUME`, `RESTORE_NATIVE`, `ORIGINAL_AF_BEGIN`, ID BF i stan Camera2, podgląd oraz JPEG. Sprawdzić brak completion starego CAF przed nowym wynikiem.

## Wideo — weryfikacja videocropaf

Potwierdzony łańcuch w workerze: `CSettings+0x338/0x348 → 0x48d610 → 0x48b500 (VideoCapture) → 0x48b9d8 → 0x4f62c0/0x4b5434`. Funkcje liczą Windowsowe okno BF dla dostarczonego viewportu. V02 w. 2181/2263–2265/3557 oraz 8560/8623–8625/9288 potwierdzają odrzucenie 1920×1080 podczas dwóch odczytów CAMIF. `re16.videocropaf=1` i `afvideocaf=1` dopuszczają znany wyśrodkowany VFE w video CAF bez ROI. **NIE 1:1 z Windows** dla końcowego viewportu po dodatkowym PP/EIS: zapis V02 nie zawiera transformacji z końcowego obrazu do sensora. V02 w. 8003 zgłasza `runmode=1` po stopie, a w. 8560 zaczyna z `controls=0`. E3 rozszerza wyśrodkowany crop na CAF bez ROI w runmode=1 tylko przy jednoczesnych `afresume=1`, `videocropaf=1`, `afvideocaf=1`. Stan VideoCapture nadal wynika z runmode=2. Test hosta po powrocie do podglądu sprawdza akceptację bez ROI, bez ustawienia VideoCapture i z odrzuceniem dla tap AF oraz mode 2.

Moduł `libtalkman_windows_af`. Scena D, 1080p i zoom 1→4× przed startem, podczas nagrania oraz po stop. Zebrać `AF_DIAG_SET type=21/22`, `ORIGINAL_AF_CROP`, `ORIGINAL_AF_BEGIN controls=4`, `WAIT_ORIGINAL_WINDOW`, nagranie i screen podglądu. Porównać obie osie viewportu w RAW/VFE/PP i filmie. Sprawdzić też tap z rzeczywistym ROI oraz wideo→zdjęcia.

Replay oryginalnego PE dla trzech viewportów zwrócił siatki 14×14. Znormalizowane rozmiary BF to 0,55×0,55 dla pełnego CAMIF, 0,37×0,37 przy VFE 1920×1080 na 5344×3008 i 0,437425×0,437134 na 2672×1504. Minimum okna Windows może wykroczyć poza sam wycinek VFE. Nie przycinam wyniku drugi raz po stronie Clark. Testuje to dokładną matematykę w granicach wejść replayu.

## LUKA 12 — LSC histereza i post-pass IIR

Caller `qccamcore:0x45910a–0x45913a` przenosi wynik `0x49f978` do `0x4d5420`. Offsety `+0x0c` i `+0x1b0` wyniku getter to scalony i pomocniczy score analizy illuminantów. Bez obu źródeł oryginalny getter zwraca -1/-1. `0x4d697c` używa stanu `core+0x134`. Replay z zewnętrznymi score dla CCT 5003 przełącza stan od ±67, utrzymuje przy ±59 i wraca do domyślnego CCT przy ±58. Brak w zebranych logach Android dowodu na dostępność oryginalnych pomiarów RGBC albo rekonstrukcję drugiego wejścia. Nie wyprowadzam ich z samego CCT.

`0x48efa4:0x48efd2–0x48efd4` kopiuje AWB+0x40 do CResults+0x704. `0x45911a` podaje to pole do post-passu, `0x4d5768` woła `0x4d579c`. `re16.lsciir=1` (domyślnie 0, wymaga `re16.lsclux=1`) używa dokładnie tego pola z kompletnej i niepominiętej próbki AWB oraz oryginalnego post-passu IIR dla sprzętu i metadanych. Historia resetuje się przy zmianie kontekstu. Dla źródła bez pełnego AWB używany jest dotychczasowy wariant LSC. W testach Unicorn pierwszy wynik jest identyczny z bazą. Drugi stosuje wagi historii 85% w trybie 0 i 90% w trybie 5, zarówno dla strength, jak i rogu R. **NIE 1:1 z Windows** dla momentów uruchamiania filtra, braku obu analiz illuminantów, dopasowania próbki AWB do sprzętu oraz geometrii DCC12. Bieżący adapter odrzuca ten tryb przed wywołaniem workera.

Moduły `libtalkman_windows_lsc` i `talkman-stock-lscd`. Próba A/B przy pełnym odczycie tyłu lub obsługiwanym przodzie, ze stałą planszą i przełączeniem zimnego/ciepłego źródła; potem powtórzyć po restarcie podglądu. Zebrać mapy 17×13, screenshot, krótki film i `LSC_LUX_PAIR`, `RE16_LSC_IIR`, `CONSUMED_STOCK_LSC`. W R00 w. 8848/8858 zapis dotyczy ARC. Pomiar tego post-passu prowadzić na podglądzie/filmie. W DCC12 logować `lscdiag` i surowy opis pełnego sensora, wycinka i skali do potwierdzenia mapowania Clarka.

## Regresje i build końcowy

Wszystkie cztery skrypty zakończyły się kodem 0. [E3](E3-af-awb-lsc.log) · [codex-p2](codex-p2.log) · [neon-p3](neon-p3.log) · [front-colour-start](front-colour-start.log).

`m -j12` przerwało przed kompilacją przez `setsockopt: operation not permitted` na `out/.path_interposer_log`. Kati i Ninja w tym samym kontenerze Ubuntu i przy lunch `lineage_talkman-userdebug` zakończyły się kodem 0 dla wszystkich pięciu modułów. `talkman-stock-awbd` zbudowany w pierwszym przebiegu jest aktualnym celem w końcowym buildzie. Kopie produkcyjnych plików sprzed E3 są w `orig/`. [m](build-m.log) · [pierwsza kompilacja AF/AWB](build-3a.log) · [końcowy build](build.log).

Do prób sprzętowych moduły z `android-19/out/target/product/talkman/vendor/`.

- `lib/libtalkman_windows_af.so` — AF, odbiór face ROI, AEC gain i długi czas.
- `lib/libtalkman_windows_awb.so` oraz `bin/talkman-stock-awbd` — samodzielny AWB, face ROI i tryb 5.
- `lib/libtalkman_windows_lsc.so` oraz `bin/talkman-stock-lscd` — opt-in LSC IIR.

## STAN ETAPU: niedokończone

Zmiany opt-in zbudowane i sprawdzone offline. Do pełnego domknięcia pozostają pomiary po stillu i po zmianie trybu, transformacja końcowego viewportu PP/EIS, sprzętowa próba AEC/AWB z detekcją twarzy oraz mapowanie pozycji UI na AWB 5. Histereza LSC ma potwierdzony algorytm i progi, ale brakuje zweryfikowanych wejść illuminantów na żywo oraz geometrii DCC12. AEC nadal wymaga przypisania statystyk do fizycznej klatki z gainem i stanem błysku. Próby telefoniczne pozostają do wykonania zgodnie z ograniczeniem offline.
