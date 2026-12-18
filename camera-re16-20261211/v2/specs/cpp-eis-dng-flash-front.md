# Specyfikacja v2 — CPP ASF/WNR/BPC44, EIS wideo, ARC/DNG, Flash Hill i Kamera Przednia

## 1. CPP ASF / WNR / BPC44 — Twierdzenie v1 #13 (**SKORYGOWANE**)
- **Co v1 pomyliło (STRONG):**
  1. `QCamera2/HAL3/TalkmanIsoSharpness.h:6-35` używa osi `{50,100,200,400,1600,3200}` zgodnej z bazowym ISO 50 raportowanym w Clark `ANDROID_SENSOR_SENSITIVITY` (`windows_aec/aec_live.c:391-394`), więc base-50 nie było błędem mapowania. Co ważniejsze, ta ścieżka jest **wyłączona w ROM-ie** (`system.prop:224,227`: `winasf=2`, `sharpeniso=0`; `QCamera3HWI.cpp:7100` wymaga `!winasf && sharpeniso`).
  2. v1 całkowicie pominęło aktywny wrapper **`vendor/msft/talkman/talkman_cpp_chromatix.c`** (`vendor/msft/talkman/Android.mk:137-156`), który już owija 12 modułów `libchromatix_mot_imx230_cpp_*` pod dokładnymi offsetami Windows (`ASF_ROWS=0x13f4, ASF_STRIDE=0x9b0`, `WNR_ROWS=0x6fc0, WNR_STRIDE=0xe0`).
- **Rzeczywiste luki (STRONG):**
  1. Aktywny tryb `winasf=2` / `winwnr=2` (`configure_asf_fit`, `configure_wnr_fit`) używa syntetycznych dopasowań na wierszach dawcy zamiast surowych 6-strefowych tabel z `qccamrearsensor` (0x4ea68), a `configure_wnr_fit:232-247` **pozostawia niezałatane profile chroma `WNR_CB_PROFILE`/`WNR_CR_PROFILE` i wagi blendu Cb/Cr** (w Windows `0x5062c4` wylicza pełne Y/Cb/Cr `hw_wt`, `hw_edge`, `hw_thr` + L4 chroma).
  2. Brak odpowiednika `talkman_cpp_chromatix.c` dla przedniej kamery Ducati (`talkman-camera-xml.mk:140-148` nadal ładuje czyste `libchromatix_ov5693_cpp_*.so`).
  3. **BPC44 (`0x52ae4c -> 0x52b4dc`):** `vendor/msft/talkman/talkman_ltm_chromatix.c` nie łata pól Chromatix `+0x3ca0 (fmin)`, `+0x3ca1 (fmax)`, `+0x3ca4 (8×u16)`.
  4. TNR = 0 (`system.prop:43-44`) — zgodne z Windows.

## 2. EIS wideo (`qccamcore:0x557120`, `0x5574b8`, `0x5578f8`, `0x558648`) — Twierdzenie v1 #14A (**SKORYGOWANE**)
- **Potwierdzony błąd w Androidzie (PROVEN w `[4C]`):**
  - `eis/talkman_wineis.c:312-352` **już dokładnie odwzorowuje** zachowanie Windows `0x005578f8:310-327,668-683` przy podwójnym przekroczeniu marginesu: zachowuje `state->combined`, zwraca `WINEIS_OK (0)`, ustawia `result->held = 1` i zapisuje prawidłową odwróconą macierz w `result->matrix` (zweryfikowane przez host-C harness `[4C]`: `rc=0 held=1`).
  - Błąd siedzi w **`eis/talkman_wineis_clark.c:326`**, które odrzuca `result.held` i cofa klatkę do Clark DIS, powodując skok kadru przy gwałtownym szarpnięciu. Dodatkowo `talkman_wineis_clark.c:237,300,306,311` wpisuje na sztywno `fps=30`, `vm=0.` i odrzuca okres poza `32000..35000 us` (blokując 24/60 fps).
- **Korekta v1 (STRONG):** v1 przypisało gałąź `result.held` do kodu powrotu `0x1d` w `0x00557120:81-104`. Disassembly dowodzi, że `0x1d` (29 = `WINEIS_MISSING_WINDOW`) zwraca `0x005574b8:197` przy **braku próbek żyroskopu** (`count == 0`, też potwierdzone `rc_empty=29` w `[4C]`), a nie przy przekroczeniu marginesu (które obsługuje `0x005578f8` zwracając `0`).

## 3. ARC / DNG (`Icaros.dll` vs `windows_arc/`) — Twierdzenie v1 #14B (**POTWIERDZONE Z DOPRECYZOWANIEM**)
- **Doprecyzowanie Windows:** `Icaros:0x100e2384` (`Calibration1/2`, `AsShotNeutral`), `0x100e259c` (`BlackLevel`, `WhiteLevel`, `OpcodeList1`) i `0x100e294c` (`NoiseProfile`) to funkcje **czytające** DNG (wywoływane przez `0x100c925c`), natomiast właściwym koderem DNG w `Icaros.dll` jest `CDNGEncoder` (`0x1019d1a8 SetCDCC/SetNVM`).
- **Potwierdzone luki w Androidzie (STRONG):**
  1. `windows_arc/talkman_icaros_dng.c:87,93-99` (własny zapis TIFF, aktywny przy `arc_dng=1`) wpisuje na sztywno `BlackLevel = 64`, `AsShotNeutral = {7619/10000, 1, 5192/10000}`, pomija tag `NoiseProfile (51041)` i odrzuca przednią kamerę (`talkman_dng_profile.h:52`).
  2. `windows_arc/talkman_icarosd.c:49-83,387-397` i `QCamera2/HAL3/talkman_arc_hal.cpp:258-269`: wylicza AG/DG przez `iso/50` zamiast z `sensor_ack`, a `read_3a()` działa tylko dla `Default` pipe.
  3. `QCamera2/HAL3/QCamera3HWI.cpp:1515-1554`: dla `nativemodes=1` w sesjach JPEG-only ustawia `talkmanArc = ... && !nativeStill`, pomijając kanał `mRawDumpChannel` dla ARC.

## 4. Flash Hill (`qccamflash8992.sys`) i Kamera Przednia (Ducati `0x2140`) — Inwentarz (**POTWIERDZONE**)
- **Flash Hill:** `qccamflash:0x409a00` (init), `0x40756c` (walidacja impulsów: PROVEN w `[4C]`), `0x406b1c` (budżet termiczny 800 ms / 1600 ms cooldown), `0x409c8c` (programowanie 3 LED). Główny ROM używa binarnego GPIO12 (`msm8992_camera.xml:10-11`), a sterownik Hill jest na osobnym obrazie `hill2` — wymaga testu sprzętowego.
- **Kamera przednia (Ducati `0x2140`):** 3A/LSC/Gamma działają na stockowym `0A214000.dcc` (z łatami P1 dla LSC lux i AWB `re16_controls` w drzewie); nadal brak CPP wrappera (używa `ov5693`), brak przedniego DNG, otwarta kwestia pełnego `SRGBMatrix`/CC40 i `winsat`.
