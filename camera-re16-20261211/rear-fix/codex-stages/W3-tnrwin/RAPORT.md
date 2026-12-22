# W3 — `re16.tnrwin=1` (N1 zad. 8): naprawa kolorowych bloków i ghostingu w podglądzie

- **Wykonawca:** Neon (W3) (`gemini-4-neon-high`)
- **Katalog etapu:** `camera-re16-20261211/rear-fix/codex-stages/W3-tnrwin/`
- **Zakres:** wyłącznie offline (bez ADB, flashowania, commitów, bez zmian jądra, bez dotykania `windows_af/**`, bez cofania F1–F11/N1–N6b/W1/W2).
- **Build:** pod `flock $WORK/.android-build.lock` (2 moduły ARM32: `camera.msm8992.so`, `libchromatix_mot_imx230_cpp_snapshot.so`).
- **Zgodność z Windows:** **NIE 1:1 z Windows** (szczegóły w sekcji 3 oraz wpisie dla `LUKI.md`).

---

## 1. Ustalona przyczyna (2 niezależne błędy potwierdzone w logach i disassembly)

Analiza zrzutu z 19.12 (`phone/tnrwin-artefakty-20261219.png`), wcześniejszego zrzutu podglądu (`phone/X6h-tnrwin.png` — ma **identyczne** artefakty jak test z 22:00, mimo `nativemodes=0`!; wcześniej oceniono tylko zdjęcie ARC `X6h-tnrwin.jpg`, które nie przechodzi przez CPP TNR), logów `phone/X6h-tnrwin.logcat.txt`, `phone/X7-native1.logcat.txt`, `phone/X6h-tnrwin.dmesg.txt` oraz disassembly `vendor/lib/libmmcamera2_cpp_module.so` i kodu `QCamera3HWI.cpp` ujawniła **dwie niezależne przyczyny**:

### Przyczyna #1 (główna — pomarańczowo-fioletowe bloki, ostra granica w połowie kadru, 2×2 zmniejszona chroma i ghosting): konflikt `CAM_QCOM_FEATURE_CPP_TNR` z `CAM_CDS_MODE_AUTO` (VFE/AXI CDS=1) w HAL3

1. **HAL3 (`QCamera3HWI.cpp`) nie wyłączał CDS przy włączonym CPP TNR:**
   - W `QCamera3HWI.cpp:1425` (łatka N1 zad. 8 scalona w F8) przy `re16.tnrwin=1` dopinany jest bit `CAM_QCOM_FEATURE_CPP_TNR` (`0x20000`) do `mStreamConfigInfo.postprocess_mask[i]` strumieni `PREVIEW`/`VIDEO` (`X6h-tnrwin.logcat.txt:796`: `RE16_TNRWIN_HAL3 cam=0 stream=0 type=1 mask=0x2068e`).
   - Jednocześnie `QCamera3HWI.cpp:6915–6922` (`constructDefaultRequestSettings`) ustawia domyślnie `QCAMERA3_CDS_MODE = CAM_CDS_MODE_AUTO (2)` (z `persist.camera.CDS`, dom. `"Auto"`), a `QCamera3HWI.cpp:7934–7943` (`translateMetadataToParameters`) wysyła `CAM_INTF_PARM_CDS_MODE = 2` do `mm-camera` (`X6h-tnrwin.logcat.txt:1540`: `iface_util_set_cds_mode: set HAL CDS mode = 2`).
   - Dla porównania w **HAL1 (`QCameraParameters.cpp:4038–4048` i `4087–4098`)** Qualcomm **bezwzględnie wymusza `CAM_INTF_PARM_CDS_MODE = CAM_CDS_MODE_OFF (0)`** zawsze gdy włącza TNR (`"CDS in video/snapshot mode is set to = off when TNR is enabled"`). W HAL3 brakowało tej blokady.

