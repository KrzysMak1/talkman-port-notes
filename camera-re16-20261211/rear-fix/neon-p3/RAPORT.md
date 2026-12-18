# RE16 P3 (`neon-p3`) · raport z audytu i wdrożeń (Lumia 950, LineageOS 19.1)

Data: 2026-12-12. Praca **offline** (bez ADB, bez flashowania, bez commitów; bez zmian w `work/publish-prep/` i `camera-re16-20261211/rear-fix/deploy-*/`).  
Limit 5h Codexa w momencie startu wynosił 97%, więc badania i realizację prowadzę lokalnie (subagenty `researcher`, hostowe testy C/Python + Unicorn ARM32, kompilacja w kontenerze Ubuntu).

## Krok 1 — Audyt rozbieżności

Pełna tabela luk (30 pozycji obejmujących cały tor Windows: AEC, AWB, AF, LSC, CCM/sRGB, YBoost/Vibrance, Gamma, LTM, ToneIdx, LA40, BPC44, CPP przód/tył w tym iHDR/HFR/night i CMCD sigma, ARC/HDR, czas zdjęcia, wideo/EIS, DNG, flash Hill, przód Ducati) została zapisana w [LUKI.md](LUKI.md).

### Najważniejsze nowe ustalenia z weryfikacji binarnej w kroku 1
1. **Offset `+0x0c` ISP Chromatix (`qccamrearsensor`/`qccamfrontsensor` @ `0x502f8`, `0xe854` B):**
   - Oba fabryczne bloki ISP Chromatix Windows (tył i przód) są **identyczne w 59476/59476 bajtach**.
   - **BPC44 (`+0x3c98..+0x3ccf` w `load_chromatix`, czyli `local_30+0x3c8c..+0x3cc3` w `qccamcore:0x52ae4c`):** Windows ma `control=1, gain=4.0/4.2, lux=354/394, normal fmin=32/fmax=96 (20,2)×4, lowlight fmin=32/fmax=64 (20,2)×4`. Clark `libchromatix_mot_imx230_snapshot.so` ma w lowlight **`fmin=64, fmax=64, (0,0)×4`** (zerowe progi, agresywne wycinanie detalu!), a `default_video.so` ma `fmin=54, fmax=64, (10,1)×4`.
   - **Gamma bazowa (`+0x4210..+0x4230` w `load_chromatix`, czyli `local_30+0x4204..+0x4224` w `0x52c4e0`):** Windows ma `gain_mode=0` (wyzwalanie po indeksie lux) i progi dokładnie **`118 / 157 / 354 / 394`**. Wcześniejsze zastrzeżenie v1/v2 wobec `windows_base_gamma.h` było nieaktualne — realną luką jest wyłącznie brak eksportu `talkman_windows_aec_tone_sample_v1`.
   - **TONE_TARGET (`+0xc07c`):** w Windows `qccamrearsensor` wynosi dokładnie **`0x32` (50)**, co potwierdza wartość używaną w `original_tone_shadow.h:64`.
2. **CPP (15 binarnych `.so` Clarka vs `qccamrearsensor:0x47aa8`):**
   - `ov5693_cpp_preview.so` ma **0 B różnic** w ASF i WNR wobec bloku Windows `0x884c`, potwierdzając pełną zgodność ABI we wszystkich rolach; `ov5693_cpp_{video,snapshot,liveshot}` różnią się w ASF o `4131/2703/2703 B` (`re16.frontcpp` łata obecnie tylko WNR).
   - 6 pominiętych ról tyłu (`video_ihdr`, `video_ihdr_4k`, `hfr_120`, `snapshot_night`, `liveshot_video_ihdr`, `liveshot_video_ihdr_4k`) ma ten sam ABI (`ac=1, wc=1, zoom=[0.25,12,2]`) i różni się o `2499–5193 B` w ASF oraz `319–559 B` w WNR.
3. **Czas zdjęcia (~10,7–12,1 s, Analyzer ~3,9–4,4 s):**
   - Inspekcja `strings talkman-icaros-temp-gpu` i `talkman_icarosd.c` wykazała, że każde zdjęcie uruchamia przez `fork()+execl()` nowy proces z zimną inicjalizacją translatora `D3D11_GLES` (EGL + kompilacja shaderów GLESv3), zapisem 30 MB NV12 na flash (`/data/vendor/camera/arc-work/`) i odczytem zwrotnym do memfd, po czym Java robi kolejną kopię 30 MB + zamianę UV + CPU `YuvImage.compressToJpeg` (~0,9 s), a wcześniej aplikacja wykonuje ~2,0–2,5 s precapture + referencyjny RAW Dynamic Flash mimo braku błysku. Windows 10 Mobile używa trwałego serwisu RichCapture z natywnym D3D11, HW JPEG, asynchronicznym zwrotem migawki i warunkowym precapture.

