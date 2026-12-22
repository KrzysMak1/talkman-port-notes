# N5 — stały worker ARC i ZSL (pkt 24 i 25 kolejki: E9b–E9d/A2 oraz A1) — WDROŻENIE OFFLINE

Data: 2026-12-19 · Wykonawca: Neon · Katalog etapu: `camera-re16-20261211/rear-fix/neon-tuning/N5-worker-zsl/`.  
Tryb pracy: **wyłącznie offline** — bez ADB, bez telefonu, bez flashowania, bez instalacji, bez commitów, bez zmian w `kernel/**` (nie wymagano łatki jądra; katalog `pending/` pusty), bez zmian w `F10-architektura-plan/**` ani w APK.  
Wszystkie kopie sprzed edycji (17 plików) zachowano w `N5-worker-zsl/orig/`. Wszystkie zmiany z `F1`–`F9` i `N1`–`N4` pozostały nienaruszone (w tym niezmieniony `talkman-icaros-direct-analyzer` SHA `100803b4a73a0792`).

---

## A. Stały worker ARC i podbicie taktowania CPU/GPU (pkt 24, E9b–E9d / A2)

### A.1 Dowód z Windows 10 Mobile (`N4-pomoc-F10/DOWODY.md`)
- **Trwały silnik `IARCEngine` w sesji aparatu:** `LumiaDeviceMFT:0x10007a34` (`CProcessor_Farc::OnProcessMessage`) uruchamia asynchronicznie `InitializeArcAsync` (`0x100089f8` → `0x10007ec4` → `0x10074bfc` `MFPutWorkItem2`) → `InitializeArc` (`0x10008aa4`): `IARCEngine::New` (`Icaros:0x100b7964`), `Arc.Config.ThreadPriority = 1`, `Arc.GpuAlgPipe.InitializeDevice = 1`, `CARCEngine::Initialize` (`Icaros:0x100b7c98` → `0x100c5310`), a zamyka zasoby dopiero przy zamknięciu aparatu w `CProcessor_Farc::Shutdown` (`0x100078ac`). Równolegle usługa tła `LCBarcSvc.dll` (`CDNGCacheStack`, `MaxBufferAmount=15`, `26,5 MB/bufor`) utrzymuje trwały proces poza pojedynczym zdjęciem.
- **Rozgrzewanie 30 shaderów i cache `HasPipe`:** `Icaros:0x100c5310` przy `InitializeShaders = 1` wywołuje `ItemFactory_Default::PopulateShaders` (`0x10126488`), kompilując dokładnie **30 shaderów (`6 VS + 24 PS + 0 CS`)**; `LumiaDeviceMFT:0x10008f48` wywołuje `CARCEngine::HasPipe("Analyzer_Gpu", 1)` (`Icaros:0x100b7f4c` → `0x100c5b94` → `0x100c5c80`), co buduje i zapisuje potok `Analyzer_Gpu` w cache `ARCFramework` (drugie wywołanie = 0 kompilacji).
- **Taktowanie CPU/GPU w Windows:** w zbadanych binariach (`LumiaDeviceMFT.dll`, `Icaros.dll`, `LCBarcSvc.dll`) znaleziono wyłącznie `Arc.Config.ThreadPriority = 1` (`0x10008aa4`) oraz klucz `ThrottleThreshold` w `LCBarcSvc.dll` — **brak dowodu na ręczne sterowanie częstotliwościami CPU/GPU z poziomu MFT/Icaros** (w Windows planowaniem zegarów zarządza PEP/OS).

### A.2 Implementacja (prop `persist.vendor.camera.talkman.re16.arcworker`, domyślnie `0`)
1. **Nowa binarka stałego workera ARM32 `talkman-icaros-worker`** (`windows_arc/talkman_icaros_worker.c`, budowana skryptem `N5-worker-zsl/build-persistent-worker.sh` → `windows_arc/rom/talkman-icaros-worker`, dodana w `windows_arc/Android.mk` bez modyfikacji istniejącego `talkman-icaros-direct-analyzer`):
   - Przy starcie wykonuje jednorazowo: mapowanie PE `windows-icaros-mapped.bin` + `windows-crt-mapped.bin`, odczyt DCC/NVM/FE9D, `IARCEngine::New (0x100b7964)`, `CARCEngine::Initialize (0x100b7c98)` z `ThreadPriority=1, InitializeDevice=1, InitializeShaders=1` (30 shaderów: 6 VS + 24 PS), `SetTuning (0x100b7e0c)` oraz **`HasPipe("Analyzer_Gpu", 1)` (`0x100b7f4c`)** (cache potoku).
   - Następnie w pętli przyjmuje zlecenia `struct arc_worker_job` + `SCM_RIGHTS` (`packet_fd`, `output_fd`, opcjonalny `lsc_fd`) przez dedykowane gniazdo `AF_UNIX SOCK_SEQPACKET` (`/data/vendor/camera/windows-arc-worker-<cam>.sock`, prawa `0600`, UID `camera`), wykonując dla każdego zdjęcia wyłącznie `BeginTask (0x100b8084) → Feed (0x100b899c) → ReserveOutput (0x100b9098) → FreeOutput (0x100b9390) → EndTask (0x100b972c)`.
   - Obsługuje pełny zestaw wejść F1b/F3/F8/E8 (`ARC_WFLAG_WIN_3A`, `ARC_WFLAG_ARC_INPUTS`, `isp_q8`, `sensor_temp`, 17×13 LSC `0x101e12c0`, bezpośredni zapis do memfd `ARC_WFLAG_DIRECT_FD`, metadane `.kurre` i telemetrię `RE16_ARC_TIME` z `warm=1`).
   - W tymczasowej kopii `win32_posix_private.h` podczas budowania `talkman-icaros-worker` dodano ponowne użycie zamkniętych slotów uchwytów (`win_objects[512]`), dzięki czemu stały worker nie wyczerpuje tablicy uchwytów po serii zdjęć (bez modyfikacji `camera-parity-20261113/gamma/`).
2. **Nadzorca cyklu życia i zasobów w `talkman-icarosd`** (`talkman_arc_worker_protocol.h`, `talkman_arc_worker_mgr.inc`, `talkman_arc_hal_lsc.inc`, `talkman_icarosd.c`, `talkman_arc_hal.cpp`, `QCamera3HWI.cpp`):
   - Przy `re16.arcworker=0` zachowana jest 100% dotychczasowa ścieżka (w tym `exec` do `talkman-icaros-stock`, gdy wszystkie propy `re16.*` wynoszą `0`).
   - `QCamera3HardwareInterface::openCamera()` i `closeCamera()` wysyłają 24-bajtowy datagram `ARC_LIFECYCLE_OPEN` / `ARC_LIFECYCLE_CLOSE` na istniejące gniazdo abstrakcyjne `talkman_arc_hal_lsc` (odrębny rozmiar 24 B i magic `0x43464C41`, bez kolizji z 48 B `arc_frame` i 3544/3552 B `talkman_arc_hal_lsc`).
   - **Pre-warm asynchroniczny:** `OPEN(cam)` uruchamia workera w tle bez blokowania pętli `poll()` (zapytania v3/v6/v8 działają równolegle). W pamięci utrzymywany jest **co najwyżej jeden** worker naraz — przełączenie `0 ↔ 1` najpierw zamyka poprzedniego workera (`reason=camera-switch`).
   - **Zwalnianie zasobów:** natychmiast po `CLOSE(cam)` (`reason=camera-close`), po **60 s bezczynności** bez otwartej kamery (`ARC_WORKER_IDLE_TIMEOUT_MS = 60000`), przy **niskiej pamięci** (`/proc/meminfo` `MemAvailable < 350 MiB` = `358400 kB`, `reason=low-memory`) oraz przy przekroczeniu przez workera **`VmRSS > 384 MiB`** (`393216 kB`, recykling po zdjęciu; twardy limit `RLIMIT_AS = 512 MiB`).
   - **Bezpieczny fallback:** każdy błąd połączenia, timeout (30 s) lub błąd zadania loguje `RE16_ARC_WORKER_FALLBACK` i automatycznie wykonuje zdjęcie na dotychczasowym zimnym workerze `talkman-icaros-direct-analyzer`.
