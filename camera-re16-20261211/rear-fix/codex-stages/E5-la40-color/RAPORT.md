# E5-la40-color · Lumia 950 (talkman) · LA40, sRGB, Vibrance, LTM, ToneIdx, DNG

Wykonawca: Sonnet (Codex miał wyczerpany limit). Praca offline (bez adb/telefonu/commitów). Kopie plików sprzed edycji: `orig/` (ścieżki względne od `android-19`). Zmiany nie ruszają E1–E4 ani `rear-fix/deploy-*`. Wszystkie nowe zachowania za propami `persist.vendor.camera.talkman.re16.*` (domyślnie 0).

## A. LUKA 14 + LUKA 13 · „vibrance+srgb = bledszy podgląd” (scena 13.12, R05)

### Przyczyna (z dowodem)
1. **Kierunek vibrance jest poprawny.** `tests/preview-chroma.py` na zrzutach podglądu (`phone/scene-1213/R00-base.png` vs `R05-vibr-srgb.png`, wynik `logs/preview-chroma.out`): promień Cb/Cr dla pikseli o jasności Y 110–160 rośnie o **+11,0%**, dla Y>160 o **+10,3%**. Log R05 daje `outScale=1.1470` (SCE40 żąda +14,7% poza skórą), więc zmiana jest zgodna z założeniem (Icaros `0x1013bd28/0x1013c0cc` zwiększa promień). Vibrance nie desaturuje.
2. **Bledszy/jaśniejszy obraz robi `re16.srgb`, nie vibrance.** Blok CC40 (VFE `0x5d0`, 13 słów) był podmieniany całym blokiem Windows, a słowa 9..11 (offsety, rejestr 11-bit) dostawały **0**. Natywny blok Clarka niesie tam kompensację pedestału: `WIN_SRGB_IOCTL … offset=5d0 … words=…/000007bf/000007bf/000007bf/…` (R00 w stanie ustalonym: `0x7bf` = −65 dla G/B/R; wczesne klatki `0x7d0` = −48), a nasz zapis (`RE16_SRGB_IOCTL`, R05) niósł `0/0/0`. Skutek mierzalny: percentyl 5 luminancji **37 → 49 (+12)**, średnia Y +6,6, percentyl 95 tylko +2 – czyli podniesiona czerń (jaśniej i mniej nasycone cienie), dokładnie opis ze sceny (średnia nasycenie 113 vs 115 łączy ten efekt z +11% chromy SCE40). W Windows offsety też nie są zerowe (`0x46e674` czyta je z `CCM+0x10/0x14/0x18`, `0x5234fc` zapisuje je zanegowane i przetasowane do `+0x1e/+0x20/+0x22`).

### Poprawka
- `windows_gamma/windows_srgb_offsets.h` (nowy) + `windows_gamma/isp_re16_ioctl.h`: przy podmianie CC40 słowa 9..11 są **kopiowane z natywnego bloku** tej samej listy ioctl (po walidacji: 12-bit współczynniki, 11-bit offsety, q≤2). Gdy w liście jest sam WB40 (CC40 dopisywane), używany jest ostatni widziany natywny offset; gdy żaden natywny blok jeszcze nie był widziany (początek sesji), lista **nie jest ruszana** (zamiast podnosić czerń). Log `RE16_SRGB_IOCTL` ma nowe pole `off=…/…/…`.
- Prop: bez nowego – to korekta błędu wewnątrz istniejącego `re16.srgb` (domyślnie 0, więc przy domyślnych propach zero zmian zachowania).
- **1:1 z Windows?** Struktura (WB40+CC40 atomowo, dynamiczne Q, GBR) jak dotąd; offsety = odpowiednik Clarka chromatix, Windows bierze je z własnej CCM (wartości Windows nie zostały odczytane z DCC) – **NIE 1:1 z Windows** co do źródła offsetów.
- Test: `tests/srgb-offsets-test.c` (prawdziwy `re16_prepare_list_patches` na hoście, wskaźniki ARM32 emulowane `MAP_32BIT`): PASS (patrz `logs/srgb-offsets-test.out`).