### Plan wdrożeń (krok 2)
Kolejność według najwyższego stosunku wpływ/koszt (każde za osobnym propem `persist.vendor.camera.talkman.re16.*`, domyślnie `0`, z kopią oryginałów w `orig/`):
1. `persist.vendor.camera.talkman.re16.toneidx` — eksport `talkman_windows_aec_tone_sample_v1` i żywy WinCore Tone Index.
2. `persist.vendor.camera.talkman.re16.aecawb` — sterowanie AWB `{0,1,0,0}` wewnątrz `windows_aec`.
3. `persist.vendor.camera.talkman.re16.bpc44` — progi BPC44 Windows w `talkman_ltm_chromatix.c`.
4. `persist.vendor.camera.talkman.re16.eis` — utrzymanie `result.held`, `virtual_margin=0.025` i dynamiczny FPS/okres w `eis/talkman_wineis_clark.c`.

---

## Wdrożenie 1 · `persist.vendor.camera.talkman.re16.toneidx` — eksport `talkman_windows_aec_tone_sample_v1` i żywy WinCore Tone Index

**Werdykt.** `libtalkman_windows_af.so` eksportuje teraz `talkman_windows_aec_tone_sample_v1`, a `talkman-stock-awbd` oblicza i pakuje żywy indeks WinCore (`0x63c9e8` + `0x64054c` + `0x6447f4`) do istniejącego pola `reserved` 280-bajtowej odpowiedzi `talkman_aec_reply` **wyłącznie** przy `persist.vendor.camera.talkman.re16.toneidx=1` (domyślnie `0`). Rozwiązuje to martwe wywołanie `dlsym` z sekcji 9 dla OBU konsumentów (`re16.ltm`/`winltmalgo` i `wingammaauto`) bez łamania 280 B ABI i bez wycofanej w v2 syntetycznej ekstrapolacji `>393`.

### Dowód (Windows + emulacja)
- `qccamcore:0x64054c` (`aec_process_calculate_lux_index`) i `0x6447f4` (pierścień lag-3): emulacja Unicorn ARM32 (`test_re16_toneidx.py` `[1B]`) potwierdza dokładnie `max(0.0f, (float)row + log10f(50.0f / max(1.0f, avg_luma)) / 0.012837225f)` bez ekstrapolacji `>393`.
- Binarna weryfikacja `qccamrearsensor_primarySMIApp8992.sys @ 0x502f8` (`[1A]`): pole `chromatix + 0xc07c` (`TONE_TARGET`) wynosi dokładnie **`0x32` (50)**, a próg bazy gammy (`+0x4210..+0x4230`) ma `mode=0` i progi `118 / 157 / 354 / 394` — więc po odblokowaniu eksportu `talkman_windows_aec_tone_sample_v1` zarówno `windows_base_gamma_select()`, jak i `windows_ltm_hook.c` dostają właściwą oś WinCore.
- Kontrakt konsumenta `windows_gamma/windows_tone_index.{c,h}`: `dlopen("/vendor/lib/libtalkman_windows_af.so", RTLD_NOLOAD)` → `dlsym("talkman_windows_aec_tone_sample_v1")`, bez IPC i bez locków ISP, z weryfikacją epoki, sesji (`0xffff0000u`), `aec_frame >= source_frame`, wieku `<= 250 ms` i `gain_q8 ∈ [256, 65536]`.

