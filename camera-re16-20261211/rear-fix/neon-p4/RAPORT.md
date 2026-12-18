# RE16 P4 (`neon-p4`) · raport z audytu i wdrożeń (Lumia 950, LineageOS 19.1)

Data: 2026-12-12. Praca **offline** (bez ADB, bez flashowania, bez commitów).  
**Katalogi zabronione (równoległa praca Codexa):** `windows_aec/`, `windows_awb/`, `windows_lsc/`, `QCamera2/HAL3/`, `sensors/`, `eis/`, `publish-prep/`, `rear-fix/deploy-*/`.  
**Katalogi dozwolone:** `windows_color/`, `windows_gamma/`, `windows_arc/`, `windows_af/` (bez `windows_aec`), `vendor/msft/talkman/`.

## Status prac (aktualizowany na bieżąco)

| Kolejność | Luka | Stan | Właściwość RE16 | Uwagi |
|---:|---|---|---|---|
| 1 | **LUKA 14**: YBoost / Vibrance (YCbCr 105°–150°, Clarity) vs `winsat` | **zrobione** | `persist.vendor.camera.talkman.re16.vibrance` | VFE44 `SCE40` post-gamma YCbCr 105°–150°, `>>8`, brak wycieku do `state+0xcec`, Clarity udokumentowane |
| 2 | **LUKA 13**: CCM i pakowanie sRGB (`SRGBMatrix`, `q=2/1/0`, GBR, WB `2.6x`, atomowy WB40+CC40) | **zrobione** | `persist.vendor.camera.talkman.re16.srgb` | Dynamiczne Q9/Q8/Q7, GBR swizzle, WB `31.99x` + CCM `2.6x`, atomowy WB40+CC40, strażnik `gain_cap=256` + opis zmiany dla `windows_awb/` |
| 3 | **LUKA 19**: Live Contrast / LA40 (`0x524ccc`, `0x524f58`, `0x48f1b8`) | **zrobione** | `persist.vendor.camera.talkman.re16.la40` | Działający moduł VFE44 LA40 (`0x112/0x113` ping-pong, `0x63c`, bit 16 `0x018`), poprawka `cmd_len=4->8`, gotowy hook `dlsym` na MICOPT z `windows_aec/` |
| 4 | **LUKA 17**: Rejestry HW LTM (`0x5267f0` / `0x5269d4`) | **zrobione** (przejął Sonnet 5.5) | `persist.vendor.camera.talkman.re16.ltmhw` | `W-1`/`H-1` crop, dzielenie int MN, split `IP_CW`, `c4=0`, `c1..c3` |
| 5 | **LUKA 22 i 23**: CPP ASF/WNR tył (6 pominiętych ról) i ASF przodu (`ov5693`) | **zrobione** (Sonnet 5.5) | `persist.vendor.camera.talkman.re16.cppext` / `re16.frontasf` | `talkman_cpp_chromatix.c` dla 6 ról tyłu i 4 ról przodu |
| 6 | **Pozostałe luki** w dozwolonych katalogach (LUKA 28 DNG CMCD/BlackLevel/przód) | **niewykonane — wymaga dalszej dekompilacji** (patrz Podsumowanie) | `persist.vendor.camera.talkman.re16.dng` | `windows_arc/talkman_icaros_dng.c` |

---

## Wdrożenie 1 (LUKA 14) · `persist.vendor.camera.talkman.re16.vibrance` — YBoost / Vibrance w domenie post-gamma YCbCr (VFE44 SCE40, maska skóry 105°–150°) + analiza Clarity

**Stan:** **zrobione** (test offline + build `m -j12` = exit 0).

**Werdykt.** Przy `persist.vendor.camera.talkman.re16.vibrance=1` (domyślnie `0`) most `windows_color_bridge.c` **wyłącza** dotychczasową heurystykę `winsat` w liniowej macierzy CCM (usuwając zarówno błędną domenę BT.601 przed gammą, jak i wyciek zmodyfikowanej macierzy do metadanych Camera2 `state+0xcec` / `colorCorrectionTransform`), wylicza parametry Windows z dokładnym ucinaniem `(ag * dg) >> 8` (`Icaros:0x100cf1e8`) i fabrycznych tablic DCC `0006/0f`, po czym `talkman_isp_ioctl` (`windows_gamma/isp_ioctl_observer.c`) programuje bezpośrednio sprzętowy blok post-gamma YCbCr **VFE44 `SCE40` (`0x694..0x718`, 34 słowa, bit 20 w `0x018`)** z 5 trójkątami CCW obejmującymi maskę skóry `105°–150°` w II ćwiartce (`Cb <= 0, Cr >= 0`) oraz transformacją zewnętrzną dla reszty barw.

### Dowód (Windows + dekompilacja + inspekcja binarna + Unicorn)
- **DCC `0006/0f` (`windows-rear.dcc @ 0x2ea92`, `windows-front.dcc @ 0x0bd06`, serializator `qccamcore:0x46370c`):**
  - Identyczne w obu sensorach (`+712` B): `iColorVibranceNbGain = 8`, `GainStep = [256, 512, 1024, 2048, 4096, 8192, 16384, 32768]`, `ColorVibranceStrength = [35, 35, 35, 35, 40, 30, 20, 10]`, `ColorSkinVibranceStrength = [15, 15, 15, 15, 15, 10, 10, 10]`.
  - YBoost (`iYBoost*SatTable`): tył `[128,128,128,128,128,128,108,88]`, przód `[128,128,128,128,118,108]`; progi `DarkSatThr=15`, `BrightSatThr=220`.
