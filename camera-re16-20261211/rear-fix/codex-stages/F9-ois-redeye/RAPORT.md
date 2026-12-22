# Etap F9 — OIS (H2, pkt 21) i red-eye lampy (pkt 22)

Wykonawca: **Neon** (pomoc równoległa dla kolejki Codexa; równolegle Codex prowadzi F7).  
Data: 2026-12-19. Tryb: **OFFLINE** (bez adb, flashowania, commitów; `kernel/**` i pliki zablokowane przez Codex F7 w `LOCKS.md` nieedytowane — zmiany jako łatki w `pending/`).

---

## Punkt 1 (H2, pkt 21 kolejki): Stan OIS i poprawka `re16.ois`

### 1.1. Ustalony stan sprzętowy, Windows 10 Mobile i obecny port

1. **Układ sprzętowy i zasilanie:**
   - Lumia 950 („talkman”) ma zintegrowany kontroler AF + OIS **Mitsumi/ROHM BU24210** na magistrali **CCI1** (adres zapisu 8-bit `0x7c` / 7-bit `0x3e`, ID modelu `0x6500`, wewnętrzny ROM bez wgrywania plików `.kar` dla rewizji `0AEACA05`).
   - W jądrze Androida (`kernel/mmo/msm8994`) istnieje generyczny sterownik `sensor/ois/msm_ois.o`, ale `talkman-camera.dtsi` nie ma węzła `qcom,ois`; zamiast tego BU24210 (zarówno AF, jak i OIS) jest obsługiwany bezpośrednio w sterowniku aktuatora `drivers/media/platform/msm/camera_v2/sensor/actuator/talkman_eaca_actuator.inc` (włączany w `msm_actuator.c:1150`) na węźle `qcom,actuator@0` (`microsoft,talkman-eaca-actuator` w `compat/talkman-camera-duke.dtb`).
   - **Kluczowy fakt sprzętowy (12.12.2026):** do 12.12 węzeł `qcom,actuator@0` nie miał zasilania cewek `cam_vaf-supply` (`pm8994_l23`, 2,85 V), przez co BU24210 odpowiadał na I2C, ale cewki nie miały napędu (`compat/README.md:48-54`, `phone/RAPORT-TESTOW.md:27-60`). Od 12.12 (`talkman-camera-duke.dtb`, SHA `937a740d…`) szyna L23 jest podłączona (AF zweryfikowany optycznie: nachylenie PDAF 0,84–0,91), natomiast **skuteczność optyczna OIS po naprawie L23 nie była jeszcze zmierzona na telefonie**.

2. **Zachowanie Windows 10 Mobile (dowód binarny 1:1):**
   - **Rejestr MainOS (`SOFTWARE\OEM\MMO\Camera\RFC\Caps`):** `OisCapability = 1` (tylko tył; przód `FFC\Caps` nie ma klucza). `qccamavs8992.sys` (`0x4b0d90..0x4b0dc4`) czyta `OisCapability` i ustawia `[r4+0x1e0] = 1` (`KSCAMERA_EXTENDEDPROP_OIS_ON`). `LumiaDeviceMFT.dll:0x10006672` udostępnia `KSPROPERTY_CAMERACONTROL_EXTENDED_OIS`.
   - **Windows używa OIS we wszystkich trzech trybach aparatu tylnego** (`qccamrearsensor_primarySMIApp8992.sys` VA `0x40DECC` → gałęzie `0x40E15C` VF, `0x40E18A` still, `0x40E1B0` wideo; wykonanie DCC `0x4138DC`; poll gotowości `0x0524` w `0x416320`; zweryfikowane w `0AEACA05.dcc` i replayu `camera-re5-20261130/evidence/ois-replay.json`):
     - **Inicjalizacja (`0x0018`, `0AEACA05.dcc @ 0x092f`):** `0520=01`, poll `0524`, `05F2=02`.
     - **Standby (`0x0014`, `@ 0x093b`):** `0520=01`, poll `0524`.
     - **Podgląd / VF (`0x0015`, `@ 0x0944`):** `0520=01`, `0525=E0`, `0521=02`, `0520=02` (z poll `0524!=0` po każdym zapisie).
     - **Zdjęcie / still (`0x0017`, `@ 0x097a`):** bajtowo identyczne 27 B z podglądem (`0521=02`), poprzedzone przejściem przez standby `0520=01` + poll przy zmianie z aktywnego VF.
     - **Wideo (`0x0016`, `@ 0x095f`):** identyczna sekwencja, ale **`0521=06`** (tryb serwa wideo).
     - **Wyłączenie (`cam_drv_SMIApp_off`, `0x40C370..0x40C3b4`):** jeśli OIS nie jest w standby (`[0x460d9c] != 3`), zapisuje `0520=01` (standby) + poll `0524` (`0x416320`), po czym stosuje blok deinit `0x0019` (`@ 0x0995`: `0520=01`, `0520=00`, `0550=01`, `0c00..0c03`, `d000..d003`).
     - **Dynamiczne wyłączenie z NIPS (`UpdateAECResults`, `0x40620A`):** jeśli NIPS zgłosi stan OFF (`[r5+0x0b] == 0`), sensor przełącza OIS na tryb 3 (standby).