### Zmienione pliki (kopie w `orig/`)
- `android-19/device/msft/talkman/camera/windows_aec/aec_protocol.h` — pomocnicze funkcje `talkman_aec_tone_pack()`, `talkman_aec_tone_reserved_valid()`, `talkman_aec_tone_unpack()` pakujące flagę `0x80000000u` + 16-bitowy indeks `0..10000` w `reply.reserved` (`sizeof(struct talkman_aec_reply) == 280` bez zmian).
- `android-19/device/msft/talkman/camera/windows_aec/tone_diag_gate.h` — bramka `tone_re16_live_enabled()` dla `persist.vendor.camera.talkman.re16.toneidx == "1"`.
- `android-19/device/msft/talkman/camera/windows_aec/original_tone_shadow.h` — akceptuje również `TALKMAN_AEC_FACE_VERSION` przy `re16.toneidx=1` dla tyłu, zapisuje `reply->reserved` dla tyłu (`profile==0`) z wyniku `0x64054c`, zachowuje 100% zgodność `wintoneidxdiag=1` z `orig/` (w tym przód przy `re16.toneidx=0`).
- `android-19/device/msft/talkman/camera/windows_awb/original_awb_worker.c` — jednokrotny odczyt `tone_live = tone_re16_live_enabled()`; przy `1` liczy `original_tone_shadow_frame()` przed `send()`, przy `0` po `send()`.
- `android-19/device/msft/talkman/camera/windows_aec/aec_live.{h,c}` — waliduje `r->reserved`, zapisuje próbki w **8-slotowym pierścieniu `s->tone_ring[8]`** (eliminując wyścig Q3A SOF `N+1` z asynchronicznym konsumentem ISP na klatce `N`), inkrementuje `s->tone_count` **wyłącznie** przy zmianie `r->sequence != s->tone_last_sequence` (zachowując kontrakt `tone_same_result()` w `windows_ltm_hook.c`), czyści pierścień w `invalidate()` i przy zmianie EV, loguje `RE16_TONE_INDEX`, eksportuje `talkman_windows_aec_tone_sample_v1` (zwraca `1` przy `re16.toneidx=0`).

### Test offline (`tests/test_re16_toneidx.py`)
```text
PASS [1A] Windows qccamrearsensor ISP Chromatix +0xc07c == 50 (0x32)
PASS [1B] Unicorn qccamcore:0x64054c exact for 5 (row, luma) pairs with TONE_TARGET=50
PASS [1C] Host C: 280B ABI, pack/unpack bounds, 8-slot ring + tone_same_result, default-OFF gate
ALL RE16 P3 #1 (re16.toneidx) TESTS PASSED
```

### Scena testowa (`SCENA-TESTOWA.md`) i oczekiwane logi
- **Sceny:** **C** (wysoki kontrast — okno + ciemny kąt) oraz **A → B** (przejście jasne → ciemne), tylny aparat, VF/wideo i natywny JPEG (A/B `re16.toneidx=0` vs `1` przy aktywnych `windowsae=2`, `wintoneidx=1`, `winltm=1`, `winltmalgo=1`, `re16.ltm=1`, `wingammaauto=1`).
- **Oczekiwane logi:**
  - `TalkmanWindowsAEC: RE16_TONE_INDEX profile=0 session=… epoch=… aecSof=… sourceFrame=… index=… gainQ8=… count=… settled=…`
  - w `windows_ltm_hook.c`: `WINDOWS_LTM_DMI … re16Ltm=1 … indexSource=windows` (zamiast dotychczasowego `indexSource=clark`).
- **Ryzyka:** tabela `tone_axis.h` obejmuje tył (`profile=0`, 394 wiersze @ 2116 linii); dla przodu (`profile=1`) eksport nadal pozostawia fallback Clarka; przy EV≠0, AE lock lub długiej ekspozycji (`integration_shift > 0`) celowo wycofuje się do fallbacku; opóźnienie IPC workera `>250 ms` unieważnia próbkę w `tone_index_valid()`.

---

## Wdrożenie 2 · `persist.vendor.camera.talkman.re16.aecawb` — sterowanie AWB `{0,1,0,0}` wewnątrz `windows_aec`

**Werdykt.** Przy `persist.vendor.camera.talkman.re16.aecawb=1` (domyślnie `0`) instancja AWB uruchamiana wewnątrz pętli `Run3A`/`windows_aec` (zarówno dla tyłu IMX230, jak i przodu Ducati) otrzymuje wektor sterowania `controls={0,1,0,0}` zamiast dotychczasowego `{1,0,0,0}`. Zamyka to lukę pozostawioną przez `re16.awb=1` (który dotyczył wyłącznie samodzielnego AWB), włączając normalną ścieżkę z filtrem czasowym IIR (`0x4b99d8`) oraz eliminując pomijanie 20/21 klatek AWB w pętli AEC. Właściwość jest zatrzaskiwana atomowo wyłącznie po stronie workera (`original_aec_construct`), a po łączu IPC pozostaje stałe `.preview_control=1` (jak w `windows_awb_bridge.c`), dzięki czemu przełączenie propa w trakcie sesji nigdy nie generuje stanu pośredniego `{0,0,0,0}`.