3. **Podbicie taktowania CPU/GPU wyłącznie na czas zdjęcia + współpraca z `re16.camcpu`** (`init.talkman.camera.rc`, `talkman-icarosd.rc`, `sepolicy/{property.te,property_contexts,camera.te,vendor_init.te}`):
   - Nowy ulotny prop `vendor.camera.talkman.arcboost` (typ `vendor_talkman_camera_boost_prop`, `exact bool`).
   - Przed wysłaniem zadania do workera handler odczytuje `/sys/class/hwmon/hwmon2/device/msm_therm`: tylko gdy `re16.arcworker=1` **i** `msm_therm < 48000 m°C` (`48,0 °C`, pierwszy próg `SKIN-CLUSTER1` w `thermal-engine-talkman.conf`), ustawia `vendor.camera.talkman.arcboost=1`. Natychmiast po zakończeniu zadania (także przy błędzie/timeoucie), przy wyłączeniu `re16.arcworker` oraz w `onrestart` usługi `talkman-icarosd.rc` ustawiane jest `vendor.camera.talkman.arcboost=0`.
   - Akcje `init.talkman.camera.rc`:
     - `arcworker=1 && arcboost=1`: `cpu0/scaling_min_freq = 1248000`, `cpu4/scaling_min_freq = 1248000`, `kgsl-3d0/min_pwrlevel = 2` (Adreno 418 `450 MHz` wg `msm8992-gpu.dtsi`).
     - `arcboost=0` lub zmiana `arcworker=*`: powrót do `384000 / 384000 / 5` (`180 MHz`).
   - **Współpraca z `re16.camcpu`:** akcje `arcboost` **nie zmieniają** `/dev/cpuset/talkman-camera/cpus` (zostaje `0-2,4-5` podczas aktywnego strumienia przy `re16.camcpu=1` i `0-2` w spoczynku) i **nigdy nie podnoszą** `scaling_max_freq` ani `kgsl/max_pwrlevel`, dzięki czemu progi `thermal-engine-talkman.conf` (`SKIN-CLUSTER1` 48/52/56 °C, `SKIN-CLUSTER0` 52/56 °C, `SKIN-GPU` 52/56 °C) pozostają nienaruszone.

### A.3 Zgodność z Windows (1:1 vs NIE 1:1)
- **1:1 z Windows (wywołania silnika):** sekwencja `IARCEngine::New (0x100b7964)` → `Initialize (0x100b7c98)` z `ThreadPriority=1`, `InitializeDevice=1`, `InitializeShaders=1` (30 shaderów = `6 VS + 24 PS`) → `SetTuning (0x100b7e0c)` → `HasPipe("Analyzer_Gpu", 1)` (`0x100b7f4c`) i wielokrotne `BeginTask..EndTask` na jednym silniku aż do `Shutdown` przy zamknięciu kamery.
- **NIE 1:1 z Windows** (dopisane do `LUKI.md`):
  1. Osobny proces `talkman-icaros-worker` + EGL pbuffer / GLES 3.2 (zamiast współdzielonego `ID3D11Device` w procesie MFT lub usługi RPC `LCBarcSvc.dll`); 22 programy GL nadal linkują się przy 1. zdjęciu w sesji (potem 0 linkowań).
  2. Podbicie taktowania CPU/GPU przez `vendor.camera.talkman.arcboost` → `init.talkman.camera.rc` (`1248/1248 MHz`, GPU `450 MHz`) z progiem termicznym `48 °C` — mechanizm specyficzny dla Androida/MSM8992 (Windows nie podbija ręcznie zegarów z MFT/Icaros).
  3. Zabezpieczenia pamięciowe `MemAvailable < 350 MiB`, `VmRSS > 384 MiB`, `RLIMIT_AS = 512 MiB` oraz timeout bezczynności 60 s — własna polityka portu.

### A.4 Pomiary i analiza liczbowa: czas, pamięć, termika
- **Emulacja ARM32 (Unicorn + Mesa llvmpipe, `tests/test_persistent_worker_emu.py`, logi `logs/emu-persistent-{fa,a}.log`):**

| Scena (RAW) | Etap | Zimny start (jednorazowy `worker_init`) | Zdjęcie 1 (rozgrzany silnik) | Zdjęcie 2 (rozgrzany + cache GL) | Zdjęcie 3 | NV12 SHA-256 (vs F1b/F3/F8) | `private_live_bytes` po zdjęciu |
|---|---|---:|---:|---:|---:|---|---:|
| **Przód FA** `2592×1944` | czas / liczniki | **662,9–672,6 ms** (`pe` 264,7–292,5 + `calib` 9,4–9,6 + `init+HasPipe` 370,6–388,5; `compiles=30`) | `setup` **23,2 ms** (vs 301,8 ms F3!), `feed` 11 459 ms, `compiles=0`, `links=22` | `setup` 39,0 ms, `feed` **10 881 ms** (**−578 ms**), `compiles=0`, **`links=0`** | `setup` 31,1 ms, `feed` **10 821 ms**, `compiles=0`, **`links=0`** | **BIT-EXACT 3/3** `a5762e0bbbfeccc9` | `20 229 148 B` → `20 229 148 B` → `20 229 148 B` (**0 B dryfu**; wyjście `492 B`) |
| **Tył A** `5344×3744` | czas / liczniki | **718,0 ms** (`pe` 300,1 + `calib` 13,6 + `init+HasPipe` 404,2; `compiles=30`) | `setup` **30,1 ms** (vs 405,8 ms F3!), `feed` 17 862 ms, `compiles=0`, `links=22` | `setup` 55,6 ms, `feed` **17 266 ms** (**−596 ms**), `compiles=0`, **`links=0`** | — | **BIT-EXACT 2/2** `44361d0b4e963b16` | `22 068 722 B` → `22 068 722 B` (**0 B dryfu**; wyjście `492 B`) |

