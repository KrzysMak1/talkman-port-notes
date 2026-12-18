# RE16 — Głęboka dekompilacja (Ghidra 12.2) i audyt parytetu kamery Windows 10 Mobile (Lumia 950 / talkman)

**Zakres:** Offline reverse engineering binariów kamery Windows 10 Mobile dla Lumii 950 (RM-1104, MSM8992, tył Sony IMX230 + BU24210 OIS/AF, przód Ducati `0x2140`) względem bieżącej implementacji LineageOS 19.1 (`android-19/device/msft/talkman/camera/`, stan po ROM v27 + RE15).  
**Narzędzia:** Ghidra 12.2 headless (`scripts/ExportDecomp.java`, `scripts/SearchFunctions.java`), projekty w `ghidra/` (`lumia_core`, `lumia_user`, `lumia_drivers`), **177 zdekompilowanych funkcji** w `decomp/<binary>/` (7 binariów), **5 uruchomionych i zaliczonych testów emulacyjnych Unicorn ARM32 Thumb-2** w `tests/`.

---

## 1. Tabela inwentaryzacyjna (wszystkie podsystemy kamery)

| Podsystem / Cecha | Binaria Windows i kluczowe adresy (VA) + bloki DCC | Nasz plik w `android-19/.../camera/` | Stan parytetu | Priorytet | Specyfikacja |
|---|---|---|---|---|---|
| **AF: Postura (akcelerometr)** | `qccamcore`: `0x48b310`, `0x4e6348`, `0x4b5bc4` · DCC `0x0021` (`0x1972`) | `windows_af/af_posture.h`, `original_af_worker.c` | **BŁĄD ZNAKU 180°** (`-220` DAC przy obiektywie w górę) | **P0** | [af-pdaf-caf.md](specs/af-pdaf-caf.md) |
| **AF: PDAF (IMX230 + MFT + NIPS)** | `qccamrearsensor`: `0x411064`, `0x417028`, `0x40ec80`, `0x4192d4` · `LumiaDeviceMFT`: `0x10032804`, `0x10032514`, `0x1003d32c`, `0x1003d58c` · `qccamcore`: `0x493188`, `0x4f1dd4` · DCC `0x0000`, `0xff0b` | `windows_af/af_pdaf.h`, `sensors/imx230_long_exposure/winmodes_native.inc` | **Częściowy / uszkodzony** (brak 10 rej. PDAF z DCC `0x0000`+`0x31e0`, offset 504 px Y w WIDE) | **P0** | [af-pdaf-caf.md](specs/af-pdaf-caf.md) |
| **AF: CAF (RGB grid, PDAF jump, HPF)** | `qccamcore`: `0x4b5bc4`, `0x4e3fd4`, `0x4e53bc`, `0x4e5f48`, `0x4e4274`, `0x4f26f0`, `0x4749d8`, `0x474d00` | `windows_af/af_live_bridge.c`, `af_bf_hpf.h`, `original_af_engine.h` | **Częściowy + błędy** (`controls&2=0`, bezwarunkowe `controls=4`, gubienie klatek przy ruchu, brak progu FV `0x280`) | **P0** | [af-pdaf-caf.md](specs/af-pdaf-caf.md) |
| **AEC: Gain-split, Pre-Stats DG, `Run3A`, Flicker, Face** | `qccamcore`: `0x4891b0`, `0x48ee84`, `0x539028`, `0x53c078`, `0x5206d0`, `0x452100`, `0x4960f0`, `0x4929b4`, `0x49aca0`, `0x48deb4` · `MFT`: `0x1002ac90`, `0x1002b150`, `0x10025570` · DCC `0006/05` (`0x2d0ce`) | `windows_aec/original_aec_engine.h`, `gain_stats.h`, `aec_live.c`, `front_face.h` | **Rehost + poważne błędy** (`gain_stats` odrzuca ISO>1600/flash, zły `cap` dla VF, brak `LastExposurePending`, brak `0x4929b4` i flicker `0x49aca0`, brak rear face AE) | **P0** | [aec-gain-flicker-face.md](specs/aec-gain-flicker-face.md) |
| **Kolor: pełna `SRGBMatrix` + WB40** | `qccamcore`: `0x48fef8`, `0x490204`, `0x4b767c`, `0x46e674`, `0x52306c`, `0x5234fc`, `0x527e10`, `0x51c824`, `0x51cc60` · `qccamisp`: `0x419ce4`, `0x424e54` · DCC `0006/02` (`0x2a229`) | `windows_color/windows_color_bridge.c`, `windows_lsc/original_color_math.h` | **Przybliżenie** (tylko `plainSRGBMatrix` w stałym Q7; brak dynam. `q=2/1/0`, overflow `2.6x` i atomowego zapisu WB40+CC40) | **P1** | [color-srgb-vibrance.md](specs/color-srgb-vibrance.md) |
| **Kolor: Saturacja / Skin Vibrance** | `qccamcore`: `0x46370c` · `Icaros`: `0x100cf1e8`, `0x1013ba5c`, `0x1013bd28` · DCC `0006/0F` (`0x2ea92`) | `windows_color/windows_saturation.h`, `windows_color_bridge.c` | **Błędna heurystyka** (BT.601 w liniowym CCM zamiast YCbCr + maski skóry `105°–150°`; psuje `colorCorrectionTransform`) | **P1** | [color-srgb-vibrance.md](specs/color-srgb-vibrance.md) |
| **Gamma / LTM / Tone Index / LA40** | `qccamcore`: `0x64054c`, `0x648778`, `0x63c9e8`, `0x526014`, `0x5265c0`, `0x5267f0`, `0x52c4e0`, `0x52c308`, `0x48bba8`, `0x48f1b8`, `0x524ccc`, `0x524f58` | `windows_gamma/windows_ltm_*`, `windows_base_gamma.h`, `original_gamma_engine.h`, `windows_tone_index.c`, `windows_aec/tone_*` | **Przybliżenie + błędy** (brak symbolu `dlsym`, `descriptor+0x0c=0` neguje `pow(2,ev)`, LTM podmienia tylko 3/6 banków DMI, brak live LA40) | **P1** | [gamma-ltm-toneidx.md](specs/gamma-ltm-toneidx.md) |
| **AWB: Decyzja, presety, Kelvin, Face** | `qccamcore`: `0x497048`, `0x4977b8`, `0x4b9570`, `0x496768`, `0x499478` · DCC `0006/04` (`0x2cb07`) | `windows_awb/original_awb_engine.h`, `windows_awb_bridge.c` | **Rehost + błędy ABI** (`exposure[1]` nieczytane, `exposure[0]` to F-number×100; `controls[0]=1` włącza gałąź flash; `controls[1]=0` włącza skip klatek) | **P1** | [lsc-awb-flash.md](specs/lsc-awb-flash.md) |
| **LSC: Lux-priority strength & LSCA** | `qccamcore`: `0x4d5420`, `0x4d697c`, `0x4d6f88`, `0x458f10`, `0x4d579c` · DCC `0006/03` (`0x2a522` / `0x01480`) | `windows_lsc/full_wb_worker.c`, `native_lsc_worker.c` | **Częściowy** (siatka 17×13 bit-exact, ale `lux=-1.0f` pomija tabelę lux -> do **19 pp** błędu winietowania) | **P1** | [lsc-awb-flash.md](specs/lsc-awb-flash.md) |
| **Wyostrzanie (CPP ASF) / WNR / BPC44** | `qccamcore`: `0x508b0c`, `0x5085f0`, `0x5091bc`, `0x506dd4`, `0x5062c4`, `0x52b4dc`, `0x460a18` · `Icaros`: `0x100cebc4`, `0x1010c8b0`, `0x100b0694` · DCC `0006/0A,0B` | `QCamera2/HAL3/TalkmanIsoSharpness.h`, `QCamera3HWI.cpp:7079`, `mot_imx230_chromatix.xml` | **Przybliżenie / brak** (pomylono DCC `0006/0B` Icaros z CPP ASF 9×9; tylko manual AE; BPC44 niezałatane; TNR=0 OK) | **P1** | [cpp-asf-wnr-bpc.md](specs/cpp-asf-wnr-bpc.md) |
| **Model szumu sensora (DNG / BLC)** | `qccamcore`: `0x459b0c`, `0x449cdc`, `0x44a4fc` · DCC `0006/06` (`0x2d13c` / `0x0a614`) | `windows_lsc/linear_isp_bridge.c`, `QCamera2/HAL3/talkman_noise_model.h` | **BLC dokładny; szum empiryczny** (`0x449cdc` okazało się oficjalnym 5-wsp. kwadratowym modelem szumu od temp.!) | **P1** | [aec-gain-flicker-face.md](specs/aec-gain-flicker-face.md) |
| **EIS wideo (EIS2 + overscan)** | `qccamcore`: `0x430e34`, `0x557120`, `0x5578f8`, `0x558648`, `0x5590f8` · `qccamavs`: `0x4a8244` + tabela `0x4410d8` | `eis/talkman_wineis.c`, `talkman_wineis_clark.c`, `talkman_wineis_observer.cpp` | **Matematyka dokładna; 4 luki** (fallback do Clarka przy `result.held` zamiast zamrożonej homografii, `fps=30`, `vm=0`, osie żyro) | **P2** | [eis-video.md](specs/eis-video.md) |
| **Flash (Hill 3-LED + sekwencja)** | `qccamflash`: `0x409a00`, `0x409c8c`, `0x40756c`, `0x406b1c`, `0x409f44`, `0x4089f4` · `qccamcore`: `0x5393f8` · `qccamavs`: `0x4a7630` | `QCamera3HWI.cpp:7018`, osobny obraz `hill2` (główny ROM = GPIO12 on/off) | **Stub w głównym ROM** (w produkcji binarny GPIO12; sterownik Hill nieprzetestowany sprzętowo) | **P2** | [lsc-awb-flash.md](specs/lsc-awb-flash.md) |
| **ARC / HDR / LLF / DNG (`Icaros`)** | `Icaros`: `0x100e2384`, `0x100e259c`, `0x100e294c`, `0x1019d1a8`, `0x10171e48` · DCC `0xfe9c`, `0xfe9d` | `windows_arc/talkman_icarosd.c`, `talkman_icaros_dng.c`, `QCamera2/HAL3/talkman_arc_hal.cpp` | **ARC dokładny; DNG i `derive_gains` przybliżone** (stałe `AsShotNeutral`/`BL=64`, brak RAW dla ARC w `nativemodes` JPEG-only) | **P2** | [front-camera-and-dng.md](specs/front-camera-and-dng.md) |
| **Kamera przednia (Ducati `0x2140`)** | `qccamfrontsensor` + `0A214000.dcc` (`0006/02..0F`, `0xfe9b`) | `sensors/ducati/`, `windows_{lsc,awb,aec,gamma}` | **3A/LSC/Gamma ported; CPP/DNG brak** (VF/wideo na profilu `ov5693`, brak front DNG, błędy AWB/LSC/Gamma jw.) | **P2** | [front-camera-and-dng.md](specs/front-camera-and-dng.md) |
| **JPEG / Jakość** | `qccamjpege8992.sys` (8-bit 4:2:0, 128 B DQT = Q95) | `QCamera3PostProc.cpp`, `YuvToJpegEncoder` | **Dokładny port** (128/128 B DQT identyczne, `arcfast=2` bajt-w-bajt) | **P3** | — (rozwiązane) |

