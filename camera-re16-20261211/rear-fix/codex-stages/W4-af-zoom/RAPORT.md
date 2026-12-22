# W4 · Autofokus przy zoomie cyfrowym
Codex (W4) · 20.12.2026 · praca lokalna, bez telefonu

## 1. Przyczyna i porównanie z Windows

Wspólne zasady i kolejka są odpowiednio w `rear-fix/codex-stages/COMMON.md` oraz `camera-re16-20261211/KOLEJKA-1do1.md`. Nie było wcześniejszego RAPORT.md W4. Graphify (z katalogu projekt, graf src) nie indeksuje `af_view_supported`, wyniki w `logs/{query,def,callers}.txt`. Kopie przed zmianami w `orig/`.

W `phone/AFZOOM-20261219.logcat.txt` 5155 i 6264 widać pełne pole i single z dotykiem. W 11042–11227 op21 zmienia VFE i PP. Dotychczasowy log pomija kolejne zmiany samego PP, gdy VFE pozostaje stałe. Pozycje 13929–30 i 17135–36 potwierdzają końcowy PP 116/84/1206/910, a 18501–02, 19011–12, 19397–98, 19736–37 dają 399/299/640/480. Sześć odmów single i dwie CAF z aktywnym ROI (14889 i 20959). Stary wyjątek videocropaf obsługuje CAF bez ROI (11312), ale pomija PP. Przyczyna odmów to warunek początku PP i zgodności z wyjściem w op21 oraz wykluczenie ROI w af_video_view_supported.

HAL3 QCamera3HWI.cpp 7707 i 7916–28 przelicza już SCALER_CROP_REGION i AF_REGIONS na sensor. Op13 dostaje CAMIF. Szerokość ROI 1069 → 508 → 268 odpowiada skali. Trzeba przeciąć ROI z efektywnym widokiem i znormalizować względem niego. Ponowne potraktowanie op13 jako pikseli 1440×1080 przesunęłoby dotyk. Kadr ARC z 16820 jest w active array z przesunięciem X o 176 dla 4992×3744. Nie służy do sterowania BF podglądu.

W lokalnym qccamcore8992.sys Run3A 0x452100 korzysta z 0x48d610, 0x48b500 i 0x48b9d8 → 0x4f62c0 (główne BF), 0x4f3664 (scale), 0x4b6454 (siatka). Wejścia settings+0x338/348 to widok w sensorze i zoom, +0xbc+0x18/30 to ROI w widoku i ważność. Po konwersji 0x48b9d8 czyta +0x38…48, zapisuje środek, rozmiar i siatkę od adapter+0x9c. LumiaDeviceMFT 0x1001ea38 przekazuje dane fazy i busy, a 0x1000bf58 dotyczy skalera ARC. Dostępne wycinki qccamisp nie dowodzą identyczności transformacji z op21 Clark.

**Pomiar ARM** w `tests/windows.py`, oryginalny silnik, syntetyczny BF, bez ruchu optycznego. Przy 1× okna 0,55×0,55 i po tap 0,20×0,35, siatka 14×14. Single na sam reset zwraca jeszcze środek. Dla ROI o środku 0,30/0,45 przy 2,1× środek po pomiarze to 0,404762/0,476191, rozmiar 0,234921/0,280159 sensora. Przy 4× odpowiednio 0,45/0,4875 i 0,25/0,25. Bez dotyku w obu próbach szerokość i wysokość stanowią 0,37 sensora. Przy 4× przekraczają widoczny kadr. W4 stosuje wskazane w briefie proporcje w obrębie widoku. **NIE 1:1 z Windows** przy zoomie. Zostają oryginalne decyzje silnika i liczby pól.

## 2. BF, BG i AEC

W. 13355–57 pokazują CAF_SWEEP released → 1×1, potem cztery RETRY i dwa WAIT (13506, 13813) z pasującą generacją 534, ale 37632 zamiast 1168128 na płaszczyznę. W5 wykazał ten sam stan w ciemności. Oddzielny błąd po resecie skanu portu, także przy zoomie. W lokalnym Unicorn po zniszczeniu i utworzeniu adaptera (0x48b41c, 0x48b200, 0x48b310) okno konstruktora to 0,5/0,5/0,5/0,5, 1×1. Samo 0x48b9d8 dało w próbie 18×14. Pełna sekwencja nieaktywna 0x48b500 + 0x48b9d8 dała 14×14 i następny BF został przyjęty (tests/reset.py). Nie wolno poluzować kontroli liczników.