2. **IFACE/VFE AXI w świetle domowym włącza sprzętowe CDS (chroma 1/2 × 1/2):**
   - Przy `gain >= 8.0` (próg `lowlight_start=6.0, lowlight_end=7.999999`, zwykłe światło pokojowe wieczorem — zarówno w `X6h-tnrwin` przy `curr_trigger=8.023`, jak i `X7-native1` przy `curr_trigger=8.401`), IFACE przełącza VFE AXI (`X6h-tnrwin.logcat.txt:1766, 1825–1834`):
     ```
     iface_handle_cds_request_to_thread: EXECUTE AXI updating!! curr enb = 0, request enb = 1
     iface_dump_axi_update_info:=== CDS DUMP: session_id 1, hw_stream_id 10002 ====
       plane[0]: Y,    width=1440, height=1080, stride=1440, scanlines=1080
       plane[1]: CbCr, width=720,  height=270,  stride=1440, scanlines=540
     ```
   - VFE zapisuje płaszczyznę chromy UV tylko w lewej-górnej ćwiartce (`720×270` wewnątrz bufora `1440×540`) i ustawia `buf_divert->is_uv_subsampled = 1`. Pozostałe 3/4 powierzchni UV (w tym dolne 270 wierszy UV = dolne 540 wierszy obrazu `1440×1080`) **nie są w ogóle nadpisywane przez VFE**.

3. **Clark `libmmcamera2_cpp_module.so` (CPP 1.8) celowo pomija upsampling CDS 2×2 gdy aktywne jest TNR:**
   - `cpp_module_notify_add_stream` (`0x7d5c..0x7d96`): dla `feature_mask & 0x20000` ustawia `hw_params->tnr_enable = 1` (`+0x1100`) oraz **`[hw_params + 0x31f8] = 0`** (przy `TNR=0` pole `+0x31f8` jest ustawiane na `1` w `0x7d70`).
   - `cpp_params_create_frame_info` (`0x18bfe..0x18c50`):
     - `0x18bfe..0x18c02`: sprawdza `[hw_params + 0x1108]` (`uv_upsample_enable == 1`, czyli aktywne CDS),
     - `0x18c04..0x18c08`: sprawdza `[hw_params + 0x31f8]` — przy `TNR=1` wynosi `0`, więc instrukcja **`cbz r1, 18c50` przeskakuje cały blok `0x18c0a..0x18c4e`** (który przy `TNR=0` dzieli `src_width`/`src_height` UV przez 2 i mnoży `h_scale_ratio`/`v_scale_ratio` przez `0.5`, wykonując 2×2 upsampling UV z powrotem do `NV12`).
   - Zamiast upsamplingu, `cpp_hw_params_update_cds_info` (`0x197bc..0x19820`) zamienia 4CC na `'NV14'`/`'NV41'`, czego SurfaceFlinger/Gralloc (`HAL_PIXEL_FORMAT_IMPLEMENTATION_DEFINED` = `NV12`) nie interpretuje jako subsampled UV.
   - **100% zgodność geometryczna z oboma zrzutami z telefonu (`X6h-tnrwin.png` i `tnrwin-artefakty-20261219.png`):**
     - Obraz podglądu `1440×1080` landscape obrócony o 90° CW na ekranie portrait `1440×2560`:
       - Granica `y = 540` (wiersz UV `270`) to dokładnie pionowa ostra linia przez środek ekranu (`X = 720`).
       - Prawa połowa ekranu (`y = 0..540`, zapisywane wiersze UV `0..270`) wyświetla 2×2 pomniejszoną chromę (różowo-zielony pas na środku `X6h-tnrwin.png` to 2× pomniejszona kopia czerwono-zielonej okładki z dołu kadru; fioletowo-niebieski blok nad kółkiem AF w `tnrwin-artefakty-20261219.png` to 2× pomniejszona chroma półki z książkami).
       - Lewa połowa ekranu (`y = 540..1080`, niezapisywane wiersze UV `270..540`) zawiera stare dane chromy sprzed przełączenia CDS, mieszane w pętli ping-pong buforów scratch TNR → duże pomarańczowo-fioletowe bloki i silny ghosting przy ruchu.

