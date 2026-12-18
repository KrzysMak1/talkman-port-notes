# Aparat Lumii 950: wszystkie pozostałe różnice wobec Windows 10 Mobile

Stan na 17.12.2026. Lista zawiera tylko to, co nadal różni się od Windows. Elementy już zgodne są wymienione na końcu.

**Źródła:**
- mapa luk `rear-fix/neon-p3/LUKI.md`;
- testy w scenie z 13.12 (`phone/scene-1213/WNIOSKI.md`);
- raporty etapów E1–E5 (`rear-fix/codex-stages/*/RAPORT.md`).

**Oznaczenia:**
- **BRAK**: nie zrobiono nic;
- **CZĘŚCIOWO**: zrobiona część;
- **HEURYSTYKA**: działa, ale **NIE 1:1 z Windows**;
- **NIESPRAWDZONE**: poprawka jest gotowa, ale nie była testowana na telefonie.

**Na telefonie (od 14.12):**
- pakiet `deploy-1214` z modułami E1–E5;
- system wystartował, usługi aparatu działają.

**Jeszcze niezainstalowane:**
- APK 9660-re16 z łatkami aplikacji (E1, E4, `scene-fixes`, `dngwin`), zbudowany i podpisany obecnym kluczem. Na telefonie nadal jest 9659.

**Jeszcze niewłączone:** nowe propy E1–E5. Po pierwszej próbie trzeba je włączyć i zrobić test w scenie.

---

## A. Różnice architektury (największe, wymagają przebudowy, a nie poprawki)

| # | Windows | U nas | Skutek | Stan |
|---|---|---|---|---|
| A1 | **ZSL:** klatki stale w buforze, zdjęcie to klatka z chwili naciśnięcia | nowe ujęcie RAW po naciśnięciu | opóźnienie migawki, inna klatka niż w podglądzie | BRAK |
| A2 | proces Rich Capture (Icaros/ARC) działa stale | `talkman-icarosd` uruchamia worker przy każdym zdjęciu | czas zdjęcia 13,6–19,3 s wobec <1 s w Windows; podgląd wraca po 6–8 s | BRAK (E4 tylko przyspiesza: `arcdirect`, `stillfast`, HEURYSTYKA) |
| A3 | analiza ARC na GPU Adreno (Direct3D) | ARC działa na GPU przez prywatną warstwę D3D11→GLES (57 shaderów DXBC przetłumaczonych przez HLSLcc). [Plan GPU](PLAN-GPU-ARC.md) i [replay F1b](rear-fix/codex-stages/F1b-front-turkus/RAPORT.md) potwierdzają tor, nie identyczność Adreno z Mesa. | pozostaje koszt startu EGL i shaderów | zgodny mechanizm, wydajność do pomiaru |
| A4 | sprzętowy koder JPEG (pliki Windows: DQT = IJG q95, 4:2:0, `DRI=334`, jedna sekcja DHT) | zwykłe zdjęcia z HAL: **już sprzętowo** (`mm_jpeg` → `OMX.qcom.image.jpeg.encoder_pipeline`, 59–77 ms dla 4992×3744 q95). Render ARC: programowo w aplikacji (pread + zamiana UV + `YuvImage`, ok. 1,0 s mediany) | wolniejszy zapis ARC (ok. 0,6–0,8 s z 5,5–7 s) | **CZĘŚCIOWO, NIESPRAWDZONE NA TELEFONIE** (E8, `rear-fix/codex-stages/E8-hw-jpeg/`): `persist.vendor.camera.talkman.re16.hwjpeg=1` (domyślnie 0, bit funkcji aplikacji 32), helper `talkman-hwjpeg` + protokół v8 w `talkman-icarosd`, blokada urządzenia JPEG w `libmmjpeg_interface.so`; E8b: HAL zwalnia rdzeń JPEG po każdym zadaniu, zoom i mniejsze rozmiary skaluje silnik (zakres 1/4…4, poza nim programowo); **NIE 1:1 z Windows**: kopia memfd→ION zamiast zero-copy DXGI, jakość skalera sprzętowego i zakres nieznane, układ znaczników i `DRI` do sprawdzenia na telefonie |
| A5 | 3A (`qccamcore`) natywnie w procesie aparatu | oryginalny kod Windows w osobnych procesach (`talkman-stock-awbd`, `talkman-stock-afd`, `talkman-stock-lscd`) z wynikiem wstrzykiwanym do demona Qualcomma (Moto X Style „Clark”) | narzut przekazywania danych, obciążenie CPU, możliwe przesunięcie o klatkę | z założenia portu, nie do usunięcia bez własnego HAL 3A |
| A6 | proces aparatu na szybkich rdzeniach | F2, prywatny cpuset qcamerasvr, 0-2 w spoczynku i 0-2,4-5 przy aktywnym strumieniu z `re16.camcpu=1` | historycznie 25–73% CPU, do 49,5 °C | domyślnie 0, NIE 1:1 z Windows, pomiar odłożony |
| A7 | tuning ISP Microsoftu w całości | baza z tuningu Motoroli, podmieniana fragmentami na dane Windows | wszystko, czego nie podmieniono, ma charakter Motoroli | CZĘŚCIOWO (wiele luk niżej) |