3. **Czy OIS działa w obecnym porcie (dowód z kodu i logów telefonu):**
   - **TAK na poziomie magistrali I2C i przełączania trybów.** Łatki z RE5 są już scalone w drzewie (`talkman_eaca_actuator.inc:67-115,207-268`, `af_live_bridge.c:91-110,520-535`, `talkman-ois.rc`, `vendor.prop:89-90`: `persist.camera.talkman.winois=1`, `persist.camera.talkman.ois=1`). SELinux `genfs_contexts:33` + `camera.te:41` nadają `sysfs_camera` (rw dla `camera`).
   - **Potwierdzenie w realnych logach z telefonu po naprawie L23 (`phone/scene-1213/` i `phone/scene-1217/`):**
     - Otwarcie + podgląd (`R00-base.dmesg.txt:158,161`; `scene-1217/A-wszystko/logcat.txt:117-118`):  
       `Talkman EACA OIS mode=1 verified: state=02 selection=02 limit=e0`  
       `Talkman EACA OIS mode=4 verified: state=02 selection=02 limit=e0`
     - Zdjęcie (`R00-base.dmesg.txt:251-252`; `A-wszystko/logcat.txt:1176-1178,1222-1224`):  
       `WINOIS_RUNTIME command=6 result=0` → `Talkman EACA OIS mode=6 verified: state=02 selection=02 limit=e0` → powrót `command=4` → `mode=4 verified`.
     - Wideo (`V01.logcat.txt:1788-1844`; `V02.logcat.txt:1694-1714,8002-8016`):  
       `WINOIS_RUNTIME command=5 result=0` → `Talkman EACA OIS mode=5 verified: state=02 selection=06 limit=e0` → powrót do podglądu `command=4` → `selection=02`.
     - Brak odmów AVC na `talkman_eaca_ois_runtime` w `scene-1217` (w starszym `scene-1213` były jeszcze `permissive=1` przed odświeżeniem `vendor` sepolicy).

4. **Zidentyfikowane braki / błędy resztkowe w porcie (luka H2):**
   - **Brak standby przed odcięciem zasilania (`talkman_eaca_power_down`):** `talkman_eaca_actuator.inc:417-425` zeruje flagi bez wysłania `0x0520=01` + poll `0x0524` przed `msm_actuator_vreg_control(a_ctrl, 0)` (`msm_actuator.c:1052-1059`). Oznacza to odcięcie L23 przy aktywnym serwie (`state=02`), inaczej niż w Windows `0x40C378..0x40C39a`. (Nie stosujemy `0x0550=01` z bloku `0x0019`, bo we wczesnych próbach `0x0550` wywoływał NAK na I2C.)
   - **Błąd własności przedniej kamery w `af_live_bridge.c:529-532`:** w gałęzi fallback (`winois=0`) brakuje sprawdzenia `s->owned`, więc zmiana `runmode` na kamerze przedniej (OV5693) zapisuje do `talkman_eaca_ois_runtime` tylnego BU24210.
   - **Brak ujednoliconego propa `re16.ois`** i brak integracji NIPS OIS OFF (`0x40620A`) oraz Camera2 `ANDROID_LENS_OPTICAL_STABILIZATION_MODE` (ogłoszenie `ON` w `QCamera3HWI.cpp:1141` wyłączyłoby `m_bEisEnable`, dlatego pozostawiono bez zmian).
   - **Brak optycznego testu A/B po naprawie L23:** fizyczne działanie żyroskopu i kompensacji drgań (1/15 s, 1/8 s, 1/4 s z ręki, wideo w marszu) nie zostało jeszcze zmierzone.

