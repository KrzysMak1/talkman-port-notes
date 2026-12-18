# Kolejka prac do aparatu 1:1 z Windows (od najprostszych)

Stan na 18.12.2026. Źródło: `POZOSTALO-DO-1do1-20261217.md` oraz `phone/scene-1217/WYNIKI-1217.md`.
F1 i F1b wykonane offline. Bieżące ustalenia F2 poniżej.
**Zasada (właściciel 18.12):** punkty, które wymagają testu na telefonie, gdy właściciel nie może go zrobić, są pomijane. Wykonawca robi część offline (kod, testy hosta, emulator), a test na telefonie trafia na listę „Testy odłożone” na końcu pliku. Kolejka idzie dalej bez czekania.
Oznaczenia: [telefon] = potrzebny telefon lub scena; [decyzja] = czeka na decyzję właściciela.

## Poziom 1: proste (godziny, jeden plik lub prop)
1. **A3.** Opisy GPU oraz stanu D1, D3 i I1 zaktualizowane w F2.
2. **C1.** F2, `re16.aecawbctl=1` przekazuje flagę i etap Run3A. W etapie 0 zwykłego startu Windows para wynosi {0,0}. [telefon]
3. **I2.** F2, `winstartdrop=1` zastępuje heurystyki `frontstart` i `rearstart`. [telefon]
4. **A6.** F2, `re16.camcpu=1` pozwala demonowi korzystać z A57 podczas strumienia. Pozostały pomiary czasu i temperatury. [telefon]
5. **L3/L5:** propy produkcyjne, czyli wyłączenie diagnostyki i `quietpreview=1` (propozycja w `E4-speed-cpu/production-camera.prop.proposal`). [decyzja]
6. Brakujące testy: wideo 10 s z zoomem i AF, przejście wideo→zdjęcie, sprzętowy JPEG przy zoomie 2×/4× i mniejszym rozmiarze, scena dzienna, twarze. [telefon]

## Poziom 2: średnie (dzień lub etap)
7. **E9a:** F3, pomiar Analyzer offline, re16.arcdiag. [telefon]
8. **BPC44** (luka 20): prawdziwa korekcja martwych pikseli zamiast samego obserwatora.
9. **K1.** F3, ACK + PIX dla stabilnego gainu, fizyczne zastosowanie niepotwierdzone. [telefon]
10. **I5/K2.** F3, DNG przodu v5 i mapa z Kurre po renderze. [telefon]
11. **E6:** Clarity (`Icaros:0x10171e48`) w podglądzie.
12. **F1-CPP:** 5 brakujących ról CPP tyłu (`video_ihdr_4k`, `hfr_120`, `snapshot_night`, liveshot iHDR ×2).
13. Próby lampy z właścicielem (`E7-full-flash/PROCEDURA-TESTU.md`), potem B6/C4 (AEC z lampą). [telefon]
14. Przekazanie mieszanki lampy (RG,BG) do AWB.

## Poziom 3: trudne (wymiana heurystyk na odtworzenie Windows, RE)
15. **E1:** pełna krzywa YBoost z maską skóry zamiast liniowego vibrance.
16. **E2:** LUT LA40 przypięty do klatki zamiast przekazywania przez plik.
17. **D3:** cap WB z możliwości sterownika (`0x452100`/`0x539028`) zamiast 4096 Q8.
18. **B2:** mapa LSC do ARC liczona jak w Windows.
19. **B4:** wejścia 3A dla ARC z tej samej klatki co w Windows.
20. Lampa: pełny LUT tablicy B, potwierdzenie progu AUTO, prądy Windows 2–2,4 A po pomiarach termicznych. [telefon]
21. **H2:** ustalenie stanu OIS.
22. Red-eye: odczyt wartości tuningu (dalsze RE).
23. **L4:** Living Images po zmniejszeniu kosztu (~130% CPU). [decyzja]

## Poziom 4: przebudowa architektury
24. **E9b–E9d / A2:** stały worker ARC z rozgrzewaniem i podbiciem taktowania na czas zdjęcia. [decyzja]
25. **A1 (ZSL):** zdjęcie z klatki z chwili naciśnięcia migawki.

Każdy punkt robimy tak jak dotychczasowe etapy: brief według `rear-fix/codex-stages/COMMON.md`, wykonawca **tylko Codex, model `gpt-6.3-astra`** (effort dobrany do zadania: proste low/medium, typowe etapy high, trudne RE xhigh). Wyjątkowo dla tej kolejki (właściciel 18.12) przy limicie Codexa Sonnet NIE przejmuje pracy: czekamy na odnowienie Codexa, praca offline, wgranie na telefon tylko po zgodzie właściciela.

