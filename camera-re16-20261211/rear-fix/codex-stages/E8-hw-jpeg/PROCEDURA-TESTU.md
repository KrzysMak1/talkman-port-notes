# E8 (rewizja E8b) — procedura testu na telefonie: sprzętowy JPEG dla renderu ARC (luka A4)

Wszystko poniżej wykonuje sesja główna (telefon: `<SERIAL>`). Etap nie zmienia `boot.img`; na telefonie zostaje jądro E7.
Prop `persist.vendor.camera.talkman.re16.hwjpeg` jest domyślnie `0`: po wgraniu pakietu nic się nie zmienia, dopóki go nie włączysz.

**Co się zmieniło po teście z 17.12 16:35** (RAPORT pkt 0): HAL niszczy sesję JPEG po każdym zadaniu (przy `hwjpeg=1`), więc `/dev/jpeg0` jest wolny między zdjęciami; helper kopiuje okno równolegle i kończy się statusem 113, gdy nie dostał urządzenia (zamiast po cichu kodować programowo); zoom i mniejsze rozmiary skaluje silnik. Cel: helper ≤ ~150 ms, `job_ms` 60–80.

## 0. Wgranie

```sh
bash deploy/deploy.sh        # kopia z telefonu do deploy/phone-backup, push 6 plików vendor (w tym camera.msm8992.so), chmod/restorecon, SHA, install APK 9662, reboot
# SKIP_APK=1 bash deploy/deploy.sh   - tylko vendor
```

Po restarcie: `adb root`, potem

```sh
adb shell dumpsys package org.lineageos.lumiacamera | grep versionCode        # 9662
adb shell sha256sum /vendor/bin/talkman-icarosd /vendor/bin/talkman-hwjpeg /vendor/lib/libmmjpeg_interface.so   # = deploy/new.sha256
adb shell getprop | grep -E 'talkman|windowsarc'                                # propy E1–E7 jak dotąd; hwjpeg ma być puste lub 0
adb shell ls -lZ /vendor/bin/talkman-hwjpeg                                     # u:object_r:vendor_file:s0, 0755
```

Do testu ARC potrzebne są te same propy co w testach E1–E5 (`persist.camera.talkman.windowsarc=1` i reszta według PROCEDURY E1/E4). Scena: `camera-re16-20261211/SCENA-TESTOWA.md`, tył, 4:3 (4992×3744), lampa OFF.

## 1. Pomiar bazowy (hwjpeg wyłączony = programowy koder)

```sh
adb shell setprop persist.vendor.camera.talkman.re16.hwjpeg 0
adb logcat -c
# 3 zdjęcia tyłem, kilka sekund przerwy (poczekaj aż ARC skończy: w logcat linia ARC_APPLIED)
adb logcat -d -s LumiaWindowsArc:I | grep -E 'RE16_HWJPEG|ARC_APPLIED'
```

Oczekiwane: `RE16_HWJPEG path=sw capture=N render=ARC ms=… bytes=… window=4992x3744` (programowy koder: pread + zamiana UV + `YuvImage` q95; z poprzednich logów ok. **1,0 s** mediany: pread 66 + uv_swap 435 + yuv_jpeg 523 ms, `logs/baseline-software-vs-hal-hw.txt`) oraz `ARC_APPLIED … ms=` (całość, ok. 5,5–7 s).
Zapisz `adb pull` jednego z tych zdjęć jako `sw.jpg` (z `/sdcard/DCIM/...`).

Dla porównania etapów: `persist.camera.talkman.arcfast=trace` dodaje `ARC_APP_STAGE ... stage=pread/uv_swap/yuv_jpeg`.

## 2. Włączenie sprzętowego JPEG

```sh
adb shell setprop persist.vendor.camera.talkman.re16.hwjpeg 1
adb shell stop talkman-icarosd; adb shell start talkman-icarosd      # demon czyta propy przy starcie (bramka „stock”)
adb logcat -d | grep ARC_SERVICE_READY | tail -n 1                    # demon wstał
adb shell am force-stop org.lineageos.lumiacamera                     # aplikacja pyta o bity funkcji przy otwarciu kamery (bit 32 = hwjpeg)
adb logcat -c
```