### Przyczyna #2 (drugi, ukryty błąd N1 zad. 8 — ekstremalny ghosting chromy na podglądzie tyłu w trybie foto): `libchromatix_mot_imx230_cpp_snapshot.so` pominięte przez `configure_n1_tnrwin()`

- W trybie foto HAL3 tylnego aparatu (zarówno przy `nativemodes=0` w `X6h-tnrwin.logcat.txt:1091–1094`, jak i przy `nativemodes=1` w `X7-native1.logcat.txt:1127–1130`, `cur_stream_mask=0xd0a`), `mm-camera-sensor` ładuje **`libchromatix_mot_imx230_cpp_snapshot.so`** również dla slotu **`[4]` (`CPPPreview`)** (nazwy wbudowane w `libmmcamera_mot_imx230.so` nie zawierają `cpp_fullres_vf.so`).
- W `vendor/msft/talkman/talkman_cpp_chromatix.c:331` warunek `if (!TALKMAN_CPP_VIDEO) return;` powodował, że `libchromatix_mot_imx230_cpp_snapshot.so` **nigdy nie otrzymywało tablic Windows `TNR_s6`** (w `X6h-tnrwin.logcat.txt` zalogowały się wyłącznie 2× `RE16_TNRWIN` z przedniej kamery `0A214001`, **0×** z tylnej `0AEACA05`).
- Tymczasem stockowe tablice TNR Clarka w `libchromatix_mot_imx230_cpp_snapshot.so` (`+0x7e80..+0x83bf`) mają:
  - **`cB = [0.0, 0.0, 0.0, 0.0]`** we wszystkich 6 wierszach → `weight_hw = round((1-0)*16) = 16/16` (**100% starej klatki w chromie = zamrożona chroma i skrajny ghosting kolorów przy każdym ruchu!**),
  - **`yB = [0.2, 0.2, 0.2, 0.2]`** → `weight_hw = 13/16` (81% starej klatki w lumie),
  - uszkodzoną wartość `row[1].cbN[3] = 24.53` (gdy sąsiednie pasma mają `0.59..1.47`).
- Dla porównania tablice Windows `TNR_s6` dla tyłu (`0AEACA05`) mają łagodne wagi `yB = 0.375..0.625` (`weight = 6..10/16`) i `cB = 0.375..0.75` (`weight = 4..10/16`).
- Ponieważ strumień still/snapshot (`type=3`, `pp_mask=0x68e`) nie ma bitu `CAM_QCOM_FEATURE_CPP_TNR` (`0x20000`), zastosowanie `configure_n1_tnrwin()` również dla `mot_imx230/snapshot` (za `re16.tnrwin=1`) ma **zero wpływu na still JPEG**, a dostarcza poprawne wagi Windows `0AEACA05` dla podglądu tyłu w trybie foto.

### Odpowiedzi na pozostałe pytania diagnostyczne z briefu W3

