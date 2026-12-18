# Specyfikacja v2 — Postura AF (akcelerometr ESP) i Tap-to-Focus / zamrożenie w DCC 12

## Część A — Nadawca akcelerometru dla postury AF (Luka b)

### 1. Pełny łańcuch Windows (`qccamcore8992.sys`, baza `0x400000`) — **STRONG / PROVEN**
Dane akcelerometru **nie** przychodzą z `LumiaDeviceMFT.dll` ani przez `KSPROPERTY` w `qccamavs8992.sys`. `qccamcore8992.sys` odpytuje bezpośrednio sterownik jądra **ESP** przez `CameraESPDriverInterface`:
1. **`0x0043da30` (`CameraESPDriverInterface::Open`)** wywołane z `0x00537ec8` otwiera uchwyt do sterownika ESP.
2. **`0x0053c078` (`NokiaElfsPlugIn::RunNokiaComponents`)** wywołuje `0x0043db04(handle, 0x22241c, &temp_0p1K, 4, &resp, 0x24)` (IOCTL **`0x22241c`**, odpowiedź 36 B: `+0x00 u32 accel_valid`, `+0x04..+0x0c float AccX/Y/Z [g]`, `+0x10 u32 gyro_valid`, `+0x14..+0x1c float GyroX/Y/Z`, `+0x20 u32 thermal`) i kopiuje 1:1 bez negacji ani zamiany osi do `aStats+0x17c..+0x198`. Loguje `(int)(val * 100.0)` (`"NokiaElfsPlugin: AccX = %11d, AccY = %11d, AccZ = %11d"`).
3. **`0x00452100` (`CNips3A::Run3A`, `0x452146..0x4521a6`)**: kopiuje `aStats+0x17c..0x1a8` → `CSettings+0x358..0x384` bez modyfikacji.
4. **`0x0048d610` (`CSettings::GetAFInputData`, `0x48d65c..0x48d6b8`)**: kopiuje `CSettings+0x358..0x384` → `CSettings+0x110..0x13c` (= `AFSettings+0x54..0x80`).
5. **`0x0048b500` (`CNips3AAdapterAF::RunAF`, `0x48b520..0x48b54a`, `0x48b674..0x48b690`)**: kopiuje `AFSettings+0x54..0x70` na stos `[sp+#0xa8..#0xc4]` i przekazuje do `0x004b5bc4` → **`0x004e6348` (`nips_af_posture_update`)**.
6. **`0x004e6348` (`0x4e63ea..0x4e6418`, PROVEN w [test_v2_af_posture_pdaf.py](../tests/test_v2_af_posture_pdaf.py)):**
   ```asm
   4e63ea: ldr r3, [r4, #0x8]      ; span = (1300 - 1190) = 110 DAC
   4e63f4: vmul.f32 s0, s0, s1     ; span * clamp(meanZ, -1.0, +1.0)
   4e63f8: vcvt.s32.f32 s0, s0     ; trunc toward 0
   4e6400: rsbs r2, r3, #0         ; neg_shift = -trunc(...) -> [r4, #0x18]
   4e6406: subs r1, r3, r2         ; adjusted = ref + trunc(span * clamp(meanZ))
   ```
   Dla obiektywu tylnego skierowanego **w górę** (ekran w dół) VCM wymaga +110 DAC (`1190 -> 1300`), więc `AccZ` musi wynosić **`+1.0f`** (konwencja Windows `Accelerometer` G-force, przeciwna do Android `TYPE_ACCELEROMETER` `-9.80665 m/s²`).

