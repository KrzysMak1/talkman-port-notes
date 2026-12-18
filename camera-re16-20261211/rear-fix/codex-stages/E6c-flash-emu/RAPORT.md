# E6c-flash-emu - poprawiona emulacja lampy Hill (algorytm B, AUTO, preflash/main) - Lumia 950 / talkman

Wykonawca: Sonnet (sam, Codex niedostepny). Praca offline (bez adb/telefonu/commitow). E6, E6b, out/ i android-19 nietkniete (E6 sprawdzone SHA256SUMS).
Material pochodny od Microsoft (inputs/, ghidra/, cache/) tylko lokalnie (`LOCAL-ONLY.md`). Wszystko "NIE 1:1 z Windows" oznaczone ponizej.

## 0. Wynik w pigulce

| Cel | Status | Kluczowe |
|---|---|---|
| 1. Algorytm B | **UZYSKANY** (dla DOMYSLNEGO NVM, nie egzemplarza wlasciciela) | przyczyna bledu E6b znaleziona i naprawiona; LUT 10542 wierszy; prady 3 LED i (RG,BG)/CCT; skrypt przeliczenia z przyszlego zrzutu NVM |
| 2. Prog AUTO | **WZOR POTWIERDZONY**, wartosc progu dla egzemplarza: nie odczytana | LED AUTO = lux_idx >= prog (0x63ceb4); iFlashUseThreshold=250 jako prog = hipoteza |
| 3. Red-eye | **NIE UZYSKANE** | wzor impulsow znany, wartosci tuningu nie (dokladnie dlaczego - sekcja 4) |
| 4. Preflash vs main | CZESCIOWO | te same prady B; timeout preflashu (wzor+tabela) potwierdzony; stosunek mocy z tuningu nie |
| 5. AWB/LSC z lampa | CZESCIOWO | wartosci DCC wlasciciela odczytane; FlashImpact/FlashRG/scoreFlash to wyjscia runtime |

## 1. Algorytm B

**Przyczyna (systematycznie, z dowodem).** E6b wywolywal `e.call(0x409dc0, ..., max_insn=400_000_000)`. `uc.emu_start(count=N)` konczy sie **cicho** po N instrukcjach, bez wyjatku.
Budowa LUT (0x42c034: 9261 kombinacji pradow x ~400 probek widma) potrzebuje ok. 2,3 mld instrukcji, wiec emulacja konczyla sie w srodku 0x42c034 (PC=0x42d4be),
a w obiekcie B zostawaly wartosci z konstruktora: B+0x5c=0, B+0x60=0x242d. Stad "puste tablice" i brak "B algo perf" w logu. Hipotezy odrzucone: brakujacy import/atrapa (importy
ntoskrnl nie sa wolane w tej sciezce; hits tylko log/alloc/free/time), blad VFP/NEON (wyniki 0x42dcfc w emulacji == niezalezny port Pythona), zla struktura wejscia (widma 401x3 niezerowe, normalizowane do 1).
Dowod: test w `run-checks.sh` (limit 400M -> wyjatek z PC w 0x42c034, B+0x5c==0), a z limitem 6 mld: "B zbudowany w 152 s, LUT: 10542 wierszy x 25 kolumn".
Poprawki emulatora (`scripts/hill_emu.py`): (a) `call()` zglasza blad, gdy funkcja nie doszla do konca; (b) hooki kodu tylko na adresach atrap (poprzednio na kazdej instrukcji; inicjalizacja 0x42ba28: 100 s -> 2,4 s);
(c) poprawiony model odczytu NVM (rejestr 0x0a = adres strony 0x10..0x40, bajty NVM = adres-0x10; przed poprawka sciezka z zrzutu NVM nie dzialala).

**Co robi B (z dekompilacji 0x42ba28/0x42c034/0x42dcfc, potwierdzone emulacja).** Z 3 widm LED z NVM i strumieni nominalnych (domyslny NVM: 115/133/155 lm) buduje widma na poziom pradu (26 krokow po 50 mA),
sumuje 21^3 kombinacji (<=1200 mA/LED, suma <=2400 mA), liczy dla kazdej (x,y), CCT, (R/G,B/G)*256 sensora i strumien, zostawia te o strumieniu >200 (LUT B+0x5c, 10542 wierszy x 25 kolumn).
Rozwiazanie 0x42dcfc: najblizszy (RG,BG) zadania (odleglosc euklidesowa, kolumny 15/16), z 10 najblizszych wybiera ten o najwiekszym strumieniu. Kolumna 0 -> rejestr 04, 1 -> 02, 2 -> 03 (0x40859c).
Port Pythona (`hill_b.py: solve_py`) == oryginalne 0x42dcfc w emulacji na 12 celach (test), port mieszanki `mix()` == kolumny LUT (<1e-3).