- **Bufory scratch / IOMMU / `msm_cpp.c`:** W `X6h-tnrwin.dmesg.txt` brak błędów `error getting scratch buffer` i brak błędów `IOMMU`. `cpp_module_handle_streamon_event` (`0xb984..0xb9a2`) przy `hw_params->tnr_enable == 1` poprawnie wywołuje `cpp_tnr_params_set_parm(..., enable=1)` (`0x1cef4`), alokuje 2 bufory ION o geometrii `stream_info->buf_planes.plane_info` (`pp_native_buf_mgr_allocate_buff`), mapuje je przez `VIDIOC_MSM_CPP_APPEND_STREAM_BUFF_INFO` (`0xc01056c6`) i zamienia ping-pong po każdej klatce (`cpp_thread_func @ 0xe1f4..0xe208 -> cpp_tnr_params_swap_scratch_buff @ 0x1d2a8`). W jądrze `msm_cpp.c:2117–2150` poprawnie dodaje adresy fizyczne IOVA do `rd_ref_pntr` (`+14`) i `wr_ref_pntr` (`+30`) oraz wpisuje `cpp_frame_msg[10] = tnr_scratch_buffer1 - tnr_scratch_buffer0` (dla FW 1.8 `0x10080021`, `STRIPE_BASE=493`, `stripe_size=48`).
- **Zgodność z `nativemodes=1` i rozdzielczością podglądu:** Błąd **nie jest** specyficzny dla `nativemodes=1` — występuje identycznie przy `nativemodes=0` (`X6h-tnrwin.png`, slot 0 Clarka, podgląd `1440×1080`) i `nativemodes=1` (`tnrwin-artefakty-20261219.png`). Rozdzielczości podglądu `1440×1080` (4:3) i `1920×1080` (16:9) mają poprawne parzyste wymiary/stride dla CPP TNR (po wyłączeniu CDS).
- **Unieważnianie referencji po zmianie trybu / AE:**
  - **Zmiana trybu (reconfigure / `streamoff`→`streamon`):** `cpp_module_handle_streamoff_event` (`0xbf0a..0xbf20`) wywołuje `cpp_tnr_params_set_parm(..., enable=0)` (zwalnia oba bufory scratch przez `VIDIOC_MSM_CPP_POP_STREAM_BUFF_INFO` i `pp_native_manager_put_buf`); ponowny `streamon` alokuje 2 świeże bufory.
  - **Zmiana AE (gain/ekspozycja):** `cpp_module_handle_aec_update_event` wywołuje `cpp_tnr_params_update_params` (`0x1ce24`), aktualizując progi/wagi z 6-węzłowej tabeli bez resetu bufora referencyjnego (filtr bilateralny TNR sam ogranicza mieszanie przy dużej różnicy jasności).
  - **Zmiana CDS (`is_uv_subsampled`):** jedyne miejsce w Clark `libmmcamera2_cpp_module.so`, które ustawia `[+0x3184] = 1` (`memset(scratch_vaddr, len, 0x80)` w `0x189a0..0x189b4`), to `0x8876` przy przełączeniu CDS — przy CDS wyłączonym na stałe nie dochodzi do przełączeń formatu UV w locie.
- **Porównanie z Windows 10 Mobile (`qccamcore8992.sys` + `qccamisp8992.sys`):**
  - `qccamcore8992.sys` `TNR_s6` (`0x46fd48`) i `OverrideTNR` (`0x52efd0`) czytają DCC `0006/19` (120 B: 24 B nagłówka ruchu + 96 B payloadu HW420, wyłączone w still bypass `r2=3`).
  - `qccamisp8992.sys` (`0x410a80..0x410bc0`, `camera-re10-20261204/blacklevel/evidence/windows-tnr-descriptor.asm`) przy `temporal BF enable` (`[r6+0x768]`) używa dwóch buforów `next state input/output` o identycznym rozmiarze co ramka strumienia (`0x410ba4`: `"TNR enabled without buffer"`), zamienia je ping-pong na nieparzystych klatkach (`0x410b14..0x410b4c`) i zapisuje różnicę jako `next state buffer distance` (`[r8+0x12c]`, odpowiednik `cpp_frame_msg[10]` w `msm_cpp.c:2148`).
  - Windows **nie łączy** CPP TNR z 1/4 subsamplingiem chromy VFE/AXI CDS; ponadto nie ma wciąż śladu ETW potwierdzającego, czy stockowy W10M na Lumii 950 w praktyce uruchamiał `temporal BF enable = 1` w zwykłym podglądzie (wg raportu społeczności ET-dev-ops na WOA/W10M w praktyce TNR był wyłączony — nadal brak bezpośredniego trace W10M).

---

## 2. Wprowadzone poprawki i diagnostyka

Wszystko pozostaje ściśle za propem `persist.vendor.camera.talkman.re16.tnrwin` (domyślnie `0`) oraz opcjonalnym propem diagnostycznym `persist.vendor.camera.talkman.re16.tnrdiag` (domyślnie `0`). Kopie oryginalnych plików zapisano w `W3-tnrwin/orig/`.