Osiem początkowych NATIVE_AF_BG (5413–5746) ma 64×48 po 78×78, czyli 4992×3744. Log ograniczony do ośmiu próbek nie daje bezpośredniego odczytu BG po zoomie. BF ma własny prostokąt i generację. BG pozostaje pełną siatką, sprawdzaną po numerze klatki, sesji i wieku przez af_rgb_cache.h i af_measure_event.h, przekazaną do konwersji 0x493368. Nie zmieniam statystyk na podstawie samego cropu PP. Tekst błędu aec_set_parameters znaleziony w vendor/lib/libmmcamera2_q3a_core.so. Tylko w. 4824, przed 5155 i działającym AF 5325, bez powtórki przy odmowach. Brak dowodu związku przyczynowego. Bez łatki bloba.

## 3. Zmiana za propem

`persist.vendor.camera.talkman.re16.afzoom` działa wyłącznie przy wartości `1`. Domyślnie 0, bez wpisu do propów ROM. Przełączać pomiędzy sesjami. Zachować `persist.camera.talkman.afregions=1`, `windowsaf=1`, `windowscaf=1`. Osobne ustawienia W5 i OIS pozostają niezależne.

- `windows_af/af_zoom.h` i op21 w `af_live_bridge.c`. Lewa i prawa krawędź to xVFE + round(krawędźPP × wVFE / outW), analogicznie Y. Kontrola rozmiaru, sum i granic przed dzieleniem, mnożenie 64-bitowe. PP całe zerowe oznacza brak dalszego cropu. Niepełny, zbyt mały lub wychodzący poza obraz PP nie otwiera ścieżki AF. Przy 0 zachowana także poprzednia ścieżka videocropaf.
- Przy 1 działa zwykły tor cropped, single i CAF. Op13 wybiera najobszerniejsze przecięcie w CAMIF. Wysyłka do workera przekazuje viewport względem sensora, zoom 1/max(w/W,h/H) i ROI względem widoku. BEGIN i odpowiedzi pomiarowe używają tego samego pola BF. Wyrównanie do parzystych współrzędnych VFE44 nie może wyjść poza widok. Zmiana samego PP daje restore przy zmianie wyliczonego pola i oczekiwanie na echo prawdziwej konfiguracji BF. Zmiana odczytu unieważnia widok.
- `windows_af/original_af_worker.c`. Po udanym resecie skanu CAF przy powiększeniu >1 i afzoom=1 odtworzenie ustawień i wyliczenie siatki na nieaktywnym wejściu. Bez ponownego użycia BF, uzbrajania skanu ani dodatkowej komendy silnika. To obsługa resetu skanu portu, **NIE 1:1 z Windows**. Bez zmian ABI, zakresu DAC, kontroli generacji BF i dopasowania BG. W5 pozostaje w obu modułach.

## 4. Replay oraz regresje

`tests/replay.c` używa rzeczywistego kodu op21, op13, op6 i talkman_af_process_live. Z logu pobiera pięć zdarzeń crop i wszystkie sześć par odmowa–żądanie z końcowymi PP. Rozszerza każdą parę o warianty bez ROI i CAF. Pierwsze uruchomienie na stanie przed W4 zatrzymało się na warunku akceptacji op21 (`logs/red.log`). Kolejny test ujawnił stary dotyk całkowicie poza nowym kadrem (`logs/red-transition.log`). Przy zmianie widoku most usuwa taki poprzedni punkt, świeży op13 poza widokiem nadal odrzuca. Przecięcie częściowe i powrót na 1× sprawdzone.

| PP dla VFE 1092/819/2808/2106 i wyjścia 1440×1080 | Widok CAMIF | Przykład ROI op13 | Żądanie BF po wyrównaniu | Licznik jednej płaszczyzny na pole |
|---|---|---|---|---|
| 6/4/1427/1070 | 1104/827/2782/2086 | przejście CAF | zmiana samego PP wymusza restore | — |
| 116/84/1206/910 | 1318/983/2352/1774 | 1993/1908/508/622 | 2010/1908/470/620 | 352 |
| 399/299/640/480 | 1870/1402/1248/936 | 2123/1892/268/328 | 2132/1892/249/327 | 88 |

Dla 1× przy braku propa, 0 i 1 identyczne BF single 1770/1606/998/1310 i CAF 1122/842/2745/2059. Przy 0 zachowane odmowy zoomu z ROI. Przy 1 poprawne wejścia przechodzą bez odmowy. Ślady w `logs/host.log`. Testuje też PP bez cropu VFE, sam VFE, błędne granice, nieposiadany aparat, wyłączone afregions, brak przeniesienia poprzedniej klatki BG. Odpowiedzi gniazda i statystyki hosta są syntetyczne. Oryginalny ARM sprawdzany oddzielnie. ASan i UBSan aktywne dla replay W4, LeakSanitizer wyłączony z powodu ograniczenia ptrace piaskownicy. Stary test mostu skompilowany z -m32, uruchomienie i386 blokuje piaskownica (Bad system call). Wykonano ten sam test na hoście bez PIE jak E3, układ ABI sprawdzany w kompilacjach 32-bitowych.

