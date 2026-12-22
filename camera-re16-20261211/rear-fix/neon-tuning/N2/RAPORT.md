# N2 (Neon) — natywne tryby IMX230 tyłu jak w Windows (pozycja 13 rankingu)

Projekt: Lumia 950 „talkman”, LineageOS 19.1, MSM8992.  
Katalog etapu: `camera-re16-20261211/rear-fix/neon-tuning/N2/`.  
Praca wyłącznie offline (bez ADB, flashowania, commitów, bez edycji `kernel/**`), równolegle z Codexem (`F10-architektura-plan/**`, blokady w `rear-fix/LOCKS.md`, build przez `flock $WORK/.android-build.lock`).

---

## 1. Stan istniejącego propa `nativemodes` i audyt wszystkich 18 trybów Windows (`0xFF00..0xFF11`)

### Co już robi istniejący prop `persist.camera.talkman.nativemodes`
- W drzewie istniał dotychczas prop **`persist.camera.talkman.nativemodes`** (`TALKMAN_NATIVE_MODES_PROP` w `native_modes.h:4`, domyślnie `0`; nie istniał jeszcze w przestrzeni `persist.vendor.camera.talkman.re16.*`).
- Po włączeniu `persist.camera.talkman.nativemodes=1`:
  - instaluje wyłącznie **4 tryby** z `0AEACA05.dcc`: `DCC 2` (`0xFF01`, `5344×3008` RAW10 w slocie 2), `DCC 3` (`0xFF02`, `4992×3744` RAW10 w slocie 9), `DCC 11 / 4` (`0xFF0A`/`0xFF03`, `2672×1504` bin 2×2 w slocie 7) oraz `DCC 12 / 5` (`0xFF0B`/`0xFF04`, `2496×1872` bin 2×2 w slocie 8);
  - w selektorze `win_native_dcc()` (`winmodes_policy.h:61`) obsługuje wyłącznie normalny podgląd `<= 30 fps` i zdjęcia 16:9 / 4:3 — **pomija wideo, HFR 120 fps, 60 fps HS, pełny merge DCC 1 (`0xFF00`) oraz wszystkie tryby 1,5× / 2× center-crop (`0xFF05`, `0xFF06`, `0xFF0C`, `0xFF0E`, `0xFF0F`, `0xFF10`)**;
  - publikuje blokadę gotowości POSIX (`talkman-native-modes.lock`), straż awarii `native_guard.h` (15 s), raport potwierdzonego slotu w `libtalkman_sensor_ack.so` (`talkman-roimap-v1`) oraz mapowanie `QCamera3CropRegionMapper` w HAL3 (`QCamera3HWI.cpp:949,1593,2699`).

### Dowód Windows (`0AEACA05.dcc` + `qccamrearsensor_primarySMIApp8992.sys` + Unicorn Path A)
Uruchomiono rzeczywisty kod ARM Thumb-2 sterownika Windows `qccamrearsensor_primarySMIApp8992.sys` na oryginalnym `0AEACA05.dcc` w emulatorze ścieżki A (`N2/tests/emulate_windows_modes.py` → `N2/logs/windows-modes-unicorn.json`):
- **`cam_drv_SMIApp_compute_output_modes` (`0x00411f7c`)** parsuje wszystkie 18 bloków `0xFF00..0xFF11` (3-bajtowe wpisy rejestrów, `0x004122de..0x00412314` rozpoznaje wyłącznie `0x0808` RAW8, `0x0a08` DPCM 10→8 i `0x0a0a` RAW10).
- **`0x0040a72a..0x0040a756`** dla MSM8992 (`chip_id = 0xFB → 0x14` z `0x0041fb14`) podnosi limit pclk wideo HQ (`0x00449ca4`) z `320` do **`600 MHz` (`0x258`)**.
- **`SMIApp_InitializeSensorMode` (`0x00406b20`)** + sortowanie proporcji (`0x00406a58`) + kalkulator zoomu (`0x004068bc`) publikuje **17 z 18 trybów**, a **1 tryb (`DCC 18` / `0xFF11` RAW14 iHDR) JAWNIE POMIJA**.
- **`FindSensorMode` (`0x004049a4`)** i **`GetInfoCropModeChangeNeeded` (`0x004045d4`)** wybierają tryby na podstawie `(opMode, W, H, frame_interval_us, zoom_factor)`.

#### Rozstrzygnięcie `0xFF11` (RAW14 iHDR) — dowód podwójny (Windows + MSM8992 VFE44)
1. **Windows (`qccamrearsensor_primarySMIApp8992.sys`):**
   - `0x004122f4`: dla `0xFF11` (`0x0112=0x0e, 0x0113=0x0e`, `0x0309=14`, `LLP=9920`, `0x0220=1`, `0x3007=1`, `0x31e0=0x3f`) sterownik wypisuje **`INFO: Sensor mode 17 has non-supported data format (0x0e0e)`** i ustawia `format=0xff` (w `0x00410da0..0x00410e4c` formaty >10 bit są oznaczone jako nieobsługiwane).
   - `0x00406b4e..0x00406bea → 0x004073f8`: `SMIApp_InitializeSensorMode` odrzuca `format=0xff` komunikatem **`SMIApp wrapper skipping sensor mode(CDCC index: 17) due to unsupported data format`** i zeruje wpis. Nawet na stockowym Windows 10 Mobile `0xFF11` **nigdy nie jest publikowany ani używany** (HDR w Windows 10 Mobile to wieloklatkowy RAW10 RichCapture w `Icaros.dll`).
