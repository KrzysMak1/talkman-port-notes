# Aparat Lumia 9652 · ustawienia, zoom, AF i samowyzwalacz

Łatka [ui2.patch](ui2.patch) jest względem `lumia-camera-app/opencamera` z opcją `-p1`. Zmiany są w kopii `app-src/`. Manifest nadal ma `versionCode=9652`.

## Pomiary

Kolumna Windows to odczyt z wejściowych PNG 1440×2560. „9652 → ui2” oznacza model układu obliczony z kodu i metryk fontów na hoście, w skali 4 px/epx. Współrzędne są liczone od góry ekranu, a końce zakresów są wyłączne. Rasteryzację Androida, zawijanie wierszy i czasy animacji na urządzeniu trzeba zweryfikować poniższymi kadrami. Górna krawędź nawigacji przy tej wysokości wypada na y=2368 dla Windows (192 px) i y=2504 dla założonego paska gestów Androida (56 px). [Skrypt pomiarowy](measurements/measure.py) · [Wyniki JSON](measurements/results.json)

| Element | Pomiar Windows | Model 9652 → ui2 |
| --- | --- | --- |
| 20.11/0001 · zamknięte pole przytrzymania migawki | y=796, obrys 8 px, pole 1344×128 px | y=867 → 796 przy tych samych widocznych pozycjach i dwóch wierszach opisu |
| 20.11/0001 · tekst | Tytuł x=49–565, y=97–166. Niebieski ślad linku x=48–647, y=554–611 | Segoe UI SemiLight 94 px em, linia bazowa tytułu y≈163 → 164. Regular 60 px em, interlinia 80 px. Odstępy liczone teraz od linii bazowych, z uwzględnieniem części fontu pod linią |
| 20.11/0002 · odstępy i opis | Tory 176×80 px, y=1104 i 1424, różnica 320 px. Opis zawiera `#999999` | Różnica 334 → 320 px. Biel z alfą 60% → nieprzezroczyste `#999999` z XAML |
| 20.11/0006 · lista i wybór | Ramka `#767676`, 4 px, x=48–1392, y=388–980. Tło `#2B2B2B`. Wybór `#364EAA`, x=52–1388, y=772–948 | Ramka 0 → 4 px. Góra listy y=459 → 388. Wysokość 592 px. Wybór y=843–1019 → 772–948, wysokość 176 px. Regular 60 px em, linie bazowe wierszy modelu y=530, 706, 882 |
| 24.11/0041 · zoom | Oś x=84, kreska 8 px, uchwyt 96×32 px, `#3E65FF` | Te same wymiary i kolor. Wygaszanie liniowe 300 ms wg XAML. Odliczanie 2000 ms do ukrycia jest teraz wstrzymane przez cały gest, również gdy uchwyt stoi. Odświeżanie stanu co 33 ms |
| 24.11/0042 · odliczanie foto | Środek bez wybranego punktu C(720,1280), Ø388 px, kreska 28 px, niebieski od godz. 3 do ok. 192°. W tej klatce widoczny jest pierścień bez cyfr | Ta sama geometria. Liniowe 359,99° → 0° wg `FocusIndicator.xaml`. Zegar monotoniczny liczony od startu operacji. Dla 5 s spóźnienie pierwszej klatki o 33 ms daje fazę ok. 357,61° zamiast 359,99°. Po wskazaniu punktu pierścień jest na tym punkcie, a potwierdzona blokada zachowuje biały znacznik |
| 24.11/0026 i 0031 · AF | 0026: koło 404×403 px i kwadrat 48×48 px. 0031: sam kwadrat 48×48 px. Pojedyncze klatki nie określają przebiegu AF | Model Ø404 px i kwadrat 48×48 px. W czasie szukania usunięto zewnętrzne koło, a kwadrat pojawia się od 1500 ms i pulsuje 1→0,1 przez 100 ms i z powrotem, ExponentialEase EaseIn. Przy blokadzie alfa 0→1 przez 50 ms i Ø212→404 px przez 150 ms, ExponentialEase EaseOut |