- **Szacunek na MSM8992 (Adreno 418):** usunięcie zimnego startu PE+EGL+30 shaderów (`0,5–0,9 s` wg `speed2/Natural.log`) + oszczędność `setup` (`~0,35 s` przez cache `HasPipe`) + usunięcie 22 linkowań od 2. zdjęcia daje **~0,85–1,25 s** oszczędności na zdjęcie (bez uwzględnienia przyspieszenia `feed` z podłogi `1248 MHz` A53/A57 + `450 MHz` GPU podczas obróbki; realny zysk na sprzęcie do zmierzenia w teście odłożonym).
- **Pamięć (liczbowo):**
  - Sterta PE Icaros w spoczynku po `HasPipe("Analyzer_Gpu", 1)`: **6,0 MiB** (przód) / **7,3 MiB** (tył); po 1. zdjęciu stabilnie **19,3 MiB** (przód) / **21,0 MiB** (tył), **0 B dryfu** między kolejnymi zdjęciami.
  - Szacowany całkowity `VmRSS` procesu z kontekstem EGL/Adreno + teksturami roboczymi: ~90–160 MiB w spoczynku, szczyt podczas `Feed` 20 MP ~260–335 MiB (wg `DOWODY.md`).
  - Twarde progi ochronne: `RLIMIT_AS = 512 MiB`, recykling po zdjęciu powyżej `VmRSS = 384 MiB`, odmowa/zwolnienie poniżej `MemAvailable = 350 MiB`, maks. 1 aktywny worker (przełączenie kamer zwalnia poprzedni), zwolnienie natychmiastowe na `closeCamera()` lub po 60 s bezczynności.
- **Termika (liczbowo):**
  - W spoczynku (otwarty podgląd, między zdjęciami): brak obciążenia CPU/GPU (worker śpi w `poll()`), zegary na domyślnej podłodze `384/384 MHz` i GPU `180 MHz` — **0 dodatkowego narzutu termicznego** poza samym podglądem.
  - Podczas zdjęcia (~3–5 s): podłoga `1248 MHz` A53/A57 i `450 MHz` GPU mieści się poniżej/na poziomie progu 52 °C (`SKIN-CLUSTER1=1344 MHz`, `SKIN-CLUSTER0=1248 MHz`, `SKIN-GPU=450 MHz`), a powyżej **`msm_therm >= 48,0 °C`** podbicie jest automatycznie pomijane (`boost=0`), więc nie pogłębia throttlingu raportowanego w E4 (`49,5 °C`).

---

## B. ZSL w HAL3 (pkt 25, A1)

### B.1 Dowód z Windows 10 Mobile (`N4-pomoc-F10/DOWODY.md`)
- **Rozmiar bufora historii:** `qccamavs:0x004ab57c` (`GetExtendedPhotoMode`) ogłasza twardo **`MaxHistoryFrames = 8`** (`param_4[9] = 8`), walidowane w `0x004ab66c` (`SetExtendedPhotoMode`); w `qccamisp:0x00418b4c` pierścień LUT ma twardy limit `min(12, queue_len)`.
- **Format w Windows vs nasz HAL3:** w Windows `LumiaDeviceMFT:0x1002912c` (`MapMediaType`) dla zwykłego PhotoSequence/ZSL ustawia `UseRawInput = 0` (YUV/NV12) i wyłącza Multipass, a `qccamisp:0x0040dcb8` jawnie blokuje ring RDI/RAW (`"VFE Mgr does not maintain the rdi/raw output buffers"`). W naszym porcie binarny `mm-camera-daemon` odrzuca offline CPP reprocess (`0x10001`), natomiast mamy działający wewnętrzny kanał `QCamera3RawDumpChannel` (`CAM_STREAM_TYPE_RAW`) i tor ARC/Icaros + HW JPEG — stąd nasz pierścień historii przechowuje **spakowane klatki RAW (`MIPI10` tył `5344×3744`, opcjonalnie `DPCM10_8` przód `2592×1944`)** (oznaczone **NIE 1:1 z Windows**).
- **Czas naciśnięcia migawki i dobór klatki:** `KSPROPERTY_CAMERACONTROL_EXTENDED_PHOTOTRIGGERTIME` (`qccamavs:0x004abf44`) w jednostkach **100 ns** (gdy 0, sterownik w `0x004a8d14` pobiera aktualny czas `0x0042c364`). `qccamisp:0x0046aa44` wyznacza `target_100ns = capture_100ns − nShutterLagCompMS × 10000`, po czym `qccamisp:0x0040cb70` (`ZslFindNearestFrame`) wybiera klatkę minimalizującą `|ts − target|` (w remisie wygrywa późniejsza, przy `diff == 0` natychmiastowy koniec). Domyślny `nShutterLagCompMS = 0` w `TriggerPreCapture` (`qccamavs:0x004a8ca4`).
- **Historia metadanych:** `qccamcore:0x00425794/0x00425908/0x00425aa0` (`CCameraMetadata` deque) paruje wybraną klatkę historyczną z jej właściwymi metadanymi 3A.

### B.2 Implementacja (prop `persist.vendor.camera.talkman.re16.zsl`, domyślnie `0`)
1. **Rdzeń polityki i algorytmu (`HAL3/talkman_zsl.h`):**
   - `TALKMAN_ZSL_MAX_HISTORY_FRAMES = 8` (1:1 z `0x004ab57c`), `TALKMAN_ZSL_META_SLOTS = 16`, `TALKMAN_ZSL_DEFAULT_LAG_MS = 0` (opcjonalne strojenie `persist.vendor.camera.talkman.re16.zsllagms` w zakresie `0..500 ms`), limit wieku klatki `500 ms`, straż pamięci `MemAvailable >= 350 MiB`.
   - `talkman_zsl_target_100ns()` i `talkman_zsl_find_nearest_100ns()` — **dokładny port 1:1** `qccamisp:0x0046aa44` + `0x0040cb70` (zweryfikowany na 120/120 wektorach przeciw oryginalnej binarce ARM w Unicorn).
   - **Źródło czasu naciśnięcia migawki (`talkman_zsl_pick_trigger_ns`, priorytet):**
     1. Nowy vendor tag `QCAMERA3_LUMIA_ZSL_TRIGGER_TIME` (`org.lineageos.lumia.camera.zslTriggerTime`, `TYPE_INT64`, ns `CLOCK_MONOTONIC`, zarejestrowany w `QCamera3VendorTags.{h,cpp}`) → `trigger_src=vendor-tag` (odpowiednik `PHOTOTRIGGERTIME` `0x004abf44`).
     2. `ANDROID_SENSOR_TIMESTAMP` w żądaniu `CaptureRequest` (jeśli > 0) → `trigger_src=sensor-ts`.
     3. `clock_gettime(CLOCK_MONOTONIC)` przy wejściu żądania BLOB do `QCamera3HardwareInterface::processCaptureRequest()` → `trigger_src=capture-clock` (odpowiednik fallbacku `0x004a8d14 → 0x0042c364`, działa natychmiast z niezmodyfikowanym APK `9662-e8`/`9663-n3`!).
