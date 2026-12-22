# W2 — RAPORT: fallback `MemAvailable` (jądro 3.10), ścieżka ZSL, pierwszeństwo `arcwin1to1`, mini-paczka wdrożeniowa

**Wykonawca:** Sonnet-agy (W2, 19.12 22:07–22:15 — pkt 1, `RE16_ZSL_SESSION`, szkielet `deploy/` i `dry-run-deploy.sh`) → **Neon (W2)** (20.12 08:44–09:00 — weryfikacja, pierwszeństwo `arcwin1to1` vs `arcframe3a`/`arclsc`, dodatkowe testy ASan/UBSan + dynamiczne IPC, przebudowa pod `flock`, `run-checks.sh`, regresje, raport i domknięcie).
**Katalog roboczy:** `$WORK` · **Tryb:** OFFLINE (bez `adb`/telefonu, bez commitów, `windows_af/**` nietknięte).
**Kopie oryginałów przed edycją:** `orig/{talkman_arc_worker_protocol.h,talkman_arc_worker_mgr.inc,talkman_icarosd.c,talkman_arc_hal.cpp,QCamera3HWI.cpp}`.

---

## Pkt 1 — Fallback `MemAvailable` dla jądra < 3.14

### Przyczyna (dowód z telefonu po W1, 19.12 21:03–21:12)
- W `camera-re16-20261211/phone/X8a-worker1.logcat.txt` przy `persist.vendor.camera.talkman.re16.arcworker=1`:
  - `12-19 21:03:06.696 15485 15485 I TalkmanWindowsARC: RE16_ARC_WORKER_SKIP camera=0 reason=meminfo-unreadable avail_kb=0 limit_kb=358400 errno=22`
  - `12-19 21:03:16.494 15906 15906 I TalkmanWindowsARC: RE16_ARC_WORKER_FALLBACK seq=4 reason=meminfo-unreadable avail_kb=0 errno=22`
  - Skutek: wszystkie 5 zdjęć (`X8a-worker1..5`) spadały na zimną ścieżkę (`worker_ms=5195..5409`, brak przyspieszenia).
- Jądro Lumii 950 (**Linux 3.10.108-perf**) nie ma w `/proc/meminfo` pola `MemAvailable:` (dodane dopiero w Linux 3.14).
- Parser `arc_parse_memavailable_kb()` (`windows_arc/talkman_arc_worker_protocol.h:254`) szukał wyłącznie `"MemAvailable:"`, zwracał `0`, co w obu miejscach (`talkman_arc_worker_mgr.inc:58` i HAL `talkman_arc_hal.cpp:121` `zslMemAvailableOk()`) kończyło się `errno=EINVAL (22)` i bezwarunkowym odrzuceniem zarówno stałego workera ARC, jak i ZSL.

### Poprawka (wspólna funkcja dla daemona i HAL)
- **`android-19/device/msft/talkman/camera/windows_arc/talkman_arc_worker_protocol.h`**:
  - Dodane wspólne funkcje `arc_estimate_memavailable_310_kb()` i `arc_meminfo_available_kb(text, &kb, &estimated)` (używane przez oba moduły: `talkman-icarosd` i `camera.msm8992.so`).
  - Jeśli `/proc/meminfo` zawiera `MemAvailable:` (jądro ≥ 3.14) — używa prawdziwej wartości (`estimated=0`).
  - Jeśli brak `MemAvailable:` (jądro 3.10) — oblicza dokładny wzór `si_mem_available()` z jądra 3.14 z pól dostępnych w 3.10:
    $$\text{avail} = \max(0, \text{MemFree} - \text{reserve}) + (\text{pgcache} - \min(\text{pgcache}/2, \text{low})) + (\text{SReclaimable} - \min(\text{SReclaimable}/2, \text{low}))$$
    gdzie `pgcache = Active(file) + Inactive(file)`, a `SReclaimable` jest opcjonalne (brak = `0`, konserwatywnie).
  - **Wybór `reserve` i `low` (udokumentowany, wariant `min_free_kbytes`):**
    - Sprawdzono sepolicy (`android-19/device/msft/talkman/sepolicy/{hal_camera.te,camera.te}` oraz skompilowany `vendor_sepolicy.cil`): domeny `camera`, `hal_camera` i `cameraserver` mają wyłącznie `allow ... proc_meminfo:file r_file_perms` — **nie mają** prawa odczytu `/proc/zoneinfo` ani `/proc/sys/vm/min_free_kbytes`.
    - Czytanie `/proc/zoneinfo` wymuszałoby przebudowę sepolicy, pełny reboot i ryzyko nowych AVC przy znikomym zysku (~7–8 MB z puli 600–960 MB).
    - Użyto stałych z telefonu (`min_free_kbytes=6597`, wyliczane przez jądro jako $4\sqrt{\text{lowmem\_kB}}$): `ARC_MEM_310_RESERVE_KB = 6597`, `ARC_MEM_310_LOW_KB = 8246` (`6597 * 5 / 4`).
  - **Fail-closed zachowany:** jeśli plik jest nieczytelny (`ENOENT`/`EACCES`) lub brakuje któregokolwiek z wymaganych pól `MemFree:`, `Active(file):`, `Inactive(file):`, funkcja zwraca `0` → `EINVAL` → odrzucenie workera / ZSL. Próg `>= 350 MiB` (`358400 kB`) nie został osłabiony.