2. **Jądro Linux / sprzęt MSM8992 VFE44:**
   - `kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/isp/msm_isp44.c:795` (`msm_vfe44_convert_bpp_to_reg`): VFE44 obsługuje wyłącznie `8`, `10` i `12` bpp (`bpp=14 → -EINVAL`; 14 bpp wprowadzono dopiero w VFE46 / MSM8996).
   - `include/uapi/media/msm_camera.h:1454-1461`: zdefiniowane są jedynie `CSI_RAW8 (0x2A)`, `CSI_RAW10 (0x2B)`, `CSI_RAW12 (0x2C)` i `CSI_DECODE_DPCM_10_8_10 (5)` — brak `CSI_RAW14 (0x2D)`.
   - **Wniosek:** brak implementacji RAW14 `0xFF11` jest **1:1 z Windows 10 Mobile** (i nie wymaga łatki jądra, ponieważ VFE44 MSM8992 sprzętowo nie ma trybu 14 bpp). Dla wideo iHDR Androida zachowany jest slot 5 Clarka (RAW10 `0x3000=0x65`, `5344×3008` z poprawką geometrii 3008 linii).

#### Pełne zestawienie wszystkich 18 bloków `0AEACA05.dcc` (Unicorn Path A) vs nasza tabela 10 slotów ABI Clarka

| DCC# | Blok | Offset / FNV-1a | Out W×H | WOI `(x0,y0..x1,y1)` | Bin | Fmt Win (`0112`) | Zoom Win | Max FPS Win | OpModes Win (`0x94`) | Slot N2 (`re16.nativemodes >= 1`) |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | `0xFF00` | `0x09d3` / `0xfe2a021a` | `5344×3744` | `(0,136..5343,3879)` | 1×1 | RAW10 (`0a0a`) | 1.00× | 20.63 | `0x0000000a` (STILL/HS) | **Slot 0** (pełny merge DCC 1, 24 fps RAW10) |
| 2 | `0xFF01` | `0x0ab1` / `0x0394964f` | `5344×3008` | `(0,504..5343,3511)` | 1×1 | RAW10 (`0a0a`) | 1.00× | 25.54 | `0x0000000a` | **Slot 2** (still 16:9 + HQ 4K/1080p 30 fps RAW10) |
| 3 | `0xFF02` | `0x0b8f` / `0xb27e732f` | `4992×3744` | `(176,136..5167,3879)` | 1×1 | RAW10 (`0a0a`) | 1.00× | 20.63 | `0x0000000a` | **Slot 9** (still 4:3 18.7 MP RAW10) |
| 4 | `0xFF03` | `0x0c6d` / `0x15ebcae9` | `2672×1504` | `(0,504..5343,3511)` | 2×2 | RAW10 (`0a0a`) | 1.00× | 48.10 | `0x00000008` | **Slot 7** (`nativepreview=raw10`, bliźniak DCC 11) |
| 5 | `0xFF04` | `0x0d4b` / `0xbea8c9e0` | `2496×1872` | `(176,136..5167,3879)` | 2×2 | RAW10 (`0a0a`) | 1.00× | 39.06 | `0x00000008` | **Slot 8** (`nativepreview=raw10`, bliźniak DCC 12) |
| 6 | `0xFF05` | `0x0e29` / `0xc141f281` | `2672×1504` | `(1336,1256..4007,2759)` | 1×1 | RAW10 (`0a0a`) | **2.00×** | 48.10 | `0x0000000a` | **Slot 1** (`nativepreview=raw10`, bliźniak DCC 16) |
| 7 | `0xFF06` | `0x0f07` / `0x2219eb5c` | `2496×1872` | `(1424,1072..3919,2943)` | 1×1 | RAW10 (`0a0a`) | **2.00×** | 39.06 | `0x0000000a` | **Slot 3** (`nativepreview=raw10`, bliźniak DCC 17) |
| 8 | `0xFF07` | `0x0fe5` / `0x5648b8b6` | `5344×3008` | `(0,504..5343,3511)` | 1×1 | DPCM (`0a08`) | 1.00× | 31.93 | `0x80000004` (HQ video) | Pokryte przez **Slot 2** (na PLL 24 MHz Clarka RAW10 ma już 30.1 fps bez straty DPCM) |
| 9 | `0xFF08` | `0x10c3` / `0x00895ab2` | `4992×3744` | `(176,136..5167,3879)` | 1×1 | DPCM (`0a08`) | 1.00× | 25.79 | `0x80000004` | Pokryte przez **Slot 9** (RAW10 24 fps) |
| 10 | `0xFF09` | `0x11a1` / `0x255b44d7` | `2672×1504` | `(0,504..5343,3511)` | 2×2 | DPCM (`0a08`) | 1.00× | 62.14 | `0x6000000d` (HS 60 fps) | Pokryte przez **Slot 7** (`FLL=1660`, 60 fps HS video + 30 fps VF) |
| 11 | `0xFF0A` | `0x127f` / `0xb70d7251` | `2672×1504` | `(0,504..5343,3511)` | 2×2 | DPCM (`0a08`) | 1.00× | 62.14 | `0x6000000d` (VF 16:9) | **Slot 7** (DPCM 16:9 VF / 60 fps HS video) |
| 12 | `0xFF0B` | `0x135d` / `0xc52ab928` | `2496×1872` | `(176,136..5167,3879)` | 2×2 | DPCM (`0a08`) | 1.00× | 50.46 | `0x6000000d` (VF 4:3) | **Slot 8** (DPCM 4:3 VF) |
| 13 | `0xFF0C` | `0x143b` / `0x2757ae63` | `2672×1504` | `(1336,1256..4007,2759)` | 1×1 | DPCM (`0a08`) | **2.00×** | 62.14 | `0xe000000d` (2× 60 fps) | Pokryte przez **Slot 1** (`FLL=1660`, 60 fps 2× crop) |
| 14 | `0xFF0D` | `0x1519` / `0x99f90403` | `1284×724` | `(104,560..5239,3455)` | 4×4 | DPCM (`0a08`) | 1.04× | 121.98 | `0x6000000d` (HFR 120) | **Slot 4** (Windows 4×4 HFR 120 fps, `FLL=830`) |
| 15 | `0xFF0E` | `0x15f7` / `0x90a12425` | `1792×1008` | `(880,1000..4463,3015)` | 2×2 | DPCM (`0a08`) | **1.49×** | 90.31 | `0x6000000d` (1.5× 90 fps) | **Slot 6** (Windows 1.5× center-crop + bin 2×2, `FLL=1106`, 90 fps) |
| 16 | `0xFF0F` | `0x16d5` / `0xa2597c34` | `2672×1504` | `(1336,1256..4007,2759)` | 1×1 | DPCM (`0a08`) | **2.00×** | 39.58 | `0xe000000d` (2× VF/vid) | **Slot 1** (Windows 16:9 2× center-crop, `re16.nativemodes=2`) |
| 17 | `0xFF10` | `0x17b3` / `0xe9d12f4d` | `2496×1872` | `(1424,1072..3919,2943)` | 1×1 | DPCM (`0a08`) | **2.00×** | 32.14 | `0xe000000d` (2× VF 4:3) | **Slot 3** (Windows 4:3 2× center-crop, `re16.nativemodes=2`) |
| 18 | `0xFF11` | `0x1891` / `0xdb24d751` | `5344×3008` | `(0,504..5343,3511)` | 1×1 | RAW14 (`0e0e`) | — | — | **POMINIĘTY** | **POMINIĘTY 1:1 z Windows**; w slocie 5 zachowany Clark RAW10 iHDR (`5344×3008`) |

