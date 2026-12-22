# N1 (Neon) — usuwanie różnic tuningu Windows 10 Mobile vs nasz port (część A: zadania 1–5)

Projekt: Lumia 950 „talkman”, LineageOS 19.1, MSM8992.  
Katalog etapu: `camera-re16-20261211/rear-fix/neon-tuning/N1/`.  
Wszystkie zmiany wykonane wyłącznie offline (bez ADB, flashowania i commitów; bez modyfikacji binarnych `.so` z `proprietary/`), każda za osobnym propem `persist.vendor.camera.talkman.re16.<nazwa>` (domyślnie `0`).

## Architektura wspólna (wszystkie 9 bibliotek Chromatix ISP)

Dotychczas tylko 2 z 9 bibliotek Chromatix ISP (`libchromatix_mot_imx230_snapshot.so` i `libchromatix_mot_imx230_default_video.so`) były budowane przez wrapper `vendor/msft/talkman/talkman_ltm_chromatix.c` + `.incbin` z niezmodyfikowanego `proprietary/vendor/lib/*.so`, natomiast pozostałe 7 (`video_4k`, `hfr_120`, `snapshot_night`, `video_ihdr`, `video_ihdr_4k` oraz przednie `ov5693_video`, `ov5693_snapshot`) kopiowano bez zmian przez `PRODUCT_COPY_FILES`. Inspekcja ELF (`readelf -SW`) potwierdziła, że wszystkie 9 bibliotek ma identyczny układ sekcji `.data` (offset `0x3004`, rozmiar `0xe854` B, wersja `0x0304`). W `vendor/msft/talkman/Android.mk` wprowadzono makro `talkman-isp-provider` (analogicznie do `talkman-cpp-provider`), a w `talkman-camera-xml.mk` przeniesiono wszystkie 9 bibliotek do `PRODUCT_PACKAGES`. Przy wszystkich nowych propach równych `0` zachowanie `snapshot` i `default_video` (`TALKMAN_ISP_LTM_LEGACY=1`) jest identyczne z dotychczasowym, a pozostałe 7 profili zwraca oryginalny blok bajt po bajcie.

---

## Zadanie 1: Wyłączenie VFE `ABF44` (`re16.abfoff`)

### Potwierdzenie twierdzenia z badania (Windows vs Clark)
- **Windows (`qccamcore8992.sys`, `VFE_10100003` @ `0x450614`, `ABF_s6` @ `0x47697c`):**
  Dezasemblacja `0x47697c` (fo `0x75d7c`): `ldr r3, [r1, #4]; movs r0, #0; bic r3, r3, #1; str r3, [r1, #4]; pop {fp, pc}` — bezwarunkowe wyzerowanie bitu 0 (`enabled=0`) przy każdym `Update`. Emulacja Unicorn Path A (`windows-vfe-autotuner-rear.json`, `windows-vfe-autotuner-front.json`) potwierdza `enabled=False` w **10/10** scenariuszy tyłu (`0AEACA05.dcc`) i **9/9** scenariuszy przodu (`0A214001.dcc`).
- **Nasz port (Clark ISP + 9 bibliotek Chromatix):**
  Dezasemblacja `libmmcamera_isp_abf44.so` (`module_id=5` @ `0xfa4`, `abf44_set_chromatix_ptr` @ `0x4272`) oraz `libmmcamera_isp_sub_module.so` (`isp_sub_module_util_configure_from_chromatix_bit` @ `0x575a..0x5768`, case `5`) wykazała, że Clark włącza ABF44, jeśli **KTÓRYKOLWIEK** z dwóch bitów Chromatix jest niezerowy: `[chromatix + 0x5a4]` (`abf3_enable > 0`) **LUB** `[chromatix + 0x58]` (`abf2_enable >= 1`). Ponadto `libmmcamera2_isp_modules.so` (`0x170b4`, ID `5`) steruje sprzętowym bitem **bit 3 (`0x8`) rejestru VFE `0x440`** (podczas gdy bit 0 = BPC44, bit 1 = BCC44), a `abf44_trigger_update` (`0x122a..0x128a`) może ponownie włączyć moduł przez `manual_noise_reduction`. W **9/9** bibliotekach Chromatix obu kamer oba pola `+0x0058` i `+0x05a4` miały wartość `1`. Twierdzenie **POTWIERDZONE**.

### Poprawka i prop
- **Prop:** `persist.vendor.camera.talkman.re16.abfoff=1` (domyślnie `0`, po zmianie restart usług kamery z uwagi na `pthread_once` w `load_chromatix`).
- **Warstwa 1 (Chromatix, wszystkie 9 profili — obie kamery):** `vendor/msft/talkman/talkman_ltm_chromatix.c` (`configure_abfoff`) zeruje oba pola `+0x0058` (`abf2_enable=0`) i `+0x05a4` (`abf3_enable=0`).
- **Warstwa 2 (sprzętowa straż VFE44 `0x440` bit 3):** `device/msft/talkman/camera/windows_gamma/isp_re16_ioctl.h` + `isp_ioctl_observer.c` (`re16_prepare_n1_list`, `re16_prepare_single_modcfg_n1`, z obsługą `num_cfg=1..8` w `VIDIOC_MSM_VFE_REG_CFG` jak `libmmcamera2_isp_modules.so:0x17208`): przy `re16.abfoff=1` czyści wyłącznie bit 3 (`mask=0x8, val=0`) w `0x440`, nie naruszając bitu 0 (`BPC44` z F4) ani bitu 1 (`BCC44`).
- **Zgodność z Windows:** **1:1 funkcjonalnie z Windows** (blok VFE ABF44 wyłączony dla obu kamer w podglądzie i wideo dokładnie jak `ABF_s6` @ `0x47697c`; straż ioctl zapobiega ponownemu włączeniu przez kontrolki Camera2 NR).
- **Oczekiwane logi:** `TalkmanISPChromatix: RE16_ABFOFF profile=<nazwa> rear=<0|1> abf2=0 abf3=0`, `TalkmanISPTuning: RE16_ABFOFF_IOCTL fd=… reg=440 mask=8 val=0 rc=0` oraz przy pojedynczym zapisie `0x440`: `RE16_ABFOFF_SINGLE fd=… reg=440 mask=8 val=0`.
- **Test na telefonie (odłożony):** SCENA-TESTOWA A (drobny druk, tkanina) i B (słabe światło), obie kamery, AUTO bez lampy, statyw, stała ekspozycja, porównanie `re16.abfoff=0/1` po restarcie usług kamery; zebrać YUV/PNG podglądu, 10 s wideo 1080p i logcat z potwierdzeniem `RE16_ABFOFF` oraz brakiem kolizji z `RE16_BPC44_IOCTL`.

---

## Zadanie 2: Neutralny `ColorConversion` tyłu bez biasu Motoroli 0.48/0.52 (`re16.colorconv`)

### Potwierdzenie twierdzenia z badania (Windows vs Clark)
- **Windows (`qccamcore8992.sys`, `ColorConv_s6` @ `0x471788`):**
  Dezasemblacja `0x471788..0x471838` oraz emulacja Unicorn Path A (`0x1030000c`, bufor `0x10400014` = 52 B) potwierdzają trzy dokładne zestawy:
  - `cspace=0` (VF / JPEG, BT.601 full-range): `chroma=[0.5, 0.5, -0.338, -0.338, 0.5, 0.5, -0.162, -0.162]`, `cbcr_off=[128,128]`, `y=[0.299, 0.587, 0.114]`, `y_off=0` (`0x3f000000, 0x3f000000, 0xbead0e56, 0xbead0e56, 0x3f000000, 0x3f000000, 0xbe25e354, 0xbe25e354, 0x00800080, 0x3e991687, 0x3f1645a2, 0x3de978d5, 0x00000000`) — 52/52 B identyczne z `qccamrearsensor@0x502f8+0x6704`.
  - `cspace=1` (wideo BT.601 limited): `y=[0.257, 0.504, 0.098]`, `y_off=16`, `chroma=[0.439, 0.439, -0.33713, -0.33713, 0.439, 0.439, -0.161731, -0.161731]`.
  - `cspace=2` (wideo BT.709 limited): `y=[0.183, 0.614, 0.062]`, `y_off=16`, `chroma=[0.439, 0.439, -0.230068, -0.230068, 0.439, 0.439, -0.091116, -0.091116]`.