2. **Pierścień historii w HAL3 (`talkman_arc_hal.{h,cpp}`, `QCamera3HWI.{h,cpp}`, `QCamera3Channel.cpp`, `QCamera3PostProc.cpp`):**
   - Przy `re16.zsl=0`: zero narzutu, zero zmian w zachowaniu HAL3.
   - Przy `re16.zsl=1` (tył) lub `=2` (tył + przód): `configureStreams()` alokuje 6 buforów VFE RDI na `mRawDumpChannel`, `processCaptureRequest()` włącza `mRawDumpChannel` w strumieniu podglądu (dla sesji bez wideo i bez jawnego RAW16), `QCamera3RawDumpChannel::streamCbRoutine()` zapisuje **spakowane** klatki RAW (`MIPI10` ~23,85 MiB/klatkę → ~190,8 MiB dla 8 klatek zamiast ~305 MiB dla RAW16, i **bez rozpakowywania MIPI10→RAW16 na podglądzie**!) z dokładnym znacznikiem SOF (`frame->ts`), a `handleMetadataWithLock()` zapisuje równolegle `(driverFrame, sofTs, exposureNs, iso, flashFired)` w 16-slotowym ringu metadanych.
   - Przy zdjęciu BLOB `talkmanArcApply()` wywołuje `trySelectZslLocked()`: dobiera klatkę przez `talkman_zsl_find_nearest_100ns()`, paruje ją z **jej własnymi** historycznymi metadanymi 3A (`|meta_ts − raw_ts| < 20 ms`), rozpakowuje **tylko tę jedną wybraną klatkę** tym samym dekoderem `unpackRawToPacketMemfd()` (`talkman_mipi10_group` / `talkman_dpcm8_line`) co tor bez ZSL, i podaje identyczny 56-bajtowy pakiet RAW16 do `talkman-icarosd` (ARC/Icaros → NV12 → `resample()` → HW JPEG).
   - Przy wykluczeniu lub braku dopasowanej klatki/metadanych: log `RE16_ZSL_SKIP reason=...` i bezstratny powrót do bieżącej klatki RAW (rozpakowanej na żądanie z bieżącego `snapTs`).

### B.3 Kiedy ZSL jest wyłączany (reguły i dowód zgodności)

| Warunek | Zachowanie ZSL | 1:1 z Windows? | Dowód / uzasadnienie |
|---|---|---|---|
| **Lampa** (`FLASH_MODE` SINGLE/TORCH, `AE_MODE` ALWAYS_FLASH/REDEYE, lub `flashFired`) | **WYŁĄCZONY** (`reason=flash`) | **1:1 z Windows** | `qccamavs:0x004a98f0` (`StartStillAfterFlashCompleted`), `0x0042435c` — błysk wymaga preflashu i nowej ekspozycji z impulsem LED. |
| **Tryby ręczne** (`CONTROL_MODE_OFF` lub `AE_MODE_OFF`) | **WYŁĄCZONY** (`reason=manual`) | **1:1 (intencja)** | `qccamavs:0x004ab66c` — bracketing / ręczna ekspozycja wymusza Multipass i świeże nastawy sensora. |
| **DNG / jawny strumień RAW** (`HAL_PIXEL_FORMAT_RAW16/10/OPAQUE` w żądaniu) | **WYŁĄCZONY** (`reason=dng-raw`) | **1:1 z Windows** | `LumiaDeviceMFT:0x1002912c` (`UseRawInput=1`), `qccamisp:0x0040dcb8` brak ringu RDI/RAW; ponadto Android wymaga zgodnego timestampu pary RAW16 + JPEG. |
| **Wideo** (`m_bIsVideo`) | **WYŁĄCZONY** (`reason=video`) | **1:1 z Windows** | `LumiaDeviceMFT:0x10008580` (`IsVideoMode`), `QCamera3HWI.cpp:1226` (`invalid configuration ZSL&Video`). |
| **AE-lock** (`ANDROID_CONTROL_AE_LOCK_ON`) | **WYŁĄCZONY** (`reason=ae-lock`) | **NIE 1:1 z Windows** | Brak jawnego wykluczenia AE-lock w zdekompilowanym `qccamavs`; konserwatywnie wyłączone, aby nie podać starszej klatki sprzed zatrzaśnięcia ekspozycji/EV. |
| **Przód (`camera=1`)** | **WYŁĄCZONY przy `re16.zsl=1`** (`reason=front`), opcjonalnie włączany przez **`re16.zsl=2`** | **NIE 1:1 z Windows** | W Windows `GetExtendedPhotoMode` wspiera `MaxHistoryFrames=8` na obu kamerach, ale u nas `re16.frontstill` podnosi limit czasu ekspozycji stilla przodu do 133/200 ms vs 66 ms w podglądzie — stąd domyślne ograniczenie `zsl=1` do tyłu. |
| **Zoom cyfrowy (`!fullFieldOfView`)** | **WYŁĄCZONY** (`reason=zoom`) | **NIE 1:1 z Windows** | Zgodne z istniejącą bramką pełnego FOV w `talkmanArcApply`. |
| **Niska pamięć / stara klatka / brak metadanych 3A** | **WYŁĄCZONY** (`low-memory` / `no-history` / `no-meta`) | **NIE 1:1 z Windows** | Straż `MemAvailable < 350 MiB`, tolerancja wieku `<= 500 ms` i zakaz łączenia pikseli klatki A z metadanymi klatki B. |

### B.4 Wyniki testów ZSL (Unicorn Path A + porównanie pikseli 20 MP)
- **Test hosta ASan/UBSan (`tests/test_zsl_core.c`):** `PASS_N5_ZSL_CORE lag=0/50/100/200ms exclusions=8/8 mipi10=bit-exact`.
- **Unicorn Path A (`tests/test_zsl_unicorn_and_pixels.py` część 1):** oryginalny kod ARM `qccamisp8992.sys:0x0040cb70` (`sha256=797e94a98bed0376`) vs skompilowany `talkman_zsl.h` — **120/120 wektorów 1:1 identycznych**, w tym na 8-klatkowym ringu 30 fps (`trigger_ns = 1 233 333 100`):
  - `lag =   0 ms` → `target_100ns = 12333331` → `idx = 7` (`diff = 0,0 µs`), Windows ARM = `7`
  - `lag =  50 ms` → `target_100ns = 11833331` → `idx = 5` (`diff = 16666,6 µs`), Windows ARM = `5`
  - `lag = 100 ms` → `target_100ns = 11333331` → `idx = 4` (`diff = 0,1 µs`), Windows ARM = `4`
  - `lag = 200 ms` → `target_100ns = 10333331` → `idx = 1` (`diff = 0,2 µs`), Windows ARM = `1`
- **Porównanie pikseli NV12 i JPEG 20 MP (`tests/test_zsl_unicorn_and_pixels.py` część 2):** prawdziwy RAW tyłu `A` (`5344×3744`) spakowany do MIPI10, umieszczony na pozycji `4` (`trigger − 100 ms`) w 8-klatkowym ringu ZSL, wybrany z `lag=100 ms`, rozpakowany przez `talkman_mipi10_group` i wyrenderowany przez `talkman-icaros-worker` (Unicorn + Mesa) → JPEG q95:
  - Pakiet RAW16 (`40 015 928 B`): **BIT-EXACT** z torem bez ZSL.
  - NV12 (`30 011 904 B`): ZSL `44361d0b4e963b16` == bez ZSL `44361d0b4e963b16` (**`max_err = 0`**).
  - JPEG q95: ZSL `e6420d0e6e9a80a2` == bez ZSL `e6420d0e6e9a80a2` (**`changed_px = 0`, `MAE = 0,0000`, `max_err = 0`**).