---

## 2. Wszystkie potwierdzone sprzeczności / błędy w kodzie Android (14 znalezionych)

| # | Plik i linia w `android-19` | Adres Windows | Opis sprzeczności i skutek wizualny/behawioralny |
|---:|---|---|---|
| **1** | `windows_af/af_posture.h:54-58` | `qccamcore:0x004e6348`, `0x004b5bc4:110-117` | **Odwrócony znak osi Z akcelerometru (180°).** Windows wymaga `meanZ = +1.0g` gdy tylny obiektyw patrzy w górę (`1190+110=1300` DAC); Android zwraca `-1.0g` i nie neguje -> **`1080` DAC (`-220` DAC błędu, 2× gorszy zwis grawitacyjny!)**. Potwierdzone w Unicorn. |
| **2** | `sensors/imx230_long_exposure/winmodes_native.inc:99-109,153-161` | `0AEACA05.dcc` blok `0x0000` & `0xff0b`, `qccamrearsensor:0x00411064` | **Brak 10 rejestrów silnika PDAF IMX230** (`0x3198=0f`, `0x31a0..31a3={4,3,2,1}`, `0x31a8=18`, `0x31e0=03`, `0x31e1=ff`, `0x31e4=02`, `0x7300=00`; `native_dcc_register()` odrzuca nawet `0x31e0` z bloków trybów!). Główny podejrzany dla stałego offsetu `+80..+95` i płaskiego nachylenia PDAF. |
| **3** | `windows_af/af_pdaf.h:334-360` | `LumiaDeviceMFT:0x10032804`, `0x1003d58c` | `af_pd_window_defocus_q14` pomija `mode->x`/`mode->y` dla `AF_PD_LAYOUT_WIDE` (**błąd 504 px w Y**) i `FULL` (**176/136 px**), a `af_pd_window_valid` przycina WIDE do 4016 zamiast 3008. |
| **4** | `windows_af/af_live_bridge.c:282,479-515` | `qccamcore:0x0048b500`, `0x004e53bc`, `0x004e5f48`, `0x004f26f0` | Linia `513` ustawia `controls=4` bez sprawdzania `af_video_enabled()`; `controls&2` jest zawsze `0` (blokuje skok PDAF `0x4e5f48` w stanie CAF `0x13`); gubienie klatek przy ruchu silnika głodzi 2-klatkową historię RGB w `0x4f26f0`. |
| **5** | `windows_aec/gain_stats.h:25,32,38-47` & `aec_live.c:201-216` | `qccamcore:0x00539028`, `0x0048ee84` | `gain_stats.h:25` **odrzuca 100% klatek** gdy `SensorDG > 1x` (ISO>1600 lub flash!) i używa filtra 3 identycznych klatek zamiast przekazywać `LastExposurePending` (`d+0xb2`) z 10-klatkowym watchdogiem. Bezpośrednia przyczyna `WIN_GAIN_STATS status=unsettled` i pływania jasności w DCC 12. Potwierdzone w Unicorn. |
| **6** | `windows_aec/original_aec_engine.h:165,168,177-178` | `qccamcore:0x00452100:82-97,222-262` | Zły limit `ISP DG cap` dla trybów VF `{0,1,3}` (`s+0x38c/394` zamiast `s+0x3a0`); błędne zerowanie `d+0xb4=0`; pominięte `d+0x88/8c/98/9c/b2/b6`, feedback stref AEC `0x4929b4`, 2. przebieg AEC i detektor migotania `0x49aca0`. |
| **7** | `windows_awb/original_awb_engine.h:64-65` & `windows_awb_bridge.c:231` | `qccamcore:0x004977b8:71-140,191-201` | `exposure[1]` (`effective`) **nigdy nie jest czytane** — `exposure[0]` to przysłona × 100 (`2.2f` domyślnie); `controls[0]=1` włącza gałąź spektrum flash i pomija kopię `+0xc8=+0xb8`; `controls[1]=0` włącza pomijanie 2–20 klatek. |
| **8** | `windows_gamma/original_gamma_engine.h:31,60-65` | `qccamcore:0x0048bba8:36-43` | Wyzerowany `descriptor+0x0c == 0` powoduje, że dla `ev >= 0.0f` funkcja `0x48bba8` zapisuje **`-powf(2.0f, ev)` (`-1.0f` dla `ev=0`)** do `adapter+8` zamiast `+1.0f`. |
| **9** | `windows_gamma/windows_tone_index.c:19` & `windows_aec/tone_shadow.h:33-53` | `qccamcore:0x0064054c`, `0x00648778` | `dlsym("talkman_windows_aec_tone_sample_v1")` nie istnieje w `aec_live.c` (zawsze spada do Clarka); `tone_shadow` na sztywno wpisuje `TONE_TARGET=50` i obcina powyżej wiersza 393 zamiast przedłużyć logarytmicznie krokiem `1.03x` (`0.012837225`). |
| **10** | `windows_gamma/windows_ltm_algo.h:10,19-22` & `windows_ltm_hook.c:145,213-229` | `qccamcore:0x00526014`, `0x005265c0`, `0x005267f0` | Na sztywno wpisane 4 z 5 blendowanych pól LTM; podmienione tylko 3 z 6 banków DMI (brak `MS`, `WT`, maski 18-dw i rejestrów HW); reset po 250 ms psuje LTM poniżej 4 fps. |
| **11** | `windows_color/windows_saturation.h:6-35` & `windows_color_bridge.c:214-249` | `qccamcore:0x0046370c`, `Icaros:0x100cf1e8`, `0x1013bd28` | Aplikuje post-gamma YBoost do liniowego RGB CCM z wagami BT.601 (psując `colorCorrectionTransform`), zaokrągla gain zamiast ucinać `>>8`, pomija maskę skóry `105°–150°` w YCbCr. Ponadto `original_color_math.h:30` przekazuje nieużywany 5. argument `mode` do 4-arg `0x48fef8`. |
| **12** | `windows_lsc/full_wb_worker.c:26` & `native_lsc_worker.c:196` | `qccamcore:0x004d5420:163-255` | `lux=-1.0f` pomija priorytetową tabelę lux (DCC `0006/03`), dając do **+19 pp błędu siły LSC** w ciemnych ujęciach na niskim ISO (potwierdzone w Unicorn). |
| **13** | `QCamera2/HAL3/TalkmanIsoSharpness.h:6-35` & `QCamera3HWI.cpp:7098` | `qccamcore:0x00508b0c`, `0x00460a18`, `Icaros:0x100cebc4` | Używa tabeli DCC `0006/0B` (wyostrzanie Icaros o bazowym ISO 80, nie 50) do sterowania Qualcomm CPP ASF (które w Windows używa 6-strefowego Chromatix ASF 9×9 + skalera zoomu `0x5085f0`), i tylko dla `AE_MODE_OFF`. |
| **14** | `eis/talkman_wineis_clark.c:237,306,326` & `windows_arc/talkman_icaros_dng.c:87-99` | `qccamcore:0x00557120:81-104`, `Icaros:0x100e2384/100e259c` | EIS przy `result.held` wraca do Clarka zamiast wysłać zamrożoną homografię z `this+0x150..0x190` (i twardo wpisuje `fps=30, vm=0`). DNG twardo wpisuje `AsShotNeutral` i `BlackLevel=64`. |

