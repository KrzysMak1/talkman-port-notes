# W1 — Procedura testów na telefonie (po wgraniu paczki W1)

Wersja: 19.12.2026 (opracowana offline na podstawie „Testy odłożone” w `KOLEJKA-1do1.md` oraz `SCENA-TESTOWA.md`).  
Wgranie paczki W1 wykonuje **Opus** po zgodzie właściciela; testy prowadzone są po kolei, po jednym propie, z czystym powrotem do `0` między krokami.

---

## Wspólna komenda restartu usług aparatu (po każdej zmianie propa)

```bash
adb shell "stop cameraserver; stop qcamerasvr; stop talkman-icarosd; stop talkman-stock-af; stop talkman-stock-awbd; stop talkman-stock-lscd; sleep 1; start qcamerasvr; start talkman-stock-af; start talkman-stock-awbd; start talkman-stock-lscd; start talkman-icarosd; start cameraserver"
```
*(W większości testów wystarczy `stop cameraserver qcamerasvr talkman-icarosd && sleep 1 && start qcamerasvr talkman-icarosd cameraserver`; pełny restart powyżej gwarantuje przeładowanie `pthread_once` w każdym procesie i daemonie.)*

---

## Krok 0 — Wgranie W1 i kontrola bazowa (wszystkie nowe `re16.* = 0`)

1. **Wgranie (Opus):**
   ```bash
   cd $WORK/camera-re16-20261211/rear-fix/codex-stages/W1-paczka-wdrozenia/deploy
   ./deploy.sh
   ```
   Sprawdzić w logu: `boot baseline ok: 072a831e…`, `vendor files to push: 42`, wszystkie `ok vendor/...`, `boot ok (06efe136da1c3cf8, 10375168 B)`, `versionCode=9664`, `REBOOTED`.
2. **Weryfikacja stanu po starcie (wszystkie nowe propy = 0):**
   ```bash
   adb shell "uname -r; cat /proc/version"
   adb shell "cat /sys/module/msm_actuator/parameters/talkman_eaca_ois_powerdown_standby \
                  /sys/module/msm_sensor/parameters/talkman_cci_ack_stamp \
                  /sys/module/msm_sensor/parameters/talkman_cci_ack_last \
                  /sys/module/msm_flash/parameters/hill_stage \
                  /sys/module/msm_flash/parameters/hill_win_mode"
   adb shell "dumpsys package org.lineageos.lumiacamera | grep -m1 versionCode"
   adb shell "getprop | grep -E 're16\.(ois|redeye|flashawb|yboost|la40frame|wbcap|arcrawlsc|arcframe3a|abfoff|colorconv|demosaic|chromaoff|ltmwin|cppdyn|tnrwin|nativemodes|arcworker|zsl|arcwin1to1)|arcboost'"
   adb shell "ls -la /data/vendor/camera/windows-lsc-live-*.bin /data/vendor/camera/arc-sof-ack-*.bin 2>&1 || true"
   adb shell "dmesg | grep -iE 'avc:|denied|talkman|eaca|hill|msm_sensor|msm_actuator|oom|panic|bug:'"
   adb logcat -d | grep -E 'avc:.*denied|RE16_ARC_WORKER|RE16_ZSL|RE16_ARC_WIN1TO1|RE16_NATIVEMODES'
   ```
3. **Zdjęcie kontrolne (SCENA-TESTOWA A/B, tył i przód, AUTO bez lampy).**
4. **Kryterium OK (Krok 0):**
   - `uname -r` = `3.10.108-perf`, oba nowe parametry jądra `N` (`0`), `talkman_cci_ack_last` = `disabled`, `hill_stage` = `0`, `hill_win_mode` = `0`.
   - `versionCode=9664`.
   - **0 nowych AVC** (w tym po relabelingu N5/F11 `sysfs_cpu_scaling_min_freq` i `sysfs_kgsl_min_pwrlevel`), brak propa `vendor.camera.talkman.arcboost`, `min_pwrlevel` zarządzane normalnie przez Power HAL.
   - Brak wpisów `RE16_ARC_WORKER_*`, `RE16_ZSL_*`, `RE16_ARC_WIN1TO1_*`, brak plików `windows-lsc-live-*.bin` i `arc-sof-ack-*.bin`.
   - Oba aparaty uruchamiają się, podgląd płynny, zdjęcia zapisują się bez błędów; `stop talkman-icarosd` kończy proces natychmiast (`SIGTERM`, F11).

