# Specyfikacja v2 — AEC, model szumu CMCD (`0x449cdc`), `0x49aca0` i Tone Index (`0x64054c`)

## 1. AEC: filtr `gain_stats`, 10-klatkowy watchdog i `Run3A` glue
- **Przesłanka v1 #5 o „odrzucaniu klatek przy SensorDG > 1x” — SKORYGOWANA (STRONG):** W naszym ROM-ie sensor DG jest przypięty na 1x (`digital_q8 == 256`), więc rzeczywistą przyczyną głodzenia AEC (`WIN_GAIN_STATS status=unsettled`) był filtr 3 kolejnych identycznych klatek w `windows_aec/gain_stats.h:38-47`, gdy program ISP jest kolejkowywany co klatkę.
- **10-klatkowy watchdog Windows `qccamcore:0x00539028` — POTWIERDZONY (PROVEN):**
  ```asm
  5392d8: ldrb.w r3, [r4, #0x145]   ; aStats->LastExposurePending
  5392dc: cmp    r3, #0x1
  5392de: bne    0x539300
  5392e0: ldr.w  r3, [r5, #0x314]   ; m_framePendingCounter++
  5392e4: adds   r3, r3, #0x1
  5392e6: str.w  r3, [r5, #0x314]
  5392ea: cmp    r3, #0xa           ; > 10 -> wymuś FALSE i wyzeruj licznik!
  5392ec: bls    0x539304
  ```
  - W aktualnym drzewie (`p0-aec` zintegrowane): `windows_aec/gain_stats.h:21-43` implementuje `talkman_gain_stats_watchdog` (opt-in `persist.camera.talkman.wingainstatswd=1`), zweryfikowany bit-exact w [test_v2_aec_noise_gamma.py](../tests/test_v2_aec_noise_gamma.py) `[2D]`.
- **`Run3A` glue `0x452100` i `0x48ee84` — CZĘŚCIOWO POTWIERDZONE (PROVEN):**
  - `0x48ee84` zweryfikowane w Unicorn `[2A]` (ISP DG wypełnia limit `cap`, nadmiar do Sensor DG; dla `flash==2` cały DG idzie do Sensor DG; zapisuje też `CResults+0x1918 = aperture` i `CResults+0x1950 = aec_out[0x10]`).
  - Poprawki glue w `windows_aec/original_aec_engine.h` (8 liczników, `cap` dla trybów VF `{0,1,3}` z `s+0x3a0`, brak zerowania `d+0xb4`) już zintegrowane przez `p0-aec` (niezależna weryfikacja `p0-aec`: 0 różnic wyjściowych w 36 przebiegach zamkniętej pętli).
- **Wycofane twierdzenia v1 #6 (PROVEN):**
  - **`0x0049aca0` NIE jest detektorem migotania (flicker):** Disassembly `0x49acc4..0x49acd8` inicjalizuje 256-elementową identycznościową LUT (`0..255`) i 256× `u16` gain `0x100`, po czym woła `0x49ad68` i `0x4c4500` — to krok krzywej tonalnej MICOPT.
  - **`0x004929b4`:** Kopiuje 18 słów statystyk stref do `param_1+0x9cc..0xa10` — brak konsumenta w ścieżce AEC.