- **`android-19/device/msft/talkman/camera/windows_arc/talkman_arc_worker_mgr.inc`** (`read_memavailable_kb`) oraz **`android-19/device/msft/talkman/camera/QCamera2/HAL3/talkman_arc_hal.cpp`** (`zslMemAvailableOk`):
  - Przełączone na `arc_meminfo_available_kb()`.
  - Jednorazowy log na proces przy użyciu estymacji 3.10:
    - daemon: `RE16_MEMAVAIL source=estimated-3.10 who=icarosd avail_kb=<N>` (w procesie rodzica przy pierwszym otwarciu, dziedziczone przez forki — loguje dokładnie raz),
    - HAL: `RE16_MEMAVAIL source=estimated-3.10 who=hal avail_kb=<N>`.
- **Prop / 1:1:** brak nowego propa — jednoznaczna poprawka błędu kompatybilności z jądrem 3.10 telefonu (mechanizm bramki pamięciowej nadal jest w całości za `re16.arcworker` i `re16.zsl`, domyślnie `0`). Bramka pamięciowa jest elementem Linux/Android (nie pochodzi z Windows — jak opisano w N5).

### Weryfikacja hosta (pkt 1)
- Fixture `/proc/meminfo` z jądra 3.10.108 Lumii (`tests/meminfo-3.10.108-lumia950.txt`, `MemFree=372500`, `Active(file)=299356`, `Inactive(file)=275420`, `SReclaimable=38000`):
  - stary parser `arc_parse_memavailable_kb()` → `0`,
  - nowy `arc_meminfo_available_kb()` → **`962187 kB` (`939 MiB`)**, `estimated=1`, bramka `>= 358400 kB` przepuszcza;
  - bez `SReclaimable`: `365903 + 566530 = 932433 kB` (~910 MiB);
  - niska pamięć (`MemFree=20000`, `file=150000`, `SReclaimable=10000`) → `160157 kB` (< 350 MiB) → odrzucone;
  - przypadek brzegowy: `358400` przepuszcza, `358399` odrzuca; brak underflow przy `MemFree < 6597`; brak aliasowania prefiksów (`XMemFree:`); nieczytelny/pusty/urwany plik → fail-closed (`EINVAL`/`ENOENT`).
- Zweryfikowane pod ASan/UBSan w: `tests/meminfo310_test.c`, `tests/test_w2_hal_meminfo310.cpp` (skompilowany bezpośrednio z prawdziwym `talkman_arc_hal.cpp` i `--wrap=open`) oraz `tests/test_w2_daemon_meminfo310.py` (prawdziwy `talkman_icarosd.c` + `talkman_arc_worker_mgr.inc` przez `AF_UNIX`, potwierdzone jednorazowe `RE16_MEMAVAIL`).

---

## Pkt 2 — Dlaczego ZSL nie wywołał się z APK (`re16.zsl=1`) + procedura ZSL przy stałych propach