Otwórz aparat, zrób **3 zdjęcia tyłem 4:3** (ta sama scena co w pkt. 1) i poczekaj na koniec ARC.

```sh
adb logcat -d | grep -E 'RE16_HWJPEG|TalkmanHwJpeg|mm-jpeg-intf.*RE16|ARC_APPLIED'
```

### Linie, które musisz zobaczyć (przy sukcesie)

| Źródło (tag) | Linia | Co znaczy |
|---|---|---|
| `LumiaWindowsArc` | `RE16_HWJPEG path=hw capture=N render=ARC ms=A service_ms=B bytes=… window=4992x3744 target=4992x3744` | **A** = całość po stronie aplikacji (połączenie + helper + odczyt JPEG), **B** = czas helpera. Do porównania z `path=sw ms=` z pkt. 1 |
| `TalkmanWindowsARC` | `RE16_HWJPEG seq=… status=0 win=4992x3744 q=95 bytes=… ms=B service_ms=…` | strona demona; `status=0` = OK |
| `TalkmanHwJpeg` | `RE16_HWJPEG_HELPER ms=… ion_ms=… open_ms=… session_ms=… copy_wait_ms=… job_ms=… bytes=… win=4992x3744 dst=4992x3744 scaled=0 q=95` | rozbicie: alokacja ION, `jpeg_open`, `create_session`, oczekiwanie na kopię okna (biegnie równolegle w 3 wątkach), **`job_ms` = czas samego silnika (w HAL: 59–77 ms, mediana 64)** |
| `mm-jpeg-intf` (proces helpera i `cameraserver`) | `RE16_HWJPEG_LOCK acquired waited_ms=N` | blokada urządzenia JPEG (jeden rdzeń `/dev/jpeg0`); `waited_ms` > 0 tylko gdy druga strona trzymała urządzenie |

Oczekiwany rząd wielkości (do zmierzenia, to nie obietnica): `job_ms` 60–80, `ms=` helpera 140–200, `path=hw ms=` 180–300 wobec ok. 1000 `path=sw` (oszczędność ok. 0,7–0,8 s z 5,5–7 s).

### Linie awaryjne (zdjęcie i tak się zapisuje programowo)

| Linia | Znaczenie / co zrobić |
|---|---|
| `RE16_HWJPEG_FALLBACK … reason=geometry-or-scale-range` | skala poza 1/4…4, nieparzyste współrzędne albo okno poza kadrem — kodowanie programowe jak dotąd |
| `RE16_HWJPEG_FALLBACK … service status 11/12/13` | demon odrzucił parametry (11 blok parametrów, 12 sprawdzenie geometrii/rozmiaru memfd, 13 ten sam fd na wejściu i wyjściu) |
| `… service status 1` | demon nie obsługuje v8 (stary `talkman-icarosd` albo prop wyłączony) |
| `… service status 106/107/108` | helper: `jpeg_open` / `create_session` / `start_job` nie powiodło się. 107 + w logcat `jpeg_hw`/`create_session failed (device busy?)` = urządzenie zajęte (blokada nie zadziałała — zapisz `ls -lZ /data/vendor/camera/mm_jpeg_hw.lock` i logi `RE16_HWJPEG_LOCK`) |
| `… service status 102–105, 112` | helper: złe argumenty / parametry (103) / alokacja ION (104) / odczyt renderu (105) / zapis wyjścia (112); 104 + `ION allocation … failed` w `TalkmanHwJpeg` = brak pamięci ION (28–30 MB) |
| `… service status 113` | helper nie dostał `/dev/jpeg0` (zajęte przez inny proces; sprawdź HAL: czy sesja została zniszczona po zadaniu i `RE16_HWJPEG_LOCK` w `mm-jpeg-intf`) — kodowanie przejęła aplikacja |
| `… service status 109 / 22` | timeout (helper 2 s na zadanie / nadzorca 5 s) |
| `… service status 110/111` | błąd zadania silnika / wynik nie jest kompletnym JPEG albo ma inny rozmiar niż cel (skala) |
| `… service status 23` | helper zginął na sygnale: `adb logcat -b crash`, `ls /data/tombstones` |
| `… service status 127+100` = `227` | brak `/vendor/bin/talkman-hwjpeg` albo zły label |
| `RE16_HWJPEG_LOCK … timeout waited_ms=2000+` | druga strona trzymała urządzenie > 2 s; kontynuacja bez blokady, helper i tak odpada (113) |
| `RE16_HWJPEG_LOCK open failed errno=…` | uprawnienia pliku blokady: `adb shell ls -lZ /data/vendor/camera/mm_jpeg_hw.lock` (oczekiwane `-rw-rw-rw- … vendor_camera_data_file`) |