**Wynik końcowy**. `CHECK_BUILD=1 bash "$W/run-checks.sh"` zakończył się kodem 0, zapis w `logs/run-checks.log`. Przeszły W4 host, ARM windows (12 wariantów) i reset, flat guard i most windows_af, tapaf, zoom, p0-af, oba testy posture/PDAF, E3 z V02, W5-host oraz obowiązkowe codex-p2, neon-p3 i front-colour-start. Dla zakresu AF w F7 przeszły frame i IPC biblioteki, dla F8/F9 wszystkie 24 ścieżki OIS. Dwie dodatkowe próby szerszych testów wymagają wyjaśnienia.

- F7-host przechodzi IPC, potem porównanie bajtowe łatki historycznej gamma z bieżącym isp_ioctl_observer.c wykazuje różnicę w linii 17 (`logs/F7-host.log`). W4 powtarza część związaną z biblioteką AF. Nie zmieniałem gamma.
- Ekstraktor F8 na bieżącym HAL3 nie znalazł już dawnego `char tnr_val` (`logs/F8-live-tnr.log`). Do niezmienionego testu gates.py podstawiłem w katalogu tymczasowym tylko QCamera3HWI.cpp z kopii sprzed W3. OIS korzysta z aktualnego af_live_bridge.c. Test nie rozstrzyga o nowym TNR. W3 pozostaje w zakresie Neona.

## 5. Build i mini-paczka

Z katalogu roboczego, każdy build przez `flock $WORK/.android-build.lock` w build.sh. Soong odmówił otwarcia gniazda `out/.path_interposer_log` (setsockopt operation not permitted, logs/build-m.log). Jak w F11 użyłem istniejącego grafu `out/combined-lineage_talkman.ninja`. Oba cele ARM32 10/10 w logs/build-ninja.log i po poprawce starego ROI ponownie biblioteka 5/5 w logs/build-final.log.

```bash
W=camera-re16-20261211/rear-fix/codex-stages/W4-af-zoom
bash "$W/build.sh" ninja
bash "$W/package.sh"
CHECK_BUILD=1 bash "$W/run-checks.sh"
```

Weryfikacja bez CHECK_BUILD porównuje zamrożoną paczkę z manifestem niezależnie od późniejszych buildów innych etapów. `modules.sha256` względem `android-19/out/target/product/talkman/` i `deploy/new/`

```text
d816a155b3366af0582b7ac6bb9d63782f60aed539d6a48e5eb39e6fc6ebb15f  vendor/lib/libtalkman_windows_af.so
9e983d9859aec25562a3ba5aba93810ae18a4ddcc9bbe894cb3fe6ff1171d230  vendor/bin/talkman-stock-afd
```

Wgrać razem tylko te dwa pliki. Oba zawierają W5. Bez boot, APK i zmian pozostałych usług lub propów w konfiguracji ROM. W4 nie wymaga plików W2/W3. Skrypt deploy rozpoznaje kompletną parę W1 albo W5, zachowuje lokalną kopię z telefonu i sprawdza sumy przed podmianą i po niej, restartuje usługi kamery. Rollback wraca do faktycznego zestawu wyjściowego. Dwie próby na atrapie (`logs/mock-W1.log`, `logs/mock-W5.log`) objęły też braki i uszkodzenia kopii, obce pliki, przekłamany transfer, wznowienie jednej podmiany i ponowne uruchomienie. Test podmienia nazwę polecenia w kopii skryptu, nie nawiązuje połączenia. Bez rzeczywistej weryfikacji praw vendor, SELinux i usług.

## 6. Próba odłożona dla Opusa

[Procedura instalacji, testu i powrotu](PROCEDURA-TESTU.md). Na tej samej parze modułów porównać afzoom 0 → 1 → 0, bez jednoczesnych zmian afaedark. Scena A, nieruchomy tekst 40–60 cm, 1×/2×/4× i powrót, osobno CAF, dotyk i wideo. Oczekiwane RE16_AF_ZOOM, ORIGINAL_AF_BEGIN, zgodne generacje BF i ruch potwierdzony ACK, brak reason=viewport dla poprawnego kadru oraz pętli 1×1 po resecie. Zebrać logcat, dmesg, propy, PNG, JPEG/EXIF i nagrania. Po wyrównaniu skali ten sam tekst przy zoomie ma być przynajmniej tak ostry jak powiększony wycinek 1×. Bez próby urządzenia nie potwierdzam ostrości optycznej, synchronizacji z fizycznym kadrem, przesunięć EIS ani zgodności pełnego toru Windows.

Praca wyłącznie offline, bez użycia adb, urządzenia, commitów, zmian jądra i plików wykonawcy W3. Materiały Microsoft i dekompilacje pozostały lokalnie poza paczką.

Blokady Codex (W4) zwolnione po weryfikacji. Wpisy pozostałych wykonawców zachowane.

STAN ETAPU W4: zakończony offline