## Testy odłożone (do zrobienia razem z właścicielem)
- **F3 I5/K2.** A/B dngfront=0/1 z dngwin, frontcolor i oboma arc_dng. Zachować frontowy DNG, log z kolejnością renderu i zapisu, pakiet, Kurre, dngwin-meta i dng-front-lsc. Sprawdzić zgodność ts, CFA GRBG, BLC i 3300 wartości OpcodeList2, także ścieżkę bez mapy.
- **F3 K1.** Po restarcie usług dngwin=1, dngregs 0/1 dla A/B, stałe ISO i skoki EV. Porównać RE16_DNG_GAIN, FRAME_META, ACK, AVC, dng-pix, dngwin-meta i tagi RAW. Zmierzyć odsetek iso-fallback i pedestał w ciemności.
- **F3 E9a.** A/B po 10 zdjęć Analyzer bez zoomu, arcdiag i arcdirect 0/1, E8 oddzielnie. Zebrać RE16_ARC_TIME i ARC_STAGE po PID, NV12 z tego samego RAW, medianę/p90, temperatury i powrót wizjera. [Procedura F3](rear-fix/codex-stages/F3-dng-pomiar/RAPORT.md).
- **F2 A6, luka 35.** Sceny A i B, re16.camcpu=0/1, po 60 s na kamerę, wyrównana temperatura początkowa. Sprawdzić RE16_CAMCPU active=1/0 rc=0 i rzeczywiste maski wszystkich TID (0-2 → 0-2,4-5 → 0-2), też po przełączeniu kamer i restarcie. Zebrać log, AVC, top -H, temperatury, częstotliwości, FPS, czasy AF, zdjęcia i powrotu wizjera. [Procedura F2](rear-fix/codex-stages/F2-poziom1/RAPORT.md).
- **F2 I2.** Sceny A/B, winstartdrop 0/1 po restarcie usług przy frontstart=rearstart=1. Po trzy starty i przełączenia. Zachować pierwsze 15 klatek YUV, film, log i SOF/AXI. Dla 1 oczekiwane RE16_WIN_START_DROP frames=0 oraz init_frame_drop=0 bez phase=fast WB. Sprawdzić clipping i zbieżność.
- **F2 C1.** A/B obu kamer w scenach A i B, AUTO bez lampy, windowsae=2, quietpreview=0, aecawbctl 0/1 przy aecawb=0 i 1. Sprawdzić route=original, RE16_AEC_AWB_CONTROLS source=Run3A i parę 0/0 w etapie 0, reakcję na zmianę światła. Zachować logi AE/AWB, PNG i nagranie startu.
- **F1b, 30/I1, przód.** Scena B i A, pojedynczy Analyzer 2592×1944 bez zoomu i lampy, porównać `re16.frontcolor=0/1` po osobnych startach usługi. Przy 1 sprawdzić `RE16_ARC_HAL_LSC … sent=1 … camera=1` i `grid=matched camera=1` z tym samym raw_ns, `RE16_ARC_LSC input=Camera2 width=17 height=13 camera=1`, `ARC_REQUEST … status=0`. Zebrać log, JPEG, DNG, PNG, pakiet, Kurre i mapę. Zmierzyć kartkę w środku i rogach, B/G, czerń i udział Y≥250. [Procedura F1b](rear-fix/codex-stages/F1b-front-turkus/RAPORT.md#telefon).
- **F1, czerń i awbmode5.** A/B `re16.srgb=0/1` przy `quietpreview=0` i `winsrgb=1`; oczekiwane `RE16_SRGB_IOCTL … off=…` z zachowanym tripletem albo `RE16_SRGB_OFFSETS_SKIP`. Podgląd tyłu AUTO przy starym `awbmode5` 0 i 1: w obu `windowsMode=0`, CCT ok. 2800 K w świetle żarowym.

## Harmonogram etapów Codex (`gpt-6.3-astra`), po kolei, jeden naraz
Briefy w `rear-fix/codex-stages/<etap>/BRIEF.md`. Każdy etap zaczyna się po sprawdzeniu poprzedniego (testy powtórzone poza piaskownicą). Przy limicie Codexa czekamy na reset.
| Etap | Punkty kolejki | Effort | Stan |
|---|---|---|---|
| F1-scena1217 | czerń off=000, awbmode5 | high | zrobiony offline |
| F1b-front-turkus | turkus przodu (brak mapy LSC) | xhigh | zrobiony offline |
| F2-poziom1 | 1–4: opis A3, C1, I2, A6 | high | wykonany offline, pomiary odłożone, ograniczenia regresji w RAPORT.md |
| F3-dng-pomiar | 7, 9, 10: E9a, K1, DNG przodu | high | w toku |
| F4-isp-bpc-clarity | 8, 11: BPC44, Clarity | high | zaplanowany |
| F5-cpp-role | 12: role CPP tyłu | high | zaplanowany |
| F6-lampa-awb | 14 (+offline 13, 20): lampa→AWB, B-table, próg AUTO | high | zaplanowany |
| F7-kolor-heurystyki | 15–17: YBoost, LA40 per klatka, cap WB | xhigh | zaplanowany |
| F8-arc-wejscia | 18–19: LSC i 3A dla ARC jak Windows | xhigh | zaplanowany |
| F9-ois-redeye | 21–22: OIS, red-eye | xhigh | zaplanowany |
| F10-architektura-plan | 24–25: projekt stałego workera i ZSL (bez wdrożenia) | xhigh | zaplanowany |
Pominięte do decyzji właściciela: 5 (propy produkcyjne), 23 (Living Images), wdrożenie 24–25. Testy na telefonie: sekcja „Testy odłożone”.