- **Pamięć i termika ZSL (liczbowo):** 8 spakowanych klatek `MIPI10` tyłu = `8 × 23,85 MiB = 190,8 MiB` (zwalniane natychmiast przy `closeCamera()`, zmianie strumieni lub `MemAvailable < 350 MiB`); utrzymanie pełnego strumienia RDI podczas podglądu wymusza tryb pełnej rozdzielczości sensora podczas `re16.zsl=1` (wyższy pobór mocy i ciepło na VFE/sensorze — dlatego domyślnie `0`, wymaga pomiaru FPS i `msm_therm` w teście odłożonym).

---

## C. Build, moduły i sumy SHA-256

Build Androida wykonany wyłącznie pod blokadą `flock $WORK/.android-build.lock` (`N5-worker-zsl/build.sh`, log `logs/build-android.log`): **`#### build completed successfully (32 seconds) ####`**, w tym `sepolicy_neverallows` PASS oraz `host_init_verifier` PASS. Pełne sumy w [modules.sha256](modules.sha256) (`sha256sum -c` = 8/8 OK).

| Moduł w `out/target/product/talkman/` | SHA-256 (16 zn.) | Rola w N5 |
|---|---|---|
| `vendor/bin/talkman-icaros-worker` | `24a467b1ff5edcf9` *(N5b; przed: `af72d25726d7d16c`)* | Nowy stały worker ARC ARM32 (`InitShaders=1`, `HasPipe("Analyzer_Gpu", 1)`) |
| `vendor/bin/talkman-icarosd` | `d6c2c6ae8fccc6d4` *(N5b; przed: `2c44520eade020b5`)* | Nadzorca stałego workera, cykl życia, limity RAM/termiki, fallback |
| `vendor/etc/init/talkman-icarosd.rc` | `30a697ea1969648b` *(N5b; przed: `e2df93db74bbfa05`)* | `onrestart setprop vendor.camera.talkman.arcboost 0` |
| `vendor/lib/hw/camera.msm8992.so` | `d1d3f195920a5695` *(N5b; przed: `f8dc9db6b10a4662`)* | ZSL ring (`MaxHistoryFrames=8`), `ZslFindNearestFrame`, tag `zslTriggerTime`, lifecycle ARC |
| `vendor/etc/init/hw/init.talkman.camera.rc` | `51ac17f19700c0de` *(N5b; przed: `3c2baeda76002e4b`)* | Przejściowa podłoga CPU/GPU na `arcboost=1`, współpraca z `re16.camcpu` |
| `vendor/etc/selinux/vendor_property_contexts` | `95a0eb4d294ad231` | Wpis `vendor.camera.talkman.arcboost` (`vendor_talkman_camera_boost_prop`) |
| `vendor/etc/selinux/vendor_sepolicy.cil` | `27f0a00b68f3153e` *(N5b; przed: `bb72621ecb683123`)* | Reguły `arcboost`, `sysfs_hwmon` dla `camera`, `cpufreq`/`kgsl` dla `vendor_init` |
| `vendor/etc/selinux/precompiled_sepolicy` | `ac99e067b45fb5ec` *(N5b; przed: `a99e23fd8a0ff183`)* | Skompilowana polityka SELinux (`sepolicy_neverallows` PASS) |

---

## D. Kontrole `N5/run-checks.sh` i regresje (18 etapów)

- **`N5/run-checks.sh` (`logs/run-checks.log`):** **`ALL N5 CHECKS PASSED` (`rc=0`, 9/9)**:
  1. `modules.sha256` 8/8 + nagłówki ELF ARM32,
  2. obecność propów, tagu `zslTriggerTime` i znaczników logów w binariach/init/sepolicy,
  3. nienaruszone SHA `talkman-icaros-direct-analyzer` (`100803b4a73a0792`),
  4. `test_worker_policy` (ASan/UBSan) PASS,
  5. `test_zsl_core` (ASan/UBSan) PASS,
  6. `test_daemon_e2e.py` (7/7: OPEN pre-warm, 2 zdjęcia + boost 0→1→0, próg termiczny 49,5 °C pomija boost, przełączenie kamer 0→1, CLOSE teardown, fallback po błędzie workera) PASS,
  7. `host_init_verifier` (`init.talkman.camera.rc` + `talkman-icarosd.rc`) PASS,
  8. `test_persistent_worker_emu.py fa` (3 zdjęcia FA na jednym silniku, 30 shaderów raz, 0 kompilacji/0 linkowań od 2. zdjęcia, bit-exact NV12, 0 B dryfu) PASS,
  9. `test_zsl_unicorn_and_pixels.py` (120/120 Unicorn `0x0040cb70` + 20 MP ZSL vs bez ZSL NV12/JPEG bit-exact) PASS.
- **Regresje (`logs/regress-summary.txt`, `logs/reg-*.log`) — ZERO regresji funkcjonalnych:**
  - **`rc=0` (pełny PASS):** `codex-p2` (79 PASS), `neon-p3` (96 PASS), `front-colour-start` (10 PASS), `F1-scena1217`, `F1b-front-turkus`, `E5-la40-color`, `N3` (12/12 + JUnit 167/167).
  - **`rc=1` wyłącznie na archiwalnych SHA / porównaniu starego sepolicy / już scalonych łatkach:**
    - `F2`: wszystkie testy funkcjonalne (`camcpu`, `host_init_verifier`, `C1`, `I2`) **PASS**; `rc=1` wyłącznie na porównaniu `vendor_sepolicy.cil` z archiwum F2.
    - `F3`, `F5`, `F6`, `F7`, `F8`, `N2`: wszystkie testy funkcjonalne **PASS** (w tym F8: `talkman-icaros-direct-analyzer: OK`, B2/B4/F1b/F3/OIS/red-eye PASS); `rc=1` wyłącznie na historycznych SHA modułów przebudowanych w późniejszych etapach (`camera.msm8992.so`, `talkman-icarosd`, itd.).
    - `F4`: wszystkie testy Clarity/BPC44 (w tym Unicorn+Mesa A/FA) **PASS**; `rc=1` wyłącznie na porównaniu `vendor_sepolicy.cil` z archiwum F4.
    - `F9`, `N1`: testy funkcjonalne **PASS**; `rc=1` wyłącznie na `patch --dry-run` łatek już scalonych w F8.
    - `E8`: **host build rzeczywistego `talkman_icarosd.c` + `talkman_hwjpeg.c`, core ASan/UBSan (2M mutacji), lock, JUnit 167/167 — PASS**; `rc=1` wyłącznie na archiwalnych SHA `talkman-icarosd`/sepolicy/HAL oraz przedistniejącym wywołaniu E7.

---

## E. Oczekiwane logi i procedura testu na telefonie (odłożona → `KOLEJKA-1do1.md`)