### Analiza ze źródeł HAL3 i APK (dowody)
1. **Przyczyna braku logów `RE16_ZSL_*` w `X8b-zsl1` i `X9b-win1to1-zsl` (ścieżka APK):**
   - W `publish-prep/repos/talkman_camera_app/.../MyApplicationInterface.java:1882`:
     ```java
     boolean wants = LumiaWindowsArc.enabled(main_activity) && main_activity.getPreview().usingCamera2API() &&
             (mode == PhotoMode.Standard || mode == PhotoMode.HDR) && !isImageCaptureIntent() &&
             !main_activity.getPreview().isVideo() && saveInBackground(false);
     ```
   - Domyślnie w Lumia Camera APK `lumia_windows_arc=true` (`LumiaWindowsArc.java:49,73`), więc w zwykłym trybie zdjęcia APK otwiera **jawny strumień Camera2 `ImageFormat.RAW_SENSOR`** (`isRawStreamRequested=true`) równolegle z JPEG i przetwarza RAW samodzielnie w Javie (`LumiaWindowsArc.offerRaw()` → gniazdo `@talkman_arc_apps` → `talkman-icarosd`), omijając HAL-owy `talkmanArcProcess()`.
   - Dowód z logu telefonu `camera-re16-20261211/phone/X8b-zsl1.logcat.txt:871-872` (i identycznie `X9b-win1to1-zsl.logcat.txt:897-898`):
     - `NATIVEMODES_HAL jpeg=4992x3744 video=0 raw_explicit=1 raw_dump=0 native_jpeg=0 re16_level=0`
     - `WINMODES_HAL video=0 jpeg=1 raw_explicit=1 raw_internal=0`
   - W HAL3 (`QCamera3HWI.cpp:1637`) bufor historii ZSL (`QCamera3RawDumpChannel`, `MaxHistoryFrames=8`) jest tworzony **wyłącznie** gdy `(dumpRaw || talkmanArc) && !isRawStreamRequested`. Przy `raw_explicit=1` `mRawDumpChannel == NULL`, więc żaden z haków ZSL (`talkmanZslStoreRaw`, `talkmanZslRegisterCapture`, `QCamera3PostProc` → `talkmanArcProcess`) nie jest wywoływany.
   - **Czy to błąd projektu?** Nie — projekt N5/F10 ZSL dotyczy wyłącznie ścieżki **HAL3 JPEG z wewnętrznym kanałem RAW (`windowsarc=1`, `mRawDumpChannel`)**. Jawny strumień `RAW_SENSOR` z Camera2 (ścieżka APK) dostarcza klatki RAW wyłącznie na żądanie spustu, nie ciągłą historię podglądu w HAL.

2. **Druga, krytyczna blokada na STAŁYM zestawie propów telefonu (`nativemodes=1`):**
   - Na telefonie na stałe włączone są (`phone/props-stale-20261219.txt`): `persist.camera.talkman.nativemodes=1` oraz `persist.vendor.camera.talkman.re16.nativemodes=1`.
   - W `QCamera3HWI.cpp:1597-1603`:
     ```cpp
     const bool nativeStill = nativeModes && jpegStream && !m_bIsVideo &&
             streamList->operation_mode == CAMERA3_STREAM_CONFIGURATION_NORMAL_MODE &&
             !isRawStreamRequested && !mEnableRawDump &&
             talkmanNativeStillSizeForLevel(jpegStream->width, jpegStream->height, re16NativeLevel);
     const bool talkmanArc = talkmanArcEnabled() && jpegStream != NULL &&
             !m_bIsVideo && !nativeStill;
     ```
   - Dla tylnego aparatu (`camera=0`) `win_native_dcc_ext(WIN_STREAM_SNAPSHOT, w, h, 0, 0, 1)` (`winmodes_policy.h:158-167`) zwraca niezerowy DCC (1/2/3) dla **wszystkich** typowych zdjęć 4:3 (≤ 4992×3744), 16:9 (≤ 5344×3008) i 5344×3744 → `nativeStill=true` → `talkmanArc=false` → **`mRawDumpChannel=NULL` nawet przy sesji JPEG bez jawnego RAW!**
   - Dla **przedniego aparatu (`camera=1`)** `talkmanNativeModes(1) == false` → `nativeStill=false` → `re16.zsl=2` uruchamia ZSL HAL3 **bez wyłączania `nativemodes`**!
   - **Nie usuwamy `!nativeStill` w W2**, ponieważ N2 celowo wyłącza wewnętrzny RAW dump przy natywnym JPEG, by działał natywny readout IMX230 (DCC 2/3).

3. **Poprawka diagnostyczna w `QCamera3HWI.cpp:1605-1618`:**
   - Gdy `re16.zsl > 0`, `configureStreams()` zamiast milczeć loguje dokładną przyczynę aktywności lub pominięcia ZSL w sesji:
     `RE16_ZSL_SESSION camera=%d zsl_prop=%d active=%d reason=<active|camera-not-in-zsl-mode|no-jpeg-stream|video|app-raw-stream(arc-in-app,no-hal-history)|native-still(no-hal-arc)|windowsarc-off>`
   - Przy `re16.zsl=0`: zero logów, zero zmiany zachowania.

---

## Uwaga Opusa 21:28 — Pierwszeństwo `arcwin1to1=1` (vs `arcframe3a=1` oraz vs `arclsc=1`)