### Kryteria zaliczenia (E8b)

1. `RE16_HWJPEG_HELPER job_ms` **≤ ~80 ms** dla okna 4992×3744 bez skali (ok. 1000 ms = silnik przeszedł na koder programowy biblioteki; w logach `jpeg_hw: Cannot open /dev/jpeg0`; po E8b taki przypadek kończy się statusem 113). Całość helpera `ms=` **≤ ~150 ms** (rozbicie: `ion_ms`, `open_ms`, `session_ms`, `copy_wait_ms`, `job_ms`). Jeśli `ms` = 150–250 przy dobrym `job_ms`: odeślij rozbicie; następny krok to stały helper.
2. W logach nie ma `RE16_HWJPEG_LOCK timeout`; w HAL po każdym zdjęciu `mm_jpeg_destroy_session … destroy session successful` zaraz po `mm_jpeg_fbd` (przy `hwjpeg=1`); `RE16_HWJPEG_LOCK acquired waited_ms=N` z N bliskim 0 poza serią zdjęć.
3. `path=hw ms=` mniejsze od `path=sw ms=` o ≥ 600 ms (4:3, bez skali).
4. Zdjęcia ze skalą: wymiary (SOF) = cel, brak statusów błędów, ocena wizualna zoomu 2× vs programowy.

## 3. Jakość i rozmiar: sprzętowy vs programowy

```sh
adb pull /sdcard/DCIM/<zdjecie-hw>.jpg hw.jpg ; adb pull /sdcard/DCIM/<zdjecie-sw>.jpg sw.jpg
python3 -I tools/jpeginfo.py hw.jpg sw.jpg                # DQT, podpróbkowanie, DRI, markery
python3 -I tools/compare-jpeg.py sw.jpg hw.jpg            # rozmiar, PSNR Y/Cb/Cr, maks. różnica (ta sama scena, ale dwa osobne zdjęcia → różnią się treścią; patrz niżej)
```

Uwaga o porównaniu: dwa różne zdjęcia nie dadzą PSNR-u kodera (szum, ruch, ekspozycja). Czyste porównanie kodera daje **to samo zdjęcie dwa razy**:

1. `setprop … hwjpeg 1`, zrób zdjęcie, `adb pull` → `hw.jpg`.
2. Surowy render ARC jest w memfd aplikacji i nie jest zapisywany; dlatego użyj kryteriów, które nie zależą od treści:
   * **DQT**: dla obu `dqt0 est_q=95 dist=0`, `dqt1 est_q=95 dist=0` (to też tablice Windows: `WP_*.jpg`: DQT = IJG q95 dist=0). `dist>0` = silnik liczy tablice inaczej niż libjpeg → do zgłoszenia (poprawka: jawne tablice przez `OMX_IndexParamQuantizationTable`, miejsce: `talkman_hwjpeg.c`, `job.encode_job.qtable[]`).
   * **Podpróbkowanie**: `comps=['id1 2x2', 'id2 1x1', 'id3 1x1']` (4:2:0) jak Windows i jak programowy.
   * **Rozmiar**: pliki tej samej sceny mają różnić się o kilka %, nie o razy. Rozmiar Windows 5344×3008 ≈ 4,4 MB, nasz programowy 4992×3744 ≈ 5–8 MB.
   * **Kolor/płaszczyzny**: otwórz `hw.jpg`; zamienione Cb/Cr dają odwrócone barwy (czerwień↔niebieskość), zły stride daje ukośne przesunięcie wierszy / zielone pasy. Oba objawy = błąd w `talkman_hwjpeg.c` (kolejność `YCBCRLP`, `stride`), nie w ARC.
   * **Struktura**: porównaj `markers` i `dri` z Windows (`DB EF C0 C4 DD …`: jedna sekcja DHT, `DRI=334`). Różnica jest dopuszczalna i zapisana jako „NIE 1:1”; zgłoś, co zwrócił silnik (`DRI`, JFIF, EXIF z silnika).