### 1.2. Poprawka, prop i status 1:1

- **Prop:** `persist.vendor.camera.talkman.re16.ois` (domyślnie `0` = zachowanie bez zmian, obecne `ois=1`/`winois=1` nienaruszone; SELinux już dopuszcza prefiks `persist.vendor.camera.talkman.re16.` w `sepolicy/property_contexts:39`).
- **Zmiana w drzewie (plik niezablokowany):** `android-19/device/msft/talkman/camera/actuators/talkman-ois.rc` — dopisano reguły `on property:persist.vendor.camera.talkman.re16.ois=1|0` zapisujące `1`/`0` do `/sys/module/msm_actuator/parameters/talkman_eaca_ois_powerdown_standby` (bezpieczny no-op na jądrze bez łatki).
- **Łatki w `pending/` (ze względu na zakaz edycji `kernel/**` i blokadę Codex F7 na `libtalkman_windows_af.so`):**
  1. `pending/kernel-ois-powerdown-standby.patch` (`talkman_eaca_actuator.inc`): dodaje `module_param(talkman_eaca_ois_powerdown_standby, bool, 0644)` (domyślnie `0`); w `talkman_eaca_power_down()` (wywoływanym przed `msm_actuator_vreg_control(..., 0)`) wysyła `0x0520=01` + poll `0x0524` tylko gdy OIS jest aktywny (`verified && effective_mode != 0`) i loguje `Talkman EACA OIS power_down standby rc=%d`.
  2. `pending/af_live_bridge-re16-ois.patch` (`af_live_bridge.c`): podpina `persist.vendor.camera.talkman.re16.ois=1` do ścieżki trybów DCC `4/5/6` z logiem `RE16_OIS_REQUEST runmode=%u use=%s cmd=%c result=%d` oraz naprawia brak sprawdzenia `s->owned` w gałęzi fallback `type==22`.
- **Zgodność z Windows:** przejścia VF/still/video (`0x0015`/`0x0017`/`0x0016` + standby preamble) i standby przed power-down (`0x40C378..0x40C39a`) są **1:1 z Windows**; pełny tor jest **NIE 1:1 z Windows** (brak bloku deinit `0x0019` `0x0550=01`, brak dynamicznego NIPS OIS OFF `0x40620A`, brak integracji Camera2 `LENS_OPTICAL_STABILIZATION_MODE`, brak potwierdzenia optycznego po L23).

### 1.3. Oczekiwane logi i test na telefonie (H2 OIS)

- **Scena testowa:** `SCENA-TESTOWA.md` (scena B — słabe światło, druk/tablica z ręki na 1/15 s, 1/8 s, 1/4 s + nagranie 1080p30 w marszu 10 s), tył AUTO bez lampy. Porównanie A/B po restarcie usług kamery: `persist.camera.talkman.ois=0` (standby) vs `persist.camera.talkman.ois=1, persist.camera.talkman.winois=1` (baza) vs dodatkowo `persist.vendor.camera.talkman.re16.ois=1` (po scaleniu obu łatek z `pending/` i przebudowie jądra + `libtalkman_windows_af.so`).
- **Oczekiwane logi:**
  - dmesg: `Talkman EACA OIS mode=4 verified: state=02 selection=02 limit=e0` (podgląd), `mode=6` (`selection=02`, zdjęcie), `mode=5` (`selection=06`, wideo), przy zamknięciu aparatu: `Talkman EACA OIS power_down standby rc=0`.
  - logcat: `RE16_OIS_REQUEST runmode=1|2|3 use=viewfinder|video|still cmd=4|5|6 result=0`, brak `avc: denied` na `talkman_eaca_ois_runtime`.
- **Potrzebne zrzuty:** dmesg, logcat, serie 5× zdjęć z ręki (1/15 s i 1/8 s) dla `ois=0` vs `ois=1`, dwa klipy 1080p30 w marszu (ocena rozmycia i braku kliknięcia/szarpnięcia soczewki przy zamknięciu aparatu).

---

## Punkt 2 (pkt 22 kolejki): Red-eye lampy — wartości tuningu Windows i `re16.redeye`

### 2.1. Przyczyna / dowód (pełne RE + emulacja Unicorn ARM32)