### Dowód (Windows + emulacja)
- `qccamcore:0x4977b8` (`nips_awb_frame`): emulacja Unicorn ARM32 (`test_re16_aecawb.py` `[2A]`) potwierdza dla stanu ustalonego (`run_count=8, total=5, input+0x13c=0`), że dotychczasowe `{1,0,0,0}` pomija solver `0x4b9570` (`adapter+0x78 = 1`), natomiast `{0,1,0,0}` wywołuje solver (`adapter+0x78 = 0`), wykonuje normalną kopię `+0xb8 → +0xc8`, włącza IIR (`controls[0]==0`) i z `exposure={0,0}` poprawnie odczytuje przysłonę DCC (`f/1.90` tył, `f/2.40` przód).
- W `original_aec_engine.h`, `e->wb.re16_controls` jest czytane przy konstrukcji sesji (`original_aec_construct`, analogicznie do `e->run3a`), dzięki czemu nie wywołuje `original_awb_reset()` w trakcie strumienia i nie kasuje ustawień `e->wb.settings` zainicjalizowanych przez `0x48bf84`/`0x48e490`.

### Zmienione pliki (kopie w `orig/`)
- `android-19/device/msft/talkman/camera/windows_aec/original_aec_engine.h` — `original_re16_aec_awb_enabled()`, ustawienie `e->wb.re16_controls` w `original_aec_construct()` i log `RE16_AEC_AWB_CONTROLS` (`aec_live.c` pozostawia stałe `.preview_control=1`, a `original_awb_engine.h:70` nadpisuje `{0,1}` atomowo dla sesji).

### Test offline (`tests/test_re16_aecawb.py`)
```text
PASS [2A] Unicorn 0x4977b8: legacy {1,0,0,0} skips (0x78=1); re16.aecawb {0,1,0,0} solves, copies +0xb8->+0xc8, f/1.90 & f/2.40
PASS [2B] Host C: re16.aecawb default-OFF -> {1,0,0,0}, ON -> {0,1,0,0}, mid-session toggle atomic
ALL RE16 P3 #2 (re16.aecawb) TESTS PASSED
```

### Scena testowa (`SCENA-TESTOWA.md`) i oczekiwane logi
- **Sceny:** **A** (światło dzienne, przejście ciepłe↔chłodne) i **B** (słabe światło, tył i przód), A/B `re16.aecawb=0` vs `1` przy `windowsae=2` (nowa sesja kamery po przełączeniu propa).
- **Oczekiwane logi:**
  - przy `0`: `TalkmanWindowsAEC: RE16_AEC_AWB_CONTROLS profile=0 enabled=0 control0=1 control1=0 aperture=profile-tuning` (i analogicznie `profile=1` dla przodu),
  - przy `1`: `TalkmanWindowsAEC: RE16_AEC_AWB_CONTROLS profile=0 enabled=1 control0=0 control1=1 aperture=profile-tuning`, ciągła praca `ORIGINAL_AEC_SOLVER` bez artefaktów pomijania 20/21 klatek AWB (`d+0xb7 == 0`).
- **Ryzyka:** zmiana właściwości wymaga nowej sesji kamery (nowej konstrukcji instancji AEC); w trybie flash AEC nadal używa natywnej ścieżki Clarka (`flash` fallback).

---

## Wdrożenie 3 · `persist.vendor.camera.talkman.re16.bpc44` — progi niskiego światła ISP BPC44/BCC44 Windows

**Werdykt.** Przy `persist.vendor.camera.talkman.re16.bpc44=1` (domyślnie `0`, niezależnie od `winltm`) wrapper `vendor/msft/talkman/talkman_ltm_chromatix.c` podmienia bloki `BPC44` (`+0x3c98..+0x3ccf`, 56 B) i sparowany `BCC44` (`+0x3cd8..+0x3d0f`, 56 B) w obu tylnych profilach ISP Chromatix (`libchromatix_mot_imx230_snapshot`, `libchromatix_mot_imx230_default_video`) na dokładne bajty fabrycznego bloku Windows z `qccamrearsensor_primarySMIApp8992.sys @ 0x502f8`. Eliminuje to agresywne zerowe progi Clarka w słabym świetle (`(0,0)×4`, `64/64` w snapshot; `(10,1)×4`, `54/64` w video), które wycinają drobny detal i faktury przy wyższym ISO na torze natywnym/VF/wideo.