**Wynik dla DOMYSLNEGO NVM** (`calib/hill-b-default.json|md`; NIE egzemplarz wlasciciela - jego NVM nigdy nie zrzucony):
LED0 (rej 04, 115 lm): ~2200 K (bursztyn); LED1 (rej 02, 133 lm): ~3300 K (cieply); LED2 (rej 03, 155 lm): zimny/niebieski (~15000 K). Zakres osiagalny: RG 100-230, BG 78-202, CCT 2417-8986 K, suma 1000-2400 mA.
Przyklady (prady mA rej04/rej02/rej03; zadanie = cialo czarne T przeliczone na (RG,BG) sensora; NIE 1:1 - cele Windows nieznane):

| T cel | prady 04/02/03 | suma | uzyskane CCT |
|---|---|---|---|
| 2700 K | 1200/250/50 | 1500 | 2604 |
| 4000 K | 1150/100/400 | 1650 | 3721 |
| 5000 K | 1200/0/800 | 2000 | 4912 |
| 6500 K | 800/0/1200 | 2000 | 6686 |

Od-konca-do-konca (SetFlash tryb 2 na oryginalnym kodzie, preflash faza 2 i main faza 4): prady po budzecie baterii zaleza od probki obciazenia S: dla S<=2500 mA pelne prady B, S=3000 -> ok. -15%, 3500 -> ok. 55%, 4000 -> ok. 25-30%, 4300 -> 250-350 mA lacznie.
**Main flash uzywa TYCH SAMYCH pradow co preflash** (bufor 0x44478a, budzet liczony raz) - rej06 rozni sie (0x58|stopien vs sam stopien). Pelne tabele w JSON/MD.
**Przeliczenie po zrzucie NVM:** `scripts/recalc-from-nvm.sh PLIK` (64 B bin lub hex; ~2,5 min; odrzuca NVM z (bajt[1]&0xF)!=4 jak sterownik) -> `calib/nvm-owner/hill-b-nvm-<sha>.json|md`.
Sciezka z plikiem zweryfikowana: NVM = domyslny podany jako plik daje identyczna strukture rozwinieta oraz wszystkie tabele (rownosc JSON, 169 s; `RUN_SLOW=1 run-checks.sh` powtarza).

## 2. Prog AUTO (potwierdzony emulacja oryginalnych funkcji)

Lancuch: ELFS Config 0x53a238 (cooldown -> tryb OFF) -> AEC `aec_process_preview_and_video` 0x645250 liczy `aec+0x8f80 = aec_get_flash_mode` (0x63c518) przy led_state==0.
`aec_get_flash_mode`: stroboskop (xenon) -> 2; **LED: tryb ON(2) albo AUTO(1) i 0x63ceb4 -> 1**; inaczej 0.
**0x63ceb4 (LED, dotyczy Hill): brak lampy gdy `lux_idx(aec+0x80e0) < prog(aec+0x7c0)` i led_state != 1; w przeciwnym razie lampa.** (lux_idx wyzszy = ciemniej; w preflashu led_state=1 zawsze TAK.)
Stroboskop xenon 0x63cef0 (NIE Hill): `g0_q8/snap_fps_q8 <= cur_lines*256/(lines_per_frame*preview_fps_q8) * cur_gain` (g0 = pierwsza pozycja tabeli ekspozycji).
Potwierdzenie: Unicorn na syntetycznej strukturze AEC, 60 + 96 + 400 probek, 0 rozbieznosci (`auto_flash.py`); tabela lux_idx -> decyzja w `calib/flash-ae.md`.
**Czego brak:** zrodla progu aec+0x7c0 (parametry AEC +0xd4e4). iFlashUseThreshold=250 (DCC) jest parsowany przez NIPS (0x45e4a0) i ustawiany przez ELFS (0x53ec8c); hipoteza, ze to ten prog lux_idx (skala Qualcomm ~0..500), **bez dowodu zapisu**.
Przy hipotezie: AUTO wlacza lampe gdy lux_idx >= 250.

## 3/4. Preflash vs main, timeout, red-eye