Wcześniejsze etapy (E6b, E6c, E7) znały sam wzór pętli w `qccamcore8992.sys:0x41e2dc` (`RunSnapShotFlashRedEyeReduction`), ale nie znały źródła ani wartości czterech pól tuningu `+0x65d8`, `+0x65dc`, `+0x65e0`, `+0x65e8` (brak ich w DCC `0AEACA05.dcc` i rejestrze `RFF`).

W F9 prześledzono pełny łańcuch w `qccamcore8992.sys`, `qccamrearsensor_primarySMIApp8992.sys`, `qccamavs8992.sys` i rejestrze MainOS:

1. **Źródło wskaźnika `GetAECTuningParameters()` (`CTuningData` w `qccamcore8992.sys`):**
   - `RunSnapShotFlashRedEyeReduction` (`0x41e2dc`) pobiera `ITuningDataAlg*` przez `FUN_0043c248` (`param_1[0x852]` vtable `+0x3fc` → slot 0) i wywołuje jego slot 0 (`GetAECTuningParameters(&local_2c)`).
   - Konstruktor `CTuningData::CTuningData()` (`0x439c98..0x439d60`):
     - `[this + 0x04]` = vtable `0x005e80f4` (`ITuningDataAlg`, pod-obiekt `pAlg = this + 0x04`).
     - `[this + 0x1c]` (`r7`, zapisane w `[this + 0x228f0]`) = bufor Chromatix o rozmiarze **`0xe854` B**, kopiowany 1:1 przez `m_pSensorService->GetChromatixData()` (`0x41bd14`) z `qccamrearsensor_primarySMIApp8992.sys` (`0x4024a8..0x4024e2`, literał `@ 0x402640 = VA 0x4524f8`, offset pliku **`0x502f8`**).
   - Slot 0 vtable `0x005e80f4` to **`0x43b1bc`** (`ITuningDataAlg::GetAECTuningParameters`): sprawdza `[pAlg + 0x228ec]` (`== [this + 0x228f0]`) i zwraca **`pAlg + 0x7e40` = `this + 0x7e44` = `Chromatix + 0x7e28`**.
   - **Niezależna weryfikacja krzyżowa:** `CAECProperty::SetLEDFluxInformation` (`0x54860c`) czyta `*(AECTuning + 0x56c4)` = `Chromatix + 0x7e28 + 0x56c4 = Chromatix + 0xd4ec = 4.0f`, dokładnie to samo pole, które `aec_set_parse_chromatix` (`0x648778:62`) kopiuje do `aec_t + 0x7cc` (obok `led_auto_threshold = 393` w `+0xd4e4` z F6!).

2. **Dokładne wartości tuningu red-eye odczytane z `qccamrearsensor_primarySMIApp8992.sys` (`@ 0x502f8`, identyczne w `qccamfrontsensor` i w Clark `libchromatix_mot_imx230_snapshot.so`):**

| Pole w `0x41e2dc` | Offset w `AECTuning` | Offset w Chromatix (`0x502f8`) | Offset pliku `qccamrearsensor` | Wartość Windows | Znaczenie |
|---|---|---|---|---|---|
| *(poprzednie pole)* | `+0x65d4` | `+0xe3fc` | `0x5e6f4` | `0` | kopiowane do `aec_t+0x326c` (`0x6489e6`) |
| `enable` | `+0x65d8` | `+0xe400` | `0x5e6f8` | **`0`** | **wyłączone w fabrycznym Chromatix Windows** (`if (==0) return 0`) |
| `count_minus_1` | `+0x65dc` | `+0xe404` | `0x5e6fc` | **`3`** | pętla `for (i=0; i<=3; ++i)` → **4 impulsy** |
| `off_ms` | `+0x65e0` | `+0xe408` | `0x5e700` | **`15`** | przerwa OFF między impulsami: **15 ms** (`FUN_004269f4` → `KeDelayExecutionThread`) |
| *(nieużywane w `0x41e2dc`)* | `+0x65e4` | `+0xe40c` | `0x5e704` | `10` | kopiowane do `aec_t+0x327c` |
| `on_ms` | `+0x65e8` | `+0xe410` | `0x5e708` | **`100`** | czas ON impulsu: **100 ms** (`FUN_00419468(eng, 3)` = `LED_FLASH_MODE_PREFLASH`, `0x41632c`) |
| *(nieużywane w `0x41e2dc`)* | `+0x65ec` | `+0xe414` | `0x5e70c` | `100` | kopiowane do `aec_t+0x3284` |
| *(stała w kodzie `0x41e396`)* | — | — | — | **`300`** | końcowe opóźnienie przed głównym błyskiem: **300 ms** (`FUN_004269f4(300)`) |

