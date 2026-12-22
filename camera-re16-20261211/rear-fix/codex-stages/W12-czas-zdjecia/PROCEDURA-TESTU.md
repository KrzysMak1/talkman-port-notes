# Pomiar czasu zdjęcia W12

Codex (W12) · do wykonania przez Opusa na telefonie po [instalacji i restarcie](deploy/README.md). W12 nie był uruchamiany na urządzeniu.

## Próba A/B

1. Zanotować wersje, etykiety, stan usług, ustawienia, dostępne KiB, RSS, temperaturę msm_therm, baterię i tryb termiczny. Zachować komplet logów z PID i czasami, stan przed próbą oraz po niej. Nie zmieniać limitów, trybu SELinux, zegarów, lampy systemowej ani jej zabezpieczeń. W aplikacji wybrać lampę wyłączoną.
2. Statyw, nieruchoma tablica z drobnym tekstem, szarością i kolorami, stałe oświetlenie. Tył 1×, 4992×3744 q95, zwykłe zdjęcie JPEG, MediaStore, bez DNG, HDR, Rich Capture, Dynamic Flash, Living Image, LLF, stabilizacji po zapisie, pieczątek i pauzy podglądu. CAF, AE i balans automatyczne. Bez dotykania punktu AF. Druga seria w półmroku, osobno przód.
3. Skrót R oznacza persist.vendor.camera.talkman.re16., C oznacza persist.camera.talkman. Stałe C windowsarc=1, arcpipe=analyzer. R arcworker=1, arcgain=1, arcdirect=1, arcwin1to1=1, arclsc=1, archallsc=1, arcwin3a=1, hwjpeg=1, zsl=0, zslapp=0, arcwinscale=0. Zanotować natywne tryby, stillfast, afzoom, afwinbf, afaedark i resztę W11. Nie zmieniać ich między A i B, z wyjątkiem osobnego przygotowania obu ramion punktu 7. Zacząć z arcprewarm=1 i arcfeedopt=1 jak w W9, osobno powtórzyć cache bez rozgrzania.
4. Kontrola A z R shottime=1, pozostałe R fastshot, rawfd, arcpbo, arccache, arcreserve, arcjpegonce, arcbackground = 0. Wyłączyć też „Szybkie zdjęcie” w APK. B różni się od A tylko jedną wymienioną opcją. Każda zmiana przy zamkniętym aparacie, potwierdzić CLOSE i nowy PID workera, otworzyć aplikację ponownie. Nie zakładać, że worker odczyta prop w trakcie sesji.
5. Kolejność A–B–B–A, trzy powtórzenia tego bloku na opcję. W każdym otwarciu pierwsze zdjęcie po 5 s stabilnego podglądu i cztery następne pojedynczo po zakończeniu poprzedniego zapisu. Oddzielić pierwsze zdjęcia od kolejnych. Przed kolejnym ramieniem wyrównać temperaturę do ±2 °C. Przerwać przy przegrzaniu, LMK, błędzie aparatu, uszkodzonym pliku lub niespójności etykiet. Wyniki z fallbackiem i nieaktywną opcją liczyć osobno.
6. Zestawić liczbę prób i błędów, medianę, p95 oraz różnicę B−A w ms osobno dla czasu do gotowości, miniatury, pierwszego trwałego pliku i finalnego pliku ARC. Sprawdzić czas otwarcia, RSS i temperaturę. Nie sumować skróceń nakładających się odcinków. Kontrolnie wykonać serię z shottime=0 dla oceny narzutu logów.

## Odczyt logu

Filtrować RE16_SHOT_TIME. Pole us jest monotoniczne i wspólne na tym samym uruchomieniu. Wartość read_end jest zapamiętana podczas ostatniego mapowania. Kolejność wyświetlenia logów z różnych procesów nie wyznacza kolejności zdarzeń. Sekwencja demona i numer zadania workera mają odrębne liczniki. Dla jednego spustu na plik użyć `python3 times.py A/*.log > A.csv` i analogicznie dla B. Puste pole oznacza brak sygnału. Narzędzie odrzuca zduplikowane etapy. Nie używać do serii nakładających się ani historii ZSL z wieloma RAW.

| Zdarzenia | Co porównać |
|---|---|
| press, af_decision_normal lub skip, ae_decision_run, fake lub skip, request | Czas decyzji do złożenia żądania. Zweryfikować rzeczywiste wywołania AF, bo tryb niskiego opóźnienia już mógł pominąć skan. |
| raw_hal, raw_app, raw_daemon | Zestawić frame, czas sensora i ARC_RAW_QUEUED. RAW wewnętrzny nie trafia do raw_app. W tle raw_daemon może wypaść po publikacji. |
| feed_begin, read_end, feed_end | Porównać z RE16_ARC_WORKER_JOB, links, setup_us i feed_us. Przy zimnym procesie zastępczym brak znaczników workera. |
| jpeg_native, jpeg_arc, file_ready, thumbnail_native, background_start, file_arc | jpeg_native oznacza callback Camera2, w punkcie 7 zawiera już wynik HAL. W tle wymagać file_arc dla sukcesu ARC i sprawdzić osobno pierwszy plik. Przy zwykłym zapisie końcem jest file_ready. |
| shutter_busy, shutter_ready, shutter_timeout | Po zakończeniu zdjęcia sprawdzane są podgląd i zgoda kolejki. Przy zajętości ponowny odczyt co 40 ms do 30 s. Sprawdzić drugim faktycznym naciśnięciem. |