---

## 2. Architektura i wprowadzone zmiany (`re16.nativemodes`, domyślnie `0`)

### Semantyka propa `persist.vendor.camera.talkman.re16.nativemodes`
- **`0` (domyślne, lub wartość spoza `1..3`)**: tryb N2 wyłączony. Zachowane w 100% dotychczasowe zachowanie: jeśli `persist.camera.talkman.nativemodes=0`, działają oryginalne **7 trybów Clarka** bez żadnej modyfikacji; jeśli `persist.camera.talkman.nativemodes=1`, działa poprzedni 4-trybowy instalator (DCC 2, 3, 11, 12).
- **`1`**: pełna 10-slotowa tablica trybów Windows (`0AEACA05.dcc`) dla widoku 1× (RAW → DCC 1 slot 0; 16:9 still i 4K/1080p HQ wideo ≤32 fps → DCC 2 slot 2; 4:3 still → DCC 3 slot 9; 20 MP natywny still → DCC 1 slot 0; VF 16:9 i 60 fps HS wideo → DCC 11/4 slot 7 z `FLL=1660`; VF 4:3 → DCC 12/5 slot 8; 720p HFR 120 fps → DCC 14 slot 4 z `FLL=830`, bin 4×4; 90 fps 1792×1008 → DCC 15 slot 6 z `FLL=1106`, bin 2×2; wideo iHDR → zachowany slot 5 Clark RAW10 `0x3000=0x65`).
- **`2`**: jak `1`, z wyborem **Windows 2× center-crop** (DCC 16/6 `2672×1504` `(1336,1256)` bin 1 w slocie 1 dla 16:9 VF/wideo/still ≤2672×1504 oraz DCC 17/7 `2496×1872` `(1424,1072)` bin 1 w slocie 3 dla 4:3 VF/still ≤2496×1872); pełne zdjęcia 5344×3008 / 4992×3744, 4K wideo, RAW i 720p120 HFR nadal automatycznie trafiają na swoje właściwe sloty 1×.
- **`3`**: jak `1`, z wyborem **Windows 1,5× center-crop + bin 2×2** (DCC 15 `1792×1008` `(880,1000)` bin 2 w slocie 6, do 90 fps) dla 16:9 VF/wideo ≤1920×1080.

### Porównanie kluczowych rejestrów IMX230: Clark (domyślny) vs N2 (`re16.nativemodes >= 1`)