---

## Krok 1 — APK 9664: domyślny JPEG q95 (N3) + brak regresji E1/E4/E8

- **Przygotowanie:** w ustawieniach aplikacji potwierdzić lub zresetować `preference_quality` (jeśli na telefonie wcześniej zapisano `"90"`, wyczyścić dane aplikacji lub wybrać „Wysoka (95)”).
- **Test:** SCENA-TESTOWA A/B, tył i przód, AUTO bez lampy — po 1 zdjęciu z ARC i (kontrolnie przy `windowsarc=0`) natywnym JPEG HAL.
- **Zebrać:** zapisane pliki `*.jpg` (tył + przód), `logcat -d | grep -E 'LumiaWindowsArc|RE16_HWJPEG'`.
- **Sprawdzenie na PC:**
  ```bash
  python3 camera-re16-20261211/rear-fix/codex-stages/E8-hw-jpeg/tools/jpeginfo.py <zdjecie.jpg>
  ```
- **Kryterium OK:** `dqt0` i `dqt1` mają `est_q=95 dist=0` (l1_err=0, IJG q95 jak Windows); działają funkcje E1 (EXIF), E4 (`stillfast`/`videostart`), E8 (`hwjpeg`).

---

## Krok 2 — F6: lampa Hill (kroki E7 1–6) i AWB z lampą (`re16.flashawb`)

> **Bezpieczeństwo:** testy świecenia wyłącznie według `E7-full-flash/PROCEDURA-TESTU.md` kroki 1–6 (od startu bez światła, NVM, torch, standby, drabiny od 150 mA, cooldown — bez ACK i bez starego HAL E7).

- **Komendy (po krokach E7 1–6, tył, SCENA-TESTOWA A/B):**
  ```bash
  # Porównanie flashawb=0 vs 1 przy flashmode=2, windowsawb=1, flashnative=1, flashwb=1
  adb shell "setprop persist.vendor.camera.talkman.re16.flashawb 1"
  # + restart usług aparatu
  ```
- **Zebrać:** `dmesg`, `logcat -d | grep -E 'RE16_FLASH_AWB|TALKMAN_FLASH_AUTO|WIN_TONE_SHADOW|TALKMAN_HILL|avc:'`, zdjęcia JPEG/YUV/PNG (kartka biała + skóra), kontrolnie tryb OFF, torch, AE-lock oraz przód.
- **Oczekiwane logi:** `RE16_FLASH_AWB_INPUT`, `RE16_FLASH_AWB_SOLVE`, `RE16_FLASH_AWB_APPLIED` powiązane z przyrostem `fired`, `last_c`, `mix`, `SOF` i `RAW`; `TALKMAN_FLASH_AUTO` / `WIN_TONE_SHADOW` vs próg `393`.
- **Kryterium OK:** brak `TALKMAN_HILL_OFF_FAULT`, brak AVC, neutralniejsza kartka przy błysku i czysty powrót wizjera po zdjęciu. Po teście ustawić `re16.flashawb 0` (i `hillflash 0` jeśli wyłączany).

---

## Krok 3 — F7: kolor i heurystyki (`re16.yboost`, `re16.la40frame`, `re16.wbcap`)

Testować **po jednym propie** `0` vs `1` po restarcie usług, obie kamery, SCENA-TESTOWA A/B, statyw, AUTO bez lampy:

1. **E1 `re16.yboost`:**
   ```bash
   adb shell "setprop persist.vendor.camera.talkman.re16.yboost 1"
   # + restart usług; powtórzyć kombinacje z chromaoff/vibrance 0/1
   ```
   - **Zebrać:** `logcat -d | grep -E 'RE16_YBOOST|avc:'`, PNG/NV12 podglądu, film 10 s, temperatura i FPS.
   - **Kryterium OK:** `RE16_YBOOST applied=1` w podglądzie i wideo, brak podwójnego nasycenia skóry, stabilny FPS. Powrót `re16.yboost 0`.