### 1. `arcframe3a=1 + arcwin1to1=1` w HAL (`QCamera3HWI.cpp:2278-2308`)
- **Dowód z telefonu (`phone/Y1-stale-tyl.logcat.txt`, `arcframe3a=1, arcrawlsc=1, arcwin1to1=1`):**
  - `21:24:44.642 RE16_ARC_HAL_FRAME camera=0 frame=212 raw_ns=3023207126094 ... source=iso ... sent=1`
  - `21:24:44.645 RE16_ARC_WIN1TO1_HAL_FRAME camera=0 frame=212 raw_ns=3023207126094 ... source=sof-ack ... sent=1`
- **Diagnoza:** niezamierzone — w `QCamera3HWI.cpp:2280-2305` stały dwa niezależne bloki `if`, więc HAL wysyłał jednocześnie stary datagram v1 (`source=iso`, bo `dngregs=0`) i nowy v2 (`source=sof-ack`).
- **Poprawka (`QCamera3HWI.cpp:2278`):** zamienione na `if (talkmanArcWin1to1Enabled()) { ... talkmanArcPublishFrameV2(...); } else if (property_get_int32(ARC_FRAME_PROP, 0) == 1 && !flash) { talkmanArcPublishFrame(...); }`.
  - Przy `arcwin1to1=1` (niezależnie od `arcframe3a`) HAL wysyła **wyłącznie v2** (`RE16_ARC_WIN1TO1_HAL_FRAME source=sof-ack|f3-pix4|iso-split`).
  - Przy `arcwin1to1=0, arcframe3a=1` zachowanie F8 bez zmian.

### 2. Wykryty przy okazji konflikt `arclsc=1 + arcwin1to1=1` na tylnym aparacie (`talkman_icarosd.c:811-885`)
- **Dowód z telefonu (`phone/X9a-win1to1`, `X9b-win1to1-zsl`, `Y1-stale-tyl`, `Y2-stale-tyl`, `Z6-win1to1` vs `Y3-stale-przod`, `Y4-stale-tyl` [przód]):**
  - Na stałym zestawie propów telefonu (`phone/props-stale-20261219.txt`) obok `re16.arcwin1to1=1` jest ustawione `re16.arclsc=1`.
  - Przez `arclsc=1` aplikacja Lumia Camera dla tyłu (`camera=0`) wysyła żądanie **protokołu v7** (`lsc_request`, 3 deskryptory: RAW + output + mapa LSC Camera2), natomiast dla przodu (`camera=1`) wysyła v1.
  - W `talkman_icarosd.c:811` warunek `const int win1to1 = prop_on(ARC_WIN1TO1_PROP) && q.version == TALKMAN_ARC_VERSION ...` sprawdzał wyłącznie `q.version == 1`. W efekcie na **każdym zdjęciu tylnym** w `X9a`/`X9b`/`Y1`/`Y2`/`Z6` `win1to1` w daemonie wynosiło **`0`**:
    - HAL wysłał `RE16_ARC_WIN1TO1_HAL_FRAME ... source=sof-ack`,
    - ale `talkman-icarosd` je ignorował, liczył stare `RE16_ARC_GAIN` / `ARC_GAIN_DERIVED` (`ISO/50`) i używał LSC z Camera2 (`RE16_ARC_LSC input=Camera2`), bez `RE16_ARC_WIN1TO1_FRAME` i `RE16_ARC_WIN1TO1_LSC` (które pojawiały się tylko na przodzie `Y3`/`Y4`!).
- **Poprawka (`talkman_icarosd.c:811-885`):**
  - Gdy `re16.arcwin1to1=1`, `win1to1` i `want_frame` obejmują także `lsc_request` (v7): daemon wiąże ramkę v2 (`arc_bind_frame_v2`, SOF-ACK), przelicza `win_iso_value`, wysyła 184 B zadanie v2 do stałego workera (`RE16_ARC_WIN1TO1_WORKER`) oraz preferuje żywe LSC Windows (`live-windows-stateful` → `raw-qccamcore`), z bezpiecznym fallbackiem do `fds[2]` (LSC z aplikacji) tylko gdyby oba źródła Windows były niedostępne.
  - Bity odpowiedzi v6 (`r.width`, linia 767) pozostają nietknięte (zgodność z `N6/tests/test_zero_impact_n6.py`).
  - Przy `re16.arcwin1to1=0`: 100% zero-impact (v7 zachowuje dokładny format 168 B v1 i LSC z `fds[2]`, potwierdzone testem `test_w2_daemon_meminfo310.py` [2]).

---