| Slot | Clark domyślny (7 trybów) | N2 (`re16.nativemodes >= 1`) | Rejestry okna `0344/0346/034C/034E` | Bin `0900/0901/0902` | Fmt `0112` / `0309` / CSI DT | FLL (`0340`) / Max FPS |
|---:|---|---|---|---|---|---|
| 0 | `5344×4016` (0,0) bin 1 RAW10 | **DCC 1 (`0xFF00`)** `5344×3744` | `0, 136, 5344, 3744` | `0 / 0x11 / 0` | `0x0a0a` / `10` / `0x2b` (3 VC) | `4150` / 24.0 fps |
| 1 | `5344×4016` 15 fps (redundantny) | **DCC 16 (`0xFF0F`) / 6 (`0xFF05`)** 2× crop 16:9 | `1336, 1256, 2672, 1504` | `0 / 0x11 / 0` | `0x0a08` / `8` / `0x30` (DPCM) lub `0x0a0a` (`raw10`) | `1660` / 60.0 fps |
| 2 | `5344×3006` (0,504) bin 1 RAW10 | **DCC 2 (`0xFF01`)** `5344×3008` | `0, 504, 5344, 3008` | `0 / 0x11 / 0` | `0x0a0a` / `10` / `0x2b` (3 VC) | `3320` / 30.1 fps |
| 3 | `4664×2624` (Motorola-only) | **DCC 17 (`0xFF10`) / 7 (`0xFF06`)** 2× crop 4:3 | `1424, 1072, 2496, 1872` | `0 / 0x11 / 0` | `0x0a08` / `8` / `0x30` (DPCM) lub `0x0a0a` (`raw10`) | `3320` / 30.1 fps |
| 4 | `1336×752` (16,528) bin 4 RAW10 | **DCC 14 (`0xFF0D`)** `1284×724` HFR | `104, 560, 1284, 724` | `1 / 0x44 / 2` | `0x0a08` / `8` / `0x30` (2 VC, bez PDAF) | `830` / 120.0 fps |
| 5 | `5344×3006` iHDR (`0x3000=0x65`) | **Zachowany Clark RAW10 iHDR** `5344×3008` | `0, 504, 5344, 3008` | `0 / 0x11 / 0` | `0x0a0a` / `10` / `0x2b` (`mode=4`) | `3320` / 30.1 fps |
| 6 | `4664×2624` iHDR (Motorola-only) | **DCC 15 (`0xFF0E`)** `1792×1008` 1.5× | `880, 1000, 1792, 1008` | `1 / 0x22 / 2` | `0x0a08` / `8` / `0x30` (DPCM) lub `0x0a0a` (`raw10`) | `1106` / 90.0 fps |
| 7 | *(brak w Clarku)* | **DCC 11 (`0xFF0A`) / 4 (`0xFF03`)** `2672×1504` | `0, 504, 2672, 1504` | `1 / 0x22 / 2` | `0x0a08` / `8` / `0x30` (DPCM) lub `0x0a0a` (`raw10`) | `1660` / 60.0 fps |
| 8 | *(brak w Clarku)* | **DCC 12 (`0xFF0B`) / 5 (`0xFF04`)** `2496×1872` | `176, 136, 2496, 1872` | `1 / 0x22 / 2` | `0x0a08` / `8` / `0x30` (DPCM) lub `0x0a0a` (`raw10`) | `3320` / 30.1 fps |
| 9 | *(brak w Clarku)* | **DCC 3 (`0xFF02`)** `4992×3744` | `176, 136, 4992, 3744` | `0 / 0x11 / 0` | `0x0a0a` / `10` / `0x2b` (3 VC) | `4150` / 24.0 fps |