## B. Zdjęcie tyłem (ścieżka ARC)

| # | Różnica | Stan i co zostało |
|---|---|---|
| B1 | **Zdjęcie ciemniejsze od podglądu** (średnia 86 wobec 154) | E1/E4: `arcgain`, `arcstill`; NIESPRAWDZONE |
| B2 | **Silna winieta** (rogi 49–60% środka); Windows przekazuje do ARC siatkę LSC 17×13 | E1: `archallsc` (siatka z HAL) + `arclsc` w APK; NIESPRAWDZONE. Mapa i wejścia to HEURYSTYKA (siatka ISP Clarka, nie mapa Windows) |
| B3 | **Ekspozycja zawsze ~33,25 ms**, a Windows liczy osobny przebieg solvera dla zdjęcia (etap 5, do 66 ms) | E1: `arcstill=1` (wymaga `windowsae=2`); NIESPRAWDZONE. Bez dopasowania ACK do konkretnego RAW |
| B4 | **Białe zbyt niebieskie** (B/G 1,07), inne AWB/CCM/ton ARC (luka 8) | E1: `arcwin3a=1` (oryginalny Analyzer z AWB, LSCA i kontrastem jak w Windows). CCM, krzywa i adaptacyjne RI nadal liczy Icaros z RAW (HEURYSTYKA); NIESPRAWDZONE |
| B5 | **EXIF:** ISO 125 zamiast 139, czas nie z tej klatki | E1 w APK 9660; poprawka bezwarunkowa przy zgodnym timestampie; NIESPRAWDZONE |
| B6 | Zdjęcie z lampą AUTO nie używa Windows AE (`route=native reason=6`) | wynika z braku lampy (H1); powtórzyć testy z lampą OFF |
| B7 | ARC dla HDR, Fast-n-Fine, LLF (luka 25) | CZĘŚCIOWO; tylko pojedyncze zdjęcie ma pełne wejścia |

## C. Ekspozycja (AEC)

| # | Różnica | Stan |
|---|---|---|
| C1 | AWB wewnątrz AEC (luka 3) | F2 re16.aecawbctl=1 pobiera flagę i etap z Run3A. Zwykły etap 0 daje {0,0}. Domyślnie 0 zachowuje legacy/P3. Metadane skip i zachowanie na telefonie otwarte. |
| C2 | Filtr statystyk przy SensorDG > 1×, lampie i długim czasie (luka 2) | CZĘŚCIOWO (E3 `gainstatsdg`); NIESPRAWDZONE |
| C3 | Pomiar twarzy tył i przód (luka 4) | CZĘŚCIOWO, HEURYSTYKA (E3 dzieli ROI z AWB); NIESPRAWDZONE |
| C4 | AEC w ciemności i z lampą | zależne od H1 i C2 |

## D. Balans bieli i winietowanie (AWB, LSC)