## Pkt 3 — Build (pod `flock`), `modules.sha256`, `W2/run-checks.sh` i regresje

- **Build:** `flock $WORK/.android-build.lock build-host/run-ubuntu -C android-19 /bin/bash -lc 'source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && m -j12 camera.msm8992 talkman-icarosd'` → **SUKCES (31 s)**, log: `logs/build-w2.log`.
- **`talkman-icaros-worker`:** nie wymaga przebudowy (używa tylko protokołu IPC, nie czyta `/proc/meminfo`; plik w `out/` identyczny z W1/N6: `ee0a14b75deff70d…`). `talkman-icaros-direct-analyzer` nietknięty (`100803b4a73a0792`).
- **`W2/modules.sha256` (ARM32 ELF):**
  - `07f68e26b7622f8022349ba3f4301c61b1ed6d6e0764b846e49fa8a8f652a8a2  vendor/lib/hw/camera.msm8992.so` (**zmieniony — do wgrania**)
  - `7c10cd51a50d922914a20658c0408a595767798cbfc11ce0a56b40bea0cdb251  vendor/bin/talkman-icarosd` (**zmieniony — do wgrania**)
  - `ee0a14b75deff70d872410489768826390f09d955438e82ddabd014ec8591d34  vendor/bin/talkman-icaros-worker` (bez zmian vs W1/N6)
- **`W2/run-checks.sh` (`logs/run-checks-w2.log`):** **7/7 PASS (`rc=0`)**:
  1. Weryfikacja `W2/modules.sha256`, `deploy/new.sha256`, zgodność binarna z `out/`, nagłówki ELF32 ARM, zachowane SHA `talkman-icaros-worker` i `talkman-icaros-direct-analyzer`.
  2. Markery binarne (`RE16_MEMAVAIL source=estimated-3.10 who=hal|icarosd`, `Active(file):`, `Inactive(file):`, `SReclaimable:`, `RE16_ZSL_SESSION`), kontrola pierwszeństwa `QCamera3HWI.cpp` (`if/else if`), kontrola SELinux `proc_meminfo`.
  3. ASan/UBSan `tests/meminfo310_test.c` z fixture 3.10.108 (`962187 kB` = `939 MiB`, `low-mem=160157 kB`, granica 350 MiB, fail-closed, underflow, prefiksy).
  4. ASan/UBSan `tests/test_w2_hal_meminfo310.cpp` na prawdziwym `talkman_arc_hal.cpp` (`--wrap=open`: 3.10 OK, niska pamięć odrzucona, fail-closed `EINVAL`/`ENOENT`).
  5. Dynamiczny test IPC `tests/test_w2_daemon_meminfo310.py` na prawdziwym `talkman_icarosd.c`: start workera na meminfo 3.10 + jednorazowy log `RE16_MEMAVAIL` + v7 `arclsc=1 + arcwin1to1=1` (184 B v2 + `source=sof-ack`) + zero-impact `arcwin1to1=0` (168 B v1) + fail-closed + `low-memory`.
  6. Test na sucho mini-paczki `tests/dry-run-deploy.sh` z atrapą `adb` (7/7 scenariuszy PASS).
  7. Funkcjonalne pakiety regresyjne `N5b`/`F11`/`N6` (zero-impact statyczne, `test_worker_policy`, `test_zsl_core`, `test_win1to1_core`, `test_hal_n6b`, `test_daemon_e2e`, `test_n6b_daemon_dynamic`, `F11/tests/host.sh` z 20 MP 24-klatkowym ZSL).
- **Regresje (`logs/regress-final.log`, po finalnym buildzie):**
  - `codex-p2/run-checks.sh` → `rc=0`
  - `neon-p3/run-checks.sh` → `rc=0`
  - `front-colour-start/run-checks.sh` → `rc=0`
  - `N3/run-checks.sh` → `rc=0`
  - `N6` Unicorn (`0x0048ee84` 56/56 + `0x0048aaf6` 76/76 + 4/4 MakerNote) → `rc=0`
  - `N5` Unicorn (`0x0040cb70` 126/126 + 20 MP ZSL bit-exact) → `rc=0`
  - `F11/tests/verify_windows.py` → `rc=0`
  - `host_init_verifier` (`init.talkman.camera.rc`, `talkman-icarosd.rc`) → `rc=0`
  - *Uwaga historyczna (oczekiwana):* pełne `N5`/`N6`/`F11/run-checks.sh` zatrzymują się wyłącznie na kroku 1 (historyczne sumy `modules.sha256` przebudowanych w W2 plików `camera.msm8992.so` i `talkman-icarosd` oraz zmienionego już w N6 `talkman-icaros-worker`); wszystkie kroki funkcjonalne (2–11 N5, 2–7 F11, 2–7 N6) przechodzą `rc=0`.