2. **E2 `re16.la40frame`** (przy `re16.la40=1`, `persist.camera.talkman.windowsae=2`):
   ```bash
   adb shell "setprop persist.vendor.camera.talkman.re16.la40frame 1"
   # + restart usług; zmiana światła, AE-lock, zamknięcie i ponowne otwarcie aparatu
   ```
   - **Zebrać:** `logcat -d | grep -E 'RE16_LA40_BIND|RE16_LA40_ACTIVE|NOSOURCE|avc:'`.
   - **Kryterium OK:** pary `RE16_LA40_BIND` ↔ `RE16_LA40_ACTIVE src=micopt-frame`, brak zapisu pliku MICOPT. Powrót `re16.la40frame 0`.
3. **D3 `re16.wbcap`** (przy `re16.srgb=1`, potem bez `srgb`):
   ```bash
   adb shell "setprop persist.vendor.camera.talkman.re16.wbcap 1"
   # + restart usług; światło neutralne, ciepłe i barwne
   ```
   - **Zebrać:** `logcat -d | grep -E 'RE16_WB_CAP|WB40|CC40|avc:'`, zdjęcia PNG/JPEG.
   - **Kryterium OK:** `RE16_WB_CAP … capQ8=8189`, brak przekłamań w ciepłym świetle. Powrót `re16.wbcap 0`.

---

## Krok 4 — F8: wejścia ARC v1 (`re16.arcrawlsc`, `re16.arcframe3a`)

- **Warunki:** sceny A/B/C, tył i przód, statyw, AUTO 4:3 bez zoomu i lampy; stałe `archallsc=1`, `arcwin3a=1`, `frontcolor=1`, `arclsc=0`, `arcdiag=1`, `dngwin=1`.
- **Komendy (macierz `0/0`, `1/0`, `0/1`, `1/1` po restarcie usług):**
  ```bash
  adb shell "setprop persist.vendor.camera.talkman.re16.arcrawlsc 1; setprop persist.vendor.camera.talkman.re16.arcframe3a 1"
  # + restart usług; dla B4 porównać dngregs=0 vs 1
  ```
- **Zebrać:** `logcat -d | grep -E 'RE16_ARC_RAW_LSC|RE16_ARC_RAW_GRID|RE16_ARC_LSC|RE16_ARC_HAL_FRAME|RE16_ARC_FRAME|ARC_REQUEST|avc:'`, DNG, JPEG, PNG.
- **Kryterium OK:** `RE16_ARC_RAW_GRID rc=0`, `RE16_ARC_HAL_FRAME sent=1`, `RE16_ARC_FRAME` z tym samym `frame`/`raw_ns` (`source=registers-pix` lub `iso`), `ARC_REQUEST status=0`. Powrót obu propów na `0`.

---

## Krok 5 — F9: OIS z jądrem W1 (`re16.ois=1`) i Red-Eye (`re16.redeye=1`)

1. **H2 OIS + nowy standby jądra W1 (`talkman_eaca_ois_powerdown_standby`):**
   ```bash
   adb shell "setprop persist.vendor.camera.talkman.re16.ois 1"
   adb shell "cat /sys/module/msm_actuator/parameters/talkman_eaca_ois_powerdown_standby"
   # Oczekiwane: Y (ustawione przez /vendor/etc/init/talkman-ois.rc)
   # + restart usług; otworzyć aparat tył, wykonać po 5 zdjęć z ręki 1/15 s, 1/8 s, 1/4 s + 10 s wideo 1080p30 w marszu, zamknąć aparat
   ```
   - **Zebrać:** `dmesg | grep -iE 'Talkman EACA OIS|actuator|i2c'`, `logcat -d | grep -E 'RE16_OIS_REQUEST|avc:'`, zdjęcia i wideo (porównać z `persist.camera.talkman.ois=0` vs `1`).
   - **Oczekiwane logi:** `Talkman EACA OIS mode=4/5/6 verified`, `RE16_OIS_REQUEST` oraz po zamknięciu kamery **`Talkman EACA OIS power_down standby rc=0`**.
   - **Kryterium OK:** `power_down standby rc=0`, 0 błędów I2C/CCI, 0 AVC, zauważalnie mniejsze poruszenie przy 1/8–1/4 s. Powrót `re16.ois 0` (sprawdzić `talkman_eaca_ois_powerdown_standby == N`).