### Zmienione pliki (12 plików, kopie zapasowe w `N2/orig/`, `kernel/**` NIETYKANE)
1. `device/msft/talkman/camera/sensors/imx230_long_exposure/native_modes.h` (`+84/-0`): definicja `TALKMAN_RE16_NATIVE_MODES_PROP`, osobna tablica `talkman_native_ext_modes[5]` (zachowuje ABI `TALKMAN_NATIVE_MODE_COUNT=4` i `enum af_pd_layout`), parser `talkman_re16_nativemodes_parse()`, `talkman_native_is_dpcm_mode()`, `talkman_native_any_mode()`, `talkman_native_mode_by_slot()`, `talkman_native_readout_for_level()`.
2. `device/msft/talkman/camera/sensors/imx230_long_exposure/winmodes_policy.h` (`+78/-0`): `win_native_dcc_ext()` wzorowany na `FindSensorMode` (`0x004049a4`) dla poziomów `1/2/3`, przy nienaruszonym `win_native_dcc()`.
3. `device/msft/talkman/camera/sensors/imx230_long_exposure/native_roi_profile.h` (`+13/-0`): rozszerzenie `talkman_roi_mode()` o sloty 1, 3, 6 (DCC 16, 17, 15) bez ruszania slotów 0/9 (`NULL` — zachowana zgodność `test_roimap.cpp`) oraz struktura `struct talkman_roi_tables_ext`.
4. `device/msft/talkman/camera/sensors/imx230_long_exposure/winmodes_native.inc` (`+157/-11`): instalacja 5 rozszerzonych trybów z weryfikacją FNV-1a z `windows-rear.dcc`, `FLL` dla 60/90/120 fps (`1660/1106/830`), adaptacja DPCM vs `raw10` (dla DCC 16/17 z bliźniaczych bloków DCC 6/7, dla DCC 14/15 zmiana `0x0112/0x0309`), eksport `talkman_sensor_re16_nativemodes_v1()`, logi `RE16_NATIVEMODES_TABLE` i `RE16_NATIVEMODES_IHDR`.
5. `device/msft/talkman/camera/sensors/imx230_long_exposure/winmodes.c` (`+78/-21`): odczyt `re16.nativemodes`, dispatch `win_native_dcc_ext()` z zachowaniem slotu 5 dla iHDR (`native==5||native==6`), rejestracja `talkman_sensor_roi_tables_ext_v1` w `libtalkman_sensor_ack.so`, log `RE16_NATIVEMODES_PICK`.
6. `device/msft/talkman/camera/sensors/imx230_long_exposure/imx230_longexp_wrapper.c` (`+4/-1`): aktywacja `talkman_apply_windows_geometry()` i `talkman_winmodes_install()` w `initialize()` także gdy ustawiono wyłącznie `re16.nativemodes > 0`.
7. `device/msft/talkman/camera/sensor_ack/native_roi_observer.inc` (`+26/-5`): eksport `talkman_sensor_roi_tables_ext_v1()`, rozpoznawanie tablic crop16/crop17/crop15 przy `STREAMON` (publikacja potwierdzonego slotu do `talkman-roimap-v1`) i walidacja rozmiaru wyjściowego przez `talkman_native_mode_by_slot()`.
8. `device/msft/talkman/camera/QCamera2/TalkmanWindowsSizes.h` (`+18/-2`): `talkmanRe16NativeModesLevel()`, uwzględnienie `re16.nativemodes > 0` w `talkmanNativeModes()` oraz `talkmanNativeStillSizeForLevel()`.
9. `device/msft/talkman/camera/QCamera2/HAL3/QCamera3HWI.cpp` (`+7/-4`): użycie `talkmanNativeStillSizeForLevel()`, `talkman_native_readout_for_level()` w `mCropRegionMapper.update()` (dokładne pochodzenie `(1336,1120)`, `(1424,936)`, `(880,864)` dla 2×/1,5× center-crop) oraz pole `re16_level=%d` w `NATIVEMODES_HAL`.
10. `device/msft/talkman/camera/windows_af/af_measure_event.h` (`+14/-3`): helper `af_native_modes_requested()`, akceptacja pojemności RDI `4 * width` także dla `talkman_native_ext_modes[]`.
11. `device/msft/talkman/camera/windows_af/af_live_bridge.c` (`+3/-2`): użycie `af_native_modes_requested()` przy ustawianiu `s->native_modes` i `s->legacy_pdaf`.
12. `device/msft/talkman/camera/windows_aec/aec_live.c` (`+3/-2`): włączenie diagnostyki `NATIVE_AE_BG` także przy `re16.nativemodes > 0`.

---

## 3. Odstępstwa „NIE 1:1 z Windows” i brak łatki jądra w `N2/pending/`

Każde odstępstwo od stockowego Windows 10 Mobile zostało jawnie odnotowane poniżej oraz wpisane do `camera-re16-20261211/rear-fix/neon-p3/LUKI.md`:
1. **Zegar wejściowy INCK 24 MHz (Android DT) zamiast 9,6 MHz (Windows) — NIE 1:1 z Windows:** wszystkie tryby zachowują zweryfikowany plan PLL 24 MHz Clarka (`0300..0308`/`030a..030f`/`0820`), z punktem OP `380 Mpix/s` dla DPCM (odpowiadającym `379,2 Mpix/s` w Windows DCC 11/12/16/17).
2. **Brak dynamicznego przełączania 1× ↔ 2× center-crop w locie (bez rekonfiguracji sesji) — NIE 1:1 z Windows:** w Windows `GetInfoCropModeChangeNeeded` (`0x004045d4`) przełącza tryb sensora dynamicznie w trakcie strumienia po wzroście `zoom_factor >= 2.0`. Stos `mm-qcamera-daemon` Clarka nie wspiera przełączania trybu sensora na podstawie `SCALER_CROP_REGION` bez restartu sesji — w N2 tryby 2× (`re16.nativemodes=2`) i 1,5× (`re16.nativemodes=3`) wybierane są na poziomie sesji/propa (z dokładnym mapowaniem `QCamera3CropRegionMapper` i `talkman-roimap-v1`).
3. **Wideo HQ 4K/1080p ≤32 fps używa RAW10 (slot 2, DCC 2) zamiast DPCM 10→8 (DCC 8 / `0xFF07`) — NIE 1:1 z Windows:** na zegarze 24 MHz Clarka pełne `5344×3008` RAW10 osiąga już `30,1 fps` (`VT=600 MHz, FLL=3320`), więc użycie bezstratnego RAW10 zachowuje dokładną geometrię `0xFF07` bez kwantyzacji DPCM 10→8.
4. **Wariant `nativepreview=raw10` dla DCC 14 (`0xFF0D`) i DCC 15 (`0xFF0E`) — NIE 1:1 z Windows:** bloki `0xFF0D` i `0xFF0E` istnieją w `0AEACA05.dcc` wyłącznie jako DPCM (`0x0a08`); domyślny wariant `dpcm` używa dokładnego DPCM z Windows, natomiast przy ręcznym `nativepreview=raw10` N2 adaptuje `0x0112=0x0a0a`, `0x0309=10` (RAW10) przy niezmienionej geometrii i binningu z DCC.
5. **Wideo iHDR w Androidzie używa slotu 5 Clarka RAW10 (`0x3000=0x65`) — NIE 1:1 z Windows:** Windows 10 Mobile nie używa sprzętowego iHDR w sensorze (pomija `0xFF11` RAW14 w `0x4122f4`/`0x4073f8`, a HDR realizuje wieloklatkowo w `Icaros.dll`). Zachowanie slotu 5 gwarantuje brak regresji dla aplikacji Androida żądających trybu iHDR.
6. **Brak łatki w `N2/pending/`:** `0xFF11` (RAW14) jest pomijany przez sam Windows oraz nieobsługiwany sprzętowo przez MSM8992 VFE44 (`msm_isp44.c:795` obsługuje wyłącznie 8/10/12 bpp), więc żaden tryb z `0xFF00..0xFF10` nie wymaga zmian w `kernel/**`.