---

## Pkt 4 — Mini-paczka `W2/deploy/`

Katalog: `camera-re16-20261211/rear-fix/codex-stages/W2-meminfo-310/deploy/`
- **Zawartość (wyłącznie 2 zmienione pliki `/vendor`, bez `boot.img`, bez APK, bez zmiany propów):**
  - `new/vendor/lib/hw/camera.msm8992.so` (`07f68e26b7622f80…`)
  - `new/vendor/bin/talkman-icarosd` (`7c10cd51a50d9229…`)
  - `files.txt`, `new.sha256`, `deploy.sh`, `rollback.sh`
- **Obsługa Wi-Fi adb (`LUMIA=<PHONE-IP>:5555`):**
  - Domyślny `SERIAL="${LUMIA:-<PHONE-IP>:5555}"`, wszystkie komendy przez `adb -s "$SERIAL"`.
  - Dla serialu z dwukropkiem (`IP:port`) wywołuje `adb connect "$SERIAL"` oraz obsługuje ponowne połączenie po `adb root` (restart `adbd` zrywa transport TCP).
- **Bezpieczeństwo wdrożenia:**
  - Weryfikuje lokalną integralność (`new.sha256`).
  - Sprawdza warunek wstępny: na telefonie muszą być wersje W1 (`74a4e498…` i `ee1ef212…`, lub już W2; nadpisanie przez `FORCE=1`).
  - Pobiera kopię zapasową z telefonu do `phone-backup/` i weryfikuje SHA pobranej kopii przed jakąkolwiek zmianą (nie nadpisuje istniejącej kopii przy ponownym uruchomieniu).
  - Zatrzymuje usługi (`cameraserver`, `camera-provider-2-4`, `talkman-icarosd`), wgrywa przez plik tymczasowy `.w2tmp` + `chown`/`chmod` + atomowy `mv -f`, wykonuje `restorecon -R /vendor/bin /vendor/lib && sync`, weryfikuje SHA na telefonie.
- **Uzasadnienie domyślnego `MODE=restart` zamiast rebootu:**
  - Zmieniają się wyłącznie dwa binaria userspace (`/vendor/lib/hw/camera.msm8992.so` ładowane przez `camera-provider-2-4` i `/vendor/bin/talkman-icarosd`). Jądro, sepolicy, pliki `.rc` i prebuilt APK są nietknięte (z W1).
  - Zatrzymanie i ponowne uruchomienie `camera-provider-2-4`, `cameraserver` i `talkman-icarosd` (który po F11/W1 kończy się w ~60 ms na `SIGTERM`) wymienia obie binarki w ~10 s bez zrywania sesji Wi-Fi i bez 90 s rebootu. Jeśli po restarcie jakakolwiek usługa nie wstanie (`init.svc.* != running`), skrypt zwraca `exit 6` i poleca `MODE=reboot` (również w pełni zaimplementowany i przetestowany).
- **`rollback.sh`:** przywraca oba pliki z `phone-backup/` (wersje W1), weryfikuje SHA, wykonuje `restorecon` + `sync`, restartuje usługi (lub `MODE=reboot`); odmawia działania przy braku kopii.
- **Test na sucho (`tests/dry-run-deploy.sh` z atrapą `adb`, 7/7 PASS):** deploy w trybie `restart` (IP:port + drop po `adb root` + zakaz nadpisania działającej binarki), idempotentność 2. uruchomienia + zachowanie kopii, pełny rollback do SHA W1, odmowa przy obcym pliku na telefonie, wykrycie uszkodzonego transferu (`exit 3`), `MODE=reboot`, odmowa rollbacku bez kopii.

---

## Procedura wdrożenia i testów na telefonie (wgrywa Opus po zgodzie właściciela)

**Zestaw stałych propów na telefonie** (`phone/props-stale-20261219.txt`, z uwzględnieniem korekty 22:05 — `re16.tnrwin` wyłączony do W3):
`arcwin1to1=1` (z `arcframe3a=0`, `arcrawlsc=0`; `arclsc=1` może zostać — teraz `arcwin1to1` wygrywa także dla v7!), `nativemodes=1`, `bpc44=2`, `yboost=1`, `la40frame=1`, `wbcap=1`, `abfoff=1`, `colorconv=1`, `demosaic=1`, `chromaoff=1`, `ltmwin=1`, `cppdyn=1`, `tnrwin=0`.
Scena testowa: A i B wg `camera-re16-20261211/SCENA-TESTOWA.md` (statyw + do ZSL stoper na ekranie).

