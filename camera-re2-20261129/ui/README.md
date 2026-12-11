# Aparat Lumia 9650 · wizjer Windows

[Łatka ui.patch](ui.patch) jest różnicą unifikowaną względem oryginalnego katalogu `opencamera`. Można ją nałożyć z jego poziomu przez `patch -p1 -i /ścieżka/do/ui.patch`. Pełna kopia źródeł jest w [app-src](app-src/). Manifest zachowuje `versionCode=9650`. `net.sourceforge.opencamera.lumiaui` jest pakietem klas Javy interfejsu. Identyfikator instalacyjny w dostarczonych źródłach to `org.lineageos.lumiacamera`.

## Auto · tła i geometria

Na zrzucie Androida 9650 podgląd kończy się na y=2212, 292 px przed dolną krawędzią układu aplikacji. Kod 9650 już rysuje czarne krążki z alfą 30%, więc na czarnym polu za dolnym rzędem zlewają się z tłem. Wizjer Windows teraz wypełnia obszar aplikacji przez centralne, proporcjonalne skalowanie widoku Camera2. Dla wejścia 1440×1920 i obszaru 1440×2504 skala wynosi 1,30417. Powiększony podgląd pokrywa miejsce pod dolnym rzędem i przycina boki. Operacja dotyczy wyświetlania i zmienia widoczne pole kadru. Ścieżka zapisu zdjęć i filmów zachowuje wybrany format. Znacznik AF i łuk samowyzwalacza przy punkcie AF uwzględniają skalę, a zwykłe siatki liczą geometrię w obszarze aplikacji i zachowują szerokość linii 1 epx.

| Kontrolka | Geometria i źródło | Pomiar Windows 20.11/0015 |
|---|---|---|
| Panorama i Wideo | `CaptureButton.xaml`, `*MinimizedState` ukrywa `SemiBackgroundEllipse` i obrys, a `MinimizedBackgroundBrush` to `SystemAltHighColor` z alfą 0,30. W ciemnym motywie jest to czerń. Tarcza 64 epx jest widoczna w skali ½. | Ø128 px, alfa czerni odpowiednio **30,2%** i **29,9%** |
| Ustawienia i przełącznik aparatu | `ViewfinderButton.xaml`, `ContentGrid` 36×36 epx, R18, pędzel `#FF000000` z alfą 0,30. Pole dotyku 48×48 epx pochodzi z `RootGrid`. | Ø144 px, alfa **30,5%** i **29,7%** |
| Miniatura | `PreviewButton.xaml` wiąże obramowanie z `AppBarBackgroundThemeBrush`. Ramka i rozmiar pochodzą z PNG. | Kwadrat **144×144 px**, ramka **4 px**, piksele **RGB(128,128,128)**. Przy pustej galerii port pokazuje glif. |
| Prawa szyna | `DashboardButton.xaml` ma przezroczyste pola ikon. `Dashboard.xaml` deklaruje wspólne tło z alfą 0,50, R22 epx i padding 15 epx. Port stosuje alfę z obserwowanej kompozycji. | Zwinięta pigułka x=1256–1431, szerokość **176 px**, R88 px, alfa **29,8%**. Bez osobnych tarcz pod ikonami. |
| Migawka | `CaptureButton.xaml` podaje średnicę 72 epx, obrys 2 epx i tarczę 64 epx. `SemiBackgroundEllipse` ma czarne wypełnienie i osobną alfę 0,60. | Ø288 px, obrys 8 px, tarcza 256 px |

Alfę oszacowałem z ilorazu RGB próbek po obu stronach obwodu nad podglądem. Dla szyny użyłem sąsiednich kolumn x=1255 i x=1256. Pomiar zakłada lokalnie podobne oświetlenie po obu stronach granicy.

## Auto · przesunięcia

Zrzuty mają 1440×2560 px i skalę 4 px/epx. Początek paska Windows to **y=2368**. Dla Androida **y=2504** jest oszacowaniem dolnej krawędzi układu. Tę samą wartość dają trzy kotwice, odpowiednio środek migawki +224 px, środek ustawień +112 px i środek trybu Wideo +144 px. Pasek gestów i pole nad nim są czarne. `ui_compare.py` bierze wiersz y=2212 za początek paska Androida. Przesunięcia pionowe narzędzia są przez to o **292 px** większe dla tej samej pary punktów.

Środki pochodzą z ramek jasnych lub ciemnych pikseli, a dla galerii z obrysu kwadratu. Znak dodatni oznacza przesunięcie Androida w prawo albo w dół. Kolumna „po” to **obliczenie z geometrii kodu** przy tym samym rozmiarze okna i stanach ikon. Rasteryzacja Androida wymaga nowego zrzutu.

