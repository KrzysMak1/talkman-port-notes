# X1-twarz: twarz w ekspozycji (A1) i autofocus na twarz (A2)

Nic nie zostało wgrane na telefon. Bez adb, bez commitów.

## Paczka `deploy/` (trzy pliki w /vendor, podmieniane razem)
| Plik | Baza (telefon) | Nowy | Co |
|---|---|---|---|
| `bin/talkman-stock-awbd` | `2032eb74…` | `ff2e6c93…` | A1 |
| `bin/talkman-stock-afd` | `9e983d98…` | `122647b9…` | A2 (typ ROI = twarz) |
| `lib/libtalkman_windows_af.so` | `8367b73b…` (W13b) | `40837d62…` | A2 (twarz jako ROI AF) |

`./deploy.sh check|deploy`, `./rollback.sh`; `LUMIA=<serial>` obowiązkowe. Nieznana wersja
któregokolwiek pliku: nic nie jest zapisywane. Podmiana to jedna transakcja z przywróceniem.
`talkman-icarosd` przebudowuje się inaczej przez wspólny nagłówek, ale bez twarzy działa tak samo,
więc nie jest w paczce. D2/D5/D7/D8/D9/D16 nie podmieniają tych plików.

## Przełączniki (oba czytane przez domenę `camera`, etykieta `vendor_talkman_camera_prop`)
- `persist.vendor.camera.talkman.re16.facemap`: domyślnie **1**; `0` = stare zachowanie.
  Działa od następnej sesji aparatu.
- `persist.vendor.camera.talkman.re16.afface`: domyślnie **0**; `1` = AF na twarz (tylny aparat).

## Kogo to dotyczy (ustalone z kodu, nie z telefonu)
- Aplikacja aparatu ma wykrywanie twarzy domyślnie **wyłączone** (`MyApplicationInterface.java:708`,
  `res/xml/preferences.xml`). HAL włącza je tylko na żądanie aplikacji (albo `persist.camera.facedetect`).
- A1, przód: `winfrontface=1` jest domyślne; działa po włączeniu wykrywania twarzy w aplikacji.
- A1, tył: dodatkowo `persist.camera.talkman.winrearface=1` (domyślnie brak).
- A2: `re16.afface=1` + wykrywanie twarzy w aplikacji + `windowsae` i `windowsaf` włączone (domyślne).
  Nie wymaga `winrearface`.

## A1: mapy wag twarzy

### Przyczyna
Windows w Run3A (`0x452100`) przed `0x4942ac` woła `0x494d84(statistics, lista, liczba, marginesy)`
i buduje mapy wag twarzy. Port tej funkcji nie wołał. Do tego ścieżka AWB ustawiała listę ROI
dopiero po `0x4942ac`, a `0x48d970` szło tylko dla przedniej kamery.

### Poprawka
`original_awb_engine.h` (wywołanie, kolejność, zwolnienie stanu przy resecie, przełącznik),
`original_aec_engine.h` (`0x48d970` i czyszczenie `0x499478` dla obu kamer).

### Skutek
W syntetycznej scenie: twarz jaśniejsza od tła = obraz ciemniejszy o około 0,5–1,8 EV niż dotąd,
twarz ciemniejsza = różnica do około 0,5 EV (ekspozycja różni się w 63 z 69 klatek). Balans bieli
bez zmian. To nie są liczby z telefonu.

## A2: AF na twarz (tylny aparat)

### Przyczyna
Windows (`0x452fcc`) podaje twarz także do AF: `0x48cbd0(settings, 1, ROI, is_face=1)`, ustępując
dotykowi (`settings+0x1e1`). Port nie podawał AF żadnej twarzy i nigdy nie ustawiał typu ROI.
Typ 1 zmienia rozmiar okna BF w oryginalnym silniku.

### Poprawka
- `aec_live.c`: nowa funkcja `talkman_af_face_rect_v1` (wybrana twarz w pikselach sensora);
  śledzenie twarzy także przy samym `afface=1`.
- `af_live_bridge.c`: twarz jako ROI AF, gdy nie ma ROI użytkownika; przy zoomie okno silnika jest
  brane bez zastępowania domyślnym; nie łączy się z trybem ciemnym (`AF_DARK_NO_SWEEP`, demon by
  odrzucił żądanie).
- `original_af_worker.c`: zapis typu ROI (waga 0); przyjmuje `roi_type` 1 tylko razem z ROI.

### Zachowanie silnika (zmierzone na oryginalnym kodzie)
- CAF: okno na twarzy od pierwszej odpowiedzi. Szerokość = szerokość twarzy (min. 0,12 kadru),
  wysokość = 1,3 × wysokość twarzy (min. 0,21). Dla porównania dotyk: stałe 0,20 × 0,35.
- Ruchoma twarz: silnik sam bierze nową pozycję co kilka klatek (w teście co 5), więc port nie
  dodaje własnego wygładzania.
- AF pojedynczy: okno na twarzy dopiero po pierwszej zmierzonej klatce; twarz, która pojawi się po
  zablokowaniu skanu, niczego nie zmienia (tak samo w kodzie Windows).

## Weryfikacja (prawdziwe binaria telefonu uruchomione na PC, Unicorn)
- A1 `tests/test_face.py`: 4 przypadki po 69 klatek, nowy = klej Windows bajt w bajt, mapy twarzy
  identyczne, `facemap=0` = wgrana wersja.