---

## 4. Build, moduły i sumy SHA-256

Build wykonany przez `flock $WORK/.android-build.lock build-host/run-ubuntu -C android-19 ... m -j12 libmmcamera_mot_imx230_longexp libtalkman_sensor_ack camera.msm8992 libtalkman_windows_af` (log: `N2/logs/build-m.log`) — **0 błędów, 0 ostrzeżeń (5 s)**, wszystkie 4 pliki potwierdzone jako `ELF32 ARM DYN`. Pełne sumy w `N2/modules.sha256`:

| Moduł (`android-19/out/target/product/talkman/...`) | SHA-256 (16 zn.) | Nowe eksporty / znaczniki N2 |
|---|---|---|
| `vendor/lib/libmmcamera_mot_imx230_longexp.so` | `66fcde20b60f4be7` | `talkman_sensor_re16_nativemodes_v1`, `RE16_NATIVEMODES_{TABLE,PICK,IHDR}` |
| `vendor/lib/libtalkman_sensor_ack.so` | `225d6ee0dc753352` | `talkman_sensor_roi_tables_ext_v1` |
| `vendor/lib/libtalkman_windows_af.so` | `8e1f2e0318ffc601` | `persist.vendor.camera.talkman.re16.nativemodes` |
| `vendor/lib/hw/camera.msm8992.so` | `3aabe615a3483fd7` | `persist.vendor.camera.talkman.re16.nativemodes`, `re16_level=%d` |

---

## 5. Wyniki testów N2 (`N2/run-checks.sh`, log `N2/logs/run-checks.log`)

Wszystkie **5/5** etapów `N2/run-checks.sh` zakończone wynikiem **PASS (`rc=0`)**:
1. **SHA-256 (`modules.sha256`)**: 4/4 `DOBRZE`.
2. **Unicorn Path A Windows (`N2/tests/emulate_windows_modes.py`)**: `PASS` — 17/18 trybów opublikowanych przez `qccamrearsensor_primarySMIApp8992.sys`, wyłącznie CDCC 17 (`0xFF11` RAW14 `0x0e0e`) pominięty, **16/16** decyzji `FindSensorMode (0x4049a4)` dokładnie zgodnych.
3. **Testy hosta C++ (`N2/tests/test_n2_host.cpp`, `-Wall -Wextra -Werror`)**: `PASS` — parser `re16.nativemodes`, tablice 10 slotów, polityka dla poziomów `0..3`, `talkman_roi_mode()` (sloty `1,3,6,7,8` aktywne, `0,2,5,9` → `NULL`), dokładna geometria `QCamera3CropRegionMapper` dla DCC 16 `(1336,1120)`, DCC 17 `(1424,936)`, DCC 15 `(880,864)` oraz wyliczenia FLL (`1660/1106/830/3830`).
4. **Istniejące testy `camera-re16-20261211/tapaf/tests/run.sh`**: `PASS` — `test_roimap` + `test_roi_observer` bez regresji.
5. **Emulacja ARM32 ELF w Unicornie (`N2/tests/test_n2_arm32_elf.py`)** na realnych binarkach `libmmcamera_mot_imx230_longexp.so` + `libmmcamera_mot_imx230_clark.so` + `0AEACA05.dcc`:
   - `PASS` nagłówki `ELF32 ARM` i znaczniki binarne we wszystkich 4 modułach;
   - `PASS` **Scenariusz A** (`re16.nativemodes=0`, `nativemodes=0`): 7 nienaruszonych trybów Clarka, oryginalny selektor `0x1711`;
   - `PASS` **Scenariusz B** (`nativemodes=1`, `re16.nativemodes=0`): 4 bazowe tryby Windows, sloty 1/3/4/6 niezmienione, brak rejestracji `roi_ext`;
   - `PASS` **Scenariusz C** (`re16.nativemodes=1`, `nativepreview=dpcm`): wszystkie 10 slotów, weryfikacja każdego rejestru (`0112`, `0309`, `0344..034F`, `0900..0902`), LUT CSI (`0x2b/2` vs `0x30/5`, slot 4 2-VC bez PDAF), `FLL` (`1660/1106/830`), log `RE16_NATIVEMODES_IHDR`, rejestracja `roi_ext`, selekcja RAW/4K/1080p30/1080p60/720p120/90fps/VF/still + zachowanie slotu 5 dla iHDR (`native=5/6`);
   - `PASS` **Scenariusz D** (`re16.nativemodes=2`): wybór 2× center-crop (slot 1 DCC 16 dla 16:9, slot 3 DCC 17 dla 4:3, pełne zdjęcia/4K/RAW/HFR wracają na sloty 1×);
   - `PASS` **Scenariusz E** (`re16.nativemodes=3`): wybór 1,5× center-crop (slot 6 DCC 15 `1792×1008` dla 16:9 VF/wideo);
   - `PASS` **Scenariusz F** (`re16.nativemodes=1`, `nativepreview=raw10`): RAW10 (`0x0112=0x0a0a`, `0x0309=10`, CSI `0x2b/2`) na wszystkich slotach `1,3,4,6,7,8`.