### Dowód (Windows + disassembly Clarka + emulacja)
- `qccamcore:0x52ae4c` → `0x52b4dc` (`isp_bpc44_config`): emulacja Unicorn ARM32 (`test_re16_bpc44.py` `[3A]`) potwierdza zapisy sprzętowe `hw+6=fmax, hw+8=min(fmin, fmax-1), hw+10..24=8×u16`: Windows daje `(64, 32, 20,2,20,2,20,2,20,2)`, podczas gdy Clark snapshot daje `(64, 63, 0,0,0,0,0,0,0,0)`.
- Disassembly Clarka `libmmcamera_isp_bpc44.so` (`bpc44_get_trigger_ratio` @ `0x27c0` i `bpc44_get_min_max` @ `0x25dc`):
  - `0x27d0/0x27d4` czyta `control_bpc` z `+0x3c98` i `trigger_pt` (`gain_start/end`, `lux_start/end`) z `+0x3c9c..+0x3cab`,
  - `0x25e8..0x264e` weryfikuje spójność krzyżową `BCC.normal.fmin (+0x3cec) <= BPC.normal.fmax (+0x3cad)` oraz `BCC.lowlight.fmin (+0x3cee) <= BPC.lowlight.fmax (+0x3caf)` (`32 <= 96` i `32 <= 64` w danych Windows),
  - `0x267c..0x26c4` ładuje `fmin/fmax` z `+0x3cac..+0x3caf` i progi normal/lowlight z `+0x3cb0..+0x3ccf`.
- Binarna ekstrakcja z `qccamrearsensor_primarySMIApp8992.sys @ 0x502f8`: `control=1 (gain)`, `gain=4.0..4.2`, `lux=354..394`, `BPC f=[32,96,32,64]`, `BCC f=[32,96,32,96]`, `normal & lowlight = (20,2)×4`.

### Zmienione pliki (kopie w `orig/`)
- `android-19/vendor/msft/talkman/talkman_ltm_chromatix.c` — dodano `configure_bpc44()` za `persist.vendor.camera.talkman.re16.bpc44 == "1"` oraz `configure_chromatix()` wywołujące niezależnie `configure_ltm()` i `configure_bpc44()` (bez zmian w `Android.mk` i bez łatania binarnego `libmmcamera_isp_bpc44.so`).

### Test offline (`tests/test_re16_bpc44.py`)
```text
PASS [3A] Unicorn qccamcore:0x52b4dc: Win=(64,32,(20,2)x4) vs Clark snap=(64,63,(0,0)x4)
  OK libchromatix_mot_imx230_snapshot.so re16.bpc44=0 winltm=0
  OK libchromatix_mot_imx230_snapshot.so re16.bpc44=1 winltm=0
  OK libchromatix_mot_imx230_snapshot.so re16.bpc44=1 winltm=1
  OK libchromatix_mot_imx230_default_video.so re16.bpc44=0 winltm=0
  OK libchromatix_mot_imx230_default_video.so re16.bpc44=1 winltm=0
  OK libchromatix_mot_imx230_default_video.so re16.bpc44=1 winltm=1
PASS [3B] Host C: real talkman_ltm_chromatix.c matches Windows @ 0x502f8 byte-for-byte on snapshot & video
ALL RE16 P3 #3 (re16.bpc44) TESTS PASSED
```

### Scena testowa (`SCENA-TESTOWA.md`) i oczekiwane logi
- **Sceny:** **B** (słabe światło, ISO 800–1600, faktura drewna/tkaniny i drobny druk) oraz **A** (kontrola niskiego ISO), tylne wideo i natywny JPEG (bez ARC), z `persist.camera.talkman.winblack=1` i restartem procesu kamery między `re16.bpc44=0` i `1` (z powodu `pthread_once`).
- **Oczekiwane logi:** przy `winblack=1` wpisy `ISP_BLACK_WRITE block=BPC44` pokazują w słabym świetle zmianę rejestrów VFE `0x444..0x453` z zerowych/obniżonych progów Clarka (`64/64, 0/0` lub `54/64, 10/1`) na wartości Windows (`fmin=32, fmax=64, progi 20/2`).
- **Ryzyka:** `pthread_once` wymaga restartu procesu kamery przy przełączeniu A/B; ARC nadal wykonuje własną korekcję defektów w `Analyzer` z RAW (zmiana wpływa na VF, wideo i natywny JPEG); na egzemplarzu z wyjątkowo dużą liczbą hot pixeli przy wysokim ISO próg 20/2 może przepuścić pojedyncze słabsze hot pixele, które Clark wcześniej usuwał kosztem detalu.

