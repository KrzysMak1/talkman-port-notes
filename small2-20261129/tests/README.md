# Testy hosta dla Lumii 950 (talkman)

Zakres obejmuje LineageOS 19.1 (Android 12L) i Aparat Lumia z `versionCode=9652`. W `copies/` jest osiem zmienionych plików z zachowaną ścieżką względem `work/`. Trzy łatki w `patches/` nakłada się z katalogu `work/` przez `patch -p1 < ścieżka-do-łatki`.

## Wyniki offline

| Próba | Wynik |
| --- | --- |
| Pełny `windows-ref-tools/tests`, Python z istniejącego venv i flaga `-B` | 66 zaliczonych, 0 pominiętych. Test importowany przez `test_makernote` sprawdził dodatkowo sześć zdjęć Windows. |
| `android-19-port/regress/tests` | 29 zaliczonych, 0 pominiętych. |
| Symulacja braku `fonts.xml` | Wszystkie 5 testów fontu pominięto z komunikatem „Brak źródłowego fonts.xml LineageOS 19.1 w android-19”. |
| `--series smoke --dry-run` | Wypisał 8 pozycji planu. |
| `patch -p1 --dry-run --fuzz=0` z katalogu `work/` | Wszystkie 3 łatki pasują. Po nałożeniu na kopie plików bazowych wynik był bajtowo zgodny z `copies/`. |

Testy uruchomiono w nakładce `tmp/overlay/copies/` z lokalnymi plikami testowymi i istniejącymi zależnościami. Pierwszy przebieg odświeżył generowany obraz `windows-ref-tools/tests/cc.png` przez odziedziczony symlink. Symlink został usunięty z nakładki, a dalsze przebiegi zapisywały obraz w nakładce. Nie uruchamiano ADB, fastboot ani kompilacji Androida. Wynik rzeczywistych zdjęć i nagrania pozostaje do sprawdzenia po flashowaniu.

## Glify i font systemowy

- `WinGlyphs.java` przypisuje `SLOW_MOTION_ON` do `EA79` i `SLOW_MOTION_OFF` do `EA7A` w `CamMDL2.ttf`. Test sprawdza oba wpisy w zbiorze wymaganym, w mapie JSON i w odwołaniach widoków Java. Pola pomiaru i kadru w mapie są puste dla tych dwóch znaków, bo aktualizacja opiera się na kodach zapisanych w źródle aplikacji.
- W 18.1 odmiany Roboto wskazywały osobne pliki statyczne. W 12L podstawowa rodzina `sans-serif` ma 18 deklaracji `Roboto-Regular.ttf` (wagi 100–900, styl normalny i kursywa) z osiami `ital`, `wdth` i `wght`. Stara podmiana nazw pomijała te deklaracje, bo pomiędzy nazwą pliku a zamknięciem elementu są osie. Poprawka dobiera statyczne odmiany Segoe UI według wagi i stylu oraz usuwa osie z tych wpisów. Zachowuje obsługę starszych wpisów i pozostałe rodziny. Test potwierdza zachowanie wszystkich deklarowanych wag i stylów oraz idempotencję.

## Seria po flashowaniu

Po nałożeniu łatek seria jest dostępna jako `windows-ref-tools/venv/bin/python -B windows-ref-tools/android_ab_series.py KATALOG_SESJI --series smoke`. Plan obejmuje tylne JPEG, JPEG+DNG, 16:9, wymuszony Rich Capture/HDR, lampę wyłączoną, lampę auto, przednie JPEG i tylne wideo. W trybie wideo `LumiaCameraKey.down()` oddaje obsługę do `MainUI`, a `Preview.takePicturePressed()` obsługuje start i stop. Skrypt wysyła dwa naciśnięcia klawisza aparatu z pięciosekundową przerwą. Czas gotowego MP4 może się różnić o opóźnienie zapisu i obsługi klawisza.

Każdy wiersz `smoke.json` i `smoke.md` zawiera wynik, pliki, metadane obrazu (wymiary, ISO, czas ekspozycji, bitmaskę lampy EXIF) i znaczniki z okna czasowego próby. JSON zawiera pełne wiersze logów i zawartość z bufora awarii. `FAIL` oznacza brak niepustego pliku lub nowy wpis w `logcat -b crash`. `WARN` obejmuje między innymi niepełną parę JPEG+DNG, niepełne metadane, ARC fallback oraz brak potwierdzenia 16:9 lub HDR. Seria kończy się kodem 1 przy dowolnym `FAIL`. Materiały testowe trafiają do `DCIM/LumiaCameraTest`. Test ze stubem poleceń sprawdza ograniczenie do numeru `<SERIAL>`, przywrócenie preferencji i sprzątanie katalogu testowego po awarii.

## Kontrole regresji aparatu

Nowe kontrole tylko odczytują liczbę urządzeń w `dumpsys media.camera`, wersję i ścieżkę faktycznie zainstalowanego APK oraz stany usług ARC, obu AWB, AF i obu LSC. Nazwy usług odpowiadają deklaracjom `service` w plikach init 12L. Porównanie oczekuje dwóch kamer, wersji 9652 i stanu `running` wszystkich sześciu usług.

Słownik porównawczy odtworzono z pól protobuf `name` i `value` w `rom-current-20261124/phone-20261120/persistent_properties.bin`. Migawka zawiera **33** klucze `persist.camera.talkman.*`, w tym 5 z pustą wartością. Notatka `camera-12l-20261129/README.md` podaje 32. Słownik zachowuje wszystkie 33 wpisy, a brak klucza odpowiada pustemu wynikowi pojedynczego odczytu `getprop`. Odczytane odstępstwa trafiają do raportu. Każdy aktywny przełącznik A/B v16 powoduje `FAIL`. Opcja `--expect-ab` dopuszcza aktywne przełączniki i nadal pokazuje ich wartości.