1. **`device/msft/talkman/camera/QCamera2/HAL3/talkman_tnr_policy.h`** (nowy nagłówek):
   - Definiuje `TALKMAN_RE16_TNRWIN_PROP`, `TALKMAN_RE16_TNRDIAG_PROP` i czyste funkcje `talkman_tnr_default_cds_mode()` oraz `talkman_tnr_effective_cds_mode()`.
   - Przy nieaktywnym TNR: 100% zero-impact (przepuszcza bez zmian ustawienie `persist.camera.CDS` i metadane klienta).
   - Przy aktywnym TNR (`re16.tnrwin=1` lub bit `CAM_QCOM_FEATURE_CPP_TNR` w `postprocess_mask`): zawsze wymusza `CAM_CDS_MODE_OFF (0)`.
2. **`device/msft/talkman/camera/QCamera2/HAL3/QCamera3HWI.h` + `QCamera3HWI.cpp`:**
   - Śledzi `mTalkmanTnrActive` per sesja w `configureStreams()` (aktywne gdy `re16.tnrwin=1` lub `postprocess_mask[i] & CAM_QCOM_FEATURE_CPP_TNR`, czyli także przy ręcznym `persist.camera.hal3.prv.feature=0x20000`).
   - Wymusza `CAM_CDS_MODE_OFF (0)` w trzech spójnych punktach:
     1. `constructDefaultRequestSettings()` (domyślny `QCAMERA3_CDS_MODE` szablonów żądań),
     2. `processCaptureRequest()` przy `mFirstRequest` w tej samej paczce `set_parms()` co `CAM_INTF_META_STREAM_INFO` (jeszcze przed `streamon`),
     3. `translateMetadataToParameters()` dla każdego requestu (niezależnie od tego, czy klient wysłał `QCAMERA3_CDS_MODE=AUTO/ON` czy go pominął).
   - Aktualizuje log `RE16_TNRWIN_HAL3 cam=%u stream=%u type=%d mask=0x%x cds=off`.
   - Dodaje lekką diagnostykę za `persist.vendor.camera.talkman.re16.tnrdiag=1` (0 logów przy `0`):
     - `RE16_TNR_DIAG stage=cfg …`,
     - `RE16_TNR_DIAG stage=first_req …`,
     - `RE16_TNR_DIAG stage=parm …` (tylko przy zmianie efektywnego CDS),
     - `RE16_TNR_DIAG stage=meta …` (tylko przy zmianie zwrotnego `CAM_INTF_PARM_CDS_MODE` z `mm-camera`).
3. **`vendor/msft/talkman/talkman_cpp_chromatix.c`:**
   - W `configure_n1_tnrwin()` rozszerzono warunek z `TALKMAN_CPP_VIDEO` o tylny profil `mot_imx230/snapshot` (`!TALKMAN_CPP_FRONT && strcmp(TALKMAN_CPP_NAME, "snapshot") == 0`), ponieważ `libmmcamera_mot_imx230.so` ładuje `libchromatix_mot_imx230_cpp_snapshot.so` także dla podglądu foto (`slot [4]`).
   - Przy `re16.tnrwin=0`: 0 bajtów różnicy (100% zero-impact). Przy `re16.tnrwin=1`: zapisuje 6 wierszy `0AEACA05 TNR_s6` i loguje `RE16_TNRWIN sensor=0AEACA05 role=snapshot tnr=1 rows=6 knots=1,2,4,8,16,32`. Pozostałe 7 profili still/front-snapshot pozostają nietknięte.

---

## 3. Zgodność z Windows (`NIE 1:1 z Windows`)

