# Aplikacja aparatu: włączenie PR „AF-scan shutter fix / Camera2 bez HAL1” (9670)

Praca offline, bez adb, commitów i pushu.

## Krok 1. Źródła APK 9669 (zrobione)

Źródła = korzeń projektu `work/lumia-camera-app/build-re16-w1/opencamera` + `app/src` i `app/build.gradle`
z `camera-re16-20261211/rear-fix/codex-stages/W13-diagnostyka-domkniecie/build/opencamera`.

Dowód: ponowna budowa tych źródeł skryptem W13 (`scripts/apk.sh`, katalog roboczy w scratchpadzie) dała
`classes.dex` identyczny bajt w bajt z `deploy/new/Aparat-Lumia-9669-w13.apk`
(SHA-256 e421014209e3820107c40c4c7aee782c215163be01e90f43070b398e58d4e82a); wszystkie pozostałe wpisy APK też
identyczne, różni je tylko META-INF (podpis). SHA APK 9669: db45d18e38d035d36424c2f3056ab6460242b5baf438a30a426c685b88ff6a7d.
Ten APK wgrano na telefon (WGRANIE-20261222, „W13 deploy OK”).

Kopia bazy (nietknięta): `work/lumia-camera-app/build-pr1/base9669`.

## Krok 2. Nałożenie PR i przegląd (zrobione)

Kopia robocza: `work/lumia-camera-app/build-pr1/opencamera`. PR `app1.diff`: jeden hunk CameraController2 odrzucony przez
`patch` (kolizja z W13 „assure focus”), scalony ręcznie; reszta z przesunięciami (Preview jeden z fuzz 2).

### Którą ścieżką chodzi telefon
W logach z telefonu (camera-re16-20261211) każde połączenie `org.lineageos.lumiacamera` z cameraserverem to
„Camera API version 2” (brak wersji 1), czyli aplikacja używa **CameraController2** (HAL pod spodem vendorowy, provider
legacy/0), nie CameraController1/openLegacy. To wynika z domyślnie włączonego Windows ARC (migracja na Camera2).
Zmiany PR w CameraController2 są więc na aktywnej ścieżce.

### Utracone zdjęcie
Potwierdzone w kodzie 9669: `CameraController2.cancelAutoFocus()` zeruje `autofocus_cb` bez wywołania.
Poprawka: zabranie callbacku atomowe pod blokadą (`takeAutofocusCallback`), wywołanie poza blokadą, dokładnie raz
(test 20000 wyścigów wynik/anulowanie); token `LumiaFocusShot` (pauza, zamknięcie i ponowne otwarcie unieważniają stare
zdjęcie); watchdog = limit AF + 1 s; brak sesji zgłasza błąd zamiast cichego `return`.
Domyślne „optymalizuj pod opóźnienie” w CAF w ogóle nie czeka na autoFocus, więc błąd dotyczy trybów AF auto/macro,
dotknięcia w trakcie, `re16.cafwait` i „optymalizuj pod jakość”.

Moje zmiany ponad PR:
- `nativeHal1Unavailable()` tylko dla SDK > 32. W PR jedno nieudane `openLegacy` na 19.1 przełączało aplikację na ścieżki
  Androida 17 (Camera2, parytet opcji, `recreate`). Teraz na 19.1 zawsze false; zostaje tylko jawny
  `persist.debug.lumia.c2_controls`.
- `CameraPageOverlay.onApplyWindowInsets`: `requestLayout()` tylko od SDK 35 (PR robił to także na 12L).
- `pausePreview`: `focus_shot.drop()` przed `updateFocusForVideo()`; przy porzuconym zdjęciu `cameraInOperation(false)`.
- `failPictureNoSession`: `resetZsl()`, żeby czas naciśnięcia nie przeszedł na następne zdjęcie.
- Czekanie na ostrość nie nadpisuje limitu przebiegu AF z W13 (`lumiaAfTimeoutMs > 0`).

Odrzucone z PR: `README.md` (plik repozytorium GitHub, w tych źródłach go nie ma).

Zmiany z PR, które na 19.1 jednak coś robią poza utraconym zdjęciem: druga próba `openLegacy` przed `Camera.open` (tylko
CameraController1) i osobny log `ARC_SERVICE_MISSING`. Reszta (parytet Camera2, paski systemowe, blokady AE/AWB,
rgb-unity) jest za bramką SDK albo `camera2Controls()`.