- **Nasz port (Clark `libmmcamera_isp_chroma_enhan40.so` + 9 bibliotek Chromatix):**
  Dezasemblacja `chroma_enhan40_trigger_update_awb` (`0x1790`) oraz `chroma_enhan40_trigger_update_aec` (`0x196c`) wykazała, że w normalnym trybie Clark czyta **sześć** kolejnych 52-bajtowych macierzy (`+0x6704, +0x6738, +0x676c, +0x67a0, +0x67d4, +0x6808`, łącznie 312 B; zestawy efektów specjalnych `+0x683c..+0x690c` i bestshot `+0xe604..+0xe66c` są osobne). W **wszystkich pięciu** tylnych profilach wideo (`default_video`, `video_4k`, `hfr_120`, `video_ihdr`, `video_ihdr_4k`) Motorola zniekształciła **wszystkie 6 macierzy** (`[0.52, 0.48, 0.52, 0.52, 0.48, 0.52]` zamiast `0.50`, przy niezmienionych `-0.338/-0.162`). Profile `mot_imx230_snapshot`, `snapshot_night` oraz przednie `ov5693_video`/`snapshot` są już w 100% zgodne z `cspace=0`. Twierdzenie **POTWIERDZONE** (i rozszerzone z 2 do wszystkich 6 aktywnych macierzy AWB+AEC).

### Poprawka i prop
- **Prop:** `persist.vendor.camera.talkman.re16.colorconv=1` (domyślnie `0`, restart usług po zmianie).
- **Zmiana:** `vendor/msft/talkman/talkman_ltm_chromatix.c` (`configure_colorconv`, kompilowane dla `TALKMAN_ISP_REAR=1`) podstawia dokładny 52-bajtowy zestaw Windows `ColorConv_s6 (cspace=0)` BT.601 full-range we wszystkich 6 normalnych macierzach `+0x6704..+0x683b` (bez ruszania efektów specjalnych).
- **Zgodność z Windows:** **1:1 z Windows w VF i JPEG** (`cspace=0` BT.601 full-range bajt po bajcie); dla **wideo NIE 1:1 z Windows** — w VFE44 Clarka `chroma_enhan40` leży przed rozwidleniem VF/enkoder (`libmmcamera_isp_color_xform_encoder40.so` jest dopiero za rozwidleniem), więc wpisanie BT.709 limited (`y_off=16`, `cspace=2`) w `chroma_enhan40` zepsułoby podgląd full-range BT.601. Ograniczenie dopisane do `LUKI.md`.
- **Oczekiwane logi:** `TalkmanISPChromatix: RE16_COLORCONV profile=<nazwa> mode=bt601_full sets=6 changed=6` (dla 5 profili wideo tyłu; `changed=0` dla `snapshot`/`snapshot_night`).
- **Test na telefonie (odłożony):** SCENA-TESTOWA A (wzorzec kolorów/szarości, przejście jasne/ciemne światło), tył AUTO bez lampy, porównanie `re16.colorconv=0/1` po restarcie usług; zebrać YUV/PNG podglądu (szczególnie `default_video`) oraz 10 s wideo 1080p/4K i logcat z `RE16_COLORCONV … changed=6`; zmierzyć stabilność saturacji/odcienia R/B względem G przy zmianie luksów i CCT.

---

## Zadanie 3: `Demosaic44` = override Nokii 376 B dla obu kamer (`re16.demosaic`)

### Potwierdzenie twierdzenia z badania (Windows vs Clark — istotne uściślenie!)
- **Windows (`qccamcore8992.sys`, `Demosaic_s4` @ `0x46dd90`, `s6=0x412440` NO-OP):**
  Emulacja Unicorn Path A (`0x1030000e`, bufor `0x10400016` = 376 B, `FNV-1a = 0x5e078823`) potwierdza statyczną 376-bajtową strukturę Nokii (identyczną dla obu kamer: `0AEACA05.dcc` i `0A214001.dcc`), z `abcc=0.1`, `wk=[1]*18`, `bk=[0..8]*2`, **`lk=[+12]*9 + [-8]*9`**, `flags=[0,0,1,0,1,1]`, `norm=low=[0.0, 0.4, 0.5, 0.0, 4, 4, 1, 1]`.
- **Nasz port (Clark `libmmcamera_isp_demosaic44.so` + 9 bibliotek Chromatix) — ważna korekta względem raportu badania:**
  Dezasemblacja `libmmcamera_isp_demosaic44.so` (`0x10f4..0x1430`) oraz `libmmcamera_isp_sub_module.so` (case `15` @ `0x576a`) wykazała, że VFE44 `demosaic44` **NIE czyta** starszego bloku `demosaic` v2 przy `+0x000c..+0x0058` (skąd skrypt badania `extract_ours_rear.py` odczytał `abcc=1.0`), lecz czyta właściwy 376-bajtowy blok `chromatix_demosaic3` przy **`+0x3d10` (`enable`) + `+0x3d2c..+0x3ea3` (376 B)**!
  Porównanie bajt po bajcie `+0x3d2c..+0x3ea3` we **wszystkich 9 bibliotekach Chromatix** (7 tył + 2 przód) oraz w fallbacku `qccamrearsensor@0x502f8` z wyjściem Unicorn `Demosaic_s4 (0x46dd90)` **POTWIERDZIŁO realną różnicę 88 B (22 słów 32-bit)**:
  - `lk[0..8]` (`+0x3e04..+0x3e24`): u nas **`+3`** → w Windows **`+12`** (4× silniejsze nachylenie kierunkowe),
  - `lk[9..17]` (`+0x3e28..+0x3e48`): u nas **`-2`** → w Windows **`-8`**,
  - `norm` (`+0x3e74..+0x3e78`) i `low` (`+0x3e94..+0x3e98`): u nas **`1, 1`** → w Windows **`4, 4`**.
  (`abcc_f` w `+0x3d2c` było już `0.1`, a `wk`/`bk`/`flags` były zgodne). Ponieważ `norm == low` w strukturze Windows, interpolacja po gain/lux w Clarku daje zawsze dokładnie tę samą konfigurację Windows. Twierdzenie **POTWIERDZONE** (po skorygowaniu offsetu ze starego `+0x0048` na prawdziwy `+0x3d2c`).

### Poprawka i prop
- **Prop:** `persist.vendor.camera.talkman.re16.demosaic=1` (domyślnie `0`, restart usług po zmianie).
- **Zmiana:** `vendor/msft/talkman/talkman_ltm_chromatix.c` (`configure_demosaic`) nadpisuje dokładnie 376 B pod `+0x3d2c..+0x3ea3` (oraz upewnia się, że `+0x3d10 = 1`) wyjściem z `Demosaic_s4 (0x46dd90)` dla **wszystkich 9 profili obu kamer**.
- **Zgodność z Windows:** **1:1 z Windows** (identyczne 376 B struktury `demosaic3_config_type` z `Demosaic_s4 @ 0x46dd90`, `s6=NO-OP`, dla obu kamer; bez zmian poza `+0x3d2c..+0x3ea3`).
- **Oczekiwane logi:** `TalkmanISPChromatix: RE16_DEMOSAIC profile=<nazwa> rear=<0|1> bytes=376 fnv=5e078823`.
- **Test na telefonie (odłożony):** SCENA-TESTOWA A (drobny druk, skośne linie / siatka / tkanina — test mory i zippering), obie kamery, AUTO bez lampy, statyw, porównanie `re16.demosaic=0/1` po restarcie usług; zebrać YUV/PNG podglądu, 10 s wideo 1080p i logcat z `RE16_DEMOSAIC … fnv=5e078823`.

---

## Zadanie 4: Wyłączenie `ChromaSuppress40` / `SCE40` / `MCE40` jak w Windows (`re16.chromaoff`)