Status **NIE 1:1 z Windows** (zaktualizowane dla `rear-fix/neon-p3/LUKI.md`):
- Rozwiązanie eliminuje krytyczne artefakty (konflikt CDS+TNR w HAL3 i zamrożoną chromę `cB=0.0` w stockowym `libchromatix_mot_imx230_cpp_snapshot.so`) i zasila CPP 1.8 wagami/progami z `qccamcore8992.sys` `TNR_s6` (`0x46fd48`) + DCC `0006/19`.
- Pozostałe różnice względem Windows:
  1. 24 B nagłówka ruchu z `TNR_s6[0..0x17]` nadal nie są przekazywane przez strukturę `chromatix_cpp_type` Clarka (odtwarzane jest 96 B payloadu HW420 w 6 węzłach gainu `1×..32×`),
  2. brak bezpośredniego logu ETW ze stockowego W10M potwierdzającego, czy W10M w praktyce ustawiał `temporal BF enable = 1` w podglądzie foto/wideo,
  3. wyłączenie `CAM_CDS_MODE_OFF` na czas TNR odpowiada mechanizmowi HAL1 Qualcomm (`QCameraParameters.cpp:4038`), nie natywnemu stosowi `qccamavs` Windows (który nie używa CDS 1/4 UV).

---

## 4. Build, sumy SHA-256 i mini-paczka `W3/deploy/`

Build wykonany pod blokadą `flock $WORK/.android-build.lock` (`logs/build.log`, 3 s, 0 błędów, 0 ostrzeżeń). Zbudowany `camera.msm8992.so` zawiera komplet wcześniejszych poprawek W2 (w tym fallback `MemAvailable` dla 3.10, `RE16_ZSL_SESSION` i pierwszeństwo `arcwin1to1`).

| Moduł (`vendor/…`) | SHA-256 (16 zn., pełne w `W3/modules.sha256`) | Zakres W3 |
|---|---|---|
| `vendor/lib/hw/camera.msm8992.so` | `b25696a85a3dcdff` | HAL3 `CAM_CDS_MODE_OFF` przy TNR + `re16.tnrdiag=1` (zachowane W2) |
| `vendor/lib/libchromatix_mot_imx230_cpp_snapshot.so` | `d03271f183c77e8b` | `0AEACA05 TNR_s6` dla podglądu tyłu w trybie foto za `re16.tnrwin=1` |

Niezmienione binaria zachowane (zweryfikowane SHA w `W3/run-checks.sh`):
- `vendor/bin/talkman-icarosd`: `7c10cd51a50d9229` (W2)
- `vendor/bin/talkman-icaros-worker`: `ee0a14b75deff70d` (N6b)
- `vendor/bin/talkman-icaros-direct-analyzer`: `100803b4a73a0792`

**Mini-paczka wdrożeniowa `W3/deploy/`** (wzór W2, domyślny telefon `LUMIA=<PHONE-IP>:5555`, bez `boot.img`, bez APK, bez zmiany propów):
- `deploy/files.txt`, `deploy/new.sha256`, `deploy/new/vendor/lib/hw/camera.msm8992.so`, `deploy/new/vendor/lib/libchromatix_mot_imx230_cpp_snapshot.so`,
- `deploy/deploy.sh` — akceptuje baseline W1 lub W2 na telefonie (odrzuca nieznane binaria bez `FORCE=1`), kopiuje kopię bezpieczeństwa do `phone-backup/`, zatrzymuje `cameraserver`, `camera-provider-2-4` oraz **`qcamerasvr`** (ładujący `libchromatix_*.so`), podmienia atomowo (`.w3tmp` + `mv`), weryfikuje SHA, przywraca SELinux `restorecon -R /vendor/lib`, uruchamia usługi i sprawdza `init.svc.*=running`,
- `deploy/rollback.sh` — przywraca kopię z `phone-backup/` i weryfikuje SHA.

---

## 5. Testy offline i regresje