1. **Test kontrolny (oba propy = `0`):** po wgraniu 8 modułów z `N5/modules.sha256` i restarcie usług (`cameraserver`, `talkman-icarosd`, `mm-qcamera-daemon`) sprawdzić brak `RE16_ARC_WORKER_*` i `RE16_ZSL_*`, działanie `talkman-icaros-stock` / `direct-analyzer` bez regresji i 0 nowych AVC.
2. **Test A — stały worker ARC + boost (`re16.arcworker=1`, `re16.arcdiag=1`, `re16.arcdirect=1`, `re16.zsl=0`):**
   - Scena A i B (`SCENA-TESTOWA.md`), tył i przód, seria 5 kolejnych zdjęć + przełączenie kamer tył↔przód + zamknięcie aparatu.
   - Oczekiwane logi: `RE16_ARC_WORKER_LIFECYCLE event=open`, `RE16_ARC_WORKER_SPAWN`, `RE16_ARC_WORKER_READY ... compiles=30`, `RE16_ARC_WORKER_WARM`, na zdjęciu 1 `RE16_ARC_WORKER_JOB ... job=1 compiles=0 links=22 boost=1`, na zdjęciach 2–5 `compiles=0 links=0`, po przełączeniu `RE16_ARC_WORKER_STOP reason=camera-switch`, po zamknięciu `reason=camera-close`.
   - Zmierzyć: `worker_ms`, `RE16_ARC_TIME`, `scaling_min_freq` / `kgsl-3d0/min_pwrlevel` w trakcie i po zdjęciu (powrót `384000/384000/5`), `dumpsys meminfo`, `msm_therm` (potwierdzić `boost=0` przy `>= 48 °C`), brak AVC, współpracę z `re16.camcpu=1` (`/dev/cpuset/talkman-camera/cpus` = `0-2,4-5` w strumieniu, `0-2` po zamknięciu).
3. **Test B — ZSL (`re16.zsl=1`, `re16.zsllagms=0/50/100/200`, opcjonalnie `re16.zsl=2` dla przodu):**
   - Scena z ruchem (stoper na ekranie) + scena statyczna A/B; porównać `re16.zsl=0` vs `1` przy `lag=0/50/100/200 ms`, a także sprawdzić wykluczenia: lampa ON/AUTO-flash (`reason=flash`), tryb ręczny (`reason=manual`), AE-lock (`reason=ae-lock`), DNG/RAW16 (`reason=dng-raw`), zoom 2× (`reason=zoom`), przód przy `zsl=1` (`reason=front`), wideo (`reason=video`).
   - Oczekiwane logi: `RE16_ZSL_SELECTED ... trigger_src=capture-clock|vendor-tag lag_ms=... picked_idx=... hist_count=8` oraz `ARC_APPLIED ... zsl=1`; dla sceny statycznej porównać JPEG/NV12 z `zsl=0` oraz zmierzyć FPS podglądu, `VmRSS` `cameraserver` i `msm_therm`.

---

## STAN ETAPU: zakończony offline

- Zrealizowano w pełni offline oba zadania: A (`persist.vendor.camera.talkman.re16.arcworker`, domyślnie `0`) oraz B (`persist.vendor.camera.talkman.re16.zsl`, domyślnie `0`, plus opcjonalny `re16.zsllagms` domyślnie `0` i vendor tag `zslTriggerTime`).
- Zbudowano 8 modułów ARM32/init/sepolicy (`build.sh` przez `flock .android-build.lock`, `sepolicy_neverallows` PASS, `host_init_verifier` PASS), zweryfikowano `N5/run-checks.sh` (9/9 PASS), emulację zimny vs rozgrzany worker (FA 3 zdjęcia, A 2 zdjęcia — bit-exact NV12, 0 B dryfu), Unicorn Path A `qccamisp:0x0040cb70` (120/120 wektorów, lag 0/50/100/200 ms) oraz porównanie pikseli NV12/JPEG ZSL vs bez ZSL (0 różnic).
- Wykonano 18 regresji (`COMMON` + `F1`–`F9` + `F1b` + `E5` + `E8` + `N1`–`N3`) bez regresji funkcjonalnych.
- Zaktualizowano `rear-fix/neon-p3/LUKI.md`, `KOLEJKA-1do1.md` („Testy odłożone” + harmonogram) i zwolniono wszystkie blokady N5 w `rear-fix/LOCKS.md`.
- Bez ADB, telefonu, flashowania, instalacji, commitów, zmian `kernel/**` ani `F10-architektura-plan/**`.

---

## N5b – poprawki po przeglądzie (19.12.2026)

Status w toku — weryfikacja wszystkich 10 ustaleń przeglądu Opus/reviewer i wdrażanie poprawek offline.

### Krok 1 (zakończony): blokady, kopie `orig/`, init/rc, `Android.mk`, SELinux (#1, #2, #10)
- Zablokowano edytowane pliki w `rear-fix/LOCKS.md` (wykonawca: Neon, etap: N5b) i skopiowano 9 nowo edytowanych plików sepolicy do `N5-worker-zsl/orig/`.
- **#1 (zero-impact init/rc):** usunięto bezwarunkowe `onrestart setprop vendor.camera.talkman.arcboost 0` z `talkman-icarosd.rc`; w `init.talkman.camera.rc` wszystkie akcje zapisu `scaling_min_freq` / `min_pwrlevel` zostały obramowane warunkami `arcworker=1 && arcboost=1`, `arcworker=1 && arcboost=0`, jednorazowego przejścia `arcworker=0 && arcboost=1` oraz crash-recovery `arcboost=1 && init.svc.talkman-icarosd=restarting|stopped`. Przy `arcworker=0` (gdy `arcboost` nigdy nie było `1`) żaden trigger init nie odpala (0 zapisów sysfs i propów; powerhint HAL nienaruszony).
- **#2 (SELinux `/proc/meminfo`):** dodano `allow camera proc_meminfo:file r_file_perms;` w `camera.te` oraz `allow hal_camera proc_meminfo:file r_file_perms;` i `allow cameraserver proc_meminfo:file r_file_perms;` w `hal_camera.te` (HAL3 działa w passthrough `cameraserver` oraz `hal_camera`).
- **#10 (`Android.mk` + zawężenie SELinux):** owinięto `talkman-icaros-worker` w `ifneq ($(wildcard $(LOCAL_PATH)/rom/talkman-icaros-worker),)` (jak `temp-gpu`); usunięto `allow camera sysfs_hwmon` z `camera.te` (czujnik `msm_therm` z `adc.dtsi` `pm8994_adc_tm` jest dostępny przez `/sys/class/thermal` = `sysfs_thermal`, już dozwolony w `domain.te`); wydzielono wąskie typy `sysfs_cpu_scaling_min_freq` (`cpu0/cpu4 scaling_min_freq`) i `sysfs_kgsl_min_pwrlevel` (`kgsl-3d0/min_pwrlevel`) w `file.te` + `genfs_contexts`, zawężając `vendor_init.te` wyłącznie do tych plików przy zachowaniu uprawnień `domain`, `hal_power_default`, `init`, `init-power-sh`, `perfd` i `thermal-engine`.