---

## Wdrożenie 4 · `persist.vendor.camera.talkman.re16.eis` — wideo EIS Windows (`result.held`, `vm=0.025`, dynamiczny FPS)

**Werdykt.** Przy `persist.vendor.camera.talkman.re16.eis=1` (domyślnie `0`, wymaga istniejących `wineis=1` i `wineiswarp=1`) adapter `eis/talkman_wineis_clark.c` zachowuje utrzymaną macierz homografii przy podwójnym przekroczeniu marginesu (`result.held == 1`, eliminując gwałtowny przeskok do Clark DIS), inicjalizuje model z wartością Windows `virtual_margin = 0.025` oraz wyznacza dynamiczny FPS i dopuszczalny okres klatki (`15000..67000 µs`, 24/30/60 fps) ze skalowanym progiem nieciągłości zegara (`2*period + 4000 µs`).

### Dowód (Windows + test na rzeczywistym `talkman_wineis.c`)
- `qccamcore:0x5578f8` (`eis_process_frame`): przy podwójnym przekroczeniu marginesu zwraca `0` (`WINEIS_OK`) i zachowuje poprzednią złożoną macierz (`state->combined`) — rdzeń `eis/talkman_wineis.c:308-352` odwzorowuje to już bitowo (`held=1`, odwrócona macierz gotowa w `result.matrix`).
- `qccamavs:0x4a8244` + tablica overscan @ `0x404d8` (`[4A]`): `1280×720 → 1408×792`, `1920×1080 → 2112×1188`; `qccamcore:0x438304` używa dynamicznego FPS strumienia i `virtual_margin = 0.025`.
- Test hosta (`[4B]`) na rzeczywistym `talkman_wineis.c` + `talkman_wineis_warp.c`: po rozgrzewce (18 klatek) skok `6 rad/s` wywołuje `rc=0, held=1` i zwraca macierz C2D równą poprzedniej (`< 1e-5`), akceptowaną przy `re16.eis=1` i odrzucaną przy `0`; dla 24/30/60 fps okna RS `wineis_bounds()` wynoszą dokładnie `41,67 / 33,33 / 16,67 ms`.

### Zmienione pliki (kopie w `orig/`)
- `android-19/device/msft/talkman/camera/eis/talkman_wineis_re16.h` *(nowy nagłówek)* — funkcje polityki `wineis_re16_virtual_margin()`, `wineis_re16_period_valid()`, `wineis_re16_fps()`, `wineis_re16_max_sof_gap()`, `wineis_re16_accept_result()`.
- `android-19/device/msft/talkman/camera/eis/talkman_wineis_clark.c` — odczyt `persist.vendor.camera.talkman.re16.eis` przy `eis2_initialize()` (spójny w całej sesji, bez wyścigu poza lockiem), użycie `talkman_wineis_re16.h`, rozszerzone logi `WINEISWARP_GEOMETRY` (`re16Eis=… vm=…`) i `WINEISWARP_READY` (`fps=… held=… re16=…`).

### Test offline (`tests/test_re16_eis.py`)
```text
PASS [4A] Windows qccamavs8992.sys overscan table: 720p->1408x792, 1080p->2112x1188 exact
PASS [4B] Host C (real talkman_wineis.c): held=1 kept under re16.eis=1 (rejected at 0), vm=0.025, 24/30/60 fps
ALL RE16 P3 #4 (re16.eis) TESTS PASSED
```

### Scena testowa (`SCENA-TESTOWA.md`) i oczekiwane logi
- **Scena:** **A** (nagranie wideo 1080p30 oraz próba 24/60 fps jeśli wspierana przez aplikację, z celowym szybkim szarpnięciem/panoramowaniem), A/B `re16.eis=0` vs `1` przy `wineis=1` i `wineiswarp=1`.
- **Oczekiwane logi:**
  - start: `TalkmanWineis: WINEISWARP_GEOMETRY input=2112x1216 output=1920x1080 eligible=1 init=0 re16Eis=1 vm=0.025`,
  - w trakcie szarpnięcia: `TalkmanWineis: WINEISWARP_READY … fps=30 … held=1 re16=1` (zamiast dotychczasowego `WINEISWARP_FALLBACK stage=stats … reason=matrix`).
- **Ryzyka:** orientacja osi żyroskopu (`talkman_wineis_observer.cpp`) nadal wymaga osobnej weryfikacji na telefonie; przełączenie `re16.eis` wchodzi w życie od kolejnej sesji nagrywania (`eis2_initialize`).