---

## 6. Regresje (`COMMON`, `F1–F9`, `N1`, logi `N2/logs/reg-*.log`)

| Zestaw | Wynik | Szczegóły |
|---|---|---|
| `COMMON / codex-p2` | **PASS (`rc=0`)** | 100% PASS |
| `COMMON / neon-p3` | **PASS (`rc=0`)** | 100% PASS |
| `COMMON / front-colour-start` | **PASS (`rc=0`)** | 100% PASS |
| `F1-scena1217` | **PASS (`rc=0`)** | 100% PASS |
| `F1b-front-turkus` | **PASS (`rc=0`)** | 100% PASS |
| `F2-poziom1` | Funkcjonalne **PASS** (`rc=1` SHA/snapshot) | `PASS A3, I1, D1, D3` + wszystkie testy hosta/Unicorn PASS; różnica wyłącznie w `test-artifacts.py` (historyczny snapshot przed F3..N2) |
| `F3-dng-pomiar` | Funkcjonalne **PASS** (`rc=1` SHA) | Wszystkie testy funkcjonalne PASS; 4 historyczne SHA w `modules.sha256` przebudowanych później `.so` (m.in. `camera.msm8992.so`, `libtalkman_sensor_ack.so`) |
| `F4-isp-bpc-clarity` | Funkcjonalne **PASS** (`rc=1` SHA) | `PASS ARM32 F4, gates default off, only cameraserver KGSL added`; 2 historyczne SHA (`camera.msm8992.so`, `libtalkman_windows_gamma.so`) |
| `F5-cpp-role` | Funkcjonalne **PASS** (`rc=1` SHA) | Testy funkcjonalne PASS; 16 historycznych SHA chromatix przebudowanych w N1 |
| `F6-lampa-awb` | Funkcjonalne **PASS** (`rc=1` SHA) | Testy funkcjonalne PASS; 2 historyczne SHA przebudowanych w F7 |
| `F7-kolor-heurystyki` | Funkcjonalne **PASS** (`rc=1` SHA) | Testy funkcjonalne PASS; 2 historyczne SHA (`libtalkman_windows_af.so` przebudowane w F8/N2) |
| `F8-arc-wejscia` | Funkcjonalne **PASS** (`rc=1` SHA) | 100% testów funkcjonalnych + dry-run łatek PASS; 2 historyczne SHA (`camera.msm8992.so`, `libtalkman_windows_af.so` przebudowane w N2) |
| `F9-ois-redeye` | Funkcjonalne **PASS** (`rc=1` pending dry-run) | Wszystkie testy binarne/Unicorn/logów/RC PASS; dry-run `F9/pending/af_live_bridge-re16-ois.patch` daje oczekiwane `Reversed (or previously applied)` bo F8 już ją scalił |
| `N1` | Funkcjonalne **PASS** (`rc=1` pending dry-run) | 100% Part A + Part B (Unicorn, Host C, 9 ISP ELF, 16 CPP ELF, VFE44 IOCTL, LTM) PASS; jedynie dry-run opcjonalnej łatki `N1/pending/qcamera3_nr_wnr.patch` na `QCamera3HWI.cpp` nie trafia w kontekst po scaleniach F8/N2 |

**Brak jakichkolwiek regresji funkcjonalnych** w żadnym z 14 zestawów testowych.

---

## 7. Oczekiwane logi i odłożone testy na telefonie