### LUKA 13 · tryb `full` zweryfikowany na danych (`tests/srgb-full-data.py`, `logs/srgb-full-data.out`)
- **Dlaczego `plain-safe`** (dane ze sceny, R08 `WIN_SRGB_SOURCE`, era `gain_cap_q8=256`): w 52 z 61 próbek pełna `SRGBMatrix` z `0x4b8744` ma wiersz 0 zaciśnięty do sumy ≈6,0× (`207335/-81474/-27506` w Q14), przy `plain` o sumach wierszy 1,000. To degeneracja przy `raw+0/4/8=[256,256,256]` ≠ cel AWB `raw+44/48/52`.
- **Czy poprawka `gain_cap_q8` (scene-fixes, `srgb_awb_cap_q8()`=4096 za `re16.srgb`) to naprawia:** oryginalny AWB Windows (`0x4977b8`, Unicorn, osobny solver na każdy wariant) na 32 zapisanych klatkach BG/BHIST tyłu i 32 przodu: cap 256 → WB40==cel w **0/32**, cap 4096 → **32/32** (obie kamery, `control` 0 i 1). Wtedy `0x4b8744` nie ma czego kompensować (`full == plain`), a strażnik `windows_srgb_full_is_coherent` przepuszcza parę, więc tryb `full` jest bezpieczny i dla zwykłych scen równoważny `plain-safe` pod względem współczynników; różni się dopiero, gdy wzmocnienie WB przekroczy cap.
- **NIE 1:1 z Windows:** 4096 Q8 (16×) to granica protokołu workera, nie dynamiczny limit sterownika (`0x452100`/`0x539028`). Brak pomiaru `mode=full` na telefonie (w scenie 13.12 był tylko `plain-safe`).
- Oczekiwany log po wgraniu: `RE16_SRGB_STATE … mode=full` (albo `plain-safe`, gdy brak zapisanego WB `applied`), `RE16_SRGB_IOCTL … off=7bf/7bf/7bf` (offsety natywne zamiast `000`).

## B. LUKA 19 · LA40 pełne: producent MICOPT (`persist.vendor.camera.talkman.re16.la40`)

### Stan przed etapem i przyczyna braku efektu w scenie
- R06 (`la40=1`): **zero** linii `RE16_LA40_*`. Konsument (`isp_re16_ioctl.h`) brał LUT z (1) `talkman_windows_aec_contrast_lut_v1` w `libtalkman_windows_af.so` – nie istniał, (2) z `talkman_re16_gamma_la40_snapshot_v1` – publikowanego tylko przez `talkman_gamma_aec()`, a ta funkcja **nie jest podpięta nigdzie** (żaden patcher/hook ELF jej nie referuje). Czyli LA40 nie miał żadnego źródła; fallback `src=tone` (syntetyczna krzywa) był martwym kodem (i **NIE 1:1 z Windows**).

### Co robi Windows (dowód)
`CNips3A::Run3A` (`qccamcore:0x452942..0x4529ba`): gdy `config+0xa9 != 0` i `config+0x4c != 5`: `0x4953ec(stats,results,stage)`, `si=0x494590(stats)` (kopiuje pola do `stats+0x8c8`), `ci=0x48d6c0(settings)` (→ `settings+0x158`), `ri=0x48ed8c(results,ci)` (→ `results+0x19d0`, r1 przechodzi bez zmiany), potem `0x49aca0(obj=CNips3A+0x34, si, ci, ri, config+0x34)` i `results+0xb40 = u16(obj+0x30)`. Obiekt to `CNips3AMICOPTAdapter::New` = `0x49aab4(tuning+4)` (alokacja 0x108 B, dtor = vtable `0x5ea208`[0] = `0x49ab4c`). Wynik: 8-bitowa `ContrastLUTY` (256 B) pod `*(results+0x1a74)` (`count`=`results+0x1a6c`=256, `bits`=`+0x1a70`=8), wejście `0x48f1b8` (buduje u16 `CResults+0x738`) i ścieżki live LA40 (`0x524ccc` pobiera 256 B przez slot interfejsu `0x2e8`; wniosek o tożsamości tego slotu z `results+0x1a74` jest wyprowadzony z rozmiaru/typu, nie z prześledzenia gettera).
Eksport Ghidry: `decomp/qccamcore8992.sys_0049ad68.c`, `_004c4500.c`, `_004c1a60.c`, `_0048d6c0.c`, `_0048ed8c.c`, `_00494590.c`, `_0048f41c.c`, `_00452100.c`; skrypty `scripts/ExportFn.java`, `FindImm.java`.