2. **Red-Eye (`re16.redeye=1` — wyłącznie po przejściu kroków E7 1–6):**
   ```bash
   adb shell "setprop persist.vendor.camera.talkman.re16.redeye 1"
   # Camera1 tył, scena B (redeye-reduction=enable / flash-mode=red-eye, hillflash=1, hill_stage=1, torchmax=1)
   # Kontrolnie też jasna scena A -> 0 impulsów
   ```
   - **Zebrać:** `logcat -d | grep -E 'RE16_REDEYE|TALKMAN_HILL|avc:'`, `dmesg`, wideo 240 fps.
   - **Kryterium OK:** w ciemnej scenie `RE16_REDEYE_START pulses=4 on_ms=100 off_ms=15 post_ms=300` i `RE16_REDEYE_DONE pulses=4 rc=0`, 4 impulsy na 240 fps, brak `TALKMAN_HILL_OFF_FAULT`, w jasnej scenie A brak impulsów. Powrót `re16.redeye 0`.

---

## Krok 6 — N1: tuning ISP, CPP i TNR (zadania 1–8)

Każdy prop testować **osobno** (`0` → `1`, dla `bpc44`: `0` → `1` → `2`) ze **SCENA-TESTOWA A/B**, statyw, AUTO bez lampy, **z pełnym restartem usług** (`pthread_once`):

| Prop (`persist.vendor.camera.talkman.re16.*`) | Kamery / tryb | Filtr logcat / dmesg | Kryterium OK |
|---|---|---|---|
| `abfoff=1` | obie (druk/tkanina + szum) | `RE16_ABFOFF\|RE16_ABFOFF_IOCTL\|RE16_BPC44_IOCTL` | brak kolizji z BPC44, 0 AVC, ostrzejszy mikrodetal |
| `colorconv=1` | tył VF + wideo 1080p/4K | `RE16_COLORCONV` | `RE16_COLORCONV … changed=6` przy zmianie CCT/lux |
| `demosaic=1` | obie (skośne linie/mora) | `RE16_DEMOSAIC` | `RE16_DEMOSAIC … fnv=5e078823`, brak zipperingu |
| `chromaoff=1` | obie (z `vibrance=0`, potem `=1`) | `RE16_CHROMAOFF\|RE16_YBOOST` | `sce_off=1` przy `vibrance=0`; `sce_off=0 vib=1` przy `vibrance=1, yboost=0` |
| `ltmwin=1` | obie (przy `winltm=1`) | `RE16_LTMWIN\|WINDOWS_LTM_DMI` | `RE16_LTMWIN … mode=off`, brak `WINDOWS_LTM_DMI` |
| `bpc44=2` | obie, ISO 100 i 800/1600 + wideo | `RE16_BPC44_DYN\|RE16_BPC44_DYN_IOCTL` | `mask440=3`, brak hot/cold pixels, brak regresji `bpc44=1` |
| `cppdyn=1` | obie (VF + wideo + JPEG ISO 100–3200) | `RE16_CPPDYN` | `sensor=0AEACA05\|0A214001`, czysta chroma (szczególnie przód) |
| `tnrwin=1` | obie VF/wideo 1080p30/4K w ciemności + ruch | `RE16_TNRWIN\|RE16_TNRWIN_HAL3` + dmesg `talkman_cpp_tnr_trace` | aktywne TNR, brak ghostingu i brak błędów `scratch`/`IOMMU` |

Po każdym podpunkcie wycofać prop na `0` (dla `bpc44` przywrócić `1`, jak przed W1).

---

## Krok 7 — N2: natywne tryby IMX230 tyłu (`re16.nativemodes=1/2/3`)

- **Scena:** A i B, tył AUTO bez lampy, statyw.
- **Komendy (kolejno `0` → `1` → `2` → `3`, z restartem usług):**
  ```bash
  adb shell "setprop persist.vendor.camera.talkman.re16.nativemodes 1"
  # + restart usług; testować przy nativepreview=dpcm, potem raw10:
  # VF 16:9 (slot 7), VF 4:3 (slot 8), still 16:9 5344x3008 (slot 2), still 4:3 4992x3744 (slot 9),
  # RAW/DNG 5344x3744 (slot 0), wideo 4K30/1080p30 (slot 2), 1080p60 (slot 7, FLL=1660),
  # HFR 720p120 (slot 4, 1284x724, FLL=830), przejście wideo->zdjęcie.
  adb shell "setprop persist.vendor.camera.talkman.re16.nativemodes 2" # 2x crop: slot 1/3 + tap-AF
  adb shell "setprop persist.vendor.camera.talkman.re16.nativemodes 3" # 1.5x crop: slot 6 1792x1008
  ```