## Macierz i warunki odbioru

| Punkt | Zmiana w B i próby szczególne |
|---|---|
| 0 | Porównać shottime wyłączone i włączone przy stałych ustawieniach, równolegle mierząc zewnętrznie. Sprawdzić ciąg zdarzeń i zgodność czasu Feed z licznikiem workera. |
| 1 | fastshot=1 lub osobno „Szybkie zdjęcie” przy propie 0. Porównać stabilny CAF i AE z ruchem obiektu, dotykiem, świeżą zmianą ekspozycji, ręcznym ISO i serią. Pominięcie tylko przy stabilnym podglądzie, bez lampy. Ocenić ostrość i ekspozycję. |
| 2 | rawfd=1. Przy arcreserve=0 sprawdzić borrowed=1, RSS, setup_us i czas raw_hal→feed_begin. Przy braku obsługi pieczęci oczekiwany borrowed=0, bez błędu zdjęcia. Nie liczyć czasu pakowania RAW jako usuniętego. |
| 3 | Bez osobnego przełącznika. W A i B z punktu 2 potwierdzić pojedyncze wejście pełnej klatki przed Feed. Brak testu strumienia częściowego. |
| 4 | arcpbo=1. Sprawdzić feed_begin→read_end, czas Feed, artefakty na granicach pasów, błędy GL i zysk wobec A. Także bez arcfeedopt. Przy regresji zostawić 0. |
| 5 | arccache=1. Oddzielić pierwsze utworzenie plików arc-gl-*.bin w /data/vendor/camera od kolejnych uruchomień z innym PID. Sprawdzić RE16_ARC_PREWARM, potem JOB, oczekiwane links=0 po trafieniu. Bez arcprewarm ocenić pierwsze JOB. Nie usuwać innych danych usługi. Przy braku binariów ocenić obsługę glProgramBinary i AVC. |
| 6 | arcreserve=1 przy rawfd=0. Sprawdzić VmRSS po OPEN i pierwszym JOB, MemAvailable, pamięć po CLOSE, przełączeniu kamer i po MEM_DROP. Poniżej 350 MiB albo bez pomiaru oczekiwany brak workera. Nie prowokować LMK przez wyczerpanie RAM. |
| 7 | Osobno A i B z C fullraw=1, windowsgeometry=1 oraz obydwoma nativemodes=0, bez ZSL i tła. W B arcjpegonce=1. Tylko przy RE16_JPEG_ONCE session=hal i RAW wewnętrznym weryfikować jeden start JPEG po ARC_APPLIED i brak drugiego kodowania w APK. W już zarejestrowanym Y2 nativemodes było aktywne, więc bez zmiany profilu B może działać jak A. Sprawdzić odrzucenie ARC, zwykły JPEG, cztery obroty, wymiary, DQT, EXIF, rzeczywiste jpeg_hw oraz czasy request→file_ready. Przy braku potwierdzenia tego samego kadru, jakości lub sprzętowego kodera nie pozostawiać włączonego. |
| 8 | arcbackground=1, arcjpegonce=0. Sprawdzić pierwszy JPEG i miniaturę, kolejne naciśnięcie podczas obróbki, trzecią próbę przy pełnej kolejce, powrót spustu po jej zwolnieniu i finalny plik w tym samym wierszu MediaStore. Sprawdzić usunięcie, zmianę nazwy i edycję przed końcem, zamknięcie aparatu oraz osobno zakończenie procesu testowego po file_ready. Dopuszczalny pełny natywny lub pełny ARC, bez pliku częściowego. Sprawdzić nazwę, rozmiar, obrót, czas, ISO, ET, GPS według ustawień, podgląd po skanowaniu, uprawnienia FUSE i pozostałości .arc-. |
| 9 | Tylko obserwacja istniejących częstotliwości, temperatury i czasu W2 w A. Bez włączania, zapisu sysfs ani wariantu B. Potencjalny pomiar pod obciążeniem wymaga odrębnej decyzji właściciela, implementacji nadzorcy i kontroli powrotu po awarii. |

Dodatkowo próba regresji W10 przy zsl=1, zslapp=1, arcwin1to1=1 i włączonym ZSL aplikacji. Obserwować sample-lost, orphan-result, unmatched-raw i kolejne rezerwacje. Po utracie próbki kolejne zdjęcie nie może otrzymać jej RAW. FnF sprawdzono na atrapach, bez prób świecenia.

Na identycznym pakiecie referencyjnym porównywać całe NV12 i zakodowany JPEG przy identycznym wejściu, metadanych i tym samym koderze. Dwa różne naciśnięcia nie dają identycznego szumu ani daty. Dla par zdjęć tablicy porównać także szczegóły, szum, kolory, geometrię i pełne tagi. Zachować ślady i przywrócić ustawienia sprzed próby.