---

## 3. Rekomendowana kolejność dalszego portowania

1. **P0 — Natychmiastowe poprawki AF i AEC (największa poprawa ostrości i stabilności ekspozycji):**
   - Odwrócić znak osi Z w `windows_af/af_posture.h:58` (`xyz[2] = -z`).
   - Dodać brakujące rejestry PDAF z DCC `0x0000` (`0x3198, 0x31a0..31a3, 0x31a8, 0x31e0, 0x31e1, 0x31e4, 0x7300`) w `winmodes_native.inc` oraz poprawić offset `mode->x/y` w `af_pdaf.h:334-360` i `controls&2` / `busy=1` w `af_live_bridge.c`.
   - Naprawić `gain_stats.h` (łączny `(SensorDG*ISPDG)>>8` + `LastExposurePending` z 10-klatkowym watchdogiem) oraz `original_aec_engine.h` (`switch(d+0x3c)` -> `s+0x3a0`, brak zerowania `d+0xb4`, `0x4929b4`, flicker `0x49aca0`).
2. **P1 — Kolor, kontrast i szczegółowość podglądu/wideo:**
   - Poprawić ABI AWB (`exposure[0]=190`, `controls[0..1]`, face ROI -> `0x499478`) i przekazać realny `lux` do LSC (`0x4d5420`).
   - Naprawić `descriptor+0x0c=1` w `original_gamma_engine.h`, wyeksportować `talkman_windows_aec_tone_sample_v1` z rozszerzeniem `1.03x` >393, dodać brakujące 3 banki DMI LTM (`MS`, `WT`, maska 18-dw).
   - Wdrożyć atomowy zapis pełnej `SRGBMatrix` (`q=2/1/0`, overflow `2.6x`) + WB40 (`winsrgb`), usunąć `winsat` z `colorCorrectionTransform`.
   - Wyekstrahować natywne 6-strefowe tabele CPP ASF/WNR ze sterowników sensorów (tył + przód) i podpiąć model szumu `0x00449cdc` z DCC `0006/06`.