### Wynik uruchomienia gałęzi Windows (Unicorn, `tests/micopt-oracle.py`, 32 zapisane klatki BG/BHIST na kamerę)
- Sekwencja jak wyżej, w miejscu Run3A (przed blokiem AE). **Wynik AE (116 B) i blok config 3A z MICOPT i bez są identyczne (0 różnic)** – producent nie zaburza zweryfikowanego AE.
- **Tył: LUT = rampa tożsamościowa na wszystkich 14/14 uruchomień** (także przy skalowaniu jasności 0,3–8×) – dla tuningu tego telefonu live contrast Windows na tylnej kamerze jest neutralny. **Przód: LUT kształtowany** (9 z 14 uruchomień, np. `[0,13,26,40,…,237]`, podniesione cienie / S-krzywa). Wniosek: efekt LA40 w Windows dotyczy praktycznie przodu; stara syntetyczna krzywa „tone” dodawałaby kontrast, którego Windows na tyle nie ma.

### Poprawka
- `windows_aec/original_aec_engine.h`: `original_micopt_frame()` (za `re16.la40=1`, czytane co klatkę): lazy `0x49aab4(tuning+4)`, wywołanie sekwencji Run3A, publikacja LUT; dtor w `original_aec_release()`. **Nie** odtwarza księgowości Run3A po wywołaniu (`config+0x9c/+0x80`, `0x4960f0`), żeby harmonogram AE pozostał bitowo ten sam (potwierdzone testem).
- `windows_aec/micopt_share.h` (nowy): plik seqlock `/data/vendor/camera/windows-micopt-{rear,front}.bin` (296 B: magic, wersja, profil, seq, klatka, `mono_us`, 256 B LUT, FNV). Zapis przy zmianie LUT lub co 0,5 s; **ABI odpowiedzi AEC 280 B bez zmian**. SELinux na urządzeniu permissive, ta sama ścieżka co `windows-bracketing-*.bin`.
- `windows_aec/aec_live.c/.h`: eksport `talkman_windows_aec_contrast_lut_v1` czyta oba pliki i zwraca najświeższy poprawny (`source=1`, `RE16_LA40_ACTIVE … src=micopt`).
- `windows_gamma/isp_re16_ioctl.h`: log `RE16_LA40_NOSOURCE` (3 pierwsze + co 600), żeby brak źródła był widoczny.
- Moduły: `talkman-stock-awbd` (worker), `libtalkman_windows_af.so`, `libtalkman_windows_gamma.so`.
- **NIE 1:1 z Windows:** transport worker→demon przez plik; LUT nie jest związany z fizyczną klatką Clarka (stosowany przy najbliższej liście ioctl z CC40); `0x524ccc`/`0x524f58` odtwarzane przez port P4 (bit-exact w Unicorn), nie wykonywane w oryginale; syntetyczny fallback `src=tone` pozostaje martwy (hook `talkman_gamma_aec` niepodpięty) i nie jest używany.
- Testy: `tests/micopt-oracle.py` PASS, `tests/micopt-share-test.c` PASS (m.in. odrzucenie każdego uszkodzonego bajtu, rozdarty seqlock), `tests/la40-consumer-test.c` PASS (LUT tożsamościowy → płaska tablica DMI `0x40`, kształtowany → inna, stary LUT >5 s odrzucony, brak źródła → lista nietknięta + log).
- Na telefonie: `re16.la40=1`, restart HAL **i** `talkman-stock-awbd` (reboot). Oczekiwane: `TalkmanWindowsAEC: RE16_MICOPT profile=0 … identity=1 publish=1` (tył), przód `identity=0` z niezerowym `lut16=`; `TalkmanISPContrast: RE16_LA40_ACTIVE … src=micopt`; brak `RE16_LA40_NOSOURCE`. Na tyle obraz ≈ bez zmian (LUT neutralny) – to wynik zgodny z Windows, nie błąd. Do oceny wpływu użyć przodu (scena pod światło, `F*`).