3. **Weryfikacja możliwości w `qccamavs8992.sys` + rejestrze MainOS:**
   - MainOS `SOFTWARE\OEM\MMO\Camera\RFC\Caps\FlashModes = 59` (`0x3B`).
   - `qccamavs8992.sys` (`0x4b0c72..0x4b0cbe`) tłumaczy `0x3B` na maskę `KSCAMERA_EXTENDEDPROP_FLASH_*` w `[r4+0x740] = 0x1A5` (`ASSISTANT_AUTO|ASSISTANT_ON|SINGLEFLASH|AUTO|ON`), **pomijając bit `0x10` (`KSCAMERA_EXTENDEDPROP_FLASH_REDEYEREDUCTION`)**.
   - **Wniosek:** na fabrycznym Windows 10 Mobile sprzętowa sekwencja impulsów LED red-eye ma zapisany pełny tuning w Chromatix (`4 × [100 ms ON / 15 ms OFF] + 300 ms = 760 ms`), ale jest **wyłączona (`+0xe400 = 0`)** (Windows przekazuje zamiast tego tryb programowego `RedEyeRemoval` w metadanych DMFT, `qccamcore:0x41c718` → `0x56eabc`).
   - Skan instrukcji `movw` w `qccamcore8992.sys` i `qccamrearsensor_primarySMIApp8992.sys` potwierdził, że żaden inny kod nie nadpisuje `+0xe400` / `+0x65d8` w czasie działania.

4. **Dowód z emulacji Unicorn ARM32 (`tests/test_redeye_unicorn.py`):**
   - Bezpośrednie wykonanie `0x43b1bc` potwierdziło `Chromatix + 0x7e28` i `flux = 4.0f`.
   - Bezpośrednie wykonanie `0x41e2dc` na binarnym `qccamcore8992.sys` + `qccamrearsensor`:
     - Case A (fabryczny `enable=0`, `flash=1`, `prop=1`): **0 impulsów, rc=0**.
     - Case B (wymuszony `enable=1`, `flash=1`, `prop=1`): dokładnie **4 impulsy `(LED=3, 100 ms, LED=0, 15 ms)` + `300 ms` = `760 ms`**.
     - Case C/D (`flash=0` lub `prop=0`): **0 impulsów, rc=0**.

### 2.2. Poprawka, prop i status 1:1

- **Prop:** `persist.vendor.camera.talkman.re16.redeye` (domyślnie `0` — dokładnie jak fabryczny Windows `+0xe400 = 0`, 0 impulsów, brak wpływu na istniejący tor lampy).
- **Łatka w `pending/QCamera2-re16-redeye.patch`** (ponieważ wynikowe `out/target/product/talkman/vendor/lib/hw/camera.msm8992.so` jest zablokowane przez Codex F7; żaden z 4 zmienianych plików źródłowych `talkman_flash_logic.h`, `HAL/QCameraParameters.{h,cpp}`, `HAL/QCamera2HWI.cpp` nie koliduje z plikami F7 w `HAL3/`):
  - `QCamera2/util/talkman_flash_logic.h`: dodaje strukturę `redeye_tuning` ze stałymi z Chromatix Windows (`{0, 3, 15, 100, 300}`), pomocniki `redeye_pulse_count()` (= 4), `redeye_total_ms()` (= 760) i szablon `redeye_run()` odwzorowujący `0x41e2dc` (z gwarancją wygaszenia LED przy błędzie I/O w trakcie serii).
  - `QCamera2/HAL/QCameraParameters.{h,cpp}`: zapisuje `m_bRedeyeReduction` w `setRedeyeReduction()`, udostępnia `isRedeyeReductionEnabled()`, a przy `re16.redeye=1` w trybie `m_bLedTorchOnly` ogłasza i obsługuje `FLASH_MODE_RED_EYE` (mapowane na `CAM_FLASH_MODE_AUTO` + flagę `m_bFlashRedeye`).
  - `QCamera2/HAL/QCamera2HWI.cpp`: w `ledStrobeStart()`, po potwierdzeniu potrzeby błysku (ON lub AUTO w ciemności), przy `re16.redeye=1` i aktywnym żądaniu red-eye uruchamia `redeye_run()` przez `QCameraTorch::setTorch(true/false)` + `usleep` (z zachowaniem wszystkich limitów bezpieczeństwa jądra `hill_stage`, `hill.max_level`, wiadra E6) i loguje `RE16_REDEYE_START` / `RE16_REDEYE_DONE`.
  - *(HAL3 `QCamera3HWI.cpp:7120-7142` już przekazuje `ANDROID_CONTROL_AE_MODE_ON_AUTO_FLASH_REDEYE` jako `CAM_FLASH_MODE_AUTO` + `CAM_INTF_PARM_REDEYE_REDUCTION=1` do demona, nie steruje bezpośrednio `QCameraTorch`; sprzętowy red-eye w HAL3 zależy od sprawdzenia natywnej ścieżki lampy E7/F6 na telefonie.)*