* Timeout preflashu (0x64469c, zweryfikowane 600 przypadkow): koniec gdy >=4 klatek i >=3 klatki z luma w tolerancji, albo gdy licznik klatek > 1,5*fps_podgladu + 3 ("LED pre-flash timeout!"); x z 0x63c0ec = fps podgladu. Tabela: 30 fps -> 49 klatek (1,63 s), 24 -> 40, 15 -> 26 (1,73 s), 10 -> 19, 7,5 -> 15 (2,0 s).
* Tablica biasu LED (0x63d778): luma_on/(luma_off*1,03^(dIdx)), stale inicjalizacji AEC (min_luma 3, k_cap 12, percentyl 0,16, ...) w `flash-ae.json`; stosunek mocy preflash:main = aec+0x7c8/aec+0x7c4 z parametrow - **nie odczytany**.
* FrameTable.FlashEnabled/FlashEvShift (0x4c0bdc): wlasciwosci zadania przechwycenia (Nips3A.Bracketing.RichCapture/FnF), nie tuning - nie ma wartosci offline.
* **Red-eye (cel 3) - nieudane.** Wzor: (+0x65dc + 1) impulsow, ON +0x65e8 ms, OFF +0x65e0 ms, na koncu 300 ms; wymaga property red-eye=1 i +0x65d8 != 0. DCC wlasciciela nie ma pol red-eye (przejrzane wszystkie nazwy komponentow),
  a stale 0x65d8/65dc/65e0/65e8 wystepuja w kodzie wylacznie w odczycie 0x41e2dc - struktura jest wypelniana posrednio (implementacja ITuningDataAlg; slot 0 interfejsu z 0x43c248). Potrzeba: dekompilacja tej implementacji
  i jej zrodla danych albo dzialajacego NIPS (emulate_nips.py abortuje na PsCreateSystemThread). Nie zgaduje wartosci.

## 5. AWB/LSC z lampa

DCC wlasciciela: iFlashDesaturationStrength=0, iFlashColorFaultDesaturationStrength=0, iNVMSensFlashCorrection=[255,0]; 8 siatek LSC 20x15 dla iluminantow [6,5,3,18,19,0,20,22] (ID 5 i 22 tylko w LSC, nie w CCM - kandydaci na tablice lampy: HIPOTEZA).
FlashImpact/FlashRG/FlashBG (0x469a10) i scoreFlash/interpWghtFlash (0x46a574) to **wyjscia** AWB/LSC w runtime; wejsciem od lampy jest (RG,BG) mieszanki z KMD = nasze `achieved_rg/bg` (calib/hill-b-default.json). NumberOfFlashLSCTables siedzi w blobie LSC.Tuning (186 B) - nie wyodrebniony.

## 6. Wplyw na E6 i nastepny krok

* E6 (jeden stopien LOW/HIGH, torch) nie zmienia sie: nic w tych wynikach nie jest zmierzone na sprzecie. Nowe: Windows miesza 3 LED wg (RG,BG) ambientu - E6 ma pojedynczy kanal, wiec **balans bieli lampy w E6 bedzie inny niz w Windows** (do udokumentowania w LUKI.md, nie zmienialem).
* Prady B wymagaja NVM wlasciciela: po zrzucie 64 B (E6d-hill-nvm?) uruchomic `scripts/recalc-from-nvm.sh`; do tego czasu tabele sa dla NVM domyslnego.
* Proponowany krok E6e: (1) dekompilacja ITuningDataAlg::GetAECTuningParameters i zrodla +0xd4e4/+0xd4e8/+0x65d8.. (red-eye, prog AUTO, stosunek mocy); (2) pomiar mA/poziom (hardware) z E6b; (3) dopiero potem opcjonalne propy `re16.flash.*` (prog lux_idx z hipotezy 250, timeout preflashu 1,5*fps+3).

## 7. Testy i pliki

`run-checks.sh`: **12/12 PASS** (`logs/run-checks.out`; wersja SLOW z przebudowa B ze sciezki NVM: `logs/run-checks-slow.out`).
Pliki: `calib/hill-b-default.json|md`, `calib/flash-ae.json|md`, `calib/flash-ae-auto.json`, `scripts/{hill_emu,hill_b,b_grid,auto_flash,flash_ae,core_emu,find_imm,run_grid}.py`, `scripts/recalc-from-nvm.sh`, `ghidra/{range_*.c,ctx*.c,awbflash.c,scripts/*.java}` (lokalnie), `cache/` (lokalnie).

## 8. Czego nie udalo sie

Red-eye (wartosci), zrodlo progu AUTO i stosunek mocy preflash:main (tuning), liczba tablic LSC lampy, NVM Hill wlasciciela (sprzet), weryfikacja sprzetowa. Poza tym: tabela budzetu baterii zalezy od zalozonej probki obciazenia S.
