# Specyfikacja v2 — AWB ABI, LSC Lux, Kolor (`0x48fef8`/CC40/Skin Vibrance), Gamma i LTM

## 1. AWB ABI (`qccamcore:0x004977b8`) — Twierdzenie v1 #7 (**SKORYGOWANE**)
- **Co potwierdzono (PROVEN w `[3B]`):**
  - `exposure[1]` nigdy nie jest czytane.
  - `controls[0] == 1` wyłącza filtr czasowy IIR (`0x4b99d8` arg5 = `controls[0] == 0`), pomija kopię `adapter+0xc8 = adapter+0xb8` i otwiera gałąź flash (dodatkowo bramkowaną przez `input+0x12c..0x138`).
  - `controls[1] == 0` (lub `5`) aktywuje pomijanie 20/21 klatek (`adapter+0x78 = 1`) gdy `run_count >= 8`, `total > 4` i `input+0x13c == 0`.
  - `0x00496768` inicjalizuje 116-bajtową lokalną strukturę wyjścia AWB (`+0x40 = 300.0f`), nie ustawia trybu (błędna nazwa w v1).
- **Korekta v1 (PROVEN w `[3B]`):** Gdy `exposure[0] <= 0`, `0x4977b8` **najpierw** sprawdza przysłonę z DCC pod `adapter+0x364` (`adapter+0x368 >= 1`), zwracając **`1.90f`** (tył) i **`2.40f`** (przód)! Domyślne `2.20f` jest używane wyłącznie przy braku DCC. Rekomendacja v1, by wpisać na sztywno `{190, 0}`, zepsułaby kamerę przednią (f/2.4). Właściwa wartość to `{0, 0}`.
- **Stan drzewa (2026-12-12):** `windows_awb/original_awb_engine.h:70` i `windows_awb_bridge.c:232` mają już zintegrowaną łatę P1 (`exposure={0,0}`, `controls={0,1,0,0}`), **ALE `windows_aec/aec_live.c:227` nadal wpisuje na sztywno `.preview_control = 1`**, przez co instancja AWB wewnątrz `windows_aec` nadal działa bez IIR i z pomijaniem 20/21 klatek! Tryb 5 i face ROI w samodzielnym AWB również pozostają otwarte.

## 2. LSC: łańcuch `LuxLevelFloat` z AWB do `0x004d5420` — Twierdzenie v1 #12 (**POTWIERDZONE, PROVEN**)
Pełny łańcuch pochodzenia `lux` zweryfikowany zarówno disassembly, jak i end-to-end w Unicorn (`[3A]`, `[3C]`):
1. `0x4b9570` zapisuje `lux` do `auStack_a0 + 0x40`.
2. `0x499524` (`0x4995aa: ldr r3,[r1,#0x40]; str r3,[r0,#0x50]`) kopiuje go do `adapter + 0x50` = **`original_output + 72`** (`+0x48`).
3. `0x48efa4` (`0x48f04a: ldr r3,[r7,#0x48]; str.w r3,[r0,#0x718]`) kopiuje go do `CResults + 0x718`.
4. `0x49f978` (`0x49f986: ldr.w r4,[r2,#0x710]`, dla `r2 = CResults + 8`) odczytuje `CResults + 0x718` i zwraca wskaźnik do `0x458f10` → **`0x004d5420(s0 = lux)`**.
- Emulacja `0x004d6f88` (`[3C]`) potwierdza różnicę **19 pp** (51% z priorytetu 1 lux=10 vs 70% z fallbacku gain=2x).
- **Stan drzewa:** Łata P1 (`LSC_ORIGINAL_CCT_LUX_MAGIC`, `lsc_isp_bridge.c`, `full_wb_worker.c`) jest już w drzewie; nadal otwarte: ścieżka non-original AWB (`LSC_MAGIC`) i argumenty `arg4/arg5/arg7 = 0` (`0x4d697c` histereza i `0x4d579c` IIR).

## 3. Kolor: 5-argumentowe `0x0048fef8`, CC40 `0x005234fc` i Skin Vibrance `Icaros:0x1013bd28` — Twierdzenie v1 #11 (**SKORYGOWANE**)
- **KRYTYCZNE WYCOFANIE Z v1 (PROVEN w `[4A]`):** Twierdzenie v1, że `qccamcore:0x0048fef8` ma tylko 4 argumenty, a 5. argument `mode` w `windows_lsc/original_color_math.h:30` jest nieużywany, to **artefakt dekompilatora Ghidry**! Disassembly `0x48ff22..0x48ff50`:
  ```asm
  48ff22: ldr  r2, [sp, #0x78]   ; 5. argument ze stosu: uint32_t *mode!
  48ff2a: ldr  r3, [r2, #0x4]    ; mode[1]
  48ff30: cmp  r3, #0x4          ; STILL?
  48ff34: cmp  r3, #0x2          ; STILL?
  48ff3c: movs r5, #0x1          ; is_still = (mode[1]==2 || mode[1]==4)
  48ff50: str  r5, [sp, #0x8]    ; przekazane do 0x48ffc4 (progi desaturacji STILL +0x5c vs VF +0x68!)
  48ff7a: str  r5, [sp, #0x2c]   ; przekazane do 0x4b767c!
  ```
  Emulacja Unicorn `[4A]` potwierdza `r5 = 1` dla `mode[1] ∈ {2, 4}` i `r5 = 0` dla `{0, 1, 5}`. **NIE wolno usuwać 5. argumentu `mode`!**