## C. LUKA 17 (LTM) i 18 (tone index) · domknięcie

### Odkrycie: w scenie 13.12 oryginalne AEC Windows nie zostało ani razu zastosowane
`tests/aec-route-check.py` (`logs/aec-route-check.out`): we wszystkich 13 logach R00–R12 jest `ORIGINAL_AEC_ROUTE route=native reason=6`, `ORIGINAL_AEC_APPLIED`=0, `RE16_TONE_INDEX`=0. Powód 6 = `native_metering` w `aec_live.c:548` = tył + tryb lampy AUTO/ON + `persist.camera.talkman.flashnative=1` (w aplikacji był AUTO). Pierścień próbek tone (`tone_ring`) jest wypełniany tylko w ścieżce *applied*, więc `re16.toneidx`, oś tone w `re16.ltm`/`ltmhw`, `wingammaauto`, `re16.gammaev` i `re16.aecawb/lsclux` były w tych próbach testowane **bez** Windows AE: fallback do indeksu Clarka (`aec.index`). To tłumaczy „brak zmian” z WNIOSKI pkt 2 dla tych propów (nie jest to dowód, że nie działają).
- **Procedura (ważne):** przed próbami tych propów ustawić w aplikacji lampę na **OFF** (lub `setprop persist.camera.talkman.flashnative 0` przy lampie OFF) i sprawdzić `ORIGINAL_AEC_ROUTE … route=original` oraz `ORIGINAL_AEC_APPLIED`; potem `RE16_TONE_INDEX` (toneidx) i `WINDOWS_BASE_GAMMA_AUTO … indexSource=windows`.
- Kod bez zmian: celowa polityka z README AEC („niezerowy tryb lampy zostaje natywny”). Nie zmieniam jej, bo wymagałoby decyzji o torze lampy (LUKA 29).