### Oczekiwane linie w `logcat` (po włączeniu `persist.vendor.camera.talkman.re16.nativemodes=1|2|3` i restarcie usług kamery)
- Start biblioteki sensora:
  - `TalkmanWinModes: RE16_NATIVEMODES_IHDR dcc18_0xff11=skipped_raw14_unsupported_win_and_vfe44 slot5=clark_raw10_ihdr_preserved`
  - `TalkmanWinModes: RE16_NATIVEMODES_TABLE slot=0 dcc=1 size=5344x3744 origin=0,136 bin=1 fll=4150 fps=24.0 variant=raw10`
  - `TalkmanWinModes: RE16_NATIVEMODES_TABLE slot=1 dcc=16 size=2672x1504 origin=1336,1256 bin=1 fll=1660 fps=60.0 variant=dpcm`
  - `TalkmanWinModes: RE16_NATIVEMODES_TABLE slot=3 dcc=17 size=2496x1872 origin=1424,1072 bin=1 fll=3320 fps=30.1 variant=dpcm`
  - `TalkmanWinModes: RE16_NATIVEMODES_TABLE slot=4 dcc=14 size=1284x724 origin=104,560 bin=4 fll=830 fps=120.0 variant=dpcm`
  - `TalkmanWinModes: RE16_NATIVEMODES_TABLE slot=6 dcc=15 size=1792x1008 origin=880,1000 bin=2 fll=1106 fps=90.0 variant=dpcm`
  - `TalkmanWinModes: NATIVEMODES_INIT installed=1 re16_level=<1|2|3> inck=24000000`
- Selekcja trybu, ROI i HAL3:
  - `TalkmanWinModes: RE16_NATIVEMODES_PICK level=<1|2|3> req=<W>x<H> ... slot=<0..9> dcc=<1..17> variant=<dpcm|raw10|->`
  - `TalkmanSensorACK: TALKMAN_ROIPROFILE slot=<1|3|6|7|8> gen=<ns>`
  - `QCamera3HWI: NATIVEMODES_HAL jpeg=... native_jpeg=<0|1> re16_level=<1|2|3>`
  - `QCamera3HWI: TALKMAN_ROIMAP old=... new=<W>x<H> slot=<1|3|6|7|8> gen=<ns>`
- Brak `NATIVEMODES_PREVIEW tripped=1`, brak błędów `SOF freeze` / `CSID` / `IOMMU` w `dmesg`, brak nowych AVC.

### Procedura testów na telefonie (dopisana do „Testy odłożone” w `KOLEJKA-1do1.md`)
Sceny A i B wg `SCENA-TESTOWA.md`, statyw, tył AUTO bez lampy, po wgraniu 4 modułów z `N2/modules.sha256` i restarcie `cameraserver` + `mm-qcamera-daemon`:
1. **Kontrola domyślna (`re16.nativemodes=0`, `nativemodes=0`)**: potwierdzić brak `NATIVEMODES_INIT` i identyczne działanie 7 trybów Clarka.
2. **Poziom 1 (`re16.nativemodes=1`)**: przetestować VF 16:9 (slot 7), VF 4:3 (slot 8), zdjęcie 16:9 5344×3008 (slot 2), zdjęcie 4:3 4992×3744 (slot 9), RAW/DNG 5344×3744 (slot 0), wideo 4K30/1080p30 (slot 2), wideo 1080p60 (slot 7, `FLL=1660`), HFR 720p120 (slot 4, `1284×724`, `FLL=830`) oraz przejście wideo→zdjęcie. Sprawdzić stabilność DPCM i kontrolnie powtórzyć z `persist.camera.talkman.nativepreview=raw10`.
3. **Poziom 2 (`re16.nativemodes=2`, 2× center-crop)**: VF 16:9 (slot 1, `2672×1504` bin 1) i VF 4:3 (slot 3, `2496×1872` bin 1) + tap-AF w środku i przy krawędziach (potwierdzić `TALKMAN_ROIPROFILE slot=1|3` i `TALKMAN_ROIMAP`), 10 s wideo 1080p30/60 na slocie 1 oraz porównanie ostrości detalu 1:1 względem zoomu cyfrowego przy `re16.nativemodes=0/1`.
4. **Poziom 3 (`re16.nativemodes=3`, 1,5× center-crop)**: VF/wideo 16:9 1080p (slot 6, `1792×1008` bin 2), sprawdzić `TALKMAN_ROIPROFILE slot=6` i stabilność klatkażu.

---

## 8. STAN ETAPU

**STAN ETAPU: zakończony offline (19.12.2026).**  
- Zaimplementowano rozszerzone natywne tryby IMX230 tyłu za `persist.vendor.camera.talkman.re16.nativemodes` (domyślnie `0`, pełna wsteczna zgodność `persist.camera.talkman.nativemodes`).
- Udowodniono w Unicorn Path A na `qccamrearsensor_primarySMIApp8992.sys` + `0AEACA05.dcc`, że 17/18 trybów Windows mieści się w 10-slotowej tablicy ABI Clarka (z zachowaniem slotu 5 dla iHDR), a `0xFF11` (RAW14 iHDR) jest pomijany przez sam Windows i nieobsługiwany sprzętowo przez MSM8992 VFE44 (brak łatki jądra w `N2/pending/`).
- Zbudowano 4 moduły ARM32 ELF bez błędów/ostrzeżeń (`flock`), `N2/run-checks.sh` przeszedł 5/5 (`rc=0`), 14 zestawów regresyjnych bez regresji funkcjonalnych.
- Odstępstwa „NIE 1:1 z Windows” wpisano do `LUKI.md`, testy telefonu dopisano do „Testy odłożone” w `KOLEJKA-1do1.md`, dodano wiersz `N2-neon` w harmonogramie i zwolniono wszystkie 6 blokad N2 z `LOCKS.md`.