- A1 `tests/test_regress.py 5000`: 12 zadań, 0 błędów; bez twarzy bit w bit jak wgrany moduł;
  5000 klatek na kamerę bez przyrostu alokacji.
- A2 `tests/test_afface.py`: 35 zadań, 0 błędów. Nowy demon z twarzą = wgrany demon z wstrzykniętym
  oryginalnym `0x48cbd0` (CAF i pojedynczy, ruch, zmiana rozmiaru, krawędzie, zmiana twarzy, dotyk po
  twarzy, zoom 2x/4x). Bez twarzy nowy = wgrany bajt w bajt (także z dotykiem i zoomem).
- A2 `tests/test_bridge.sh`: prawdziwe `af_live_bridge.c` + `aec_live.c` na hoście. Przy `afface=0`
  żądania identyczne jak ze źródła wgranej wersji.
- Po obu zmianach: `run-checks.sh` (codex-p2, neon-p3, front-colour-start) oraz testy AF z W4, W5,
  W8: rc=0.
- Przebudowa bez zmian odtworzyła 4 wgrane moduły bit w bit.
- `tests/test_deploy.sh` (fałszywe adb): OK.

Uruchomienie testów Unicorn (z katalogu `tests/`):
`PYTHONPATH=$W/camera-re16-20261211/.pylib:$W/windows-rear-camera-20261030/pythonlib:. python3 test_afface.py`

## Lista kontrolna na telefonie
1. `LUMIA=<serial> ./deploy.sh check`, `./deploy.sh`, restart.
2. W aplikacji włącz wykrywanie twarzy.
3. A1: selfie z jasną i z ciemną twarzą. `adb logcat -s TalkmanWindowsAEC`: ma być
   `WIN_FRONT_FACE_INPUT ... active=1`. Porównaj `setprop persist.vendor.camera.talkman.re16.facemap 0`
   i `1` (po zmianie zamknij i otwórz aparat). Bez twarzy od otwarcia aparatu: bez różnicy.
4. A2: `setprop persist.vendor.camera.talkman.re16.afface 1`, otwórz aparat ponownie, tylny aparat,
   twarz z boku kadru, tło dalej. W logcat (`grep -E "RE16_AF_FACE|ORIGINAL_AF_WINDOW|ORIGINAL_AF_BEGIN"`):
   `RE16_AF_FACE ... active=1` i okno w miejscu twarzy. Ostrość ma być na twarzy.
5. Dotknij tła: ostrość ma iść za dotykiem (`active=0`). Poczekaj, aż aplikacja wyczyści punkt:
   `active=1` powinno wrócić.
6. Porusz twarzą w CAF: sprawdź, czy AF nie zamiera (`WAIT_ORIGINAL_WINDOW` co chwilę = problem).
7. Zoom 2x z twarzą; wyjście twarzy z kadru.
8. Powrót: `./rollback.sh` albo oba propy na 0.

## NIE 1:1 z Windows
- Port wybiera **jedną** twarz (jak `CProcessor_FaceTracker`), Windows przekazuje listę.
- Okno BF: liczby zmiennoprzecinkowe z silnika są identyczne, ale potem port kwantuje je jak dotąd
  dla ISP44 (parzyste piksele, lewa krawędź min. 20, szerokość regionu w dół). Jak kwantuje sterownik
  Windows, **niezweryfikowane**.
- Blokada dotyku: port ustępuje, dopóki aplikacja ma aktywny ROI; Windows ma zatrzask `+0x1e1`
  do resetu.
- Ręczna ekspozycja i tryb ciemny (żądanie startowe) wyłączają AF na twarz.
- Po zniknięciu twarzy port czyści spakowaną listę `0x499478(-1)`; Windows nie. Wynik w teście bez różnicy.
- Przy blokadzie AE mostek nie wysyła twarzy do AE/AWB (sprzed zmiany). AF dostaje ją nadal.
- Port nie podaje ROI dotyku do AE/AWB (brak sprzed zmiany).

## Ryzyka
- Nie sprawdzone na telefonie: rzeczywiste ostrzenie, opóźnienie przekonfigurowania BF przy ruchomej
  twarzy, współrzędne twarzy Clarka przy zoomie.
- A1 wyraźnie zmienia ekspozycję zdjęć z jasną twarzą (zgodnie z Windows).

## Pytania otwarte
- `0x53b52c` może w Windows czyścić ROI twarzy między `0x452fcc` a Run3A sterownika; która instancja
  3A steruje podglądem, nie sprawdzono dynamicznie.
- AWB: w 54 scenach barwnych na kamerę mapy nie zmieniły wyniku; nie ustalono, czy solver ich używa.

## Proponowane wiersze LUKI (nie edytowano LUKI.md)
| Luka | Stan |
|---|---|
| Brak `0x494d84` (mapy wag twarzy) w AE/AWB | naprawione w X1-twarz, do testu na telefonie |
| Tylna kamera bez `0x48d970` | naprawione w X1-twarz |
| AF bez twarzy (`0x48cbd0 is_face=1`) | zaimplementowane, `re16.afface` domyślnie 0, do testu |
| Port mierzy jedną twarz zamiast listy | otwarte, NIE 1:1 |
| Kwantyzacja okna BF względem sterownika Windows | niezweryfikowana |
| Brak ROI dotyku w AE/AWB | otwarte |
| Aplikacja ma wykrywanie twarzy domyślnie wyłączone | decyzja właściciela |

STAN ETAPU: zakończony (bez wgrania i bez testu na telefonie).
