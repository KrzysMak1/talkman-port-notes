# Aparat Lumii 950 (talkman): stan portu LineageOS 19.1 wobec Windows 10 Mobile

## Korekta F2 z 18.12.2026 (offline)

- **A3** ARC działa na GPU przez prywatną warstwę D3D11→GLES (57 shaderów DXBC przetłumaczonych przez HLSLcc). [Plan GPU](PLAN-GPU-ARC.md) i [replay F1b](rear-fix/codex-stages/F1b-front-turkus/RAPORT.md) potwierdzają tor, nie identyczność Adreno z Mesa.
- **D1** F1 wycofał wymuszenie `awbmode5` w AUTO (tryb 0). Tryb 5 to osobny preset ok. 2000 K. Mapowanie UI otwarte, `awbface` bez zmian.
- **D3** F1 uwzględnia data_offset, zachowuje znaną kompensację CC40 i pomija podmianę przy nieznanej zamiast utrwalać `off=000/000/000`. `re16.srgb=0` domyślnie. Cap 4096 Q8 i źródło offsetów Clarka nadal NIE 1:1 z Windows.
- **I1** F1b (luka 30) wykazał, że brak mapy 17×13 wyłączał LSCA 33×25. `re16.frontcolor=1` przekazuje mapę przodu według raw_ns (domyślnie 0). W replay FA prawa kartka RGB 87/119/98 → 224/207/181. Sprawdzić światła i kolor na telefonie.

Testy na telefonie pozostają otwarte. [F1](rear-fix/codex-stages/F1-scena1217/RAPORT.md) opisuje scenę 17.12. Poniżej historyczny stan z korektami A3 i wskazanych wierszy F1–F2.

Stan na 14.12.2026, wieczór. Źródła:
- mapa luk `rear-fix/neon-p3/LUKI.md` (35 pozycji);
- testy w scenie z 13.12 (`phone/scene-1213/WNIOSKI.md`);
- raporty etapów E1–E4 (`rear-fix/codex-stages/`);
- pomiary pierwszych klatek (`rear-fix/front-colour-start/RAPORT.md`).

**Ocena ogólna:** ok. **70% zgodności z Windows** i ok. **90% jako zwykły, używalny aparat**. To szacunek na podstawie listy luk i testów, a nie wynik pomiaru.

---

## 1. Co jest na telefonie dzisiaj

- **Wgrane pakiety:** 8, od `deploy-1212` do `deploy-1213c`. Jądro ma stałe `camif pad` dla przedniej kamery.
- **Włączone na próbę wszystkie 25 propów RE16.** Szybki test 13.12 przeszedł:
  - zdjęcie tyłem 4992×3744, zapis w 14 s;
  - przód prosto, zapis w 8 s;
  - wideo 1080p;
  - 0 crashy.
- **Living Images wyłączone:** CPU aplikacji spadło ze ~130% do ~27%.
- **Gotowe offline, jeszcze niewgrane:** E1, E2, E3 i E4. E5 trwa.
- **Ustalenie z właścicielem:** wgranie zbiorczego pakietu E1–E5 z nowym APK nastąpi po zakończeniu E5.

## 2. Architektura: u nas a w Windows

Sprzęt jest ten sam (Snapdragon 808: VFE/ISP, CPP, koder wideo i JPEG, Adreno 430). Różni się warstwa programowa między sprzętem a obrazem.

| Warstwa | Windows 10 Mobile | Nasz port |
|---|---|---|
| Sterowniki matryc (IMX230 tył, OV5693 „Ducati” przód) | Microsoft/Qualcomm | jądro Qualcomm `camera_v2` + biblioteki matryc z Moto X Style („Clark”) |
| ISP (VFE) i CPP | sprzęt, tuning Microsoftu | ten sam sprzęt, tuning Motoroli podmieniany na dane Windows (gamma, LTM, LSC, CPP, kolory) |
| 3A (AEC/AWB/AF) | `qccamcore` natywnie w procesie aparatu | **oryginalny kod Windows** (`qccamcore`) w procesach `talkman-stock-awbd/afd`, w odtworzonym środowisku Windows; wynik trafia do demona Qualcomma. Ten sam algorytm, ale z narzutem |
| Zdjęcie „Rich Capture” (Icaros/ARC) | stale działający proces, analiza na GPU (Direct3D), ZSL, sprzętowy JPEG | GPU D3D11→GLES, oryginalny `Icaros` przez `talkman-icarosd`; proces startuje przy każdym zdjęciu, nowe ujęcie RAW zamiast ZSL, programowy JPEG |
| Wideo | koder sprzętowy, EIS w ISP | ten sam koder przez Android; EIS na rdzeniu Windows, ale adapter z Clarka ma błędy |
| Lampa | sterownik Hill (`qccamflash8992.sys`) | brak (tylko zaślepka GPIO12) |
| Rozmieszczenie CPU | proces aparatu na szybkich rdzeniach | domyślnie 3 rdzenie A53 dla qcamerasvr, od F2 opt-in A57 (luka 35) |