### Stan LTM/ToneIdx
- ToneIdx (#18): eksport `talkman_windows_aec_tone_sample_v1` istnieje (`aec_live.c:669`), `TONE_TARGET=50` zweryfikowane (neon-p3). Wiersz tabeli LUKI „brak/martwy dlsym” jest nieaktualny. Otwarte tylko: dowód na telefonie przy AE w trybie `original` (jak wyżej).
- LTM (#17): 6 banków DMI (P2) + rejestry HW (`re16.ltmhw`, R08: 33× `RE16_LTM_HW_PATCH`, wszystko zgodne z oczekiwanymi liniami) – zamknięte offline. Otwarte: stripe/dual-VFE (`ltm_is_split` zależy od `state+0x3280`), ocena obrazu przy tone index z Windows.

## D. LUKA 28 · DNG w torze ARC DNG bez łatki aplikacji (wykonał podagent Sonnet, zweryfikowane przeze mnie)
Pełny opis: `RAPORT-luka28-part.md`. Skrót: za `persist.vendor.camera.talkman.re16.dngwin=1` HAL zapisuje rekord (timestamp, AG/DG, BlackLevel[4], NoiseProfile S/O, neutral) do `/data/vendor/camera/dngwin-meta-rear.bin` (pierścień 16 klatek, zapis atomowy), a `talkman-icaros-dng` dopasowuje go po timestampie z nagłówka pakietu ARC v5 (słowa 10..11) i pisze tagi 50713/50714 (BlackLevel + RepeatDim), 50728 (AsShotNeutral), 51041 (NoiseProfile, DOUBLE). Bez dopasowania: BlackLevel/NoiseProfile z gainów pakietu (`source=gains`), stary neutral; bez niczego: stary nagłówek. `dngwin=0` → nagłówek bajt w bajt jak dotąd. **NIE 1:1 z Windows:** plik pośredni + timestamp, AG/DG to estymata z ISO, RepeatDim niepotwierdzony, neutral stały bez rekordu. Przód: protokół v5 przyjmuje tylko tył (poza zakresem). Test `tests/dng-run.sh`: 991 sprawdzeń, 0 błędów (także ASan/UBSan). Moduły: `camera.msm8992.so`, `talkman-icaros-dng`.

## E. Testy, build, regresje (realne wyniki z 14.12)

| Co | Wynik |
|---|---|
| `E5-la40-color/run-checks.sh` (E5: 11 PASS) | **rc=0**, `logs/run-checks-final.log` (default props bez `re16.*`, bramki propów, offsety sRGB, konsument LA40, plik MICOPT, DNG, dane sceny, Unicorn MICOPT, Unicorn sRGB-full) |
| `rear-fix/codex-p2/run-checks.sh` | rc=0 |
| `rear-fix/neon-p3/run-checks.sh` | rc=0 |
| `rear-fix/front-colour-start/run-checks.sh` | rc=0 |
| `codex-stages/E3-af-awb-lsc/run-checks.sh` | rc=0 |
| `codex-stages/E4-speed-cpu/run-checks.sh` (w tym 163 testy aplikacji, `LC_ALL=C.UTF-8`) | rc=0 |
| Build zwykłym `m -j12 libtalkman_windows_gamma libtalkman_windows_color libtalkman_windows_af talkman-stock-awbd talkman-icaros-dng camera.msm8992` (bez piaskownicy Kati/Ninja) | **`build completed successfully`** (`logs/build-1.log`, `logs/build-2.log`); w binarkach potwierdzone: `RE16_MICOPT` (worker), `talkman_windows_aec_contrast_lut_v1` (af), `off=%03x` (gamma), `DNGWIN_META` (dng), `dngwin-meta` (HAL) |

## F. Moduły do wgrania (ścieżki w `android-19/out/target/product/talkman/`)
| Moduł | Ścieżka | sha256 (16 zn.) | Po co |
|---|---|---|---|
| `libtalkman_windows_gamma.so` | `vendor/lib/libtalkman_windows_gamma.so` | abe1480e33067e0a | offsety sRGB, log LA40 (konsument ioctl) |
| `libtalkman_windows_af.so` | `vendor/lib/libtalkman_windows_af.so` | b094005f86d21250 | eksport `talkman_windows_aec_contrast_lut_v1` |
| `talkman-stock-awbd` | `vendor/bin/talkman-stock-awbd` | 5459cd4d459e74bb | worker AEC: producent MICOPT |
| `camera.msm8992.so` | `vendor/lib/hw/camera.msm8992.so` | 553921f29ebba017 | HAL: rekord DNG (`dngwin`) |
| `talkman-icaros-dng` | `vendor/bin/talkman-icaros-dng` | 476cd6f214cb3dc4 | worker ARC DNG |
`libtalkman_windows_color.so` nie zmieniał się w E5 (przebudowany identycznie źródłowo; nie trzeba wgrywać, jeśli E4 jest na telefonie). **Aplikacja:** E5 **nie zmienia APK**, brak łatki E5 – obowiązuje `E4-speed-cpu/talkman_camera_app-E4.patch` (kumulatywna E1+E4). Zmiany LUKI 28 działają „bez łatki aplikacji”, jak w briefie.
**Domyślne wartości:** żaden prop E5 nie jest ustawiony w `vendor.prop`/`system.prop` (test w `run-checks.sh`); przy wszystkich `re16.*`=0 zachowanie jest jak po E4. Nowe operacje: worker czyta `re16.la40` co klatkę (tanie), brak innych ścieżek.

## G. Procedura sprawdzenia na telefonie (scena: `camera-re16-20261211/SCENA-TESTOWA.md`)
0. Aplikacja z łatką E4, lampa **OFF** (kluczowe dla AE/tone, patrz §C). Sprawdzić `adb logcat | grep ORIGINAL_AEC_ROUTE` → `route=original`, potem `ORIGINAL_AEC_APPLIED`.
1. **sRGB+vibrance (bledszy obraz)**: A/B `base` vs `re16.vibrance=1 + re16.srgb=1` (restart HAL). Oczekiwane: `RE16_SRGB_IOCTL … off=7bf/7bf/7bf` (nie `000/000/000`), p5 luminancji podglądu ≈ jak w base (±2), promień Cb/Cr Y>110 +~10%. Zrzuty podglądu jak `preview-props.png`, analiza `tests/preview-chroma.py` (podmienić nazwy). Osobno tylko `vibrance=1` i tylko `srgb=1`, żeby rozdzielić efekty. Sprawdzić też `mode=full` w `RE16_SRGB_STATE`.
2. **LA40**: `re16.la40=1`, reboot (worker). Logi: `RE16_MICOPT profile=0 … identity=1 publish=1`; przód (selfie pod światło) `identity=0`; `RE16_LA40_ACTIVE … src=micopt`; brak `RE16_LA40_NOSOURCE`. Plik `/data/vendor/camera/windows-micopt-rear.bin` 296 B. Tył: obraz bez zmian (zgodnie z Windows). Przód: A/B zrzuty `la40=0/1`, scena kontrastowa; wrażenie: podniesione cienie.
3. **ToneIdx/LTM/gammaev**: lampa OFF; `re16.toneidx=1` → `RE16_TONE_INDEX`, `WINDOWS_BASE_GAMMA_AUTO … indexSource=windows`; potem `re16.ltm=1`, `+re16.ltmhw=1` (A/B zrzuty sceny z cieniem i oknem).
4. **DNG (ARC)**: `arc_dng=1`, `re16.dngwin=1`, restart HAL; zdjęcie tył z timerem 0; w logcat `TalkmanDng: DNGWIN_META match=1 source=hal`; `exiftool -G1 -a -BlackLevel -AsShotNeutral -NoiseProfile plik.dng`, `dng_validate -v`; porównać z `dngwin=0` (stary nagłówek).
Zrzuty do odesłania: `logcat` (props+`dmesg` jak w `phone/scene-1213`), PNG podglądu A/B, pliki `windows-micopt-*.bin`, `dngwin-meta-rear.bin`, DNG/JPEG.

## STAN ETAPU: zakończony (kod i testy offline); niedokończone / wymaga telefonu:
- Brak jakiejkolwiek weryfikacji na sprzęcie: odczyt natywnego CC40 w liście ioctl (offsety), faktyczna aktywacja `src=micopt`, wywołania `0x49aab4/0x49aca0` w workerze na ARM (zweryfikowane tylko w Unicorn tą samą sekwencją), zapis/odczyt plików `/data/vendor/camera`, DNG w Lightroom/dng_validate.
- LA40: LUT nie jest związany z fizyczną klatką; tożsamość getteru `0x2e8` z `results+0x1a74` wnioskowana; tył = LUT neutralny (nic do zobaczenia).
- sRGB `full`: limit 4096 Q8 zamiast limitu sterownika; potwierdzone tylko w Unicorn/logach.
- ToneIdx/LTM/gammaev: czekają na powtórkę sceny z AE `original` (lampa OFF).
- DNG przód: poza zakresem protokołu v5.