| Element | Środek Windows (x; y) | Środek Android 9650 (x; y) | Przed, względem dołu (Δx; Δy) | Po, model (Δx; Δy) |
|---|---:|---:|---:|---:|
| Migawka, obrys | 720; 2143,5 | 720; 2280 | 0; +0,5 | 0; +0,5 |
| Migawka, glif | 720; 2141 | 720; 2279 | 0; +2 | 0; +2 |
| Panorama | 479,5; 2225 | 480; 2360 | +0,5; −1 | +0,5; −1 |
| Wideo | 960,5; 2224 | 960; 2360 | −0,5; 0 | −0,5; 0 |
| Miniatura | 96; 2256 | 96; 2392 | 0; 0 | 0; 0 |
| Ustawienia | 1344; 2256 | 1344; 2392 | 0; 0 | 0; 0 |
| Przełącznik aparatu | 1344; 113,5 | 1344; 112,5 | 0; −137 | 0; −137 |
| Lampa | 1346,5; 1016 | 1344,5; 1016 | −2; −136 | −2; −136 |
| HDR | 1344; 1189,5 | 1344; 1192 | 0; −133,5 | 0; −133,5 |
| Samowyzwalacz | 1344; 1368 | 1344; 1368 | 0; −136 | 0; −136 |
| Szewron w dół | 1343,5; 1546 | 1344; 1544 | +0,5; −138 | +0,5; −136 |

Przełącznik jest liczony od góry, a szyna od środka wyświetlacza. W tych kotwicach odchylenia (Δx; Δy) to przełącznik (0; −1), lampa (−2; 0), HDR (0; +2,5), samowyzwalacz (0; 0) i szewron (+0,5; −2). Dla HDR zrzuty pokazują różne stany i kierunki glifu. Współrzędna slotu jest taka sama, a jego środek Y=1192 wypada na środku pola ikony. Dla szewronu ślad w Auto zmniejsza się z **38×22 px** do około **34×20 px** (Windows **33×20 px** w 20.11/0015 i **34×20 px** w 24.11/0002). Glif przesuwa się o **2 px** w stronę grotu, także w stanie Pro, zgodnie z 24.11/0010 i 0043. Miniatura zachowuje środek, a nowa ramka otacza pole obrazu 136×136 px.

## Wideo i Pro

- **Wideo.** 24.11/0015 pokazuje stan gotowości z małymi przyciskami trybów. 24.11/0016–0017 dają środek pauzy **(968; 2144)**, średnicę **144 px**, obrys **4 px** i glif **22×44 px**. Geometria koła i czerwonego stopu **80×80 px** zgadza się z modelem portu. Zmieniłem glif pauzy z 12 do **15 epx**. Przy dostępnej pauzie tarcza ma półprzezroczyste czarne tło i biały obrys, a po wstrzymaniu białe wypełnienie i czarny glif.
- **Pro.** Wartości na szynie korzystają z pomiarów 24.11/0021–0035 i 0043. Wartości automatyczne przy otwartym własnym pokrętle lub przy zamkniętych pokrętłach mają **50% bieli**. Gdy jest otwarte inne pokrętło, wartość automatyczna ma **25%**, ręczna **50%**. Niedostępna wartość ma **25%**, a aktywna wartość ręczna **100%**. Zachowałem zaznaczenie wybranego elementu dla dostępności.
- **Panorama.** Zrzut 9649 ma tę samą krawędź podglądu y=2212 co Auto 9650. Wspólne wypełnienie Camera2 i nowe tło pod dolnym rzędem obejmują również panoramę. Geometria prowadnicy jest liczona w warstwie wizjera.

## Weryfikacja offline

- Lokalny JDK 17 skompilował wszystkie źródła Javy i testy przy użyciu istniejących artefaktów SDK i `R.jar`. **147 testów JUnit** zakończyło się powodzeniem, w tym 6 nowych testów. Osobny `LumiaFocusMetricTest` zgłosił `PASS`. [Log Javy](tests/java.log)
- Gradle 8.13 w trybie `--offline` zatrzymał się przy tworzeniu `FileLockContentionHandler` z błędem `Could not determine a usable wildcard IP for this machine`. Próba zakończyła się przed zadaniami kompilacji Gradle i utworzeniem APK. [Log Gradle](tests/gradle.log)
- `patch --batch --fuzz=0 -p1` na świeżej kopii 9650 nałożył wszystkie 9 plików, a porównanie z `app-src` dało brak różnic.

Polecenia do odtworzenia pomiarów i testów z katalogu `work`.

```sh
windows-ref-tools/venv/bin/python -B camera-re2-20261129/ui/measurements/measure.py
python3 -B camera-re2-20261129/ui/tests/java_offline.py
```

[Pomiary wejściowe i model po zmianie](measurements/measurements.json)

## Do potwierdzenia zrzutem z talkmana

Potrzebne są zrzuty Auto tył i przód przy dziennym lub równomiernym świetle, najlepiej z tymi samymi stanami lampy, HDR i samowyzwalacza co Windows. Pozwolą zmierzyć rzeczywistą krawędź obszaru nawigacji, kontrast krążków, położenie i rasteryzację ikon oraz ramkę miniatury. Warto uchwycić punkt AF przy brzegu kadru i siatkę, żeby zweryfikować projekcję po skalowaniu. Kolejne klatki do porównania to Wideo przed startem, nagrywanie i pauza, zdjęcie Pro z otwartym pokrętłem oraz panorama gotowa i aktywna. Sesja przebiegła bez dostępu do urządzenia i bez sieci.