| # | Różnica | Stan |
|---|---|---|
| D1 | AWB tryb 5 i ROI twarzy (luka 7) | F1 wycofał wymuszenie `awbmode5` w AUTO (tryb 0). Tryb 5 to osobny preset ok. 2000 K. Mapowanie UI otwarte, `awbface` bez zmian. |
| D2 | Histereza illuminantów LSC, post-pass IIR, DCC12 (luka 12) | CZĘŚCIOWO (E3 `lsciir`); progi potwierdzone, brak żywych wejść illuminantów; NIESPRAWDZONE |
| D3 | Pakowanie sRGB i cap WB (luka 13) | F1 uwzględnia data_offset, zachowuje znaną kompensację CC40 i pomija podmianę przy nieznanej zamiast utrwalać `off=000/000/000`. `re16.srgb=0` domyślnie. Cap 4096 Q8 i źródło offsetów Clarka nadal NIE 1:1 z Windows. |

## E. Kolor i ton

| # | Różnica | Stan |
|---|---|---|
| E1 | **Vibrance/YBoost** (selektywna saturacja z maską skóry, luka 14) | HEURYSTYKA: SCE40 liniowo przybliża krzywą Windows. Bledszy obraz z testu wynikał z `srgb`, naprawione w E5; NIESPRAWDZONE |
| E2 | **Lokalny kontrast LA40** (luka 19) | HEURYSTYKA (E5): oryginalny MICOPT liczy LUT, ale transport plikiem, bez powiązania z fizyczną klatką. Na tyle LUT wychodzi tożsamościowy, więc efekt dotyczy praktycznie przodu; NIESPRAWDZONE |
| E3 | **LTM** (luka 17) | CZĘŚCIOWO: 6 banków + rejestry HW; otwarte stripe/dual-VFE i ocena przy AE `original` |
| E4 | **Tone/Lux Index** (luka 18) | CZĘŚCIOWO: eksport istnieje, ale w scenie 13.12 nie zadziałał ani razu, bo Windows AE nie było aktywne. Powtórzyć z lampą OFF |
| E5 | **Korekcja martwych pikseli BPC44** (luka 20) | **BRAK**, tylko obserwator |
| E6 | Clarity (`Icaros:0x10171e48`) | BRAK osobnej implementacji w podglądzie |

## F. Szum i ostrość (CPP)

| # | Różnica | Stan |
|---|---|---|
| F1 | CPP tył: 6 ról specjalnych (`video_ihdr`, `video_ihdr_4k`, `hfr_120`, `snapshot_night`, `liveshot_video_ihdr`, `liveshot_video_ihdr_4k`, luka 22) | `cppext=1/2` wgrywa dane Windows dla `video_ihdr` (opt-in), reszta **BRAK** |
| F2 | CPP przód (OV5693, luka 23) | CZĘŚCIOWO: WNR zgodne, ASF z Windows tylko przez `frontasf` (opt-in) |
| F3 | Wyjątek skali `<0,7` w CPP tyłu (luka 21) | drobna różnica |

## G. Ostrość (AF)

| # | Różnica | Stan |
|---|---|---|
| G1 | Wyścig CAF po zdjęciu, mode 2, przejście wideo→zdjęcie (luka 10) | CZĘŚCIOWO (E3 `afresume`); NIESPRAWDZONE |
| G2 | **AF w wideo po zoomie** (luka 32) | HEURYSTYKA `videocropaf`: brak pełnej transformacji viewportu PP/EIS; NIESPRAWDZONE |

## H. Lampa i inny sprzęt

| # | Różnica | Stan |
|---|---|---|
| H1 | **Lampa 3-LED Hill** (`qccamflash8992.sys`): przedbłysk, lampa przy zdjęciu, latarka (luka 29) | **BRAK**, u nas zaślepka GPIO12. E6: przeniesienie łatek z talkman-cam-clean (GPL-2.0) jako wariant jądra; szacunek 7–15 dni |
| H2 | OIS (stabilizacja optyczna) | stan nieustalony (próby `r05-ois` z 19.11); do sprawdzenia |

## I. Przód (OV5693 „Ducati”) i start podglądu