- **Zebrać:** `logcat -d | grep -E 'RE16_NATIVEMODES|NATIVEMODES_|TALKMAN_ROIPROFILE|TALKMAN_ROIMAP|avc:'`, `dmesg | grep -iE 'sof|csid|iommu|vfe|camif'`, zdjęcia i filmy.
- **Kryterium OK:** `RE16_NATIVEMODES_{IHDR,TABLE,PICK}`, `NATIVEMODES_HAL … re16_level=1|2|3`, brak `tripped=1`, brak błędów `SOF freeze`/`CSID`/`IOMMU` w dmesg, 0 AVC. Po teście ustawić `re16.nativemodes 0`.

---

## Krok 8 — N5 / N5b / F11: stały worker ARC (`re16.arcworker=1`) i ZSL (`re16.zsl=1/2`)

1. **Etap 8A — stały worker ARC + boost (`arcworker=1, zsl=0`):**
   ```bash
   adb shell "setprop persist.vendor.camera.talkman.re16.arcworker 1"
   adb shell "setprop persist.vendor.camera.talkman.re16.arcdiag 1"
   adb shell "setprop persist.vendor.camera.talkman.re16.zsl 0"
   # + restart usług
   ```
   - **Test (wg F10/N5/F11):** seria 5 kolejnych zdjęć tyłem i przodem (SCENA A/B), przełączenie kamer, zamknięcie aparatu, oraz **otwarty podgląd >3 min** (weryfikacja heartbeat F11). Dodatkowo kontrola `dumpsys meminfo`, `cat /sys/devices/system/cpu/cpu{0,4}/cpufreq/scaling_min_freq /sys/class/kgsl/kgsl-3d0/min_pwrlevel` w trakcie i po zdjęciu, oraz temperatura `msm_therm`.
   - **Zebrać:** `logcat -d | grep -E 'RE16_ARC_WORKER|RE16_ARC_BOOST|RE16_ARC_TIME|avc:'`, `dmesg | grep -i avc`.
   - **Kryterium OK:**
     - `RE16_ARC_WORKER_READY … compiles=30`; zdjęcie 1: `compiles=0 links=22 boost=1`; zdjęcia 2–5: `compiles=0 links=0`; realny spadek `worker_ms`.
     - Po zdjęciu zegary wracają do `384000/384000/5` (`arcboost=0`); powyżej `msm_therm >= 48 °C`: `RE16_ARC_BOOST state=0 … reason=thermal-limit`.
     - Przy podglądzie >3 min: co ~60 s `RE16_ARC_WORKER_HEARTBEAT … sent=1`, brak `RE16_ARC_WORKER_LEASE_EXPIRED`.
     - Po `kill` `cameraserver`: `LEASE_EXPIRED` po 3 min; po `kill -9` handlera: `arcboost` wraca do `0`; 0 AVC (`proc_meminfo`, `sysfs_cpu_scaling_min_freq`, `sysfs_kgsl_min_pwrlevel`).
2. **Etap 8B — ZSL diagnostycznie (`arcworker=0, zsl=1`, potem `1/1` i przód `0/2 → 1/2`):**
   ```bash
   adb shell "setprop persist.vendor.camera.talkman.re16.arcworker 0"
   adb shell "setprop persist.vendor.camera.talkman.re16.zsl 1"
   adb shell "setprop persist.vendor.camera.talkman.re16.zsllagms 0" # potem 50, 100, 200
   # + restart usług
   ```
   - **Test:** stoper na ekranie + fizyczny spust, statyczna A/B, seria z różną lampą (`OFF`/`ON`/`AUTO`), `ENABLE_ZSL=false`, wykluczenia (manual, AE-lock, DNG, zoom, wideo, przód przy `=1`).
   - **Zebrać:** `logcat -d | grep -E 'RE16_ZSL_|ARC_APPLIED|avc:'`, zdjęcia JPEG + EXIF, `VmRSS`, FPS podglądu.
   - **Kryterium OK:** `RE16_ZSL_SELECTED … hist_count=8 … meta_match=frame-idx … request=<N>` i `ARC_APPLIED … zsl=1`, brak zamiany żądań (przy zamianie przerwać!), poprawne `RE16_ZSL_SKIP reason=flash|manual|ae-lock|dng-raw|zoom|front|video|disabled`, zgodny czas na stoperze z `zsllagms`. Dopiero po OK: test `arcworker=1, zsl=1` oraz przód `zsl=2`. Po teście powrót `arcworker=0, zsl=0, arcdiag=0`.