## 2. Model szumu `qccamcore:0x00449cdc` (`CDCC.IQ.CMCD iNoiseCharacterization`) — **PROVEN**
W v1 funkcja `0x449cdc` została błędnie nazwana `spatial_pedestal_apply.c` (co myliło recenzenta `p0-aec`), ale jednocześnie nie wykazano łańcucha dowodowego do DCC `0006/06`. W v2 zamykamy ten dowód **w 100% z disassembly**:
1. **`0x004662c2`:** `add.w r0, r4, #0x478 ; bl 0x4618b8` — konstruktor obiektu `CDCC.IQ.CMCD` (DCC `0006/06`) jest osadzony pod offsetem **`+0x478`** struktury nadrzędnej CDCC.
2. **`0x00461aec` (`0x4620a6..0x46220e`)** oraz `0x0046237c` (`0x462a0c..0x462c00`) serializują pola CMCD z jawnymi nazwami stringów:
   - `cmcd + 0x6c` (`cdcc + 0x4e4`): `"iNoiseCharacterization.NumberOfTemperatures"` (`u8`)
   - `cmcd + 0x70` (`cdcc + 0x4e8`): `"iNoiseCharacterization.Temperatures"` (`int8*`)
   - `cmcd + 0x74` (`cdcc + 0x4ec`): `"iNoiseCharacterization.iNoiseModels[%d].A"` (2× `i32`: `a1, a0`) i `.B` (3× `i32`: `b2, b1, b0`) — łącznie 20 B/wpis!
   - `cmcd + 0x78` (`cdcc + 0x4f0`): `"iNoiseCharacterization.iNoiseModelsPedestalRemoved[%d].A/.B"` (20 B/wpis).
3. **`0x00459b0c` (`cmcd_blc_and_noise_pack`)** wywołuje OBA niezależne modele z CMCD:
   - `0x459b96: bl 0x44a4fc` → 4-kanałowy BLC/pedestal `[r5, #0x18..#0x1e]` (fallback `0x3f = 63`);
   - `0x459bda: bl 0x449cdc` → model szumu `(A, B)` z temperaturą sensora (`+0x1cc1`) i całkowitym gainem `(ag*dg)>>8` do `[r5, #0x20/+0x24]`.
4. **`0x0047d3c0`** przekazuje wyjście `(A, B)` z `0x449cdc` bezpośrednio do `0x00449c64` (obliczenie `sqrt((A+B)>>15)` = sigma szumu dla VST/WNR).
5. Emulacja Unicorn `[2C]` potwierdza bit-exact oba wzory (`A = ((a1*G)>>4)+a0`, `B = (((b2*G)>>10)*G>>7)+((b1*G)>>7)+b0`) oraz interpolację temperaturową dla `param_4=0` i `1`. Nasz `QCamera2/HAL3/talkman_noise_model.h` nadal używa empirycznego dopasowania dla jednego egzemplarza zamiast wywołania `0x449cdc` na DCC `0006/06`.

## 3. Tone Index `qccamcore:0x0064054c` / `0x00648778` (Twierdzenie v1 #9 — **SKORYGOWANE**)
- **POTWIERDZONE (nadal nienaprawione w drzewie):**
  1. `windows_gamma/windows_tone_index.c:19` szuka przez `dlsym("talkman_windows_aec_tone_sample_v1")` symbolu, którego `windows_aec/aec_live.c` nie eksportuje — `wingammaauto` i `winltmalgo` zawsze spadają do indeksu Clarka.
  2. `windows_aec/original_tone_shadow.h:64` wpisuje na sztywno `((uint8_t*)s->qc)[TONE_TARGET] = 50` zamiast `*(uint8_t*)(chromatix + 0xc07c)` (`0x648778:34`), a ponadto działa tylko pod `tone_diag_enabled()`.
- **WYCOFANE jako twierdzenie o binariach Windows (PROVEN w `[3D]`):**
  - `0x0064054c` (`aec_process_calculate_lux_index`) w **żadnym miejscu** nie liczy `norm_prod` ani nie rozszerza tabeli powyżej wiersza 393! Emulacja Unicorn `[3D]` dla `avg_luma = {0, 25, 50, 100}` dowodzi bit-exact, że `0.012837225f` (`log10(1.03)`) służy wyłącznie do wzoru `max(0.0f, (float)exp_idx + log10f(def_target / max(1.0f, avg_luma)) / 0.012837225f)`. Formuła rozszerzenia `>393` z v1 (i `p1/pending-windows_aec.patch`) jest syntetyczną ekstrapolacją (a test v1 `test_ltm_gamma_tone.py:63-81` był czystym Pythonem bez Unicorn).