---

## Niezależna recenzja kodu (`reviewer`) i poprawki pokontrolne

Po pierwszym buildzie niezależny subagent `reviewer` sprawdził cały diff względem `orig/` (10 plików) i zgłosił 6 uwag (2 High, 1 Medium, 3 Low) — **wszystkie zostały naprawione przed finalnym buildem i regresją**:
1. **(High)** `s->tone_count` rósł na każdym SOF nawet przy ponownym użyciu tego samego `s->result` (łamało `tone_same_result()` w `windows_ltm_hook.c:197-207`) → dodano `s->tone_last_sequence`, inkrementacja tylko na nowej sekwencji.
2. **(High)** Jednoslotowe `s->tone_cache` było nadpisywane przez SOF `N+1` przed asynchronicznym odczytem ISP (`talkman_gamma_trigger` / `talkman_ltm_dmi`) na klatce `N` → zastąpiono 8-slotowym pierścieniem `s->tone_ring[8]`.
3. **(Medium)** Asymetryczny odczyt `re16.aecawb` (na klatkę w `aec_live.c` vs na sesję w `original_aec_engine.h`) mógł wygenerować `{0,0,0,0}` przy przełączeniu w trakcie sesji → `aec_live.c` wysyła stałe `.preview_control=1`, zatrzask wyłącznie po stronie workera.
4. **(Low)** Podwójny odczyt `tone_re16_live_enabled()` w `original_awb_worker.c` → zapis do jednej zmiennej lokalnej `tone_live`.
5. **(Low)** `q->profile != 0` w `original_tone_shadow.h` blokowało archiwalny log `wintoneidxdiag=1` na przodzie przy `re16.toneidx=0` → zawężono do `(!diag && q->profile != 0)` i pakowanie tylko dla `live && q->profile == 0`.
6. **(Low)** Czyszczenie `tone_ring` / `tone_count` / `tone_last_sequence` również w gałęzi `if (s->ev != ev)` w `aec_live.c`.

---

## Kompilacja Android (`m -j12`) i weryfikacja artefaktów

Polecenie `m -j12` w kontenerze Ubuntu (`build-host/run-ubuntu -C android-19`) **zadziałało bezpośrednio bez potrzeby obejścia Kati/Ninja** (`m_exit=0`, 0 ostrzeżeń pod `-Wall -Wextra -Werror`). Pełny log: [build-m.log](build-m.log). Zbiorczy diff względem `orig/`: [neon-p3.patch](neon-p3.patch).

```text
[  9% 1/11] target thumb C: libtalkman_windows_af_32 <= device/msft/talkman/camera/windows_af/../windows_aec/aec_live.c
[ 45% 5/11] Install: out/target/product/talkman/vendor/lib/libtalkman_windows_af.so
[ 63% 7/11] target thumb C: talkman-stock-awbd <= device/msft/talkman/camera/windows_awb/original_awb_worker.c
[100% 11/11] Install: out/target/product/talkman/vendor/bin/talkman-stock-awbd
#### build completed successfully (2 seconds) ####
m_exit=0
```
*(Pierwszy build skompilował wszystkie 30/30 celów włącznie z `libchromatix_mot_imx230_snapshot`, `libchromatix_mot_imx230_default_video` i `libtalkman_wineis_warp` w 3 s, `m_exit=0`; drugi przebieg po poprawkach z recenzji przebudował 11/11 celów dla `libtalkman_windows_af` i `talkman-stock-awbd` w 2 s, `m_exit=0`.)*

Weryfikacja eksportu symboli dynamicznych (`llvm-nm -D`):
```text
0000e840 T talkman_windows_aec_tone_sample_v1
```

---

## Zbiorcze testy offline i regresja (`run-checks.sh`)

Skrypt [run-checks.sh](run-checks.sh) uruchamia wszystkie 4 nowe testy `neon-p3`, pełny zestaw regresji `codex-p2/run-checks.sh` oraz testy v2 (`test_v2_awb_lsc_tone.py`, `test_v2_aec_noise_gamma.py`). Pełne wyjście: [tests.log](tests.log).