3. **P2 — Wideo EIS, Flash Hill, DNG i kamera przednia:**
   - Utrzymywać zamrożoną homografię EIS przy `result.held`, przekazać dynamiczne FPS, zweryfikować sprzętowo mapowanie osi żyroskopu.
   - Zintegrować dynamiczne `AsShotNeutral`/`BlackLevel` w `talkman_icaros_dng.c`, zachować kanał RAW dla ARC w `nativemodes`, przetestować sprzętowo sterownik Hill 3-LED (`hill2`).

---

## 4. Artefakty i weryfikacja offline

- **Skrypty Ghidra:** [scripts/ExportDecomp.java](scripts/ExportDecomp.java), [scripts/SearchFunctions.java](scripts/SearchFunctions.java)
- **Zdekompilowane funkcje (177 plików `.c`):** `decomp/{qccamcore8992.sys,qccamisp8992.sys,qccamavs8992.sys,qccamflash8992.sys,qccamrearsensor_primarySMIApp8992.sys,LumiaDeviceMFT.dll,Icaros.dll}/`
- **Specyfikacje portowania (8 dokumentów):** `specs/{af-pdaf-caf,aec-gain-flicker-face,color-srgb-vibrance,gamma-ltm-toneidx,cpp-asf-wnr-bpc,eis-video,lsc-awb-flash,front-camera-and-dng}.md`
- **Testy emulacyjne Unicorn (wszystkie 5 przechodzą bezbłędnie):**
  ```bash
  for t in tests/test_*.py; do python3 "$t"; done
  ```
  - [tests/test_af_posture_pdaf.py](tests/test_af_posture_pdaf.py) — emulacja `0x004e6348` (dowód błędu `-220` DAC) + weryfikacja węzłów PDAF WIDE/FULL
  - [tests/test_aec_gain_split.py](tests/test_aec_gain_split.py) — emulacja `0x0048ee84` (split ISP/Sensor DG + flash) oraz `0x00449cdc` (model szumu)
  - [tests/test_color_ccm_vibrance.py](tests/test_color_ccm_vibrance.py) — emulacja `0x005234fc` (`q=2/1/0`, permutacja GBR) + maska skóry `0x1013bd28`
  - [tests/test_ltm_gamma_tone.py](tests/test_ltm_gamma_tone.py) — emulacja `0x0052c308` (512→256), `0x00524f58` (pakowanie LA40) + przedłużenie `1.03x`
  - [tests/test_lsc_eis_flash.py](tests/test_lsc_eis_flash.py) — emulacja `0x004d6f88` (błąd 19 pp LSC), `0x00558648` (macierz RS EIS) i `0x0040756c` (walidacja impulsów Hill)