### `W3/run-checks.sh` (`logs/run-checks.log`): **7/7 PASS (`rc=0`)**
1. `[1/7]` SHA-256 `W3/modules.sha256` i `W3/deploy/new.sha256`, zgodność bitowa z `out/`, nagłówki ELF32 ARM, zachowane SHA `talkman-icarosd`/`worker`/`direct-analyzer` — **PASS**.
2. `[2/7]` Obecność wszystkich markerów W3 (`RE16_TNRWIN_HAL3 … cds=off`, `RE16_TNR_DIAG stage=cfg|first_req|parm|meta`, `RE16_TNRWIN`) oraz W2 (`RE16_MEMAVAIL`, `RE16_ZSL_SESSION`) w zbudowanych binariach ARM32 — **PASS**.
3. `[3/7]` `tests/test_w3_tnr_policy.c` (Host C, ASan+UBSan, `-Wall -Wextra -Werror` na realnym `talkman_tnr_policy.h`): zero-impact przy `tnr=0`, wymuszenie `CAM_CDS_MODE_OFF=0` przy `tnr=1` dla `AUTO`/`ON`/`OFF`/braku tagu — **PASS**.
4. `[4/7]` `tests/test_w3_clark_cpp_disasm.py`: weryfikacja instrukcji `0x7d62`/`0x18c08`/`0x197f8` w `libmmcamera2_cpp_module.so` oraz dowodu z `phone/X6h-tnrwin.logcat.txt` — **PASS**.
5. `[5/7]` `tests/test_w3_cpp_snapshot_arm32.py`: dowód stockowego `cB=0.0` (`16/16`) i `yB=0.2` (`13/16`) w `cpp_snapshot.so` + wykonanie w Unicorn ARM32 wszystkich **16 zbudowanych bibliotek CPP ELF** (`tnrwin=0` i `tnrwin=2`: 0 B diff; `tnrwin=1`: 9 profili aktywnych z `0AEACA05`/`0A214001` w tym tylny `snapshot`, 7 profili no-op; kombinacja `cppdyn=1+tnrwin=1` PASS) — **PASS**.
6. `[6/7]` `tests/dry-run-deploy.sh`: test na sucho `W3/deploy/deploy.sh` i `rollback.sh` z atrapą `adb` dla `LUMIA=<PHONE-IP>:5555` (8 scenariuszy: baseline W2→W3, idempotentność, rollback do W2, baseline W1→W3, odmowa dla nieznanego baseline, wykrycie uszkodzonego pusha `exit 3`, `MODE=reboot`, odmowa rollbacku bez backupu) — **PASS**.
7. `[7/7]` Pełne testy funkcjonalne W2 (`meminfo310_test`, `test_w2_hal_meminfo310`, `test_w2_daemon_meminfo310`), N5b (`test_zero_impact_static`, `test_zsl_core`), N6/N6b (`test_zero_impact_n6`, `test_hal_n6b`), F11 (`host.sh`) — **PASS**.

### Regresje COMMON + N1 / N6 / W2 (`logs/reg-*.log`)
- `codex-p2/run-checks.sh`: **PASS (`rc=0`)**
- `neon-p3/run-checks.sh`: **PASS (`rc=0`)**
- `front-colour-start/run-checks.sh`: **PASS (`rc=0`)**
- `N1/run-checks.sh`: wszystkie testy części A (Unicorn, Host C, 9 ISP ELF, VFE44 IOCTL, LTM hook), `gen_cpp_n1_data.py --check` oraz `TASK 6 BRIDGE` + `TASK 6 ARM32-ELF` **PASS**; `rc=1` wyłącznie na archiwalnej asercji `test_n1_partb.py:316` (`still profile should not be touched by tnrwin` dla `libchromatix_mot_imx230_cpp_snapshot.so`), świadomie zastąpionej przez poprawkę W3 i zweryfikowanej na wszystkich 16 profilach CPP w `W3/tests/test_w3_cpp_snapshot_arm32.py`.
- `N6/run-checks.sh`: `rc=1` wyłącznie na archiwalnym `N6/modules.sha256` (2 moduły przebudowane w W2/W3: `camera.msm8992.so` i `talkman-icarosd`; pozostałe 4 moduły `DOBRZE`); wszystkie testy funkcjonalne N6 PASS w kroku `[7/7]` `W3/run-checks.sh`.
- `W2/run-checks.sh`: `rc=1` wyłącznie na archiwalnym `W2/modules.sha256` (`camera.msm8992.so` przebudowane w W3; `talkman-icarosd` i `talkman-icaros-worker` `DOBRZE`); wszystkie testy funkcjonalne W2 PASS w kroku `[7/7]` `W3/run-checks.sh`.