## 3. Zgodność obszarami (według LUKI.md)

Oznaczenia stanu:
- **zgodny** – odtworzone 1:1, często włączane propem;
- **częściowo** – część zrobiona albo heurystyka;
- **brak** – nic nie zrobiono.

### Ekspozycja (AEC)
| # | Element | Stan |
|---|---|---|
| 1 | Solver, podział wzmocnień, watchdog | **zgodny** |
| 5 | Limit czasu zdjęcia przodu 133/200 ms | **zgodny** |
| 2 | Filtr statystyk przy DG > 1×, lampie, długim czasie | częściowo (E3) |
| 3 | AWB wewnątrz AEC | F2, `re16.aecawbctl=1` przekazuje flagę i etap Run3A, zwykle {0,0} w etapie 0. Harmonogram częściowy. |
| 4 | Pomiar twarzy tył i przód | częściowo, NIE 1:1 |
| 25 | Ekspozycja i EXIF zdjęcia ARC | częściowo: E1 dodaje `arcstill` (osobny przebieg solvera dla zdjęcia, dotąd stałe ~33 ms) i EXIF z właściwej klatki |

### Balans bieli i winietowanie (AWB, LSC)
| # | Element | Stan |
|---|---|---|
| 6 | Samodzielny solver AWB | **zgodny** |
| 11 | LSC z LuxLevel | **zgodny** |
| 7 | AWB tryb 5 i twarz | F1 wycofał awbmode5 w AUTO, awbface bez zmian. Mapowanie UI otwarte. |
| 12 | Histereza illuminantów LSC | częściowo (E3) |
| 8 | AWB, CCM i LSC w zdjęciu ARC (siatka 17×13) | częściowo, NIE 1:1 (E1: `archallsc`, `arcwin3a`) |

### Ostrość (AF)
| # | Element | Stan |
|---|---|---|
| 9 | CAF, PDAF, Touch-AF | **zgodny** |
| 10 | Wyścig CAF po zdjęciu i przy zmianie trybu | częściowo (E3) |
| 32 | AF w wideo po zoomie | NIE 1:1 (`videocropaf`) |

### Kolor i ton
| # | Element | Stan |
|---|---|---|
| 15, 16 | Gamma czasowa i bazowa | **zgodny** |
| 13 | CCM i pakowanie sRGB | F1 chroni offsety CC40 przy off=000. Cap 4096 Q8 i źródło kompensacji NIE 1:1. |
| 14 | Vibrance / YBoost | częściowo, NIE 1:1; w scenie podgląd był bledszy (E5) |
| 17 | LTM | częściowo (E5) |
| 18 | Tone/Lux Index | **brak** (E5) |
| 19 | Lokalny kontrast LA40 | **brak**, tylko obserwator (E5) |
| 20 | Korekcja martwych pikseli BPC44 | **brak** |

### Szum i ostrość obrazu (CPP)
| # | Element | Stan |
|---|---|---|
| 21 | CPP tył, 6 zwykłych ról | **zgodny** |
| 22 | CPP tył, 6 ról specjalnych (iHDR, 4K-iHDR, HFR, noc) | **brak** |
| 23 | CPP przód | częściowo (WNR tak, ASF nie) |

### Przód i start
| # | Element | Stan |
|---|---|---|
| 30 | Turkus przodu | F1b potwierdził przyczynę w replay GPU, `frontcolor=1` dostarcza brakującą mapę 17×13. Otwarty test telefonu. |
| 31 | Pierwsze klatki podglądu | F2, `winstartdrop=1` zastępuje okna AE/WB/LSC licznikiem E2. Pełny start NIE 1:1. |
| – | Orientacja przodu | potwierdzone: `frontorient=1` daje zdjęcie jak w Windows |

### Wideo, szybkość, obciążenie
| # | Element | Stan |
|---|---|---|
| 27 | EIS | częściowo: rdzeń dokładny, błędy w adapterze |
| 26 | Czas zdjęcia | NIE 1:1: plik po 13,6–19,3 s, podgląd wraca po 6–8 s; Windows <1 s |
| 33 | Start wideo | ~1,2 s od pliku do pierwszej klatki; dodatkowe 2 s dawał timer w aplikacji (`videostart`) |
| 34 | Obciążenie CPU podglądu | demon 25–73% CPU, telefon do 49,5 °C; logi to tylko ~0,5% rdzenia |
| 35 | Demon na A53 | F2, `camcpu=1` dopuszcza A57 podczas strumienia, koszt cieplny do pomiaru. |

### Inne
| # | Element | Stan |
|---|---|---|
| 28 | DNG zgodne z Windows | częściowo: `dngwin`, wymaga APK; przód bez profilu |
| 29 | Lampa Hill | **brak** (E6; szacunek 7–15 dni) |
| 24 | Mapowanie sigmy na CPP | nie dotyczy (osobne tory w Windows) |