### Krok 2 (zakończony): poprawki workera ARC i nadzorcy w `talkman-icarosd` (#1–#5, #8, #9)
- **`talkman_arc_worker_protocol.h`:** fail-closed w `arc_worker_should_boost()` (`!thermal_known` → `0`) i `arc_worker_mem_allow_keep()` (`!avail_known` → `0`), rozszerzono `arc_parse_thermal_mc()` o format `qpnp-vadc` (`"Result:<val> Raw:<hex>"` — zidentyfikowany w `drivers/hwmon/qpnp-adc-voltage.c:2137`), dodano `arc_worker_lease_active()` (`ARC_WORKER_LEASE_TIMEOUT_MS = 180000 ms` = 3 min), dodano zdarzenia `ARC_LIFECYCLE_BOOST_ACQ`/`ARC_LIFECYCLE_BOOST_REL` oraz rodzicielski automat stanu `arc_boost_state` (licznik referencji + termin `ARC_WORKER_BOOST_TIMEOUT_MS = 45000 ms`).
- **`talkman_arc_hal_lsc.inc`:** przekazywanie `SCM_CREDENTIALS` (`pid`, `uid`) do `hal_lifecycle_cb` oraz wywołanie `hal_activity_cb(camera)` przy klatkach `arc_frame` / `talkman_arc_hal_lsc` (odświeżanie lease).
- **`talkman_arc_worker_mgr.inc` + `talkman_icarosd.c`:**
  - **#1:** `wmgr_startup_reset_boost()` i `wmgr_set_boost_prop()` nie zapisują `vendor.camera.talkman.arcboost`, gdy `re16.arcworker=0` (chyba że odzyskują po zastanym `arcboost=1`).
  - **#2:** `read_memavailable_kb()` fail-closed (`meminfo-unreadable` z `errno` w logach w `wmgr_ensure`, `wmgr_tick` i `run_persistent_analyzer`).
  - **#3:** `discover_msm_therm_path()` szuka `msm_therm` po nazwie: najpierw `/sys/class/thermal/thermal_zone*/type == "msm_therm"` → `temp` (zgodnie z `adc.dtsi` `pm8994_adc_tm` i `thermal-engine`), z fallbackiem na `/sys/class/hwmon/hwmon*/{device/msm_therm,msm_therm,name}` bez sztywnego indeksu `hwmon2`; błąd odczytu = brak podbicia.
  - **#4:** zastąpiono `open_cameras[]` przez `camera_lease_ms[]` (3 min, odświeżany przez `OPEN`/`WARM`/`BOOST_ACQ`/`arc_frame`/`hal_lsc`, wygasany w `wmgr_tick` z logiem `RE16_ARC_WORKER_LEASE_EXPIRED`).
  - **#5:** właścicielem `arcboost` jest wyłącznie rodzic (`talkman-icarosd`) z refcountem per `cred.pid` handlera, terminem 45 s oraz natychmiastowym zwolnieniem po `waitpid()` nawet przy `SIGKILL` handlera; równoległe handlery nie kasują sobie podbicia.
  - **#9:** usunięto `signal(SIGCHLD, SIG_IGN)`; dodano self-pipe `SIGCHLD` + `waitpid(-1, ..., WNOHANG)` (kompatybilne z jądrem Linux 3.10 bez `pidfd`), synchroniczne czekanie na wyjście starego workera przed startem nowego na `camera-switch` oraz eskalację `SIGTERM` → `SIGKILL` po `1500 ms`.