- **POTWIERDZONE (PROVEN w `[4A]` i `[4B]`):**
  - Pełny łańcuch VFE CC40 (`0x46e674 -> 0x52306c -> 0x5234fc`): dynamiczne `q_code = 2/1/0` (Q9/Q8/Q7), clamp `15.99f`, limit overflow WB `2.6f`, permutacja RGB→GBR `{4,5,3,7,8,6,1,2,0}` i negacja offsetów `[G,B,R]` — bit-exact w Unicorn `[4A]`. W drzewie `windows_color_bridge.c:196-199` przy `winsrgb=1` tylko loguje `extended.full` i nadal wysyła `extended.plain` w Q7.
  - `Icaros.dll:0x1013bd28` (**prawdziwa emulacja Unicorn `[4B]`**, zastępująca Python-stuba z v1): w II ćwiartce YCbCr (`u <= 0, v >= 0`) mnoży przyrost promienia z int32 LUT (`+0x134`) przez `0.2f` (`110°–145°`), `0.8f` (`105°–110°`, `145°–150°`) i `1.0f` poza zakresem skóry. Nasze `windows_saturation.h` używa tabeli `iYBoost*SatTable` z wagami BT.601 w liniowym CCM (bez maski skóry); łata P1 w `windows_color_bridge.c` naprawiła już ucinanie `(ag*dg)>>8` i wyciek do `colorCorrectionTransform` (`state+0xcec`), ale nie wdrożyła jeszcze YCbCr vibrance ani pełnego CC40+WB40.

## 4. Gamma (`0x0048bba8` + `0x004b6a30`) — Twierdzenie v1 #8 (**POTWIERDZONE Z NIUANSEM**)
- Emulacja Unicorn `[2B]` dowodzi bit-exact: gdy `descriptor+0x0c == 0` i `ev >= 0.0f`, `0x48bba8` zapisuje `-powf(2.0f, ev)` (`-1.0f` dla `ev=0`, `-2.0f` dla `ev=+1`) do `adapter+8` i podaje w `s0` do `0x4b6a30`.
- **Niuans pominięty w v1 (PROVEN w `[2B]`):** `0x004b6a30` (`0x4b6a62..0x4b6a6a: vcmpe.f32 s16, #1.0; ble return`) wraca natychmiast dla każdego `scale <= 1.0f`. Dlatego dla **`ev == 0.0f`** oraz **`ev < 0.0f`** tablica LUT jest **identyczna** niezależnie od `descriptor+0x0c`! Błąd psuł wyłącznie cyfrowe rozjaśnianie dla **`ev > 0.0f`**. W drzewie `original_gamma_engine.h:43` ma już `e->descriptor[0x0c] = 1` (z P1), choć runtime nadal wymaga `ev == 0`.

## 5. LTM (`0x526014`, `0x5265c0`, `0x5267f0`, `libmmcamera_isp_ltm44.so:0x3524`) — Twierdzenie v1 #10 (**POTWIERDZONE + KOREKTA MAPY DMI**)
- **5-polowy blend (`0x526014`) i timeout 250 ms:** Potwierdzone; łata P1 w `windows_ltm_algo.h` i `windows_ltm_hook.c` jest w drzewie (5 pól + timeout 5 s).
- **Weryfikacja `libmmcamera_isp_ltm44.so:write_lut_to_dmi` (`0x3524..0x35ca`, PROVEN z disassembly):**
  - `state + 0x050` (`0x100` B) → DMI `0x20/0x21` (MC)
  - `state + 0x150` (`0x100` B) → DMI `0x22/0x23` (MS)
  - **`state + 0x350` (`0x100` B) → DMI `0x24/0x25` (SC)**
  - **`state + 0x250` (`0x100` B) → DMI `0x26/0x27` (SS)**
  - **`state + 0x450` (`0x100` B = 64 dw) → DMI `0x28/0x29` (WEIGHT!)**
  - **`state + 0x550` (`0x048` B = 18 dw) → DMI `0x2a/0x2b` (MASK!)**
  Potwierdza to realną zamianę `SC`/`SS` wykrytą w P1 (`+0x350` vs `+0x250`), a jednocześnie koryguje komentarz w `item10` dotyczący `+0x450`/`+0x550` (`+0x450` ma 256 B = WEIGHT, `+0x550` ma 72 B = 18 dw MASK).
- **Nadal otwarte:** `windows_ltm_hook.c` podmienia tylko 3/6 banków (brak MS, WT, 18-dw MASK i rejestrów HW z `0x5267f0`); `windows_base_gamma.h:24-31` nadal ma sztywne progi `118/157/354/394` i ignoruje `+0x4204`; brak live LA40 (`0x524ccc`/`0x524f58`).