---

## 6. Procedura minimalnego testu na telefonie (Opus, po wgraniu `W3/deploy/`)

1. **Wdrożenie mini-paczki W3** (uwaga: jeśli W2 nie było jeszcze wgrane, W3 zastąpi `camera.msm8992.so` wersją zawierającą już W2+W3, a `talkman-icarosd` wymaga wgrania z `W2/deploy/`):
   ```bash
   LUMIA=<PHONE-IP>:5555 bash camera-re16-20261211/rear-fix/codex-stages/W3-tnrwin/deploy/deploy.sh
   ```
2. **Krok 0 — kontrola zero-impact (`tnrwin=0`, `tnrdiag=0`):** otworzyć podgląd tyłu i przodu (SCENA-TESTOWA A/B), sprawdzić brak `RE16_TNRWIN*` i brak `RE16_TNR_DIAG`.
3. **Krok 1 — test właściwy `re16.tnrwin=1` + `re16.tnrdiag=1` + trace jądra:**
   - Włączyć propy i trace jądra:
     ```bash
     adb -s <PHONE-IP>:5555 shell '
       setprop persist.vendor.camera.talkman.re16.tnrwin 1
       setprop persist.vendor.camera.talkman.re16.tnrdiag 1
       echo 1 > /sys/module/msm_cpp/parameters/talkman_cpp_tnr_trace
       stop cameraserver; stop camera-provider-2-4; stop qcamerasvr
       sleep 2
       start qcamerasvr; start camera-provider-2-4; start cameraserver
     '
     ```
   - W scenie B (słabe światło pokojowe, gdzie wcześniej włączał się CDS przy `gain >= 8`!) na aktualnym zestawie stałym (`nativemodes=1`, `arcwin1to1=1`, F7, N1):
     1. Otworzyć podgląd **tyłu** (foto 4:3 i 16:9), wykonać szybki poziomy i pionowy ruch dłonią / telefonem (3–5 s) + nagrać krótki klip 1080p30 z ruchem + zrobić zrzut ekranu podglądu (`screencap`) i zdjęcie ARC.
     2. Przełączyć na **przód**, powtórzyć ruch na podglądzie (3 s) + zrzut ekranu.
   - **Oczekiwane dowody w logcat i dmesg:**
     - `RE16_TNRWIN sensor=0AEACA05 role=snapshot tnr=1 rows=6 knots=1,2,4,8,16,32` (nowe — tył foto!),
     - `RE16_TNRWIN sensor=0A214001 role=preview tnr=1 …` (przód),
     - `RE16_TNRWIN_HAL3 cam=0 stream=0 type=1 mask=0x2068e cds=off`,
     - `RE16_TNR_DIAG stage=cfg … tnr_active=1 cds_forced=1`, `stage=first_req … cds=0`, `stage=parm … eff_cds=0`, `stage=meta … meta_cds=0`,
     - `iface_util_set_cds_mode: set HAL CDS mode = 0` oraz **ZERO** linii `EXECUTE AXI updating!! curr enb = 0, request enb = 1` i **ZERO** `plane[1]: width = 720, height = 270`,
     - w `dmesg`: `TALKMAN_CPP_TNR … tnr=1` oraz brak `error getting scratch buffer` / `IOMMU` / `Fatal signal`,
     - wizualnie na podglądzie: brak pomarańczowo-fioletowych bloków, brak pionowej granicy w połowie ekranu, brak zamrożonych kolorów/ghostingu przy ruchu.
4. Po teście wyłączyć diagnostykę: `setprop persist.vendor.camera.talkman.re16.tnrdiag 0` oraz `echo 0 > /sys/module/msm_cpp/parameters/talkman_cpp_tnr_trace`. (Decyzja o włączeniu `re16.tnrwin=1` na stałe należy do właściciela po ocenie obrazu w ruchu).

---

## STAN ETAPU W3: zakończony offline

Podpis: **Neon (W3)**