- **`talkman_icaros_worker.c` (#8):** usunięto `setrlimit(RLIMIT_AS, 512 MiB)` (przestrzeń adresowa Adreno/EGL + 40 MB RAW16 + 30 MB NV12 mogła ją przekraczać); zachowano kontrolę fizycznego `VmRSS <= 384 MiB` + fail-closed `MemAvailable >= 350 MiB`.

### Krok 3 (zakończony — przejęte przez Sonnet-agy, 19.12 16:25): poprawki HAL3 ZSL (#2, #6, #7)
Poprzedni wykonawca (Neon) przerwany limitem w trakcie; stan plików zweryfikowany przez Sonnet-agy (diff vs `orig/`, kompilacja) — kod kroku 3 był już w drzewie i jest kompletny:
- **#2 (HAL):** `zslMemAvailableOk()` w `talkman_arc_hal.cpp` — fail-closed (błąd `open/read/parse` → `false`, `errno` w logu `RE16_ZSL_MEM_DROP … reason=meminfo-unreadable` / `RE16_ZSL_SKIP … reason=low-memory mem_err=`), przy odmowie historia ZSL jest czyszczona (`dropZslLocked`), a `talkmanArcApply` wraca do ścieżki bez ZSL.
- **#6 (parowanie metadanych):** `talkman_zsl_match_meta()` (talkman_zsl.h): 1) dokładnie po `frame_idx` (`vb.sequence` == `metadata_buf->bufs[0]->frame_idx`, z szerokim oknem sanity), 2) zapas: `bufTs ≈ metaTs + exposureNs + rollingShutterSkewNs` (±20 ms), 3) zapas bezpośredni `|metaTs − bufTs| < 20 ms`. Uzasadnienie: `CAM_INTF_META_SENSOR_TIMESTAMP` to początek ekspozycji, a `buf->ts` to koniec odczytu VFE — różnica = ekspozycja + skew + ≈3 ms, więc samo porównanie z tolerancją 20 ms dawałoby „no-meta” przy ekspozycjach > ~17 ms (przegląd miał rację). `RecordMeta` zapisuje teraz `frame_idx`, `exposure`, `skew`; log `RE16_ZSL_SELECTED … meta_match=frame-idx|ts-comp|ts-direct`.
- **#7 (prealokacja):** 8 slotów ZSL (`gZslRaw[8].packed/capacity`) jest używanych ponownie: bufor jest odłączany pod `gLock`, `memcpy` bez blokady, ponowne wpięcie z kontrolą `gZslEpoch` (zwolnienie przy close/rekonfiguracji/low-memory = `dropZslLocked`); `malloc` tylko przy pierwszym użyciu slotu lub zmianie rozmiaru; wybrany bufor wraca do puli (`recycleZslBuffer`). Brak `malloc/free` per klatka w stanie ustalonym.

### Krok 4 (zakończony — Sonnet-agy): build (flock) i nowe testy
- `build-persistent-worker.sh` → `talkman-icaros-worker` 378696 B, `24a467b1ff5edcf9`; `build.sh` (flock, `m -j12 camera.msm8992 talkman-icarosd talkman-icaros-worker init.talkman.camera.rc vendor_property_contexts vendor_sepolicy.cil precompiled_sepolicy sepolicy_neverallows`) → „build completed successfully”, log `logs/build-android-n5b.log`. CIL zawiera: `allow camera/hal_camera/cameraserver proc_meminfo (file (… read open …))`, brak `allow camera sysfs_hwmon`, osobne typy `sysfs_cpu_scaling_min_freq` / `sysfs_kgsl_min_pwrlevel` w `vendor_init`.
- Testy zaktualizowane (stare asercje „fail-open” odwrócone): `tests/test_worker_policy.c` (+ fail-closed termika/pamięci, format qpnp-vadc, lease 3 min, refcount boost 0→1/1→0, deadline 45 s po SIGKILL handlera, reset przy arcworker 1→0, pełna tablica holderów), `tests/test_zsl_core.c` (+ fail-closed pamięci, parowanie `frame_idx` przy ekspozycji 400 ms, fallbacki), `tests/test_daemon_e2e.py` (czujnik po nazwie `thermal_zone*/type=msm_therm`, [3b] czujnik nieczytelny → brak podbicia, [5b] `/proc/meminfo` nieczytelny/niski → brak workera i zimna ścieżka, [8] arcworker=0 → zero zapisów propów, brak workera), nowy `tests/test_zero_impact_static.py` (rc/daemon/HAL: zero zapisów sysfs/propów przy arcworker=0, zsl=0). `run-checks.sh` rozszerzony do 11 kroków (m.in. [2b] SELinux CIL, [7b] test statyczny, brak `onrestart arcboost`). `modules.sha256` zaktualizowane.

### Krok 5 (zakończony — Sonnet-agy): uzasadnienie punktów przeglądu, weryfikacja i regresje
Zgodność z ustaleniami przeglądu (wszystkie zweryfikowane w kodzie, żadnego nie odrzucono):

| # | Stan | Dowód / uwagi |
|---|---|---|
| 1 | naprawione | rc: akcje zapisu sysfs tylko `arcworker=1 && arcboost=0|1`, `arcboost=1 && init.svc.talkman-icarosd=restarting|stopped` oraz jednorazowe `arcworker=0 && arcboost=1`; brak `onrestart`; `set_arc_boost(0)` zastąpione bramkowanym `wmgr_startup_reset_boost()`. Dowód: `tests/test_zero_impact_static.py` (PASS) + e2e [8] (arcworker=0 → 0 zapisów propów, brak workera, w ogóle brak nasłuchu lifecycle). Zapis `arcboost` bez arcworker=1 tylko jako odzysk po zastałym `arcboost=1`. |
| 2 | naprawione | SELinux `camera`, `hal_camera`, `cameraserver` → `proc_meminfo:file r_file_perms` (CIL: `*_32_0` potwierdzone w `run-checks` [2b]); `read_memavailable_kb` / `zslMemAvailableOk` fail-closed + log z `errno`. Testy: `test_worker_policy`, `test_zsl_core`, e2e [5b]. |
| 3 | naprawione | `msm_therm` po nazwie (`thermal_zone*/type`, potem `hwmon*/{device/msm_therm,msm_therm,name}`); nieczytelny odczyt = brak podbicia (e2e [3b]); format `qpnp-vadc` „Result:… Raw:…” sparsowany. |
| 4 | naprawione | `camera_lease_ms[]` (3 min), odświeżany OPEN/WARM/BOOST_ACQ/klatką; wygasanie w `wmgr_tick` (`RE16_ARC_WORKER_LEASE_EXPIRED`); `arc_worker_lease_active` w teście jednostkowym. Wygaśnięcia nie da się szybko przetestować e2e (3 min) – pokryte testem jednostkowym i kodem ticka. |
| 5 | naprawione | podbicie posiada rodzic: refcount per `pid` handlera (SCM_CREDENTIALS), termin 45 s w `wmgr_tick`, zwolnienie po `waitpid`; test jednostkowy: równoległe holdery, SIGKILL (deadline), reset 1→0, pełna tablica. |
| 6 | naprawione | parowanie po `frame_idx` (test z ekspozycją 400 ms) + zapas ts-comp/ts-direct. Źródła znaczników: `metaTs` = `CAM_INTF_META_SENSOR_TIMESTAMP` (początek ekspozycji), `bufTs` = znacznik VFE przy `buf_done` — różnią się o ekspozycję + skew + ~3 ms, więc stare porównanie z tolerancją 20 ms trafiało w „no-meta” przy ekspozycjach > ~17 ms. |
| 7 | naprawione | 8 prealokowanych slotów, bez `malloc/free` per klatka w stanie ustalonym; zwolnienie przy `dropZslLocked` (close/rekonfiguracja/low-memory), kontrola epoki. |
| 8 | naprawione | usunięty `RLIMIT_AS`; zostaje kontrola `VmRSS <= 384 MiB` i `MemAvailable >= 350 MiB`. |
| 9 | naprawione | `SIGCHLD` self-pipe + `waitpid` zamiast `SIG_IGN`; poczekanie na stary worker przed nowym; SIGTERM → SIGKILL po 1,5 s. `pidfd` niedostępny w jądrze 3.10 – świadomie `waitpid`. |
| 10 | naprawione | `Android.mk` z `$(wildcard)`; usunięto `allow camera sysfs_hwmon`; `vendor_init` zawężony do `sysfs_cpu_scaling_min_freq` / `sysfs_kgsl_min_pwrlevel` (nowe typy w `file.te` + `genfs_contexts`). |

**Wyniki:**
- `N5/run-checks.sh` — 11/11, `ALL N5 CHECKS PASSED` (`logs/run-checks-n5b.log`): sha 8/8, ELF ARM32, markery, CIL, ASan/UBSan (2 testy), e2e daemon 10 podtestów (`[1]–[8]` + `[3b]`,`[5b]`), `host_init_verifier`, test statyczny zero-impact, emulacja Unicorn+Mesa workera (FA 3 zdjęcia: NV12 bit-exact `a5762e0bbbfeccc9`, 0 kompilacji / 22→0 linkowań od zdjęcia 2, 0 B dryfu), Unicorn Path A `0x0040cb70` 120/120, 20 MP ZSL vs bez ZSL: NV12 `44361d0b4e963b16` = `44361d0b4e963b16`, JPEG `e6420d0e6e9a80a2` — **obraz nadal bit-exact**.
- Regresje (`run-regressions.sh`, `logs/n5b-regress-summary.txt`, `logs/n5b-reg-*.log`): identyczny wzorzec jak w N5 — `rc=0`: `codex-p2`, `neon-p3`, `front-colour-start`, `F1`, `F1b`, `E5`, `N3`; `rc=1` wyłącznie na archiwalnych SHA modułów / porównaniu `sepolicy` / łatkach już scalonych (F2–F9, E8, N1, N2) — porównanie zbiorów linii „FAIL/NIEPOWODZENIE” względem `logs/reg-*.log` nie wykazało nowych błędów funkcjonalnych (część SHA-checków wcześniej oznaczonych jako niepowodzenia nadal je pokazuje, bo moduły zostały przebudowane po N5; to nie są regresje).
- Odstępstwa „NIE 1:1 z Windows” dopisane w `neon-p3/LUKI.md` (wiersze N5: lease/termin/fail-closed, parowanie po `frame_idx`, prealokacja slotów); „Testy odłożone” w `KOLEJKA-1do1.md` uzupełnione o kontrole N5b i wiersz N5 w harmonogramie.
- Bez ADB/telefonu/commitów, bez zmian `kernel/**` i `F10-architektura-plan/**`.

### NASTĘPNY KROK
Brak — etap N5b zamknięty. Pozostają wyłącznie testy na telefonie (opis w `KOLEJKA-1do1.md` → „Testy odłożone”, pkt N5).

STAN ETAPU N5b: zakończony offline