- **Zgodność z Windows:** **NIE 1:1 z Windows** (przy `re16.redeye=1`).
  - **1:1:** liczba impulsów (4), czasy ON/OFF/post (100/15/300 ms) i bramkowanie (`flash_required && app_redeye_req`) z `qccamcore:0x41e2dc` + `Chromatix+0xe400..0xe414`; a przy `re16.redeye=0` (domyślnie) brak impulsów jest zgodny z fabrycznym `enable=0`.
  - **Różnice:** `re16.redeye=1` nadpisuje fabryczne `Chromatix+0xe400 = 0`, a impulsy są generowane przez `QCameraTorch::setTorch` (tryb torch z limitem `re16.torchlevel` / `hill.max_level`) zamiast `qccamcore::ConfigureLED(3)` (`LED_FLASH_MODE_PREFLASH`).

### 2.3. Oczekiwane logi i test na telefonie (Red-eye)

- **Warunek wstępny:** dopiero po pozytywnym przejściu kroków 1–6 procedury lampy `E7-full-flash/PROCEDURA-TESTU.md` oraz po scaleniu `pending/QCamera2-re16-redeye.patch` i przebudowie `camera.msm8992.so`.
- **Scena testowa:** `SCENA-TESTOWA.md` (scena B — ciemna, tył, Camera1 z `redeye-reduction=enable` lub `flash-mode=red-eye`, `re16.hillflash=1`, `hill_stage=1`, `torchmax=1`), porównanie `re16.redeye=0` vs `1` (w tym kontrolnie przy jasnej scenie A, gdzie AUTO nie wymaga lampy → 0 impulsów).
- **Oczekiwane logi:**
  - Przy `re16.redeye=0`: brak `RE16_REDEYE_*`.
  - Przy `re16.redeye=1` i wymaganym błysku:  
    `RE16_REDEYE_START pulses=4 on_ms=100 off_ms=15 post_ms=300`  
    4× pary `QCameraTorch: flash-torch (Hill) brightness=...` / `brightness=0`  
    `RE16_REDEYE_DONE pulses=4 rc=0`  
    następnie główny strobe i zapis zdjęcia.
- **Potrzebne zrzuty:** logcat, dmesg (brak `TALKMAN_HILL_OFF_FAULT` i błędów I2C), nagranie 240 fps potwierdzające 4 krótkie impulsy + ok. 300 ms przerwy przed głównym błyskiem.

---

## Build, moduły, SHA-256 i weryfikacja

### Zbudowane moduły (przez `flock $WORK/.android-build.lock`)

| Plik / artefakt | SHA-256 (16 zn.) | Uwagi |
|---|---|---|
| `android-19/out/target/product/talkman/vendor/etc/init/talkman-ois.rc` | `64d3f8f3382be392` | Zbudowany (`m -j12`, 2 s, rc=0) |
| `F9-ois-redeye/pending/kernel-ois-powerdown-standby.patch` | `ae95443563c0c045` | Łatka jądra (`kernel/**` nieedytowane w F9) |
| `F9-ois-redeye/pending/af_live_bridge-re16-ois.patch` | `2626fd7e754b0327` | Czeka na zwolnienie `libtalkman_windows_af.so` (F7) |
| `F9-ois-redeye/pending/QCamera2-re16-redeye.patch` | `84f76d47b90089f5` | Czeka na zwolnienie `camera.msm8992.so` (F7) |