### Potwierdzenie twierdzenia z badania (Windows vs Clark — istotne ustalenia z dezasemblacji!)
- **Windows (`qccamcore8992.sys`, `0AEACA05.dcc` i `0A214001.dcc` `0006/14` CNS):**
  - `ChromaSuppress_s4` (`0x4771bc`): `bic [r0,#4], #1`; `ChromaSuppress_s6` (`0x477208`) czyta `0006/14` (wszystkie 8 tabel równe `0` na obu kamerach) → `enabled=False` w **10/10** scenariuszy tyłu i **9/9** przodu (Unicorn Path A).
  - `MCE_s4` (`0x475f14`): `bic [r0,#4], #1`, `s6=NO-OP` (`0x412440`) → `enabled=False`.
  - `SCE_s4` (`0x46e03c`): `bic [r4,#4], #1`, `s6=NO-OP` (`0x412440`) → `enabled=False`.
- **Nasz port (Clark ISP + 9 bibliotek Chromatix) — dwa ważne odkrycia w binariach Clarka:**
  1. Dezasemblacja `libmmcamera_isp_sub_module.so` (`0x580c..0x581c`) pokazała rzeczywiste offsety bitów `enable` w Chromatix:
     - ID `24` (`ChromaSuppress40`): **`+0x6a20`** (`1` w `ov5693_video.so`, `0` w pozostałych; wcześniejsze badanie odczytywało `+0x6a2c`, którego `configure_from_chromatix_bit` nie sprawdza),
     - ID `25` (`MCE40`): **`+0x6a28`** (`1` w `ov5693_video.so`, `0` w pozostałych),
     - ID `26` (`SCE40`): **`+0x6a84`** (`1` w `ov5693_snapshot.so`, `0` w pozostałych).
  2. **Kluczowe odkrycie w `libmmcamera_isp_sce40.so` (`sce40_init` @ `0x3204` + `sce40_set_chromatix_ptr` @ `0x2ff4..0x3024`):** `sce40_init` inicjuje `sce_factor = 0.0`, a `sce40_set_chromatix_ptr` przy `[submod+0x54] == 0` i `-1.0 <= sce_factor <= 1.0` **BEZWARUNKOWO WYMUSZA `submod_enable = 1`** nawet wtedy, gdy bit Chromatix `+0x6a84` wynosi `0`! Samo zerowanie Chromatix nie wyłączyłoby więc sprzętowego `SCE40`!
  3. Sprzętowe bity VFE44 (`libmmcamera2_isp_modules.so` `0x17136..0x17182`): `ChromaSuppress40` = reg `0x668` bit `24` (`0x01000000`), `MCE40` = reg `0x668` bit `28` (`0x10000000`), `SCE40` = reg `0x018` bit `20` (`0x00100000`). Twierdzenie **POTWIERDZONE** (wraz z odkryciem wymuszania `SCE40` przez Clarka).

### Poprawka, prop i brak kolizji z vibrance / F7 E1
- **Prop:** `persist.vendor.camera.talkman.re16.chromaoff=1` (domyślnie `0`, restart usług po zmianie).
- **Warstwa 1 (Chromatix, wszystkie 9 profili — obie kamery):** `talkman_ltm_chromatix.c` (`configure_chromaoff`) zeruje `+0x6a20` (CS40), `+0x6a28` (MCE40) i `+0x6a84` (SCE40).
- **Warstwa 2 (sprzętowa straż VFE44 w `isp_re16_ioctl.h` / `isp_ioctl_observer.c`):**
  - Czyści `0x668` bity `24 | 28` (`0x11000000` — CS40 + MCE40) zarówno w `VFE_NATIVE_LIST_REQUEST`, jak i w `VIDIOC_MSM_VFE_REG_CFG`.
  - Czyści `0x018` bit `20` (`SCE40`) **WYŁĄCZNIE gdy `persist.vendor.camera.talkman.re16.vibrance != 1`** (`!vib_on`) i w liście nie ma aktywnego zapisu `sce_appended`/`sce_disabled` — dzięki temu **nie koliduje** z obecnym `re16.vibrance` ani z F7 E1 (Codex)!