- **`Icaros.dll`:**
  - `0x100cf1e8`: oblicza `total_gain_q8 = (ag_q8 * dg_q8) >> 8` (ucinanie, nie `(ag*dg+128)/256`).
  - `0x10124214`: mapuje `ColorVibranceStrength / 100.0f` → `+0x128` (`0.35f`) i `ColorSkinVibranceStrength / 100.0f` → `+0x12c` (`0.15f`), zachowując krawędziowy współczynnik `0.80f` z konstruktora `0x1013ba5c` (`+0x130`).
  - `0x1013c0cc`: buduje 8-bitową krzywą promieniową `vibrance_lut[r]` z węzłów `(3,3), (8,16), (18,33), (24,40), (30,47), (44,56), (52,59), (63,66), (68,68)` (średni przyrost względny w typowym nasyceniu `r ∈ [16..48]` to `~0.42 × vib_strength`).
  - `0x1013bd28`: w II ćwiartce YCbCr (`u=Cb <= 0, v=Cr >= 0`) tłumi przyrost promienia przez `skin_strength` dla `110°–145°`, `0.80` dla `105°–110°` i `145°–150°`, oraz `1.0` poza maską skóry.
  - **Clarity (`Icaros:0x10171e48`, `CGpuAlgorithm_Clarity::CalculateClarityParams`):** w DCC `iClarityAmount = 30` (tył i przód → `30/256 = 0.1172f`), `iClarityFacePercentage = 40` (tył) / `50` (przód) z elipsą skóry `(centerU=0.4132, centerV=0.6115, sinMul=-0.3125, cosMul=0.375)`. Jest to wyłącznie shader GPU D3D11 (już działający na stillach ARC w `talkman-icaros-temp-gpu`); VFE44 nie posiada sprzętowego filtra Clarity (kontrast lokalny w VF/wideo realizują LTM44 i LA40 — luki #17 i #19).
- **VFE44 `SCE40` (`qccamisp8992.sys:0x425e10` + `0x4248dc` oraz Clark `libmmcamera_isp_sce40.so:0x3548`):**
  - Identyczny układ 34 słów w `0x694..0x718`: 5 trójkątów CCW w `(Cr, Cb)` (`s8`), 6 transformacji afinicznych (5 wnętrz + 1 zewnętrze `idx=5`), wzór `Cr_out = (((A*Cr + B*Cb)>>mshift) + C)>>oshift` z `offset_shift=10, matrix_shift=0` (Q10, `[-2046, 2046]`).
  - `VFE_MODULE_CFG (0x018)` bit `20` (`0x00100000`) włącza `SCE40` (zweryfikowane w `qccamisp8992.sys:0x417c14` `r4[0x15]` → `0x424944` oraz `libmmcamera2_isp_modules.so:0x1717c`).

### Zmienione pliki (kopie w `orig/`)
- `android-19/device/msft/talkman/camera/windows_color/windows_vibrance_snapshot.h` *(nowy)* — współdzielony ABI `struct talkman_re16_vibrance_snapshot` (`version=1`).
- `android-19/device/msft/talkman/camera/windows_color/windows_saturation.h` — dodano `windows_vibrance_total_gain_q8()` (`>>8`) i `windows_vibrance_dcc_params()` (tablice DCC `0006/0f`); zachowano legacy `windows_sat_gain`/`windows_sat_matrix` dla `re16.vibrance=0`.
- `android-19/device/msft/talkman/camera/windows_color/windows_color_bridge.c` — przy `re16.vibrance=1` pomija liniową mutację CCM, wpisuje czystą `base_matrix` do `state+0xcec` (brak wycieku do Camera2), eksportuje `talkman_re16_vibrance_snapshot_v1()`, loguje `RE16_VIBRANCE_STATE`.
- `android-19/device/msft/talkman/camera/windows_gamma/windows_vibrance_sce40.h` *(nowy)* — 5 trójkątów CCW (`105°–110°`, `110°–121.67°`, `121.67°–133.33°`, `133.33°–145°`, `145°–150°`) + pakowanie 34 słów Q10 dla VFE44 `SCE40`.
- `android-19/device/msft/talkman/camera/windows_gamma/isp_re16_ioctl.h` *(nowy)* — bezpieczne, niemutujące buforów wywołującego kopiowanie listy `vfe_list32` i dopinanie `SCE40` (`0x694`, `0x88` B) + bitu 20 w `0x018` (oraz czyste wyłączenie bitu 20 po przestawieniu propa na `0`).
- `android-19/device/msft/talkman/camera/windows_gamma/isp_ioctl_observer.c` — podpięcie `isp_re16_ioctl.h` w `talkman_isp_ioctl()` (zero alokacji i 100% pass-through przy propach `=0`).

### Test offline (`tests/test_re16_vibrance.py`) i build
```text
PASS [1A] Windows DCC 0006/0f rear & front: Vibrance/Skin/Clarity tables verified byte-for-byte
PASS [1B] Unicorn Icaros:0x1013bd28 with DCC (0.35/0.15/0.80) matches across [45, 100, 107, 115, 128, 140, 147, 160, 240] deg
PASS [1C] Host C: OK SCE40 Q10 out=1.1470 edge=1.1176 core=1.0221 (highISO=0.7164)
ALL RE16 P4 #1 (re16.vibrance / LUKA 14) TESTS PASSED
```
Build (`m -j12 libtalkman_windows_color libtalkman_windows_gamma`):
```text
#### build completed successfully (28 seconds) ####
00002294 T talkman_re16_vibrance_snapshot_v1
```

### Scena testowa (`SCENA-TESTOWA.md`), oczekiwane logi i ryzyka
- **Sceny:** **A** (kolorowe przedmioty + dłoń/twarz dla odcienia skóry, ISO 100–200) oraz **B** (słabe światło ISO 800–3200 dla desaturacji YBoost), tylny i przedni VF/wideo i natywny JPEG (A/B `re16.vibrance=0` vs `1` przy `wincolor=1`; sprawdzić również Camera2 `colorCorrectionTransform` przy `winsat=1`).
- **Oczekiwane logi:**
  - `TalkmanWindowsColor: RE16_VIBRANCE_STATE sensor=0 session=… totalQ8=… AG=… DG=… vib=0.350 skin=0.150 yboost=1.0000 ccmClean=1`
  - `TalkmanISPVibrance: RE16_VIBRANCE_SCE40 fd=… sensor=0 … outScale=1.1470 edgeScale=1.1176 coreScale=1.0221 yboost=1.0000 …`
  - po wyłączeniu propa w trakcie sesji: `TalkmanISPVibrance: RE16_VIBRANCE_SCE40_DISABLED fd=…`
- **Ryzyka:** sprzętowy `SCE40` wykonuje skalowanie liniowe promienia (stały współczynnik `0.42` z krzywej `0x1013c0cc` zamiast nieliniowej krzywej promieniowej dla `r > 52`, więc bardzo mocno nasycone barwy poza skórą mogą dostać delikatnie wyższy boost niż w Icaros); bit 20 w `0x018` włącza wcześniej nieużywany w Clarku blok `SCE40` (do weryfikacji na żywym VFE44 w pierwszym teście A/B; przy `re16.vibrance=0` blok pozostaje nietknięty).

---

## Wdrożenie 2 (LUKA 13) · `persist.vendor.camera.talkman.re16.srgb` — Pakowanie `SRGBMatrix`, dynamiczne `q=2/1/0` (Q9/Q8/Q7), swizzle GBR, overflow WB `31.99x`→`2.6x` i atomowy zapis `WB40+CC40`

**Stan:** **zrobione** (test offline Unicorn + Host C + build `m -j12` = exit 0).

**Werdykt.** Przy `persist.vendor.camera.talkman.re16.srgb=1` (domyślnie `0`) most `windows_color_bridge.c` pobiera rozszerzony wynik z `talkman_srgb_query`, stosuje dokładny łańcuch Windows `0x527e10` (`WB40` cap `31.99x` + overflow) → `0x46e674` (dynamiczne `q_code = 2/1/0` dla Q9/Q8/Q7 + clamp `15.99x`) → `0x52306c` (limit extra gain `2.6x`) → `0x5234fc`/`0x419ce4` (swizzle RGB→GBR `{4,5,3,7,8,6,1,2,0}`), publikuje atomowy snapshot `talkman_re16_srgb_snapshot_v1()`, a `talkman_isp_ioctl` przepisuje **atomowo `WB40 (0x58c, 8 B)` i `CC40 (0x5d0, 52 B)` w tym samym ioctl `VIDIOC_MSM_VFE_REG_LIST_CFG`**. Camera2 `state+0xcec` pozostaje czystą `base_matrix`.

### Krytyczne odkrycie binarne (Unicorn na `qccamcore:0x004b8744` + `0x004711d4` + `0x0048efa4`)
- W Windows `0x4711d4` (`0x1040002c` `EConfig_WhiteBalance`) wysyła do sprzętowego VFE `WB40` **`raw+0/4/8`** (`CResults+0x6c/0x70/0x74`, czyli gainy ograniczone parametrem `gain_cap_q8`), natomiast `0x4b8744` buduje `full SRGBMatrix` kompensując różnicę `raw+0/4/8` względem docelowego `awbQ8` (`raw+44/48/52`).
- Tymczasem w drzewie (w **zakazanym** katalogu `windows_awb/windows_awb_bridge.c:236`) jest na sztywno `.gain_cap_q8 = 256` (`1.0x`), przez co `raw+0/4/8 = [256, 256, 256]`, a równocześnie `windows_awb_bridge.c:542` wysyła do Clarka `WB40 = awbQ8` (`[542, 256, 379]`).
- Emulacja Unicorn `0x4b8744` udowodniła, że przy `raw+0/4/8 = [256, 256, 256]` i `awbQ8 = [542, 256, 379]` (dokładnie jak w logu `phone/L0-legacy-sweep.logcat.txt:seq=725`) składowa R wektora `plain @ (wb40/awb)` spada niemal do zera → `d1 = 87916` → **clamp wiersza 0 macierzy `full` na `6.0009x`** (`[207330, -81479, -27521]`), a na przodzie (`F1-front`) `full` powiela `awbQ8` (`1.50x` na B), co w parze z `WB40 = awbQ8` dałoby podwójny balans bieli i zniekształcone kolory!
- **Rozwiązanie (strażnik `windows_srgb_full_is_coherent()`):**
  - Gdy `windows_awb` dostanie poprawkę w zakazanym katalogu (patrz poniżej) i `raw+0/4/8` będzie spójne z `awbQ8` (brak degeneracji `gain_cap=256` i brak saturacji `6.0x`), `re16.srgb=1` **automatycznie** przechodzi w tryb **`mode=full`** (`WB40 = raw+0/4/8`, `CC40 = extended.full`).
  - Przy obecnym drzewie (`gain_cap_q8=256`) strażnik wybiera bezpieczny tryb **`mode=plain-safe`**: `WB40 = awbQ8` (z capem `31.99x` i overflowem) + `CC40 = plain` w **Windowsowym dynamicznym Q9/Q8/Q7 (4× dokładniejsze Q9 zamiast Clarkowego sztywnego Q7)** + `2.6x` overflow + swizzle GBR + **atomowy zapis WB40+CC40** w jednym ioctl.
- **Potrzebna zmiana w zakazanym katalogu (`windows_awb/`, NIE edytowano):** w `android-19/device/msft/talkman/camera/windows_awb/windows_awb_bridge.c:236` zmienić `.gain_cap_q8 = 256` na realny limit `WB40` (np. `4096`, lub za osobnym propem `re16.awbcap`), żeby `0x4977b8` wyliczyło fizyczne `raw+0/4/8` (`WB40`) i spójną `extended.full` (`0x4b8744`) bez saturacji `6.0x`. W `windows_lsc/original_color_math.h:30` **NIE** usuwać 5. argumentu `mode` (zweryfikowane w `v2/specs/awb-lsc-color-gamma-ltm.md` — jest czytany przez `0x48ff22`).

### Zmienione pliki (kopie w `orig/`)
- `android-19/device/msft/talkman/camera/windows_color/windows_srgb_snapshot.h` *(nowy)* — ABI v1 `struct talkman_re16_srgb_snapshot` (`112 B`).
- `android-19/device/msft/talkman/camera/windows_color/windows_srgb_pack.h` *(nowy)* — dokładny port `0x527e10`, `0x527d20`, `0x424e54`, `0x46e674`, `0x52306c`, `0x5234fc`, `0x419ce4` + `windows_srgb_full_is_coherent()`.
- `android-19/device/msft/talkman/camera/windows_color/windows_color_bridge.c` — obsługa `re16.srgb=1`, wywołanie `talkman_srgb_query`, eksport `talkman_re16_srgb_snapshot_v1()`, ochrona `state+0xcec`, log `RE16_SRGB_STATE`.
- `android-19/device/msft/talkman/camera/windows_gamma/isp_re16_ioctl.h` i `isp_ioctl_observer.c` — atomowa podmiana (lub dopisanie brakującego partnera z pary) `WB40 (0x58c, 8 B)` + `CC40 (0x5d0, 52 B)` w tym samym `VFE_NATIVE_LIST_REQUEST`, log `RE16_SRGB_IOCTL`.

### Test offline (`tests/test_re16_srgb.py`) i build
```text
PASS D65 1.0x -> Q9 (q=2): q=2 cc40=['0x2e6', '0xf9a', '0xf80']... off=['0x7fe', '0x7fa', '0x7fc'] w12=2
PASS D65 2.5x -> Q8 (q=1): q=1 cc40=['0x3a0', '0xf80', '0xf60']... off=['0x7fe', '0x7fa', '0x7fc'] w12=1
PASS D65 5.0x -> Q7 (q=0): q=0 cc40=['0x3a0', '0xf80', '0xf60']... off=['0x7fe', '0x7fa', '0x7fc'] w12=0
PASS D65 12.0x (>15.99 clamp) -> Q7 (q=0): q=0 cc40=['0x671', '0xf1d', '0xee4']... off=['0x7fe', '0x7fa', '0x7fc'] w12=0
PASS WB normal [2.117, 1.0, 1.480]: ovf=1.0000 extra_cc=1.0000 wb40=['0xbe0080', '0x10f'] cc_q=2
PASS WB overflow [40.0, 10.0, 20.0]: ovf=1.2504 extra_cc=1.2504 wb40=['0x7ff0400', '0xfff'] cc_q=2
PASS WB extreme [100.0, 10.0, 10.0] (2.6x CCM cap): ovf=3.1260 extra_cc=2.6000 wb40=['0x1990199', '0xfff'] cc_q=1
PASS coherence guard: rejects gain_cap=256 6.0x saturation, accepts coherent wb40==awb
ALL RE16 P4 #2 (re16.srgb / LUKA 13) TESTS PASSED
```
Build (`m -j12 libtalkman_windows_color libtalkman_windows_gamma`):
```text
#### build completed successfully (2 seconds) ####
00002410 T talkman_re16_srgb_snapshot_v1
```

### Scena testowa (`SCENA-TESTOWA.md`), oczekiwane logi i ryzyka
- **Sceny:** **A** (kolorowa kartka/tkanina + szara/biała kartka, A/B `re16.srgb=0` vs `1` przy `wincolor=1` i `windowsawb=2`) oraz **C** (mieszane źródła światła, sprawdzanie atomowej zmiany WB40+CC40 bez klatki rozjazdu kolorów podczas przejścia z ciepłego na zimne).
- **Oczekiwane logi:**
  - `TalkmanWindowsColor: RE16_SRGB_STATE sensor=0 session=… mode=plain-safe q=2 ovf=1.0000 extra=1.0000 wb=… wb40=… cc0=…` (lub `mode=full` po wdrożeniu poprawki `gain_cap_q8` w `windows_awb/`)
  - `TalkmanISPSrgb: RE16_SRGB_IOCTL fd=… sensor=0 … mode=plain-safe q=2 wbApp=0 ccApp=0 wb40=… cc=…`
- **Ryzyka:** w trybie `plain-safe` `CC40` dostaje `q=2` (Q9 — 4× dokładniejsze zaokrąglenie niż Clark Q7) i atomową synchronizację z `WB40`, ale pełne skalowanie highlight-recovery z `0x4b8744` uaktywni się dopiero po zmianie `.gain_cap_q8` w zakazanym `windows_awb/`. Ponieważ `CC40` jest nadpisywane w `talkman_isp_ioctl`, przy równoczesnym użyciu z legacy `winsat=1` (gdy `re16.vibrance=0`) `re16.srgb=1` używa czystego `matrix` (bez `winsat` w CCM) — rekomendowane połączenie to `re16.srgb=1` + `re16.vibrance=1`.

---

## Wdrożenie 3 (LUKA 19) · `persist.vendor.camera.talkman.re16.la40` — Aktywny moduł Live Contrast / VFE44 LA40 (`0x48f1b8` → `0x524ccc` → `0x524f58`) + naprawa `cmd_len=4→8`

**Stan:** **zrobione** (test offline Unicorn 256/256 + 64/64 bit-exact + build `m -j12` = exit 0).

**Werdykt.** Przy `persist.vendor.camera.talkman.re16.la40=1` (domyślnie `0`) `libtalkman_windows_gamma.so` przestaje być wyłącznie biernym obserwatorem LA40 i staje się działającym sterownikiem sprzętowego bloku **VFE44 `LA40`**:
1. Wykonuje dokładny łańcuch Windows `qccamcore:0x0048f1b8` (filtr pudełkowy `half=min(d_lo,d_hi,15)`) → `0x00524ccc` (redukcja 256→64 binów Q10 w `[0x300, 0xff5]`) → `0x00524f58` (24-bitowe pakowanie split `y|d` dla 64 słów DMI).
2. Naprawia błąd Clarka `cmd_len=4→8` w węzłach selekcji DMI `{0x910, 0, 4, 1}, {0x914, 4, 4, 1}` (jądro `msm_isp_util.c:988-997` odrzuca drugi rejestr przy `cmd_len=4` z `-EINVAL`).
3. W `talkman_isp_ioctl()` dopina do listy VFE pojedynczy 5-komendowy węzeł DMI (`0x910=0x112/0x113` ping-pong, `0x914=0`, `VFE_WRITE_DMI_32BIT` 64 słowa = 256 B, `0x910=0x100`, `0x914=0`, `cmd_len=268`), rejestr banku `0x63c` (`0`/`1`) oraz bit 16 (`0x00010000`) w `VFE_MODULE_CFG (0x018)` (i czysto go zeruje po wyłączeniu propa).
4. **Źródło 256-bajtowej krzywej `ContrastLUTY`:**
   - **Priorytet 1 (gotowy hook `dlsym`):** wywołuje `talkman_windows_aec_contrast_lut_v1()` z `libtalkman_windows_aec.so` (jeśli obecny) — wtedy używa wprost surowej tablicy `ContrastLUTY` z MICOPT (`0x49aca0 -> 0x4c4500`).
   - **Priorytet 2 (aktywny od razu bez edycji `windows_aec/`):** `windows_gamma_bridge.c` publikuje w `talkman_gamma_aec()` monotoniczną krzywą kontrastu napędzaną żywym `WinCore Tone Index` / `aec.index` i gainem (wygaszana do dokładnej identyczności przy wysokim ISO `>= 4x` lub ciemnej scenie `tone >= 354`).
- **Potrzebna zmiana w zakazanym katalogu (`windows_aec/`, NIE edytowano):** dodać 10-liniowy eksport `int talkman_windows_aec_contrast_lut_v1(struct talkman_re16_la40_lut *out)` kopiujący 256-bajtowe `ContrastLUTY` ze stanu MICOPT w `windows_aec/` (ABI zdefiniowane w `windows_gamma/windows_la40_pack.h`, `sizeof == 288`, `source = 1`); po jego dodaniu `re16.la40=1` automatycznie przełączy się z `src=tone` na `src=micopt`.

### Zmienione pliki (kopie w `orig/`)
- `android-19/device/msft/talkman/camera/windows_gamma/windows_la40_pack.h` *(nowy)* — dokładny port `0x48f1b8`, `0x524ccc`, `0x524f58`, generator krzywej `windows_la40_synth_tone_lut()` oraz ABI `struct talkman_re16_la40_lut`.
- `android-19/device/msft/talkman/camera/windows_gamma/windows_gamma_bridge.c` — publikacja `talkman_re16_gamma_la40_snapshot_v1()` z `talkman_gamma_aec()` gdy `re16.la40=1`.
- `android-19/device/msft/talkman/camera/windows_gamma/isp_re16_ioctl.h` i `isp_ioctl_observer.c` — naprawa `cmd_len=4→8`, dopinanie 5-komendowego węzła DMI `0x112/0x113` ping-pong + `0x63c` + bit 16 w `0x018` (w tym utrzymanie bitu 16 w `WINSRGB_SINGLE_REQUEST` i czyste wyłączenie po przełączeniu propa na `0`).

### Test offline (`tests/test_re16_la40.py`) i build
```text
PASS identity: 256/256 0x48f1b8 exact, 64/64 0x524ccc+0x524f58 exact (eff0/eff5), dmi0=00000040 dmi63=0000c040
PASS s_curve_clipped: 256/256 0x48f1b8 exact, 64/64 0x524ccc+0x524f58 exact (eff0/eff5), dmi0=00000030 dmi63=00a6bf40
PASS shadow_lift: 256/256 0x48f1b8 exact, 64/64 0x524ccc+0x524f58 exact (eff0/eff5), dmi0=0075e7d5 dmi63=00e2bf40
PASS synth tone curve: bright monotonic (mid64=56, mid192=200), high-ISO/dark=exact identity
ALL RE16 P4 #3 (re16.la40 / LUKA 19) TESTS PASSED
```
Build (`m -j12 libtalkman_windows_gamma`): `#### build completed successfully (1 seconds) ####`.

### Scena testowa (`SCENA-TESTOWA.md`), oczekiwane logi i ryzyka
- **Sceny:** **A** (scena dzienna z kontrastem cienie/światła, A/B `re16.la40=0` vs `1`) oraz **B** (ciemna scena / ISO >= 800, weryfikacja wygaszania krzywej do identyczności bez podbijania szumu w cieniach).
- **Oczekiwane logi:**
  - `TalkmanISPContrast: RE16_LA40_ACTIVE fd=… profile=0 session=… frame=… src=tone tone=… bank=0|1 fixedCmdLen=0 dmi0=… dmi31=… dmi63=…`
  - po wyłączeniu propa: `TalkmanISPContrast: RE16_LA40_DISABLED fd=…`
- **Ryzyka:** VFE44 `LA40` działa równolegle z `LTM44` — w pierwszym teście A/B sprawdzić czy łączne `re16.ltm=1` + `re16.la40=1` nie daje zbyt mocnego kontrastu w jasnych scenach (w razie potrzeby MICOPT z `windows_aec/` dostarczy dokładny `ContrastLUTY` zsynchronizowany z LTM); bit 16 w `0x018` włącza blok nieaktywny domyślnie w Clarku (`re16.la40=0` utrzymuje pełny pass-through).


---

## Wdrożenie 4 (LUKA 17) · `persist.vendor.camera.talkman.re16.ltmhw` — korekta rejestrów HW LTM44 (crop `W-1/H-1`, całkowite MN, split `IP_CW`, RGB2Y)

**Stan:** **zrobione** (przejęte po Neonie po limicie; kod Neona zweryfikowany, dopisany test Unicorn+C, build OK). Wykonawca: Claude Sonnet 5.5 (główny wątek).

**Werdykt.** Przy `re16.ltmhw=1` (domyślnie `0`) `talkman_isp_ioctl` (`windows_gamma/isp_re16_ioctl.h`) wykrywa 7-komendowy blok LTM44 Clarka (`0x978,0x980,0x98c,0x998,0x9b0,0xab0,0xab4`, 0x48 B, wszystkie offsety/długości sprawdzane) i poprawia go w kopii (pamięć wywołującego nietknięta) przez `windows_ltm_hw_patch_block()` (`windows_ltm_hw.h`):
- `H_CROP 0xab0` / `V_CROP 0xab4`: ostatni piksel/linia = `in-1` (Windows `qccamcore:0x519684` zapisuje `0xffff+W` = `W-1` w `+0x1a`; Clark pisze `W`) — patch tylko gdy dokładnie wzorzec Clarka `first=0,last=in`;
- `H/V_SCALE_MN 0x984/0x990`: `((1<<(reso+13))*in)/out` całkowite (`0x519684:0x51978e..0x519796`, `udiv 0x401484`), tylko przy downscale;
- `IP_CW 0x9a8`: `[25:16]=cw` przy aktywnym dual-VFE split (Windows `0x5267f0`: `+0x56=0` gdy `shared+0x21104==0`; źródło flagi po stronie Clarka: `state+0x3280`, wg `codex-p1/RAPORT.md` i eksport `talkman_re16_ltm_is_split_v1` z `windows_ltm_hook.c`);
- `RGB2Y_0 0x9b0 = 0x07596532` (c1=306,c2=601,c3=117 = BT.601·1024 obcięte; floaty z chromatix `0x3e991687/0x3f1645a2/0x3de978d5` = już używane w `talkman_ltm_chromatix.c`).

### Dowód
- `decomp/qccamcore8992.sys/005267f0_isp_ltm_pack.c` + **własna dezasemblacja `qccamisp8992.sys:0x00426c74..0x426e44`** (capstone, w tej sesji): `0x9b0 = c1 | c2<<10 | c3<<20` z `+0x5c/+0x5e/+0x60`; `0x9b4 = k(+0x64) | thr(+0x66)<<16`; **c4 (`+0x62`) NIE jest nigdzie zapisywany do rejestru** (więc „c4=0” z notatek Neona jest bez znaczenia; maska `0x03ff03ff` na `RGB2Y_1` jest no-opem, k/thr nie są ruszane); `0x9a0/0x9a4/0x9a8/0x9ac` z `+0x4c..+0x5a` jak w `windows_ltm_ip_cells_5267f0()`.
- `qccamcore:0x519684` (dezasm.): `[r5+0x1a]=W-1`, `[r5+8]=((1<<(reso+13))*in)/out`.

### Pliki (kopie w `orig/`)
`windows_gamma/windows_ltm_hw.h` (nowy), `windows_ltm_hook.c` (eksport `talkman_re16_ltm_is_split_v1`), `isp_re16_ioctl.h`, `isp_ioctl_observer.c`.

### Test offline i build (prawdziwe wyjście)
`PYTHONPATH=camera-re16-20261211/.pylib python3 rear-fix/neon-p4/tests/test_re16_ltmhw.py` (zapis: `tests/ltmhw.out`; Unicorn wykonuje prawdziwe `0x5267f0`, getery rozmiaru podstawione hookiem):
```text
PASS 0x5267f0 2496x1872 split=0: emu 9a0=0x9d009d 9a4=0x9d009d 9a8=0xd0 9ac=0xd000d0 9b0=0x7596532 9b4=0x800166 ...
PASS 0x5267f0 2496x1872 split=1: ... 9a8=0xd000d0 ...
PASS 0x5267f0 5344x3744 split=1 / 1920x1080 / 1440x1080 / 3840x2160 split=1 / 1280x720 / 640x480
PASS patch_block split=0 mask=0x23 hcrop=2495 vcrop=1871 ipcw=0xd0 rgb0=0x7596532
PASS patch_block split=1 mask=0x33 hcrop=2495 vcrop=1871 ipcw=0xd000d0 rgb0=0x7596532
PASS patch_block MN: h=65536==65536 v=65536==65536
PASS patch_block idempotent
ALL RE16 P4 #4 (re16.ltmhw / LUKA 17) TESTS PASSED
```
Build: `m -j12 libtalkman_windows_gamma libtalkman_windows_color` → `#### build completed successfully ####`. Testy #1–#3 ponownie zielone.

### Scena i logi
Scena **A** (SCENA-TESTOWA, A/B `re16.ltmhw=0/1` przy `re16.ltm=1`; podgląd/wideo 2496×1872 i 4K). Log: `TalkmanISPLtm: RE16_LTM_HW_PATCH fd=… split=… mask=… W×H->… crop=… mn=… ipcw=… rgb2y=…` (pierwsze kilka wystąpień).
### Ryzyka
Offset crop `W-1` oparty na analizie Windows, nie na pomiarze rejestrów Clarka na telefonie: przy zaobserwowaniu artefaktów na prawej/dolnej krawędzi wyłączyć prop. Nie weryfikowano wpływu na ISP bez telefonu. Moduły do wgrania: `libtalkman_windows_gamma.so`.

---

## Stan przekazania (aktualizacja) — **następne: pozycja 5 (LUKA 22/23, CPP ASF/WNR 6 ról tyłu + przód)**

### Ustalenia wstępne LUKA 22+23 (Sonnet 5.5) — patrz Wdrożenie 5 poniżej
- Analiza 12 donorów `libchromatix_mot_imx230_cpp_*.so` (wszystkie `ASF_CONTROL=1`, `WNR_CONTROL=1`, ten sam układ `0x884c`): pominięte role mają **inne wiersze trigger** niż okno Windows: `video_ihdr*` row0=(1.8,3.0), `snapshot_night`=(1.0,2.2), `hfr_120`=(1.0,1.2), a Windows (`re16_*_rows`) row0=(1.4,1.68). Windows ma wyjątki strumieni ASF `qccamcore:0x508fbc` dla trybów strumienia `r6=6,7,8` (zerowanie banków/skal; dezasm. w tej sesji) — brak dowodu, że dotyczą ról iHDR/HFR/night.
- **Decyzja:** `re16.cppext=1` = dane Windows (jądra, LUT, limity, profile Y/Cb/Cr, blend) **z zachowaniem wierszy trigger Clarka**; `=2` = pełne dane Windows razem z trigger. Przód: `re16.frontasf=1` = wiersze ASF Windows (front i tył mają ten sam blok `0x884c`, SHA-256 identyczny; `ov5693_cpp_preview` ma 0 B różnic → triggery Windows pasują).
- Edytowany plik: `android-19/vendor/msft/talkman/talkman_cpp_chromatix.c` (kopia w `orig/`).


---

## Wdrożenie 5 (LUKA 22 + 23) · `persist.vendor.camera.talkman.re16.cppext` (tył, 6 ról) i `persist.vendor.camera.talkman.re16.frontasf` (przód, ASF)

**Stan:** **zrobione** (test hostowy PASS + build 11 modułów CPP = exit 0). Plik: `android-19/vendor/msft/talkman/talkman_cpp_chromatix.c` (kopia w `orig/`). Wykonawca: Claude Sonnet 5.5.

**Werdykt.**
- **LUKA 22 (`re16.cppext`, domyślnie `0`)** — role `video_ihdr`, `video_ihdr_4k`, `hfr_120`, `snapshot_night`, `liveshot_video_ihdr`, `liveshot_video_ihdr_4k`: `=1` wpisuje 6 wierszy ASF (0x9a8 B) i 6 wierszy WNR (0xd8 B) Windows (jądra, LUT, limity, profile Y/Cb/Cr, blend) **zachowując 8-bajtowy trigger Clarka** każdego wiersza; `=2` zastępuje też trigger (pełna zgodność z Windows). Niezależne od `re16.cpp` (która obejmuje 6 ról zwykłych i nie zmieniła się).
  - Powód wariantu `=1`: donory mają własne punkty pracy (video_ihdr row0 = 1.8..3.0, night 1.0..2.2, hfr 1.0..1.2; Windows row0 = 1.4..1.68), a Windows obsługuje tryby iHDR/HFR przez wyjątki strumienia `qccamcore:0x508fbc` (strumienie 6/7/8; dezasm. w tej sesji, niewdrożone w Clarku). Bez pomiaru na telefonie triggery Clarka są bezpieczniejsze; `=2` do A/B.
- **LUKA 23 (`re16.frontasf`, domyślnie `0`)** — `ov5693` `preview/video/snapshot/liveshot`: wpisuje 6 wierszy ASF Windows (trigger Windows — blok frontu ma ten sam SHA-256 co tył; `preview` ma 0/6 różnych wierszy ASF vs Windows, `video/snapshot/liveshot` 6/6). `re16.frontcpp` (WNR) bez zmian; każdy prop działa osobno.

**Test:** `python3 camera-re16-20261211/rear-fix/neon-p4/tests/test_re16_cppext.py` (kompiluje prawdziwy plik C na hoście ze stubami propów, `.incbin` prawdziwych donorów Clarka `0x3004/0x884c`, porównuje bajty):
```text
PASS video_ihdr: props=none -> block unchanged (default 0)
PASS video_ihdr: cppext=1 -> Windows rows (Clark triggers), rest of block intact | LOG TalkmanCPP: TALKMAN_CPP_PROFILE video_ihdr re16Asf=1 re16Wnr=1 cppext=1 trigger=clark
PASS video_ihdr: cppext=2 -> Windows rows (Windows triggers) ... cppext=2 trigger=windows
PASS video_ihdr: props={re16.cpp: 1} -> block unchanged (default 0)
 ... (to samo dla video_ihdr_4k, hfr_120, snapshot_night, liveshot_video_ihdr, liveshot_video_ihdr_4k)
PASS video (core role): cppext=1 ignored
PASS video: re16.cpp=1 still full Windows (regression) | ... re16Asf=1 re16Wnr=1 trigger=aec_gain
PASS front preview: frontasf=1 -> ASF rows = Windows (donor rows differing: 0/6) | ... ov5693/preview re16Asf=1 re16Wnr=0
PASS front video|snapshot|liveshot: frontasf=1 -> ASF rows = Windows (donor rows differing: 6/6)
PASS front *: frontcpp=1 -> WNR only (regression); both -> ASF+WNR Windows
ALL RE16 P4 #5 (re16.cppext + re16.frontasf / LUKA 22+23) TESTS PASSED
```
Build: `m -j12 libchromatix_mot_imx230_cpp_{video,video_ihdr,video_ihdr_4k,hfr_120,snapshot_night,liveshot_video_ihdr,liveshot_video_ihdr_4k} libchromatix_ov5693_cpp_{preview,video,snapshot,liveshot}` -> `#### build completed successfully ####`.

**Scena i logi.** Tył `=1/2`: wideo iHDR/4K iHDR, HFR 120, zdjęcie nocne (SCENA-TESTOWA: scena słabe światło + scena z ruchem), A/B `cppext=0/1/2`; log `TalkmanCPP: TALKMAN_CPP_PROFILE <rola> re16Asf=1 re16Wnr=1 cppext=N trigger=clark|windows`. Przód: selfie wideo i zdjęcie natywne, `frontasf=0/1`; log `TalkmanCPP: TALKMAN_CPP_PROFILE ov5693/<rola> re16Asf=1 re16Wnr=<0|1>`.
**Ryzyka.** (1) Brak pomiaru na telefonie; WNR Y-blend Windows w iHDR może dać inną miękkość — wycofanie: prop `0`. (2) Wyjątki strumienia `0x508fbc` nie są odtworzone. (3) Zmiana dotyczy tylko danych chromatix. **Moduły do wgrania:** `libchromatix_mot_imx230_cpp_{video_ihdr,video_ihdr_4k,hfr_120,snapshot_night,liveshot_video_ihdr,liveshot_video_ihdr_4k}.so`, `libchromatix_ov5693_cpp_{video,snapshot,liveshot}.so` (`preview` bez zmian bajtowych; przebudowany dla spójności logu).

---


## Podsumowanie końcowe (stan po przejęciu przez Sonnet 5.5)

| Luka | Stan | Prop (domyślnie 0) | Test (wynik) |
|---|---|---|---|
| 14 YBoost/Vibrance | zrobione (Neon) | `re16.vibrance` | `test_re16_vibrance.py` PASS (ponownie uruchomiony) |
| 13 CCM/sRGB | zrobione (Neon) | `re16.srgb` | `test_re16_srgb.py` PASS (ponownie uruchomiony) |
| 19 LA40 | zrobione (Neon) | `re16.la40` | `test_re16_la40.py` PASS (ponownie uruchomiony) |
| 17 HW LTM | zrobione (Sonnet) | `re16.ltmhw` | `test_re16_ltmhw.py` PASS |
| 22 CPP 6 ról tyłu | zrobione (Sonnet) | `re16.cppext` (1=triggery Clarka, 2=Windows) | `test_re16_cppext.py` PASS |
| 23 CPP przód ASF | zrobione (Sonnet) | `re16.frontasf` | `test_re16_cppext.py` PASS |
| 28 DNG (NoiseProfile/BlackLevel/AsShotNeutral/przód) | **niewykonane** | — | brak |

Uruchamianie testów: `cd $WORK && PYTHONPATH=camera-re16-20261211/.pylib python3 camera-re16-20261211/rear-fix/neon-p4/tests/test_re16_<nazwa>.py` (w tej sesji doinstalowano `capstone` do `.pylib` na potrzeby dezasemblacji).

**Dlaczego LUKA 28 nie została zrobiona:** `NoiseProfile` wymaga odwzorowania wyjścia `0x449cdc` (P1/P2, int64, jednostki nieznane) na parametry DNG (S,O per kanał) wg `Icaros:0x1019d1a8` — brak tej dekompilacji w repo; pakiet ARC nie zawiera temperatury sensora (pola `[12]/[13]` to tylko gainy Q8); dynamiczny `BlackLevel` (`0x44a4fc`) i `AsShotNeutral` z żywego AWB wymagają nowego pola w protokole pakietu (zmiana HAL, dozwolone? `QCamera2/HAL3/` jest zabronione). Następny wykonawca: najpierw zdekompilować `Icaros:0x1019d1a8/0x100e2384/0x100e259c/0x100e294c`, potem dodać pola do `talkman_arc_protocol.h` (wymaga zmiany w `QCamera2/HAL3/` — uzgodnić z właścicielem Codexa).

**Zmiany wymagane w zabronionych katalogach (NIE edytowano):**
1. `windows_aec/`: eksport `int talkman_windows_aec_contrast_lut_v1(struct talkman_re16_la40_lut *out)` (LA40 z MICOPT, opis w Wdrożeniu 3) oraz `talkman_windows_aec_tone_sample_v1` (LUKA 18, `re16.toneidx`).
2. `windows_awb/`: `.gain_cap_q8` > 256 (Wdrożenie 2) aby `re16.srgb` przeszedł z `plain-safe` na `full`.

**Pliki zmienione w tej sesji przez Sonneta:** `android-19/vendor/msft/talkman/talkman_cpp_chromatix.c` (kopia w `orig/`), `windows_gamma/*` (LTM HW — kopie `windows_ltm_hook.c`, `isp_ioctl_observer.c` w `orig/` pochodzą z poprzedniego wykonawcy), nowe testy `tests/test_re16_ltmhw.py`, `tests/test_re16_cppext.py`.

**Pełna lista modułów do wgrania (wszystkie nowe funkcje domyślnie wyłączone):** `libtalkman_windows_gamma.so`, `libtalkman_windows_color.so`, `libchromatix_mot_imx230_cpp_{video,video_ihdr,video_ihdr_4k,hfr_120,snapshot_night,liveshot_video_ihdr,liveshot_video_ihdr_4k}.so`, `libchromatix_ov5693_cpp_{preview,video,snapshot,liveshot}.so`. Brak flashowania/adb/commitów w tej sesji.

**Zalecana kolejność testu na telefonie:** `re16.vibrance=1` + `re16.srgb=1` (razem), potem `re16.la40=1`, `re16.ltmhw=1` (wymaga `re16.ltm=1`), na końcu CPP `re16.cppext=1`/`2` i `re16.frontasf=1`; każdy prop wycofywalny samym ustawieniem `0` (restart HAL kamery).