### Testy F9 (`F9-ois-redeye/run-checks.sh`)

- `test_redeye_unicorn.py`: **PASS** (Chromatix `rear==front==Clark`, `0x43b1bc` = `Chromatix+0x7e28`, `0x41e2dc` przypadki A/B/C/D).
- `test_ois_verify.py`: **PASS** (`0AEACA05.dcc` bloki `0x0014..0x0019`, logi telefonu `scene-1213/1217` tryby `1/4/5/6`, `talkman-ois.rc`).
- `patch --dry-run` wszystkich 3 łatek z `pending/`: **PASS**.
- `test_redeye_host.cpp` (g++ `-Wall -Wextra -Werror` na załatanych kopiach): **PASS** (6 grup asercji + bezpieczeństwo gaszenia LED przy błędzie).
- `test_ois_host.c` (gcc `-Wall -Wextra -Wno-unused-parameter -Werror` na załatanej kopii `talkman_eaca_actuator.inc`): **PASS** (default=0 brak I2C, opt-in=1 `0x0520=1` + poll `0x0524`, standby=0 brak I2C, `talkman_ois_mode.h`).
- `sha256sum -c modules.sha256`: **PASS**.

### Regresje (pełny log: `logs/regressions.log`)

| Skrypt `run-checks.sh` | Wynik | Uwagi |
|---|---|---|
| `F9-ois-redeye` | **PASS (rc=0)** | Wszystkie testy F9 (Unicorn, DCC, logi, dry-run łatek, host C/C++, SHA-256) |
| `codex-p2` (COMMON) | **PASS (rc=0)** | Bez regresji |
| `neon-p3` (COMMON) | **PASS (rc=0)** | Bez regresji |
| `front-colour-start` (COMMON) | **PASS (rc=0)** | Bez regresji |
| `E5-la40-color` | **PASS (rc=0)** | Pełna seria (włącznie z Unicorn MICOPT/sRGB) |
| `E7-full-flash` | **PASS (rc=0)** | Pełna seria lampy Hill |
| `E8-hw-jpeg` | FAIL (rc=1) | Wyłącznie archiwalne SHA z wcześniejszych etapów (`icarosd` zmieniony w F3, `sepolicy` zmienione w F2/F4); wszystkie testy funkcjonalne PASS |
| `F1-scena1217` | **PASS (rc=0)** | Pełna seria (włącznie z Unicorn AWB) |
| `F1b-front-turkus` | **PASS (rc=0)** | Pełna seria |
| `F2-poziom1` | FAIL (rc=1) | Wszystkie testy funkcjonalne (C1/I2/A6/A3/host_init_verifier) PASS; `test-artifacts.py:22` sprawdza deltę `vendor_sepolicy.cil` wyłącznie F2 względem E8 (późniejszy etap F4 dopisał reguły GPU Clarity) |
| `F3-dng-pomiar` | FAIL (rc=1) | Wszystkie testy funkcjonalne PASS; 2 archiwalne SHA (`libtalkman_windows_gamma.so` z F4/N1, `camera.msm8992.so` z F4/F7) |
| `F4-isp-bpc-clarity` | FAIL (rc=1) | Wszystkie testy funkcjonalne PASS; 2 archiwalne SHA (`libtalkman_windows_gamma.so` z N1, `camera.msm8992.so` z F7) |
| `F5-cpp-role` | FAIL (rc=1) | Wszystkie testy funkcjonalne PASS; 16 archiwalnych SHA bibliotek `libchromatix_*_cpp_*.so` zmienionych w N1 cz. B |
| `F6-lampa-awb` | FAIL (rc=1) | Wszystkie testy funkcjonalne PASS; 2 archiwalne SHA (`talkman-stock-awbd`, `libtalkman_windows_awb.so` zmienione przez równoległe F7 Codexa) |
| `N1` (`neon-tuning/N1`) | **PASS (rc=0)** | Wszystkie testy cz. A i B PASS |

Żaden test regresyjny nie wykazał błędu ani zmiany wywołanej przez F9. Blokady Neona z `LOCKS.md` zostały zwolnione.

---

## STAN ETAPU

**STAN ETAPU: zakończony offline (testy telefonu odłożone; 3 łatki w `pending/` do scalenia po zwolnieniu blokad F7 i decyzji ws. jądra).**
