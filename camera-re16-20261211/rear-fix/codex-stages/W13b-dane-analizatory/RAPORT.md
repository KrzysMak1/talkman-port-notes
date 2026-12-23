# W13b • Sonnet (W13b) • raport

## Stan i następny krok
Start. Następny krok: tabela potrzeb.

Krok 1 zrobiony: potrzeby.md (41 grup). Następny: diagpack (kolejka w talkman_diagpack.h, rejestry/DMI VFE,
CPP, żyroskop, pełna siatka BG, OIS). Uwaga: źródła w drzewie zmieniane od teraz; kopie w orig/.

Krok 2 (kod) zrobiony i zbudowany (build.sh, logs/build.log rc=0): kolejka + wątek zapisu i TKD_DROPPED w
talkman_diagpack.h; listy rejestrów/DMI i zdarzenia EPOCH0 (windows_gamma/isp_diagpack.h); pakiety CPP
(eis/talkman_cpp_diag.h, preload demona); żyroskop (obserwator + HAL); pełna siatka BG
(re16.diagstats=N + znacznik diag/still); żądania OIS; DG ISP dla właściwego profilu (aec_live.c).
Następny: czytnik tkdg.py dla nowych typów i testy hosta, potem skrypt sesji.

Testy zbieraczy: tests/diagpack.py rc=0 (w tym -m32 dla list VFE). Czytnik tests/analiza/tkdg.py obsługuje nowe typy.
Następny: skrypt sesji w13b (poprawki z recenzji, kontrola kompletności po scenie, powtórka sceny, wznawianie, Wi-Fi).

Krok 3 zrobiony: phone/w13b-sesja.sh (+ tests/analiza/sprawdz.py) i poprawki w phone/w13-sesja.sh (oryginał w orig/);
tests/sesja.py rc=0; test podwójnego Ctrl-C na oryginale W13 nie przechodzi (dowód).
Następny: paczka deploy/ (bazowe SHA), run-checks.sh, potem analizatory.

Krok 4 zrobiony: build.sh rc=0; deploy/ (6 plików, APK bez zmian), tests/transport.sh rc=0;
run-checks.sh (logs/run-checks.out) - przebieg pełny w toku (--quick po poprawce testów: PASS).
Następny: analizatory (krok 5): Unicorn tam, gdzie jest harness; jawne kryteria dla reszty.

## Wynik końcowy

### Grupy: czy da się rozstrzygnąć po jednej sesji

| Po sesji | Grupy | Uwagi |
|---|---|---|
| TAK, z automatycznym werdyktem | 3,6; 1,2 (bez Embedded Data); 25,28 (bez odczytu shift z sensora); 31; W13 | werdykty.py |
| TAK, dane zebrane, analizator do napisania | 14a; 7,8,12,25 (treść LSC); 9,10; 9,32; 13; 17,N1-5; 19; 21-23,N1-7; 22,23; 26 A2/A3; 33; diag,34,35 | werdykty.py: NIEROZSTRZYGALNE; można domknąć bez telefonu |
| CZĘŚĆ | 8,25 R5,7; 4,7; 5,8,30; 8,11,12; 8,25 ton; 15,16,18; 20,N1-6; 21-23,N1-8; 25,32; 26 A1; 26 A4; 29 F6/F9; 27,H2; N2/13; 24,28; N1-2,14; 30 | powód w potrzeby.md |
| NIE | 25 R1-4,6; 25,26 R8-11; 14b; 14c; 29 E7; 29 F6; 7 | brak przyrządu/Windows/haka; potrzeby.md |

Pełna lista potrzeb i kryteriów: potrzeby.md. Oryginalny kod ARM jest podłączony tylko dla AE/AWB (qccamcore w
Unicorn); Icaros (ton/HDR), DCC i solver LSC nie mają w W13b replayu.

### Dowody
- build.sh rc=0, 0 ostrzeżeń (logs/build.log).
- run-checks.sh pełny z macierzą ARC rc=0 (logs/run-checks.out; przed dodaniem zapisu żądań AEC);
  po wszystkich zmianach run-checks.sh --quick rc=0, ALL PASS (logs/run-checks-final.out). Testy jednostkowe
  aplikacji pominięte: aplikacja i APK bez zmian.
- tests/diagpack.py, sesja.py, werdykty_test.py, transport.sh rc=0. Replay Unicorn na parach z telefonu z 8.11:
  AE 116 B i AWB 112 B identyczne; zmieniony 1 bajt wykryty. Na katalogu bez danych: BRAK DANYCH.

### Paczka i sesja
- deploy/ (6 bibliotek, deploy/new.sha256, baza deploy/base.sha256, rollback.sh). APK 9669 bez zmian.
- Sesja: phone/w13b-sesja.sh, szacunkowo ok. 20 minut pracy właściciela (nie zmierzone). Po przerwaniu
  uruchomić ponownie; pojedyncza scena: ./w13b-sesja.sh S6.

### Ryzyka (niezweryfikowane na telefonie)
- ioctl w preloadzie demona (pakiety CPP): jeśli moduł pproc nie przejdzie przez ten symbol, brak tagu cpp
  (sprawdz.py pokaże to po pierwszej scenie). Błąd w tym kodzie zatrzymałby demona aparatu: rollback.sh.
- SELinux: diag/still (cameraserver tworzy, demon czyta) i żyroskop z cameraserver nie były sprawdzone.
- Objętość danych oszacowana (ok. 1 MB/s na tag ae/af); limit 512 MB na tag i na scenę, nadmiar = zgubione
  rekordy, liczone i zgłaszane.
- Baza obserwatora żyroskopu pochodzi z builda ROM z 10.12; inna wersja w telefonie = deploy.sh odmawia (rc=2).
- Sesja w sposób trwały zmienia tylko ustawienie lampy w aplikacji i propy, i przywraca je na końcu.

### Nie zrobione
- Analizatory rejestrów VFE, pakietów CPP, gyro i BF (grupy z drugiego wiersza tabeli).
- Stan soczewki OIS i Embedded Data sensora: wymagają jądra/potoku (uzasadnienie w potrzeby.md); osobnego
  obrazu jądra nie ma.

STAN ETAPU W13b: zbieranie danych, sesja i paczka gotowe (offline); analizatory częściowo.