Wersja ui2 pokazuje po błędzie AF sam kwadrat i zachowuje udaną blokadę, do wyczyszczenia wskazanego punktu albo do zmiany stanu AF. Zachowanie po błędzie, utrzymanie blokady i widok timera z ustawionym punktem wymagają potwierdzenia na telefonie. Podpis po wybraniu opóźnienia używa zasobu „Czasomierz {0}-sekundowy”. W widoku odliczania zdjęcia zachowano pierścień bez liczby zgodnie z 0042. `TimerControl.xaml` definiuje również panel tekstowy wideo z wygaszaniem 200 ms oraz animację ułamków sekundy. Tych stoperów wideo ta runda nie zmienia.

## Kadry Androida do zebrania

Pion, tylny aparat, polska lokalizacja, pełne PNG z widocznym paskiem systemowym. Dla animacji wyeksportuj wskazane kadry z nagrania ekranu, zachowując znaczniki czasu. Czas licz od dotyku lub zwolnienia opisanego przy danym kadrze.

| Plik | Ekran, stan i droga |
| --- | --- |
| A01 | Zdjęcie → koło zębate → początek Ustawień. Pole przytrzymania przycisku ustawione na „Wyłączone”, proporcje 16:9, siatka wyłączona, JPEG. Porównanie z 20.11/0001 |
| A02 | Na A01 dotknij pola przytrzymania przycisku. Lista otwarta, trzecia pozycja „Wyłączone” zaznaczona. Porównanie z 20.11/0006 |
| A03 | Zamknij listę. Wybierz „Użyj ustawień lampy błyskowej” w polu „Ostrość — oświetlenie”. Przewiń do jednoczesnej widoczności opisu, wyłączonych przełączników Poklatkowe i Przechwytywanie obrazów na żywo oraz nagłówka Filmy. Porównanie z 20.11/0002 |
| A04 | W tym samym miejscu włącz oba przełączniki. Jeden kadr z dwoma niebieskimi torami |
| A05 | Zdjęcie → rozwiń Pro → gest powiększania dwoma palcami. Złap w pełni widoczny pionowy suwak z uchwytem ok. 1/3 toru od dołu. Porównanie z 24.11/0041 |
| A06–A08 | Na tym samym suwaku przytrzymaj uchwyt bez ruchu przez 3 s. Kadr A06 przed zwolnieniem, A07 po ok. 2,15 s od zwolnienia, A08 po ok. 2,4 s od zwolnienia |
| A09–A12 | Pro z AF ustawionym na Auto. Stuknij kontrastowy detal poza środkiem. A09 ok. 0,2 s po potwierdzeniu ostrości, A10 po ok. 2 s bez dalszego dotyku. Następnie stuknij mało kontrastowy fragment. A11 po ok. 1,55 s, jeśli AF nadal szuka, A12 tuż po nieudanym wyniku, jeśli wystąpi. Udana blokada do porównania z 24.11/0026. Sam kwadrat do porównania z 24.11/0031 |
| A13–A14 | Otwórz ponownie aparat i nie stukaj w wizjer. W Pro klikaj ikonę zegara do ustawienia 5 s. A13 tuż po wyborze, z podpisem. Naciśnij migawkę i weź A14 po ok. 2,33 s, z łukiem na środku, do porównania z 24.11/0042 |
| A15–A16 | W Pro z timerem 5 s stuknij kontrastowy detal poza środkiem i poczekaj na białe koło AF. Naciśnij migawkę. A15 po ok. 2,33 s, z łukiem na punkcie AF. Ponownie dotknij migawki, aby anulować. A16 po ok. 0,2 s, kiedy łuk już zniknął |

Do porównania białych elementów od dolnej krawędzi obszaru aplikacji użyj `ui_compare.py` z `--windows-bar 192 --android-bar 56` dla pełnych kadrów o tej samej szerokości i wskazanych wysokościach pasków. Dla ustawień i środka ekranu porównuj surowe współrzędne od góry, a dla ramki i niebieskiego wypełnienia próbkuj RGB.

## Weryfikacja offline

- `python3 -B tests/java_offline.py` — `javac` 17 skompilował źródła aplikacji i testy z lokalnym SDK oraz istniejącymi artefaktami Androida. **155 testów JUnit przeszło**, osobny `LumiaFocusMetricTest` zgłosił **PASS**. Kompilator podał informację o użyciu przestarzałego API. [Log](tests/java.log)
- `patch -d ../../lumia-camera-app/opencamera -p1 --dry-run --fuzz=0 < ui2.patch` — kod 0, sprawdzono 11 plików bez przesunięć. [Log](tests/patch-dry-run.log)