### 2. Stan Androida i wykryty nowy błąd w `original_af_worker.c`
- **Znak Z w `windows_af/af_posture.h:60-62`:** **NAPRAWIONE** (P0 patch w drzewie: `xyz[0..2] = 0.0f - x/y/z`, zweryfikowane bit-exact przeciw `0x4e6348` w `[1A]`).
- **Nowy błąd (`windows_af/original_af_worker.c:183-193, 243`, STRONG):** Linie `192–193` zapisują `q->motion` do `AFSettings+0x54` (`CSettings+0x110`), ale wywołanie `0x48d610` w linii `243` natychmiast nadpisuje `CSettings+0x110` wartościami z `CSettings+0x358..0x384`! Jeśli zewnętrzny klient przekaże `TALKMAN_AF_ACCEL_VALID`, gałąź `live_accel` (`:183`) zeruje `CSettings+0x358`, przez co zewnętrzny akcelerometr z `q->motion` jest tracony. Naprawa: zapisać `q->motion` do `CSettings+0x358` przez `af_posture_write_settings()`.
- **Otwarte pytanie (HYPOTHESIS):** Binarny sterownik ESP obsługujący IOCTL `0x22241c` nie jest obecny w `local-resources/extracted/` — brak bezpośredniego zrzutu jego transformacji osi IMU, choć algebra `0x4e6348` jednoznacznie dowodzi, że jego wyjście Z ma konwencję Windows (`+1g` = obiektyw w górę).

---

## Część B — Przepływ Tap-to-Focus / Touch AF w Windows vs zamrożenie w DCC 12 (Luka c)

### 1. Architektura Windows — aktualizacje IN-PLACE bez rozbiórki adaptera (**STRONG**)
Windows **nigdy** nie niszczy i nie tworzy od nowa adaptera NIPS AF przy zmianie ROI, dotknięciu ani powrocie do CAF:
- **Ustawienie / wyczyszczenie ROI (`0x5393f8:127 -> 0x53b52c ConfigROI -> 0x48cbd0 SetAFROICoordinates`):**
  ```asm
  48cbd8: ldrb.w r4, [r0, #0x1e1]  ; jeśli user touch ROI aktywne...
  48cbde: cbz    r4, 0x48cbe8
  48cbe0: cbz    r3, 0x48cbea      ; ...ignoruj NIPA face ROI (r3 == 1)!
  ...
  48cc44: strb.w r5, [r0, #0xec]   ; AFSettings+0x30 = 1 (enable) lub 0 (clear)
  ```
- **Dotknięcie ROI w trakcie CAF (`0x48b500 -> 0x4b5bc4 -> 0x4e53bc`):** `0x4e53bc` wykrywa zmianę ROI (`off <-> on`) i ustawia `sm+0x30 = 10` (natychmiastowe wyszukanie ostrości na nowym ROI), a `0x48b9d8 -> 0x4f62c0 -> 0x4b5434` przelicza okno BF wokół ROI w granicach viewportu.
- **Start / stop / reset ostrości (`0x53df2c OnStartHalfShutter`, `0x53e08c OnStopHalfShutter`, `0x53e0f8 OnResetFocus`):**
  - W trybie CAF (`GetAFMode() == 1`): wywołuje **`0x00442fa8` (`CNips3AAPI::TriggerCAF`)** — zeruje liczniki `sm+0x4c/50/44/48`, ustawia `sm+0x30 = 10`, `ctrl+0x30 = 10` i woła `0x4b66d0` **in-place, pozostając w CAF**.
  - W trybie SAF (`GetAFMode() == 0`): wywołuje `0x442ee0 SetNIPS3AMode(1 = HalfPress)` (`0x452d70`), a po `Nips3AState == 4` (`0x53c078:504-530`) lub w `OnStopHalfShutter` (`0x53e08c`) wraca do `SetNIPS3AMode(0=VF / 5=Video)` bez restartu adaptera. `OnResetFocus` (`0x53e0f8`) ustawia `sm+0x30 = 0` i pozycję domyślną z `0x4e6450`.

### 2. Dlaczego Tap-to-Focus w Androidzie zamraża Windows AF w trybie DCC 12 (`2496×1872`)
Sekwencja w `AparatLumia` (`Preview.java:713,733,761,794,7070,7107,7142`) wysyła kolejno w kilku ms: `type=11` (`CANCEL`) → `type=13` (`AF_REGIONS`) → `type=9` (`AF_MODE=AUTO`) → `type=6` (`AF_TRIGGER_START`), a po 3 s `type=11` + `type=9` (`CONTINUOUS_PICTURE`) bez `clearFocusAreas()`. W `windows_af/af_live_bridge.c` powoduje to **4 nakładające się błędy**:

1. **Błąd 1 — Permanentny deadlock w `s->phase == 2` (STRONG):**
   - `type=11/13/9` (`af_live_bridge.c:349-351,381-384`) wywołuje `restore()` (`:221-227`): niszczy socket workera, ustawia `s->phase = 2`, kopiuje `s->backup -> obj+0x3c18`, wpisuje `gen = sof`, emituje `config_output(s)` **i przepuszcza wywołanie do `original()` (`:422`)**, które nadpisuje `obj+0x3c18`!
   - W `talkman_af_process_live` (`:462-465`): `s->phase == 2` **nie ma ŻADNEGO watchdoga/timeoutu** (watchdog SOF z `:447` dotyczy tylko `phase == 1`, a 90-klatkowy timeout z `:484` jest nieosiągalny w `phase == 2`), a w dodatku `:464` wysyła **`config_output(s)` w KAŻDEJ klatce** bez throttlingu, uniemożliwiając dopasowanie `bf->config_id == get32(obj, 0x3c18)`. Dopóki `phase == 2`, warunek `!s->phase` (`:459`) na stałe blokuje restart CAF.
2. **Błąd 2 — Wyścig `11→13→9→6` i uszkodzenie `s->backup` w DCC 12 (STRONG):**
   - `begin()` (`:290`: `if (!s->phase || s->phase == 2) memcpy(s->backup, obj+0x3c18, 0xf8)`) nadpisuje `s->backup` już zmodyfikowaną strukturą `obj+0x3c18` po `restore()`/`original()`.
   - Zmiana trybu odczytu `type=3` (`:425-436`) odświeża `s->backup` tylko gdy `s->native_modes && (s->phase == 1 || s->phase == 3)`. Gdy przełączenie na DCC 12 (`2496×1872`) nastąpi w `phase == 0/2`, `s->backup` zachowuje geometrię `4992×3744`, odrzucaną przez ISP44 przy kolejnym `restore()` → natychmiastowy deadlock `phase == 2`.
3. **Błąd 3 — Połowowa rozdzielczość DCC 12 (`2496×1872`) i rygoryzm `af_geometry` (STRONG / HYPOTHESIS):**
   - `QCamera3CropRegionMapper::toSensor` (`QCamera3CropRegionMapper.cpp:184-197`) przycina filary `176 px` z pełnej matrycy `5344×3744` na `2496×1872`; tapnięcia przy krawędziach mogą oblać `af_region_inside` (`s->roi_ok = 0`).
   - `af_geometry_make` (`af_geometry.h:18-26`) odrzuca minimalny ujemny ułamek (`left < 0` → `-3`) lub `x < 20`, a `af_geometry_accept` (`:28-37`) wymaga dokładnie `bf->count[c][i] == g->pixels/4` na każdej komórce. Po 90 klatkach `WAIT_ORIGINAL_WINDOW` (`:484`) woła `restore()` → deadlock `phase == 2`.
4. **Błąd 4 — Zbędna rozbiórka adaptera + brak syntezy `AF_TRIGGER_ID` (STRONG / HYPOTHESIS):**
   - W przeciwieństwie do Windows (`0x48cbd0` + `0x442fa8` in-place), mostek niszczy socket i wchodzi w 2-sekundowy `caf_hold` (`:222`).
   - Do weryfikacji w logcat: `QCamera3HWI.cpp:7045-7046` wymaga istnienia `ANDROID_CONTROL_AF_TRIGGER_ID` obok `ANDROID_CONTROL_AF_TRIGGER` (w przeciwieństwie do `AE_PRECAPTURE_TRIGGER` z `:7018-7042`, który ma już syntezę ID).