| # | Różnica | Stan |
|---|---|---|
| I1 | **Turkusowy odcień przodu w słabym świetle** (luka 30) | F1b (luka 30) wykazał, że brak mapy 17×13 wyłączał LSCA 33×25. `re16.frontcolor=1` przekazuje mapę przodu według raw_ns (domyślnie 0). W replay FA prawa kartka RGB 87/119/98 → 224/207/181. Sprawdzić światła i kolor na telefonie. |
| I2 | **Pierwsze klatki podglądu tył i przód** (luka 31) | F2: `winstartdrop=1` zastępuje okna AE/WB/LSC licznikiem E2. Przy 0 dostępne stare propy do A/B. Pełny start NIE 1:1 z Windows, telefon otwarty. |
| I3 | Orientacja przodu | `frontorient=1` zgodne z Windows, ale nie jest domyślne (decyzja właściciela) |
| I4 | Lustro podglądu i wideo przodu | nieustalone; do sprawdzenia na scenie z napisem |
| I5 | Profil DNG przodu | BRAK (protokół v5 obejmuje tylko tył) |

## J. Wideo

| # | Różnica | Stan |
|---|---|---|
| J1 | EIS (luka 27) | CZĘŚCIOWO: rdzeń Windows dokładny, błędy w adapterze Clarka |
| J2 | Start nagrywania (luka 33) | ok. 1,2 s (koder i sesja, bez zbędnego opóźnienia po naszej stronie); dodatkowe 2 s z timera aplikacji usuwa `videostart` (HEURYSTYKA, APK 9660) |
| J3 | Tryby iHDR, 4K-iHDR, HFR 120 | dane CPP Windows nie w pełni (F1); nie testowane |

## K. DNG (RAW)

| # | Różnica | Stan |
|---|---|---|
| K1 | NoiseProfile z CMCD, dynamiczny BlackLevel, AsShotNeutral (luka 28) | HEURYSTYKA (`dngwin`): plik pośredni z dopasowaniem po timestampie, AG/DG szacowane z ISO, stały neutral bez rekordu; NIESPRAWDZONE |
| K2 | DNG przodu | BRAK (I5) |

## L. Szybkość, obciążenie, aplikacja

| # | Różnica | Stan |
|---|---|---|
| L1 | Czas zdjęcia (luka 26) | patrz A2 |
| L2 | **Obciążenie CPU i grzanie** (luka 34) | logi dają tylko ok. 0,5% rdzenia; przyczyna główna nieustalona (A5, A6). `quietpreview=1` w propozycji produkcyjnej |
| L3 | Propy diagnostyczne włączone w `vendor.prop` (`wincolourdiag`, `pdafdiag`, `flashtrace`, `wintoneidxdiag`, `winblack`, `winsrgb`, `ispgaincap`) | do wyłączenia (`E4-speed-cpu/production-camera.prop.proposal`) |
| L4 | **Living Images** | wyłączone przez obciążenie (~130% CPU aplikacji); w Windows działają bez takiego kosztu |
| L5 | Wiele funkcji tylko przez propy opt-in | trzeba wybrać zestaw domyślny po testach |
| L6 | Zasoby Windows (ikony, czcionki, dźwięki) w publicznym repozytorium aplikacji ładowane z `/vendor/etc/lumiacamera`, którego ROM nie instaluje | APK budowany z drzewa z wbudowanymi zasobami; do uporządkowania przed publikacją |

---

## Już zgodne z Windows (dla porządku)

Solver AEC z podziałem wzmocnień i watchdogiem (1), limit ekspozycji zdjęcia przodu (5), samodzielny solver AWB (6), CAF/PDAF/Touch-AF (9), LSC z LuxLevel (11), gamma czasowa i bazowa (15, 16), CPP tyłu w 6 zwykłych rolach (21), zoom, wideo 1080p 29,8 kl./s, orientacja przodu z `frontorient=1`.

## Kolejność dalszych prac

1. **Test na telefonie:** APK 9660, włączenie propów E1–E5, scena w dzień, z lampą OFF, zrzuty RAW przodu. Weryfikuje większość pozycji „NIESPRAWDZONE”.
2. **E6: lampa Hill (H1).** Odblokowuje też B6 i C4.
3. **C1** do sprawdzenia na telefonie po F2. **E5 (BPC44)** pozostaje otwarte.
4. **A6:** pomiar czasu i temperatury po zmianie init w F2.
5. **Wymiana heurystyk** (D3, E1, E2, K1) na odtworzenie Windows.
6. **Duża przebudowa A1, A2 i A4** (ZSL, stały worker ARC, sprzętowy JPEG).