### persist.debug.lumia.shutterwait (domyślnie wyłączone)
Nigdy nie przyspiesza. Gdy włączone i AF nie jest ustabilizowany (świeżość 250 ms), zdjęcie **opóźnia się**: do 3 s przy
trwającym skanie (7 s z lampą/af_wait), do 1 s gdy skan nie trwa lub brak stanu AF. Przy stabilnym AF bez opóźnienia.
Porzuca też wybraną klatkę ZSL (bierze świeżą). Przy `re16.cafwait=1` nie działa (tamta ścieżka ma pierwszeństwo).
Z Windows niesprawdzone.

## Krok 3. Wersja, budowa, testy (zrobione)

versionCode 9670, versionName 1.56.2-lumia.54-re16-pr1. Pełny Gradle offline (`build-pr1/gradle.sh`, prywatny
GRADLE_USER_HOME, kopia gradle-home): baza i 9670 BUILD SUCCESSFUL. Budowa Gradle nietkniętej bazy dała zasoby
identyczne z APK 9669 (inne tylko dex i baseline.prof).

| test | baza 9669 | 9670 |
|---|---|---|
| JUnit (`build-pr1/run_unit_tests.py`) | 167 OK | 181 OK |
| LumiaFocusMetricTest (main) | PASS | PASS |
| testCheckSaveLocation | przechodzi | przechodzi |
| W13 shutter_caf (kopia z atrapami nowych symboli + scenariusze utraconego zdjęcia) | PASS (oryginał testu) | PASS |
| W12 ready (kopia kompilująca LumiaFocusShot) | PASS (oryginał testu) | PASS |
| lost_shot.py (prawdziwe takeAutofocusCallback/cancelAutoFocus) | nie dotyczy | PASS |
| W12 controller, app, review | PASS | PASS |
| W12 contract, winapp, times | FAIL | FAIL (tak samo; brak worker.sh / modułu pri_strings w kopii testowej) |

Dwa „wcześniejsze niepowodzenia” z PR u nas nie występują: testCheckSaveLocation przechodzi (u autora atrapy), a
LumiaFocusMetricTest to program z `main()`; uruchomiony przez JUnit daje tylko „No runnable methods”.
Nie uruchamiano macierzy ARC ani testów natywnych W12/W13 (kod natywny bez zmian).

## Krok 4 i 5. Podpis i paczka (zrobione)

Podpis `sign-apk-re16.py`, v2/v3, certyfikat SHA-256 25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4
(taki sam jak 9669).
Paczka `work/k19-port/D8-aparat-app`: `new/Aparat-Lumia-9670-pr1.apk`
SHA-256 284a452a75cfba3c4f6540b577808742112d1660181f31a5b075bca6f61e283b, `deploy.sh`, `rollback.sh`, `README.md`,
`source.patch`, `tests/transport.sh` (atrapa adb: PASS).

## Ryzyka i dalsze kroki

- Nic nie sprawdzone na telefonie; przyczyna utraconego zdjęcia z czytania kodu, bez logu z awarii.
- Jeśli coś anuluje AF w trakcie czekania, zdjęcie powstaje od razu i może być nieostre.
- Zdjęcia seryjne i `runPrecapture()` nadal cicho wracają bez sesji; watchdog nie obejmuje AF od dotknięcia.
- CameraController1 (nieużywany na telefonie, m.in. LumiaContrastFocus.cancel) nadal może zgubić callback. Do osobnej poprawki.
- Watchdog i wynik AF mają teoretyczne okno kilku mikrosekund między zabraniem callbacku a `claim`.

Do sprawdzenia na telefonie:
1. Po `deploy.sh`: versionCode 9670, zdjęcia z obu kamer, seria kilku zdjęć pod rząd.
2. AF auto/macro i dotknięcie ekranu, spust w trakcie ostrzenia: zdjęcie zawsze powstaje, dokładnie jedno.
3. Spust w trakcie ostrzenia + Home / przełączenie kamery, powrót: interfejs i spust działają, brak zaległego zdjęcia.
4. W logcat brak „no autofocus result” (watchdog) i nieoczekiwanego `ARC_SERVICE_MISSING`.
5. `getprop persist.debug.lumia.c2_controls` i `...shutterwait` puste; opcjonalnie porównać czas i ostrość ze shutterwait=1.
6. Lampa, Rich/HDR, ZSL i `re16.cafwait=1` bez regresji czasu.