### Krok 0 — Wdrożenie mini-paczki W2 (kontrola regresji przy `arcworker=0, zsl=0`)
```bash
LUMIA=<PHONE-IP>:5555 bash camera-re16-20261211/rear-fix/codex-stages/W2-meminfo-310/deploy/deploy.sh
```
1. Zrobić 1 zdjęcie tyłem i 1 przodem w Lumia Camera (`arcworker=0`, `zsl=0`):
   - **Oczekiwane (naprawa konfliktu `arclsc=1 + arcwin1to1=1` na tył!):** na **obu** kamerach (`camera=0` i `camera=1`) w logcat pojawiają się `RE16_ARC_WIN1TO1_HAL_FRAME … source=sof-ack … sent=1`, `RE16_ARC_WIN1TO1_FRAME … source=sof-ack`, `RE16_ARC_WIN1TO1_LSC … source=live-windows-stateful` i `ARC_REQUEST … status=0`. Brak `ARC_GAIN_DERIVED`, brak `RE16_ARC_HAL_FRAME`, brak `RE16_MEMAVAIL`, brak `RE16_ZSL_*`, 0 nowych AVC.
   - *(Opcjonalny test pierwszeństwa `arcframe3a=1 + arcwin1to1=1`)*: chwilowo ustawić `arcframe3a=1` → potwierdzić brak `RE16_ARC_HAL_FRAME source=iso`, tylko `RE16_ARC_WIN1TO1_HAL_FRAME source=sof-ack` → przywrócić `arcframe3a=0`.

### Krok 1 — Włączenie stałego workera ARC (`re16.arcworker=1`)
```bash
adb -s <PHONE-IP>:5555 shell 'setprop persist.vendor.camera.talkman.re16.arcworker 1; setprop persist.vendor.camera.talkman.re16.arcdiag 1; stop talkman-icarosd; start talkman-icarosd'
```
1. Otworzyć Lumia Camera (tył, scena A/B), odczekać 3 s, zrobić serię **5 kolejnych zdjęć** (bez zamykania aplikacji), następnie przełączyć na przód (2 zdjęcia) i zamknąć aplikację.
2. **Oczekiwane linie w logcat (`TalkmanWindowsARC`):**
   - Dokładnie **raz**: `RE16_MEMAVAIL source=estimated-3.10 who=icarosd avail_kb=<~600000..1000000>`
   - **Zero** wystąpień `meminfo-unreadable` i `RE16_ARC_WORKER_FALLBACK`.
   - Po otwarciu kamery: `RE16_ARC_WORKER_READY … compiles=30` (1× na kamerę).
   - Na zdjęciach 1–5: `RE16_ARC_WIN1TO1_WORKER` (tył i przód!), `RE16_ARC_WORKER_JOB … status=0 … boost=1` (zdjęcie 1: `compiles=0 links=22`, zdjęcia 2–5: `compiles=0 links=0`), wyraźny spadek `worker_ms` względem ~5,3 s z zimnej ścieżki W1, powrót zegarów po zdjęciu (`384000 384000 5`, `vendor.camera.talkman.arcboost=0`).
   - Po zamknięciu aplikacji / po >180 s bezczynności: zwolnienie workera bez wycieku procesów.
   - Po zakończeniu pomiarów wyłączyć diagnostykę: `setprop persist.vendor.camera.talkman.re16.arcdiag 0`.

### Krok 2 — Procedura wywołania i testu ZSL (`re16.zsl=1` / `re16.zsl=2`) przy stałym zestawie propów
> **Ważne:** zwykłe zdjęcie z Lumia Camera (przy `lumia_windows_arc=true`) używa jawnego strumienia `RAW_SENSOR` (ARC w aplikacji) — tam ZSL HAL3 nie ma historii i zaloguje `RE16_ZSL_SESSION camera=0 zsl_prop=1 active=0 reason=app-raw-stream(arc-in-app,no-hal-history)`. Aby wywołać ZSL HAL3, trzeba otworzyć sesję **Camera2 JPEG bez jawnego RAW**.