- **Zgodność z Windows:** **1:1 z Windows** dla wyłączenia VFE CS40/MCE40/SCE40 (gdy `re16.vibrance=0`); gdy jednocześnie włączony jest `re16.vibrance=1`, `SCE40` pozostaje pod kontrolą `re16.vibrance` (osobna heurystyka w `LUKI.md` #14).
- **Oczekiwane logi:** `TalkmanISPChromatix: RE16_CHROMAOFF profile=<nazwa> rear=<0|1> cs=0 mce=0 sce=0`, `TalkmanISPTuning: RE16_CHROMAOFF_IOCTL fd=… cs_mce_off=1 sce_off=<1|0> vib=<0|1> rc=0` (oraz `RE16_CHROMAOFF_SINGLE` przy pojedynczym `VIDIOC_MSM_VFE_REG_CFG`).
- **Test na telefonie (odłożony):** SCENA-TESTOWA A i B (cienie, światła, skóra, żywe kolory), obie kamery, AUTO bez lampy, porównanie `re16.chromaoff=0/1` przy `re16.vibrance=0` (oczekiwane `sce_off=1 vib=0`) oraz kontrola braku kolizji przy `re16.vibrance=1` (oczekiwane `cs_mce_off=1 sce_off=0 vib=1` i aktywne `RE16_VIBRANCE_SCE40`); zebrać YUV/PNG podglądu, wideo i logcat.

---

## Zadanie 5: `LTM44` w zwykłym VF/wideo wyłączony jak w Windows (`re16.ltmwin`)

### Potwierdzenie twierdzenia z badania (Windows vs Clark)
- **Windows (`qccamcore8992.sys`, `LTM_s4` @ `0x4747e0`, `LTM_s6` @ `0x412440` NO-OP, `OverrideLTM` @ `0x52e608..0x52e6b4`):**
  Dezasemblacja `0x4747e0`: `bics r3, r5` (`enabled=0`), `s6=NO-OP`. Dezasemblacja `OverrideLTM` (`0x52e63a..0x52e654`): odczytuje `AutoTuner::IsBlockEnabled(0x10300012)` → `0`, przekazuje `0` do `SetOverrideModuleEnable(0x81500021, 1, 0)` (`0x52e64a`), po czym natychmiast wychodzi (`cmp r8, #0; beq 0x52e6b2`) bez wgrywania konfiguracji LTM `0xa18`. Emulacja Unicorn Path A potwierdza `enabled=False` w **10/10** scenariuszy tyłu i **9/9** przodu.
- **Nasz port (Clark `libmmcamera_isp_ltm44.so` + `libmmcamera_isp_sub_module.so` + `talkman_ltm_chromatix.c` + `windows_ltm_hook.c`):**
  Dezasemblacja `libmmcamera_isp_sub_module.so` (case `19` @ `0x5794`) wykazała, że Clark włącza moduł LTM44 (`submod_enable=1` i `submod_enable_bit=1`) według **`[chromatix + 0xe7ac] > 0`** (w obecnych blobach `1` we wszystkich 5 tylnych profilach wideo oraz w przednim `ov5693_video.so`!), natomiast `ltm44_handle_set_chromatix_ptr` (`0x4310`) sprawdza **`[chromatix + 0xe49c]`** (`1` w `ov5693_video.so` oraz w `mot_imx230_{snapshot,default_video}` przy `persist.camera.talkman.winltm=1`). Gdy oba pola wynoszą `0`, w zwykłym VF/wideo (`hdr_mode == 0`) `ltm44_trigger_update` (`0x4bd8`, `0x4c4a`) nie programuje sprzętowego LTM44. Twierdzenie **POTWIERDZONE** (i rozszerzone o drugi kluczowy offset `+0xe7ac`, który włączał LTM44 nawet przy `+0xe49c=0`).

### Poprawka i prop
- **Prop:** `persist.vendor.camera.talkman.re16.ltmwin=1` (domyślnie `0`, restart usług po zmianie). Obecne `persist.camera.talkman.winltm` pozostaje **bez zmian**, gdy `re16.ltmwin=0`.
- **Warstwa 1 (Chromatix, wszystkie 9 profili — obie kamery):** `talkman_ltm_chromatix.c` (`configure_ltm` pomijane gdy `re16.ltmwin=1`, a `configure_ltmwin` zeruje `+0xe49c` i `+0xe7ac`).
- **Warstwa 2 (hook DMI + HW LTM):** `windows_ltm_hook.c` **nie wymagał edycji** — jego `rear_profile()` (`windows_ltm_hook.c:77`) już wymaga `chromatix+0xe49c == 1`, więc wyzerowanie `+0xe49c` przez `re16.ltmwin=1` automatycznie wygasza wstrzykiwanie banków DMI (`WINDOWS_LTM_DMI`), zachowując 100% zgodność z testem `codex-p2/test_ltm_gate.c`. Równocześnie `isp_ioctl_observer.c` wyłącza łatkę rejestrów HW (`re16.ltmhw`) przy `re16.ltmwin=1`.
- **Zgodność z Windows:** **1:1 z Windows dla zwykłego VF/wideo** (wyłączony VFE LTM44 jak `0x4747e0`/`0x52e64a` dla obu kamer; tryb HDR z jawnym `ltm_enable` z HAL pozostaje niezależny w `ltm44_handle_set_chromatix_ptr:0x4304`).
- **Oczekiwane logi:** `TalkmanISPChromatix: RE16_LTMWIN profile=<nazwa> rear=<0|1> mode=off e49c=0 e7ac=0` oraz brak `WINDOWS_LTM_DMI` i `RE16_LTM_HW_PATCH` nawet przy `winltm=1`.
- **Test na telefonie (odłożony):** SCENA-TESTOWA A (wysoki kontrast) i B (słabe światło), obie kamery, AUTO bez lampy, statyw, porównanie `re16.ltmwin=0/1` po restarcie usług (przy obecnym `winltm=1` w `vendor.prop`); zebrać YUV/PNG podglądu, wideo i logcat z `RE16_LTMWIN … mode=off` oraz brakiem `WINDOWS_LTM_DMI`.

---

## Build, moduły i SHA-256 (16 znaków)

Kopie oryginałów sprzed edycji: `N1/orig/`. Zmodyfikowane pliki źródłowe:
- `android-19/vendor/msft/talkman/Android.mk` (makro `talkman-isp-provider` dla wszystkich 9 bibliotek Chromatix ISP),
- `android-19/vendor/msft/talkman/talkman-camera-xml.mk` (przeniesienie 7 bibliotek ISP z `PRODUCT_COPY_FILES` do `PRODUCT_PACKAGES`),
- `android-19/vendor/msft/talkman/talkman_ltm_chromatix.c` (zadania 1–5 za niezależnymi propami),
- `android-19/device/msft/talkman/camera/windows_gamma/isp_re16_ioctl.h` i `isp_ioctl_observer.c` (sprzętowa straż VFE44 `0x440` b3, `0x668` b24/28, `0x018` b20 bez kolizji z `vibrance`/F7 E1 oraz wyłączenie `ltmhw` przy `re16.ltmwin=1`).

Build przez `flock $WORK/.android-build.lock … m -j12` (`logs/build-m.log`, `logs/build-m-final.log`) zakończony czysto (`exit=0`, 0 ostrzeżeń). Pełne sumy w `N1/modules.sha256`:

| Moduł (`android-19/out/target/product/talkman/…`) | SHA-256 (16 zn.) | Zadania |
|---|---|---|
| `vendor/lib/libtalkman_windows_gamma.so` | `61b4e4ff6a7f53af` | 1 (`abfoff`), 4 (`chromaoff`), 5 (`ltmwin`) |
| `vendor/lib/libchromatix_mot_imx230_snapshot.so` | `36a79db501226c1a` | 1–5 (tył still/VF) |
| `vendor/lib/libchromatix_mot_imx230_default_video.so` | `de39925abc4ed886` | 1–5 (tył VF/wideo) |
| `vendor/lib/libchromatix_mot_imx230_video_4k.so` | `54680d41499b7543` | 1–5 (tył 4K) |
| `vendor/lib/libchromatix_mot_imx230_hfr_120.so` | `0531ce1c419f8859` | 1–5 (tył HFR 120) |
| `vendor/lib/libchromatix_mot_imx230_snapshot_night.so` | `67a38d1c6fa3f045` | 1–5 (tył noc) |
| `vendor/lib/libchromatix_mot_imx230_video_ihdr.so` | `21be75f25000dfcc` | 1–5 (tył iHDR) |
| `vendor/lib/libchromatix_mot_imx230_video_ihdr_4k.so` | `c6e2d2c096ccb784` | 1–5 (tył iHDR 4K) |
| `vendor/lib/libchromatix_ov5693_video.so` | `34428ced981c7e36` | 1, 3, 4, 5 (przód VF/wideo) |
| `vendor/lib/libchromatix_ov5693_snapshot.so` | `c05c1e60a37fd02d` | 1, 3, 4, 5 (przód still) |

---

## Zadanie 6 — BPC44 + BCC44 z dynamicznego AutoTunera (`re16.bpc44=2`)

- **Dowód (Windows + Unicorn Path A + Clark `libmmcamera_isp_{bpc,bcc}44.so`):**
  - `qccamcore8992.sys` `BPC_s6` (`0x476b08` / `OverrideBPC` `0x52dbf0`) i `BCC_s6` (`0x471500` / `OverrideBCC` `0x52ddb4`) na DCC `0006/10` zwracają w Unicorn Path A:
    - **BPC44:** `offsets = [20]*8` (`0x00140014u` × 8) na **obu** kamerach (`0AEACA05.dcc` tył i `0A214001.dcc` przód) zamiast `(20, 2)*4` ze statycznego `qccamrearsensor` (F4 `re16.bpc44=1`).
    - **BCC44:** `offsets = [80]*8` (`0x00500050u` × 8 — 4× wyższe od BPC44!) na obu kamerach.
    - **`Fmin/Fmax`:**
      - Tył VF (`0AEACA05.dcc`, `r2=0`): `1× (10ms) -> 50/77` (`33ms -> 52/75`), `2× -> 55/72`, plateau `4×..32× -> 61/66`.
      - Tył wideo (`0AEACA05.dcc`, `r2=1`) oraz Przód VF/wideo (`0A214001.dcc`): `1× (10ms) -> 50/77` (`33ms -> 51/76`), `2× -> 53/74`, `4× -> 56/71`, `8× -> 57/70`, `16×..32× -> 62/65`. Płaszczyzny temperatury `20/30/55 °C` są identyczne.
  - Disassembly Clark `libmmcamera_isp_bpc44.so` (`0x2878..0x2944`) i `libmmcamera_isp_bcc44.so` (`0x173e`/`0x18d0`, `0x1d34..0x2084`):
    - BPC44 pakuje `0x444` (16 B = 4 słowa): `w[0]=(Fmax<<8)|Fmin`, przy `offsets=[20]*8` dokładnie `w[1]=0x01405014`, `w[2]=0x01405014`, `w[3]=0x00005014`; włączane w VFE44 `0x440` bit 0 (`mask=1`).
    - BCC44 pakuje `0x454` (16 B = 4 słowa): `w[0]=(Fmax<<8)|Fmin`, przy `offsets=[80]*8` dokładnie `w[1]=0x05014050`, `w[2]=0x05014050`, `w[3]=0x00014050`; włączane w VFE44 `0x440` bit 1 (`mask=2`).
- **Poprawka:**
  - `vendor/msft/talkman/Android.mk`: dodany parametr `TALKMAN_ISP_VIDEO` (`0` dla `mot_imx230_snapshot`, `mot_imx230_snapshot_night`, `ov5693_snapshot`; `1` dla 5 profili wideo tyłu i `ov5693_video`).
  - `vendor/msft/talkman/talkman_ltm_chromatix.c`: zachowano bez zmian tryb `re16.bpc44=1` (F4); dodano tryb `re16.bpc44=2` dla **wszystkich 9 profili** (tył+przód): `enable=1` (`+0x3c90`/`+0x3cd0`), `control=1` (gain), BPC `offsets=[20]*8`, BCC `offsets=[80]*8`; tył VF/snapshot `gain 1.0..4.0 -> [50,77]..[61,66]` (FNV BPC `0x70f217f6` / BCC `0xe87644f6`), tył wideo i przód `gain 1.0..16.0 -> [50,77]..[62,65]` (FNV BPC `0x6b80b9cf` / BCC `0x286ea6cf`).
  - `device/msft/talkman/camera/windows_gamma/windows_gamma_bridge.c`: rozszerzono `bpc_windows` o tryb `2` (akceptuje oba profile `0` tył i `1` przód po weryfikacji obu 56 B FNV BPC+BCC) oraz dodano `talkman_bpc44_mode()` przy zachowaniu pełnej zgodności wstecz `talkman_bpc44_session()` dla F4 (`re16.bpc44=1`).
  - `device/msft/talkman/camera/windows_gamma/isp_re16_ioctl.h` + `isp_ioctl_observer.c`: `re16_prepare_bpc44_dyn()` waliduje pakiety `0x444` (`[20]*8`) i `0x454` (`[80]*8`) z `Fmin∈[50,62]`, `Fmax∈[65,77]`, `Fmin≤Fmax` i dopina jeden masked write `{0x440, mask, mask, 3}` (`mask ∈ {1,2,3}` — bez ruszania bitu 3 ABF44).
- **Prop:** `persist.vendor.camera.talkman.re16.bpc44` (domyślnie `0`; `1` = dotychczasowe F4 bez zmian; `2` = dynamiczne BPC44+BCC44 dla obu kamer).
- **1:1 z Windows:** **NIE 1:1 z Windows** (dopisane do `LUKI.md`) — skrajne węzły `Fmin/Fmax` oraz offsety BPC `[20]*8` / BCC `[80]*8` są dokładne z `BPC_s6`/`BCC_s6`, ale Clark `bpc44`/`bcc44` ma tylko 2-punktową interpolację liniową po gainie (brak pełnej dwuwymiarowej osi `AG × exp_us` co klatkę z `0x476b08`/`0x471500`).
- **Oczekiwane logi:** `RE16_BPC44_DYN profile=<nazwa> rear=<0|1> video=<0|1> fword=<423d4d32|413e4d32> bpc_off=20 bcc_off=80` (tag `TalkmanISPChromatix`) oraz `RE16_BPC44_DYN_IOCTL fd=<fd> session=<hex> mask440=<1|2|3> bpc=<w0>/01405014 bcc=<w0>/05014050 rc=0` (tag `TalkmanISPBlack`).
- **Test telefonu:** A/B `re16.bpc44=0` vs `1` vs `2` na tyle i przodzie (ISO 100 + ISO 800/1600 w ciemnym kadrze + wideo): weryfikacja logów `RE16_BPC44_DYN` i `RE16_BPC44_DYN_IOCTL mask440=3` na obu kamerach oraz brak artefaktów hot/cold pixels i brak regresji `re16.bpc44=1`.

---

---

## Zadanie 7 — CPP ASF 9×9 + WNR dynamiczne z `ASF_s6` (`0x46d9bc`) i `WNR_s6` (`0x475664`) (`re16.cppdyn`)

- **Dowód (Windows + Unicorn Path A + Clark `libmmcamera2_cpp_module.so`):**
  - W `qccamcore8992.sys` dynamiczny AutoTuner `VFE_10100003` generuje w czasie rzeczywistym:
    - **`ASF_s6` (`0x46d9bc`, `OverrideASF` `0x52ea40`, `0x9a4` B):** identyczne dla VF (`r2=0`) i wideo (`r2=1`), ale **różne dla każdej kamery** (`0AEACA05.dcc` tył vs `0A214001.dcc` przód) i silnie zależne od gainu (np. przód zmienia 190–402 B między kolejnymi węzłami `1×..32×`), podczas gdy statyczny blok `qccamrearsensor`/`qccamfrontsensor @ 0x47aa8` (używany przez P1/P4/F5) jest identyczny dla obu kamer i uśredniony.
    - **`WNR_s6` (`0x475664`, `OverrideWNR` `0x52eee0`, `0x60` B = 96 B):** identyczne dla VF i wideo, dokładnie w formacie sprzętowym HW420 (`12×u32 edge`, `15×u16 thresh`, `15×u8 weight = round((1-blend)*16)`), także różne między `0AEACA05.dcc` i `0A214001.dcc` (szczególnie na wysokim gainie `8×..16×`).
  - **Dowód mapowania na `chromatix_cpp_type` (`0x884c` B):**
    - `ASF_s6` (`0x9a4` B) mapuje się bijektywnie 1:1 na wiersz `chromatix_asf_9x9_type` (`0x9b0` B pod `+0x13f4`): `[0x014..0x170] <- asf[0x840..0x99c]` (348 B: flagi, 4×25 kernele, coring), `[0x170..0x970] <- asf[0x040..0x840]` (2048 B: 8×64 float LUT), nagłówek/progi `[0x970..0x9b0]` z `asf[0x004..0x040]`/`asf[0x99c..0x9a4]`. W teście roundtrip Unicorn (`ASF_s6 -> chromatix -> Clark 0x157f0 vs Windows 0x5091bc @ scale=1.0` na 6 węzłach `1×..32×`): **0 bajtów różnicy** na obu kamerach (`lut_diff=0`, oba Q4 ogony `0x28d..0x28e == 00 00`).
    - `WNR_s6` (`0x60` B) odwrócono analitycznie przez zweryfikowane równania `cpp_prepare_bf_info` (`0x12030`) / `WinCore 0x5062c4` (`noise = thresh/16`, `scale = 1`, `blend = 1 - w_hw/16`, `softness = 1.31 * (K / (edge*noise))^2`, pasmo 4 chromy w `+0xd0..+0xd4`). W teście roundtrip przez prawdziwe Clark `cpp_hw_params_update_wnr_params` (`0x17f34`) na 6 węzłach `1×..32×`:
      - Tył (`0AEACA05.dcc`): `max_edge_err=14` (na skali `~10000`, `<0,15%`), `max_thresh_err=1 LSB`, `max_weight_err=0 LSB`.
      - Przód (`0A214001.dcc`): `max_edge_err=10` (`<0,10%`), `max_thresh_err=1 LSB`, `max_weight_err=0 LSB`.
- **Poprawka:**
  - Generator `N1/tests/gen_cpp_n1_data.py` wygenerował `vendor/msft/talkman/talkman_cpp_n1_data.h` (6 węzłów `1×, 2×, 4×, 8×, 16×, 32×` osobno dla `0AEACA05.dcc` i `0A214001.dcc`, pod `#if TALKMAN_CPP_FRONT`).
  - `vendor/msft/talkman/talkman_cpp_chromatix.c`: dodano obsługę osobnego propa `persist.vendor.camera.talkman.re16.cppdyn=1` (zamiast `re16.cpproles=2`, ponieważ kontrakt testu `F5-cpp-role/tests/roles.py` jawnie wymaga, by `re16.cpproles=2` było no-opem; `BRIEF.md` dopuszcza osobny prop). Nakłada 6 wierszy `n1_dyn_asf_rows` (`+0x13f4`) i 6 wierszy `n1_dyn_wnr_rows` (`+0x6fc0`) na wszystkie 16 profili CPP (12 tył + 4 przód), nie zmieniając ani bajtu dla `re16.cpproles=1` (F5) ani `re16.cppdyn=0`.
- **Prop:** `persist.vendor.camera.talkman.re16.cppdyn` (domyślnie `0`; `re16.cpproles=1` z F5 pozostaje bez zmian).
- **1:1 z Windows:** **NIE 1:1 z Windows** (dopisane do `LUKI.md`) — 6-węzłowa tablica w `chromatix_cpp_type` (`1×..32×`) aproksymuje per-frame AutoTuner (`0x46d9bc`/`0x475664`) w punktach pośrednich oraz ma jedno wspólne `denoise_edge_softness_chroma` dla Cb i Cr (max błąd `≤14` na `edge ~10000`, `≤1 LSB` na `thresh`, `0` na `weight`; dla ASF 0 B różnicy na wszystkich 6 węzłach, brak jedynie niskoskalowego override coringu Windows dla `scale < 0,7`).
- **Oczekiwane logi:** `RE16_CPPDYN sensor=<0AEACA05|0A214001> role=<rola> asf=1 wnr=1 knots=1,2,4,8,16,32` (tag `TalkmanCPP`).
- **Test telefonu:** A/B `re16.cppdyn=0` (z `re16.cpp=1, re16.cpproles=1`) vs `re16.cppdyn=1` na tyle i przodzie (podgląd + wideo + JPEG ISO 100/800/3200): sprawdzenie logu `RE16_CPPDYN`, ostrości drobnego tekstu i poziomu szumu chromy/lumy, szczególnie na przedniej kamerze `0A214001`.

---

---

## Zadanie 8 — CPP TNR w VF/wideo z `TNR_s6` (`0x46fd48`) + DCC `0006/19` (`re16.tnrwin`)

- **Dowód (Windows + Unicorn Path A + Clark `libmmcamera2_cpp_module.so` + HAL3 `QCamera3HWI.cpp`):**
  - `qccamcore8992.sys` `TNR_s6` (`0x46fd48`, `OverrideTNR` `0x52efd0`) na DCC `0006/19` zwraca w Unicorn Path A blok `0x78` B (120 B) identyczny dla VF (`r2=0`) i wideo (`r2=1`), wyłączony w still bypass (`r2=3`):
    - bajty `0x00..0x17` (24 B): nagłówek parametrów ruchu/historii `(3, 5, 5, 0x000c000c, 12, 0)` (z `0006/19`),
    - bajty `0x18..0x77` (96 B = `0x60` B): identyczny sprzętowy payload HW420 jak WNR (`12×u32 edge`, `15×u16 thresh`, `15×u8 weight = round((1-blend)*16)`).
    - Kamera przednia (`0A214001.dcc`) ma ~2,8× silniejszy TNR niż tylna (`0AEACA05.dcc`) (np. `1×` `edge_y[0] = 1451` vs `4072`, `weight_y[0] = 8` vs `6` -> `blend 0,50` vs `0,625`).
  - Disassembly Clark `libmmcamera2_cpp_module.so`:
    - `cpp_tnr_params_interpolate` (`0x1c5f8..0x1cb70`) czyta `chromatix_cpp_type + 0x7e7c` (`tnr_control`, `1`=gain) oraz 6 wierszy × `0xe0` B pod `+0x7e80..+0x83bf` (identyczny układ jak WNR, ale z osobnym pasmem 4 Y w `+0xd0..+0xd4` i chromy w `+0xd8..+0xdc` oraz wzorem `edge_double = 53.46118010087111 / (soft * noise)` — bez `sqrt` i bez `/1.31`!).
    - `cpp_create_frame_message_1_8` (`0x1b830..0x1ba16`, dla CPP 1.8 `0x50010000`) kwantyzuje `edge_hw = round(edge_double * (256 if b==3 else 1024))`, `thresh_hw = min(4095, round(scale*noise*16))`, `weight_hw = clamp(round((1-blend)*16), 0, 16)`.
    - `cpp_module_notify_add_stream` (`0x7d62`) aktywuje TNR na strumieniu gdy ustawiony jest bit `0x20000` (`CAM_QCOM_FEATURE_CPP_TNR = 1U<<17`) w `stream_info->pp_config.feature_mask`.
    - W HAL3 (`QCamera3HWI.cpp:1396..1416`) `CAM_QCOM_FEATURE_CPP_TNR` nie jest ustawiane domyślnie (jest tylko w HAL1 `QCameraParameters.cpp:11819` pod `persist.camera.tnr.*`), natomiast `QCamera3HWI.cpp` czyta `persist.camera.hal3.prv.feature` i dopina go do `mStreamConfigInfo.postprocess_mask[i]` dla `CAM_STREAM_TYPE_PREVIEW` i `CAM_STREAM_TYPE_VIDEO`.
  - Roundtrip analityczno-binarny `TNR_s6[0x18:] -> chromatix +0x7e80 -> wzory 0x1c5f8/0x1b8bc`:
    - Tył (`0AEACA05.dcc`): `max_edge_err=53` (na skali `~48000`, `<0,11%`), `max_thresh_err=1 LSB`, `max_weight_err=0 LSB`.
    - Przód (`0A214001.dcc`): `max_edge_err=61` (`<0,13%`), `max_thresh_err=0 LSB`, `max_weight_err=0 LSB`.
- **Poprawka:**
  - `vendor/msft/talkman/talkman_cpp_n1_data.h` + `talkman_cpp_chromatix.c`: dodano `configure_n1_tnrwin()` pod propem `persist.vendor.camera.talkman.re16.tnrwin=1` (niezależnie od `cppdyn`/`cpproles` i bez ruszania globalnych `persist.camera.tnr.*`): dla wszystkich 8 profili VF/wideo (`TALKMAN_CPP_VIDEO=1`: 6 tył + 2 przód) ustawia `data[0x7e7c]=1` i zapisuje 6 wierszy `n1_dyn_tnr_rows` (`+0x7e80..+0x83bf`) z `TNR_s6` odpowiedniej kamery (`0AEACA05` / `0A214001`). Profile `snapshot`/`liveshot` pozostają nietknięte.
  - **Plik HAL3 zablokowany przez Codexa (F7):** ponieważ `device/msft/talkman/camera/QCamera2/HAL3/QCamera3HWI.cpp` i `out/.../camera.msm8992.so` są zablokowane przez Codexa w `LOCKS.md`, **nie edytowano** `QCamera3HWI.cpp`; przygotowano czystą łatkę **`N1/pending/QCamera3HWI-tnrwin.patch`** (zweryfikowaną `patch --dry-run`), która w `HAL_PIXEL_FORMAT_IMPLEMENTATION_DEFINED` pod `persist.vendor.camera.talkman.re16.tnrwin=1` dodaje `CAM_QCOM_FEATURE_CPP_TNR` do `mStreamConfigInfo.postprocess_mask[i]` (z logiem `RE16_TNRWIN_HAL3`). Do czasu jej scalenia TNR w HAL3 można także testować z `re16.tnrwin=1` + `persist.camera.hal3.prv.feature=0x20000`.
- **Prop:** `persist.vendor.camera.talkman.re16.tnrwin` (domyślnie `0`; nie zmieniono `persist.camera.tnr.*`).
- **1:1 z Windows:** **NIE 1:1 z Windows** (dopisane do `LUKI.md`) — 6-węzłowa tablica w `chromatix_cpp_type` (`+0x7e80`) odtwarza 96 B payloadu HW420 (`edge`/`thresh`/`weight`, błąd `<0,13%`, `≤1 LSB`), ale (1) brak osobnej ścieżki nadpisywania 24 B nagłówka ruchu z `TNR_s6[0..0x17]` przez Chromatix, (2) włączenie bitu `CAM_QCOM_FEATURE_CPP_TNR` w HAL3 wymaga scalenia `N1/pending/QCamera3HWI-tnrwin.patch` (lub `persist.camera.hal3.prv.feature=0x20000`) i weryfikacji `TALKMAN_CPP_TNR` w dmesg na telefonie (brak dowodu, czy stockowy W10M zawsze włączał bit temporal BF w podglądzie — wg `camera-re10`).
- **Oczekiwane logi:** `RE16_TNRWIN sensor=<0AEACA05|0A214001> role=<rola> tnr=1 rows=6 knots=1,2,4,8,16,32` (tag `TalkmanCPP`); po scaleniu łatki HAL3 także `RE16_TNRWIN_HAL3 cam=<0|1> stream=<i> type=<1|4> mask=0x...`.
- **Test telefonu:** A/B `re16.tnrwin=0` vs `re16.tnrwin=1` (+ `QCamera3HWI-tnrwin.patch` lub `persist.camera.hal3.prv.feature=0x20000`) w podglądzie i wideo 1080p30/4K na tyle i przodzie w słabym świetle + szybki ruch obiektu (sprawdzenie ghostingu, logu `RE16_TNRWIN` i opcjonalnie `talkman_cpp_tnr_trace` w dmesg; brak błędów `scratch`/`IOMMU`).

---

---

## Zadanie 9 — JPEG q95 Windows (tylko łatka aplikacji w `N1/pending/`)

- **Dowód (Windows 10 Mobile + `lumia-camera-app/opencamera`):**
  - Rejestr Windows 10 Mobile: `SOFTWARE\Qualcomm\Camera\WIC\JpegQuality = 95`.
  - Referencyjne zdjęcia Windows 10 Mobile (`ours/jpeg-comparison-both.json`): **6/6** plików `WP_*.jpg` (4 tylne `5344×3008` + 2 przednie `2592×1456`) ma tablice kwantyzacji DQT Luma i Chroma dokładnie równe IJG **q95** (`l1_err = 0` na wszystkich 128 współczynnikach).
  - W źródłach aplikacji `lumia-camera-app/opencamera`: choć `app/src/main/assets/lumia_features.json:1033` deklaruje już `"default": "95"` (`"Wysoka"`), realne wartości domyślne w XML i Javie pozostają równe **`90`**:
    - `app/src/main/res/xml/preferences_sub_photo.xml:36` (`android:defaultValue="90"`),
    - `app/src/main/java/net/sourceforge/opencamera/MyApplicationInterface.java:659,666` (`getString(..., "90")` oraz fallback `image_quality = 90;`),
    - `app/src/main/java/net/sourceforge/opencamera/cameracontroller/Camera2Settings.java:33` (`byte jpeg_quality = 90;`).
- **Poprawka (tylko łatka, bez edycji źródeł APK i bez budowania/podpisywania APK):**
  - Przygotowano kanoniczną łatkę **`N1/pending/opencamera-jpeg-q95.patch`** zmieniającą powyższe 3 pliki z `90` na `95`. Zweryfikowano `patch --dry-run -p1 -d lumia-camera-app/opencamera` (3/3 pliki czysto, `rc=0`). Nie ruszano `lumia-camera-app/` ani `publish-prep/`.
- **Prop:** brak (ustawienie po stronie aplikacji `preference_quality`, nie HAL).
- **1:1 z Windows:** **1:1** (DQT IJG q95, `l1_err=0` po zastosowaniu łatki i przebudowaniu APK; HAL nie zmienia DQT z aplikacji).
- **Oczekiwane logi:** brak (weryfikacja po tablicach DQT wygenerowanego pliku `.jpg`).
- **Test telefonu:** Po zaaplikowaniu `N1/pending/opencamera-jpeg-q95.patch`, zbudowaniu/podpisaniu APK i czystej instalacji (lub resecie ustawień aplikacji) wykonać zdjęcie na tyle i przodzie oraz sprawdzić, że DQT Luma/Chroma = IJG q95 (`l1_err=0`).

---

## Zbudowane moduły i sumy SHA-256 (16 zn., pełne w `N1/modules.sha256`)

Zbudowane przez `flock $WORK/.android-build.lock … m -j12` (`logs/build-partB.log`, 28 s, 0 błędów/ostrzeżeń; `camera.msm8992.so` zablokowane przez Codexa F7 — nietknięte):

| Moduł (`vendor/lib/…`) | SHA-256 (16 zn.) | Zakres N1 |
|---|---|---|
| `libtalkman_windows_gamma.so` | `66700cb068b34d63` | Zad. 1, 4, 5, 6 (straż VFE44 `0x440`/`0x668`/`0x018` + `re16.bpc44=2` BPC+BCC) |
| `libchromatix_mot_imx230_snapshot.so` | `e83949e5105bd7b4` | Zad. 1–6 (tył VF/snapshot, legacy F4/winltm zachowane) |
| `libchromatix_mot_imx230_default_video.so` | `1e01d6c82a58bbc8` | Zad. 1–6 (tył wideo, legacy F4/winltm zachowane) |
| `libchromatix_mot_imx230_video_4k.so` | `35571c7f5baf1519` | Zad. 1–6 (tył wideo 4K) |
| `libchromatix_mot_imx230_hfr_120.so` | `a31356602df9437c` | Zad. 1–6 (tył HFR 120) |
| `libchromatix_mot_imx230_snapshot_night.so` | `61c300e7c9106c95` | Zad. 1–6 (tył noc) |
| `libchromatix_mot_imx230_video_ihdr.so` | `a22c10ce2fa12fac` | Zad. 1–6 (tył iHDR) |
| `libchromatix_mot_imx230_video_ihdr_4k.so` | `e46a1128a763ead5` | Zad. 1–6 (tył iHDR 4K) |
| `libchromatix_ov5693_video.so` | `9783f78378a9e10f` | Zad. 1, 3, 4, 5, 6 (przód wideo) |
| `libchromatix_ov5693_snapshot.so` | `d5102d8e44e0591b` | Zad. 1, 3, 4, 5, 6 (przód snapshot) |
| `libchromatix_mot_imx230_cpp_video.so` | `ca1139f71366159f` | Zad. 7 (`cppdyn`) + Zad. 8 (`tnrwin`) |
| `libchromatix_mot_imx230_cpp_video_4k.so` | `6c78db853f7b2bc3` | Zad. 7 + Zad. 8 |
| `libchromatix_mot_imx230_cpp_video_ihdr.so` | `60598472d9dcfda5` | Zad. 7 + Zad. 8 |
| `libchromatix_mot_imx230_cpp_video_ihdr_4k.so` | `b3684f286c697393` | Zad. 7 + Zad. 8 (F5 `cpproles=1` zachowane) |
| `libchromatix_mot_imx230_cpp_hfr_120.so` | `c5578540506e3c07` | Zad. 7 + Zad. 8 (F5 zachowane) |
| `libchromatix_mot_imx230_cpp_fullres_vf.so` | `cadacab333038b59` | Zad. 7 + Zad. 8 |
| `libchromatix_mot_imx230_cpp_snapshot.so` | `26a87952e83e20ce` | Zad. 7 (`tnrwin` no-op) |
| `libchromatix_mot_imx230_cpp_snapshot_night.so` | `3f66d3aba7420349` | Zad. 7 (F5 zachowane, `tnrwin` no-op) |
| `libchromatix_mot_imx230_cpp_liveshot.so` | `4d295101f7ef15ad` | Zad. 7 (`tnrwin` no-op) |
| `libchromatix_mot_imx230_cpp_liveshot_video_4k.so` | `252c2a6702dad5bd` | Zad. 7 (`tnrwin` no-op) |
| `libchromatix_mot_imx230_cpp_liveshot_video_ihdr.so` | `b7c0e236c42a5014` | Zad. 7 (F5 zachowane, `tnrwin` no-op) |
| `libchromatix_mot_imx230_cpp_liveshot_video_ihdr_4k.so` | `ecf3eaa43c62685d` | Zad. 7 (F5 zachowane, `tnrwin` no-op) |
| `libchromatix_ov5693_cpp_preview.so` | `5835dd582cb8a267` | Zad. 7 (`0A214001`) + Zad. 8 (`0A214001`) |
| `libchromatix_ov5693_cpp_video.so` | `aebe6d30e3cf9e9b` | Zad. 7 (`0A214001`) + Zad. 8 (`0A214001`) |
| `libchromatix_ov5693_cpp_snapshot.so` | `7c1aa48b5aec2b4d` | Zad. 7 (`0A214001`, `tnrwin` no-op) |
| `libchromatix_ov5693_cpp_liveshot.so` | `65189510822ae69e` | Zad. 7 (`0A214001`, `tnrwin` no-op) |

Łatki odłożone w `N1/pending/`:
- `N1/pending/QCamera3HWI-tnrwin.patch` (Zad. 8 — HAL3 `CAM_QCOM_FEATURE_CPP_TNR` pod `re16.tnrwin=1`; `QCamera3HWI.cpp` zablokowane przez Codexa F7).
- `N1/pending/opencamera-jpeg-q95.patch` (Zad. 9 — domyślna jakość JPEG `90→95` w `preferences_sub_photo.xml`, `MyApplicationInterface.java`, `Camera2Settings.java`).

## Testy hosta, emulatora i regresje

- **`N1/run-checks.sh` (`logs/reg-N1-full.log`):** **PASS (`rc=0`)**:
  - `PASS [WIN-EMU]` — Unicorn Path A na `qccamcore8992.sys` (`VFE_10100003`) potwierdził zadania 1–5 (`ABF=0`, `ColorConv cspace=0` 52 B, `Demosaic_s4` 376 B, `CS/MCE/SCE=0`, `LTM=0`).
  - `PASS [HOST-C]` — kompilacja realnego `talkman_ltm_chromatix.c` (`-Wall -Wextra -Werror`) dla wszystkich 9 profili: domyślnie `0 B` diff, błędne wartości propa = `0 B` diff, zadania 1–5 zgodne bajt po bajcie z Unicorn Path A, legacy `winltm`/`bpc44=1` nienaruszone.
  - `PASS [ARM32-ELF]` — wykonanie w Unicorn ARM32 funkcji `load_chromatix()` ze **wszystkich 9 zbudowanych bibliotek ISP ELF `vendor/lib/libchromatix_*.so`** (zad. 1–5 oraz zad. 6 `re16.bpc44=2`).
  - `PASS [N1-IOCTL]` — `test_n1_ioctl.c` na realnym `isp_re16_ioctl.h`: współistnienie `abfoff` (`0x440` b3) z `F4 BPC44` (`0x440` b0) oraz `N1 BPC44+BCC44 dyn` (`0x444`/`0x454` → `0x440` b0|b1), odrzucenie pakietów F4 w trybie 2, czyszczenie `0x668` b24|28 i `0x018` b20 przy `vibrance=0`, brak kolizji z `vibrance=1`, zbiorczy zapis `num_cfg=3`.
  - `PASS [N1-LTMHOOK]` — `test_n1_ltmhook.c` potwierdza wygaszanie `rear_profile()` przy `re16.ltmwin=1`.
  - `PASS [gen_cpp_n1_data.py --check]` — Unicorn Path A + Clark `libmmcamera2_cpp_module.so` roundtrip (`REAR`/`FRONT` ASF `lut_diff=0`, WNR `edge≤14/10, thresh≤1, weight=0`, TNR `edge≤53/61, thresh≤1, weight=0`, `talkman_cpp_n1_data.h` `sha256=f629d3f0d9a643f3`).
  - `PASS [TASK 6 BRIDGE]` — Host C na realnym `windows_gamma_bridge.c`: `re16.bpc44=2` na tyle i przodzie, split VFE, odrzucenie mutacji BCC, izolacja trybu `1` (F4).
  - `PASS [TASKS 7+8 ARM32-ELF]` — wykonanie w Unicorn ARM32 wszystkich **16 zbudowanych bibliotek CPP ELF** (`all_off=0`, `cppdyn=1` zgodny co do bajtu z `0AEACA05`/`0A214001`, `tnrwin=1` na 8 VF/wideo i no-op na 8 still, kombinacja `cppdyn=1+tnrwin=1`).
  - `PASS [PENDING PATCHES]` — `patch --dry-run` dla `QCamera3HWI-tnrwin.patch` i `opencamera-jpeg-q95.patch` (`rc=0`).
  - `sha256sum -c N1/modules.sha256` — **26/26 `DOBRZE`**.
- **Regresje COMMON + F1…F5 (`logs/reg-final-*.log`):**
  - `codex-p2`: **PASS (`rc=0`)**
  - `neon-p3`: **PASS (`rc=0`)**
  - `front-colour-start`: **PASS (`rc=0`)**
  - `F1-scena1217`: **PASS (`rc=0`)**
  - `F1b-front-turkus`: **PASS (`rc=0`)**
  - `F2-poziom1`: wszystkie testy funkcjonalne PASS (`PASS A3, I1, D1, D3`); `rc=1` wyłącznie na przedistniejącym `test-artifacts.py:22` (reguła SELinux KGSL z F4).
  - `F3-dng-pomiar`: wszystkie testy funkcjonalne PASS; `rc=1` wyłącznie na archiwalnym `sha256sum` 2 bibliotek (`libtalkman_windows_gamma.so` z N1 + `camera.msm8992.so` z F4/F7).
  - `F4-isp-bpc-clarity`: wszystkie testy funkcjonalne PASS (`bpc.py`, `session.sh`, `mesa.sh`, `hal.sh`, `pass15.py`, `clarity.py`, `verify.py` — `PASS ARM32 F4, gates default off, only cameraserver KGSL added`); `rc=1` wyłącznie na archiwalnym `sha256sum` 2 bibliotek (`libtalkman_windows_gamma.so` z N1 + `camera.msm8992.so` z F7).
  - `F5-cpp-role`: **wszystkie testy funkcjonalne PASS** (`render_cpp_tables.py --check`, `roles.py`, `arm.py` na wszystkich 16 zbudowanych ARM32 ELF CPP, `neon-p4/test_re16_cppext.py`); `rc=1` wyłącznie na archiwalnym `sha256sum` 16 bibliotek CPP przebudowanych w N1 cz. B.

## STAN ETAPU

**ETAP N1 (część A + część B, zadania 1–9): ZAKOŃCZONY OFFLINE.**
- Zrobione (wszystkie zmiany w Androidzie za osobnymi propami domyślnie `0`, zbudowane 26 modułów, zweryfikowane w Unicorn Path A + Host C + Unicorn ARM32 ELF + regresjach COMMON/F1…F5):
  1. `re16.abfoff` — ABF44 OFF, obie kamery, 1:1.
  2. `re16.colorconv` — ColorConversion tył BT.601 full-range bez biasu Motoroli 0,48/0,52 w 6 macierzach; VF/JPEG 1:1, wideo BT.709 limited `NIE 1:1 z Windows` (`LUKI.md`).
  3. `re16.demosaic` — Demosaic44 376 B (`Demosaic_s4 @ 0x46dd90`, offset `+0x3d2c`), obie kamery, 1:1.
  4. `re16.chromaoff` — ChromaSuppress40/MCE40/SCE40 OFF, obie kamery, bez kolizji z `re16.vibrance`/F7 E1, 1:1 przy `vibrance=0`.
  5. `re16.ltmwin` — LTM44 OFF w zwykłym VF/wideo (`+0xe49c`, `+0xe7ac`), obie kamery, `winltm` nienaruszone przy `ltmwin=0`, 1:1.
  6. `re16.bpc44=2` — BPC44 (`[20]*8`) + BCC44 (`[80]*8`) z dynamicznego AutoTunera (`0x476b08`/`0x471500` + `0006/10`) dla obu kamer (`0x440` b0|b1), `re16.bpc44=1` (F4) nienaruszone; `NIE 1:1 z Windows` (`LUKI.md`).
  7. `re16.cppdyn` — dynamiczne CPP ASF 9×9 (`0x46d9bc`) + WNR (`0x475664`) dla `0AEACA05` i `0A214001` (osobny prop zachowujący kontrakt F5 `cpproles=1`/`2`); `NIE 1:1 z Windows` (`LUKI.md`).
  8. `re16.tnrwin` — CPP TNR z `0x46fd48` + `0006/19` w 8 profilach VF/wideo tył+przód (bez zmian `persist.camera.tnr.*`) + łatka HAL3 `N1/pending/QCamera3HWI-tnrwin.patch` (ponieważ `QCamera3HWI.cpp` i `camera.msm8992.so` zablokowane przez Codex F7); `NIE 1:1 z Windows` (`LUKI.md`).
  9. JPEG q95 — potwierdzone `WIC\JpegQuality=95` i 6/6 `WP_*.jpg` (`l1_err=0`), przygotowana wyłącznie łatka aplikacji `N1/pending/opencamera-jpeg-q95.patch` (3 pliki, `90→95`, bez budowania/podpisywania APK).
- Zaktualizowano `KOLEJKA-1do1.md` („Testy odłożone” + harmonogram), `rear-fix/neon-p3/LUKI.md` i zdjęto wszystkie blokady Neon z `LOCKS.md`.
- Nie zrobiono (zgodnie z zakazami / równoległością): brak testów na telefonie / adb / flashowania / commitów, nie edytowano zablokowanego `QCamera3HWI.cpp` ani `camera.msm8992.so` (łatka w `N1/pending/`), nie budowano ani nie podpisywano APK (łatka w `N1/pending/`).