---

## Krok 9 — N6 / N6b: ujednolicone wejścia ARC 1:1 (`re16.arcwin1to1=1`) + jądro CCI ACK

1. **Uruchomienie (z `arcworker=1`, a potem osobno z `zsl=1/2`; przy `re16.arcstill=0` dla sprawdzenia niezależności w APK 9664!):**
   ```bash
   adb shell "setprop persist.vendor.camera.talkman.re16.arcwin1to1 1"
   adb shell "setprop persist.vendor.camera.talkman.re16.arcworker 1"
   # opcjonalnie sprawdzić przy re16.arcstill=0, czy APK 9664 aktywuje strictRawMatch (v6 bit 6 -> features & 128) na obu kamerach
   # + restart usług
   ```
2. **Test:** SCENA-TESTOWA A/B, obie kamery:
   - **Stabilna scena >5 s** (weryfikacja poprawki N6b: `source=sof-ack` bez fałszywego fallbacku po 2 s!),
   - Rampa ekspozycji (zmiana oświetlenia w trakcie),
   - EV ±1, preset AWB (nie-AUTO), błysk,
   - Przód z HAL3/ZSL (`re16.zsl=2`): kontrola braku turkusu oraz spójności EXIF `ET`/`ISO`/`Flash`.
3. **Zebrać:** `logcat -d | grep -E 'RE16_ARC_WIN1TO1|LumiaWindowsArc|ARC_APPLIED|avc:'`, pliki JPEG, DNG, EXIF, `/data/vendor/camera/{windows-lsc-live,arc-sof-ack}-*.bin`.
4. **Oczekiwane logi i kryterium OK:**
   - `RE16_ARC_WIN1TO1_HAL_FRAME … source=sof-ack` (również w stabilnej scenie >5 s oraz przy rampie AE),
   - `RE16_ARC_WIN1TO1_FRAME`,
   - `RE16_ARC_WIN1TO1_LSC … source=live-windows-stateful|raw-qccamcore` (dla APK i HAL3/ZSL),
   - `RE16_ARC_WIN1TO1_WORKER camera=0|1 iso=… flash=… exif_flash=… bias=… orient=0/0` — **na przodzie `iso` w bazie 100 (2× względem Android ISO)**,
   - Brak turkusu przodu przy `zsl=2`, spójny EXIF `ET`/`ISO`/`Flash` przy ZSL, 0 nowych AVC.
5. **Opcjonalny test parametru jądra W1 (`talkman_cci_ack_stamp`, N6b):**
   ```bash
   adb shell "echo 1 > /sys/module/msm_sensor/parameters/talkman_cci_ack_stamp"
   # otworzyć podgląd tyłu i przodu (zmiana światła), następnie odczytać:
   adb shell "cat /sys/module/msm_sensor/parameters/talkman_cci_ack_last"
   # Oczekiwane 2 wiersze: "0 1 <seq> <mono_ns> <ag> <dg> <lines> <shift>" oraz "1 1 ..."
   adb shell "echo 0 > /sys/module/msm_sensor/parameters/talkman_cci_ack_stamp"
   adb shell "cat /sys/module/msm_sensor/parameters/talkman_cci_ack_last" # oczekiwane: disabled
   ```
   *(Odczyt znacznika jądra po stronie `sensor_ack.c` pozostaje odłożony do osobnej integracji.)*

---

## Krok 10 — Powrót awaryjny (rollback)

W razie dowolnej regresji po wgraniu W1 (jądra, vendora, sepolicy lub APK):
```bash
cd $WORK/camera-re16-20261211/rear-fix/codex-stages/W1-paczka-wdrozenia/deploy
./rollback.sh
```
Skrypt wyłącza opt-in propy/parametry jądra, przywraca pliki z `phone-backup/`, usuwa wyłącznie nowo dodane pliki (`phone-backup/new-files.txt`), przywraca partycję `boot` (E7 `072a831e…`), instaluje z powrotem poprzednie APK (`app-before.apk` z flagą `-d`) i restartuje telefon. Alternatywny obraz E7 pozostaje nienaruszony w `E7-full-flash/boot-hill-full.img`.