1. **Test 2A — Przód (`camera=1`, `re16.zsl=2`, BEZ zmiany `nativemodes` — na 100% stałym zestawie propów):**
   - Ustawić: `setprop persist.vendor.camera.talkman.re16.zsl 2` (opcjonalnie `re16.zsllagms 100`).
   - Uruchomić sesję JPEG bez jawnego RAW — jeden z dwóch sposobów:
     - **Sposób 1 (intent na Lumia Camera — najprostszy):**
       `adb -s <PHONE-IP>:5555 shell am start -a android.media.action.IMAGE_CAPTURE -n org.lineageos.lumiacamera/net.sourceforge.opencamera.MainActivity --eu output content://...` (albo wybrać w aplikacji systemowej / OpenCamera tryb Camera2 JPEG bez RAW, lub wywołać `am start -a android.media.action.IMAGE_CAPTURE` wybierając Lumia Camera — wtedy `isImageCaptureIntent()==true` → `lumiaArcWantsRaw()==false` → sesja JPEG-only!).
     - **Sposób 2 (aparat systemowy LineageOS Aperture/Snap, tryb JPEG Camera2):** otworzyć aparat systemowy i przełączyć na przód.
   - Skierować aparat na stoper, odczekać ~2 s (zapełnienie pierścienia 8 klatek), wcisnąć spust.
   - **Oczekiwane linie logu:**
     - `RE16_ZSL_SESSION camera=1 zsl_prop=2 active=1 reason=active`
     - Jednorazowo: `RE16_MEMAVAIL source=estimated-3.10 who=hal avail_kb=<~600000..1000000>`
     - Przy spuście: `RE16_ZSL_SELECTED … camera=1 … meta_match=frame-idx … hist_count=8` oraz `ARC_APPLIED … zsl=1`, zero `meminfo-unreadable`, zero turkusu przodu.

2. **Test 2B — Tył (`camera=0`, `re16.zsl=1`):**
   - Najpierw **kontrola ze stałym `nativemodes=1`** przez `IMAGE_CAPTURE` (lub aparat systemowy, tył 4:3/16:9):
     - Oczekiwane w logcat: `RE16_ZSL_SESSION camera=0 zsl_prop=1 active=0 reason=native-still(no-hal-arc)` — potwierdza, że przy `nativemodes=1` HAL3 świadomie wybiera natywny readout still bez wewnętrznego RAW dumpu.
   - Następnie **aktywny test ZSL tyłu** (tymczasowe wyłączenie obu propów `nativemodes`):
     ```bash
     adb -s <PHONE-IP>:5555 shell 'setprop persist.camera.talkman.nativemodes 0; setprop persist.vendor.camera.talkman.re16.nativemodes 0; setprop persist.vendor.camera.talkman.re16.zsl 1; setprop persist.vendor.camera.talkman.re16.zsllagms 100; stop cameraserver; stop camera-provider-2-4; stop mm-qcamera-daemon; start mm-qcamera-daemon; start camera-provider-2-4; start cameraserver'
     ```
     - Uruchomić sesję JPEG-only (Sposób 1 `IMAGE_CAPTURE` lub Sposób 2 aparat systemowy), skierować na stoper, odczekać ~2 s, zrobić 3 zdjęcia (lag `0` i `100` ms) + 1 test wykluczenia (np. zoom lub lampa).
     - **Oczekiwane linie logu:**
       - `RE16_ZSL_SESSION camera=0 zsl_prop=1 active=1 reason=active`
       - `RE16_MEMAVAIL source=estimated-3.10 who=hal avail_kb=<...>` (raz na start `camera-provider-2-4`)
       - `RE16_ZSL_SELECTED … camera=0 … meta_match=frame-idx … hist_count=8`, `ARC_APPLIED … zsl=1`, `RE16_ARC_WIN1TO1_HAL_FRAME … source=sof-ack` i (z `arcworker=1`) `RE16_ARC_WORKER_JOB … status=0`.
       - Dla wykluczenia: `RE16_ZSL_SKIP … reason=zoom|flash`.
     - Po teście przywrócić stałe `nativemodes=1` (oba propy) i zrestartować usługi; decyzja właściciela, czy zostawić `re16.zsl=1`/`2` (przy `nativemodes=1` i APK `lumia_windows_arc=true` pozostawienie `re16.zsl=1` jest bezpieczne i bezkosztowe — dla zwykłych zdjęć APK loguje tylko 1 linię `RE16_ZSL_SESSION ... active=0`, a dla przodu przy `=2` w trybie JPEG-only aktywuje ZSL).

- **Zrzuty do zachowania:** `logcat` (w tym `avc:`), `dmesg`, `getprop | grep camera`, zdjęcia JPEG ze stopera i sceny A/B, czasy `RE16_ARC_TIME` / `RE16_ARC_WORKER_JOB` i zegary CPU/GPU po serii.

---

**STAN ETAPU W2: zakończony offline**