3. Jeśli chcesz liczbowe PSNR koder-do-kodera: wykonaj dwa zdjęcia **statycznej** sceny na statywie z `hwjpeg=0` i `=1` i uruchom `compare-jpeg.py` (spodziewane Y ≥ 40 dB — różnica tylko z implementacji DCT/zaokrągleń; ≪ 35 dB oznacza błąd danych wejściowych).

## 4. Testy dodatkowe

| Test | Oczekiwanie |
|---|---|
| **Seria**: 5 zdjęć tyłem co ~2 s (kolejne ARC nakładają się na siebie) | wszystkie 5 zapisane, brak `create_session failed`, w logach `RE16_HWJPEG_LOCK acquired waited_ms=…` po obu stronach, żadne zdjęcie bez JPEG z HAL |
| **Zoom 2×** (4:3, ta sama scena) | `path=hw … window=2496x1872 target=4992x3744 scaled=1`, helper `scaled=1`; zdjęcie poprawne, bez „schodków”; **porównaj z zoomem 2× przy `hwjpeg=0`** (`path=sw`, Bitmap bilinear) |
| **Zoom 4×** | jak wyżej, `window=1248x936` |
| **Zoom > 4×** (6–8×) | `RE16_HWJPEG_FALLBACK … reason=geometry-or-scale-range`, potem `path=sw` (poza zakresem 1/4…4) |
| **Mniejszy rozmiar JPEG** (ustawienia: 8 MP 4:3 = 3264×2448 albo 16:9 8 MP = 3840×2160, potem 1280×960) | `path=hw … target=3264x2448 scaled=1`; wymiary w `jpeginfo.py` = cel; 1280×960 (3,9×) na granicy zakresu |
| 16:9 (5344×3008) i przód | `path=hw`, okno = rozmiar docelowy |
| HDR/FnF (jeśli włączone propy) | `path=hw` dla Natural, Artistic z `offset` (druga połowa memfd) |
| Wyłączenie: `setprop … hwjpeg 0` + restart aparatu | `path=sw`, brak `RE16_HWJPEG_LOCK` w logach (blokada nieaktywna) |
| Zdjęcie bez ARC (zwykłe, HAL) przy `hwjpeg=1` | bez zmian; HAL nadal koduje sprzętowo (`mm_jpeg_fbd … send jpeg callback`), pojawia się tylko `RE16_HWJPEG_LOCK acquired` |

Po testach: `adb logcat -b crash -d`, `adb shell ls /data/tombstones`, `adb shell dmesg | grep -i -E 'jpeg|ion'`.

## 5. Co odesłać

`adb logcat -d` z całej sesji (z pkt. 1 i 2), `hw.jpg`, `sw.jpg`, wynik `jpeginfo.py` i `compare-jpeg.py`, `getprop | grep talkman`, `ls -lZ /data/vendor/camera/mm_jpeg_hw.lock /vendor/bin/talkman-hwjpeg`.

## 6. Cofnięcie

```sh
adb shell setprop persist.vendor.camera.talkman.re16.hwjpeg 0     # natychmiast wraca programowy koder; blokada JPEG wyłączona
bash deploy/rollback.sh                                           # pełne cofnięcie plików vendor z phone-backup i poprzedniej aplikacji
```