**Podsumowanie mapy:**
- około 10 pozycji zgodnych;
- około 17 częściowych, z czego wiele to heurystyki NIE 1:1;
- w zestawieniu z 14.12 do braków zaliczono AWB w AEC, Tone Index, LA40, BPC44, CPP ról specjalnych, lampę i pełne zdjęcie z ZSL. Po F2 AWB w AEC ma status częściowy.

## 4. Wyniki testów w scenie (13.12) – najważniejsze różnice widoczne dla użytkownika

1. **Zdjęcie tyłem ciemniejsze od podglądu** (średnia jasność 86 wobec 154) i z mocną winietą (rogi na 49–60% jasności środka). E1 dostarcza siatkę LSC i ekspozycję zdjęcia jak w Windows.
2. **Białe na zdjęciu zbyt niebieskie** (B/G 1,07), ekspozycja zawsze ~33,25 ms, a ISO w EXIF się nie zgadza (RAW 139, EXIF 125). E1 to poprawia.
3. **`vibrance` i `srgb` dają bledszy podgląd** zamiast żywszego. Naprawia to E5.
4. **AF w wideo po zoomie** był odrzucany (`reason=viewport`). Prop `videocropaf` jest wgrany, ale niesprawdzony.
5. **Szybkość i ciepło:** zdjęcie 14–17 s, start wideo ~3 s (z timerem), demon 25–73% CPU, do 49,5 °C.
6. **Działa dobrze:** zoom, wideo 1080p (29,8 kl./s), przód prosto z `frontorient=1`, brak crashy, start przodu bez prześwietlenia (runda 4).

## 5. Prace w toku

| Etap | Zakres | Stan |
|---|---|---|
| E1 | zdjęcie ARC: LSC 17×13, ekspozycja zdjęcia, AWB/CCM, EXIF | offline gotowe, czeka na telefon |
| E2 | start 1:1, turkus przodu, orientacja | offline gotowe, czeka na telefon |
| E3 | AF po zdjęciu i w wideo, AWB z twarzą, histereza LSC | offline gotowe, czeka na telefon |
| E4 | szybkość zdjęcia i startu wideo, CPU, propy produkcyjne | offline gotowe (Sonnet), czeka na telefon |
| E5 | LA40, sRGB/vibrance, LTM, Tone Index, DNG w ARC | **trwa** (Sonnet) |
| E6 | lampa Hill jako wariant jądra | po E5 |

**Kolejne kroki:**
1. Po E5 złączenie łatek aplikacji: `scene-fixes`, `dngwin` i E4 (zawierający E1). Łatka E4 koliduje z `scene-fixes` w `LumiaArcJpeg.java` i `LumiaWindowsArc.java`.
2. Podpisanie APK obecnym kluczem, pakiet E1–E5 z kopią plików z telefonu, wgranie i test w scenie. Pakiet zawiera nową politykę SELinux z E1, więc jest bardziej ryzykowny niż poprzednie.

**Limity wykonawców:**
- Codex: tygodniowy limit wyczerpany do 19.12, ok. 9:00;
- Neon: do 18.12, ok. 18:20;
- Sonnet w Antigravity: do 19.12, ok. 11:45.

Do tego czasu etapy robi Sonnet w Claude Code.

## 6. Narzędzia bez telefonu (od 14.12)

`work/w10m-emulator-20261214/README.md` opisuje dwie ścieżki:
- **A:** oryginalny kod ARM z MainOS Lumii w Unicorn. Daje solver AEC `qccamcore`, `Icaros`, odczyt rejestru i `arm-call.sh` do wywołania dowolnej funkcji. Wyniki zgadzają się z testami E1.
- **B:** oficjalny emulator SDK W10M x86 (build 15254) w QEMU/KVM, startuje do ekranu Start. Nie ma w nim sterowników ani bibliotek aparatu Lumii.

## 7. Co dzieli nas od 1:1 (w kolejności wpływu)

1. **Ścieżka zdjęcia:** brak ZSL, ARC startuje przy każdym zdjęciu, zimny start EGL i shaderów GPU, programowy JPEG. To jedyna duża różnica architektury. Zmiana wymaga przebudowy; po E6.
2. **Lampa Hill:** sprzęt nieobsługiwany.
3. **Kolor i ton:** LA40, Tone Index, vibrance/sRGB, BPC44 (E5 i dalej).
4. **Heurystyki zamiast Windows:** start podglądu, część AWB/sRGB, czas zdjęcia. Każda jest oznaczona w LUKI.md.
5. **Narzut uruchamiania kodu Windows obok demona Qualcomma:** obciążenie CPU, ciepło i rdzenie A53.
6. **Weryfikacja:** wiele poprawek (E1–E4) nie było jeszcze na telefonie. Część ocen „zgodny” pochodzi z testów offline.
