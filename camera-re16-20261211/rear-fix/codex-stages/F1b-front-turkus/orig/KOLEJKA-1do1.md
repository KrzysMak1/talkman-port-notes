# Kolejka prac do aparatu 1:1 z Windows (od najprostszych)

Stan na 18.12.2026. Źródło: `POZOSTALO-DO-1do1-20261217.md` oraz `phone/scene-1217/WYNIKI-1217.md`.
Teraz w toku jest **F1-scena1217** (Codex): offsety sRGB `off=000`, `awbmode5` i turkus przodu. Kolejka rusza po F1.
**Zasada (właściciel 18.12):** punkty, które wymagają testu na telefonie, gdy właściciel nie może go zrobić, są pomijane. Wykonawca robi część offline (kod, testy hosta, emulator), a test na telefonie trafia na listę „Testy odłożone” na końcu pliku. Kolejka idzie dalej bez czekania.
Oznaczenia: [telefon] = potrzebny telefon lub scena; [decyzja] = czeka na decyzję właściciela.

## Poziom 1: proste (godziny, jeden plik lub prop)
1. Poprawić opis A3 (ARC już działa na GPU) w `ROZNICE-APARAT-vs-WINDOWS.md` i w raporcie stanu.
2. **C1:** u nas `preview_control=1` jest na sztywno (`windows_aec/aec_live.c:260`), Windows używa `controls={1,0}`. To błąd po naszej stronie.
3. **I2:** zamienić heurystykę `frontstart`/`rearstart` na licznik Windows `winstartdrop` (licznik jest gotowy z E2).
4. **A6:** wypuścić `qcamerasvr` z trzech rdzeni A53 na szybkie rdzenie: zmiana w init i pomiar czasu oraz temperatury. [telefon]
5. **L3/L5:** propy produkcyjne, czyli wyłączenie diagnostyki i `quietpreview=1` (propozycja w `E4-speed-cpu/production-camera.prop.proposal`). [decyzja]
6. Brakujące testy: wideo 10 s z zoomem i AF, przejście wideo→zdjęcie, sprzętowy JPEG przy zoomie 2×/4× i mniejszym rozmiarze, scena dzienna, twarze. [telefon]

## Poziom 2: średnie (dzień lub etap)
7. **E9a:** pomiar czasu workera ARC (wstęp do E9c).
8. **BPC44** (luka 20): prawdziwa korekcja martwych pikseli zamiast samego obserwatora.
9. **K1:** `dngwin` z dokładnymi AG/DG klatki zamiast szacowania z ISO.
10. **I5/K2:** DNG przodu.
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
- (uzupełniane przez kolejne etapy: punkt, co zmierzyć, oczekiwane linie logu)