```text
ALL RE16 P3 #2 (re16.aecawb) TESTS PASSED
ALL RE16 P3 #3 (re16.bpc44) TESTS PASSED
ALL RE16 P3 #4 (re16.eis) TESTS PASSED
ALL RE16 P3 #1 (re16.toneidx) TESTS PASSED
ALL AWB/LSC/TONE V2 TESTS PASSED
... (komplet testów codex-p2: LSC paired gain, gamma live EV, front still, LTM 6 banków + LTM44 overlay, 16 wrapperów CPP) ...
ALL AEC/GAMMA/NOISE V2 TESTS PASSED
ALL NEON-P3 + REGRESSION TESTS PASSED (exit=0)
checks_exit=0
```

---

## Nowe właściwości (wszystkie domyślnie `0`)

Prefiks `persist.vendor.camera.talkman.re16.` ma już kontekst `vendor_talkman_camera_prop` w `device/msft/talkman/sepolicy/property_contexts:39` (brak wymaganych zmian SELinux).

| Właściwość | Domyślnie | Wymagania / aktywacja | Działanie przy `1` |
|---|---:|---|---|
| `persist.vendor.camera.talkman.re16.toneidx` | `0` | `windowsae=2`, `wintoneidx=1` (+ `re16.ltm=1`/`wingammaauto=1`) | Pakuje żywy WinCore Tone/Lux Index (`0x64054c`) w 280 B `talkman_aec_reply.reserved` i udostępnia go przez eksport `talkman_windows_aec_tone_sample_v1` (8-slotowy pierścień) dla LTM i bazowej gammy. |
| `persist.vendor.camera.talkman.re16.aecawb` | `0` | `windowsae=2` (nowa sesja kamery) | Ustawia `controls={0,1,0,0}` dla instancji AWB wewnątrz `windows_aec` (tył i przód): włącza IIR `0x4b99d8`, kopię `+0xb8→+0xc8` i usuwa pomijanie 20/21 klatek. |
| `persist.vendor.camera.talkman.re16.bpc44` | `0` | restart procesu kamery (`pthread_once`) | Podmienia progi BPC44 (`+0x3c98..+0x3ccf`) i BCC44 (`+0x3cd8..+0x3d0f`) w tylnych profilach ISP Chromatix (`snapshot`, `default_video`) na fabryczne wartości Windows (`32/64`, `(20,2)×4`). |
| `persist.vendor.camera.talkman.re16.eis` | `0` | `wineis=1`, `wineiswarp=1` (nowa sesja wideo) | Utrzymuje macierz homografii przy `result.held==1` (`0x5578f8`), ustawia Windows `virtual_margin=0.025` i dynamiczny FPS/okres klatki (`15000..67000 µs`, 24/30/60 fps). |

---

## Lista modułów do wgrania na telefon

Wszystkie 5 plików zbudowane w `android-19/out/target/product/talkman/vendor/`:

| Moduł | Ścieżka docelowa na urządzeniu | SHA-256 | Zakres |
|---|---|---|---|
| `libtalkman_windows_af` | `/vendor/lib/libtalkman_windows_af.so` | `8b602ee529f40b6fa5c0d3b34b32ac941889bf8ec7cfa8c28158c423dc826d6c` | `re16.toneidx` (eksport + pierścień) |
| `talkman-stock-awbd` | `/vendor/bin/talkman-stock-awbd` | `20d6523a025aa1c3f3e3f5da54c117cc6bbe950ff6111540e93e09c5787a1053` | `re16.toneidx` (worker) + `re16.aecawb` |
| `libchromatix_mot_imx230_snapshot` | `/vendor/lib/libchromatix_mot_imx230_snapshot.so` | `c137826e215ea529ea66b6ce82582902ed1dcf5f98f54a278e5757eba40a387a` | `re16.bpc44` (snapshot) |
| `libchromatix_mot_imx230_default_video` | `/vendor/lib/libchromatix_mot_imx230_default_video.so` | `04dc1c8d337a66f05faaadc0b13293ebf8a2da1014533541a9e194aaa7343f12` | `re16.bpc44` (video/VF) |
| `libtalkman_wineis_warp` | `/vendor/lib/libtalkman_wineis_warp.so` | `d00bddb7bf1d8bb3bc863106e519953f112b0fa644d65ce011b0f945ea2fbcb1` | `re16.eis` |

Prace wykonane w 100% **offline** (bez ADB, flashowania, commitów; katalogi `work/publish-prep/` oraz `camera-re16-20261211/rear-fix/deploy-*/` nie były dotykane). Wszystkie 4 nowe funkcje są wyłączone domyślnie (`0`) i gotowe do testów A/B na scenach A–C z `SCENA-TESTOWA.md`.
