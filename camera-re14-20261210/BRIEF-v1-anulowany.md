# camera-re14 — autofokus i ekspozycja jak w Windows (ROM v26), 10.12.2026

Cel: tylny aparat Lumii 950 (IMX230, talkman) ma ostrzyć i naświetlać jak na Windows 10 Mobile:
szybkie i poprawne łapanie dali i bliży, PDAF działający w trybie, w którym aparat naprawdę pracuje,
bez przejaśnienia.

Katalog roboczy: $WORK
Kod: android-19/device/msft/talkman/camera/ (windows_af/, sensors/imx230_long_exposure/, …)
Wcześniejsze rundy i dowody RE: camera-re12-20261207/pdaf-fix/README.md (PDAF RDI, siatka, slope OTP),
camera-re13-20261207/, camera-re3-20261130/evidence/ (Clark/Windows asm, clark-modes.json, nips-pdaf-consumer.asm, mft-pdaf-convert.asm).
Wyniki testu na telefonie, które masz naprawić: camera-12l-20261129/af-ab-v25-20261210/WYNIK.md
oraz logi A-pdaf-off.logcat.txt (PDAF off) i C-pdaf-on.logcat.txt (PDAF on, procedura re12 C) w tym samym katalogu.

## Problemy (z logów telefonu na v25)
1. Faza PDAF nie dociera do workera. PDAF_DIVERT used=965 usable=1 rdi=1, ale PDAF_SHADOW=0 i PDAF_NIPS=0.
   Hipoteza: af_live_bridge.c przyjmuje fazę tylko gdy af_pd_rdi_layout(get32(obj,0x3b64),get32(obj,0x3b60)) daje FULL/WIDE
   (5344×3744/4016 lub 5344×3006/3008), a aparat pracuje w 4992×3744 (AF_VIEWPORT sensor=4992x3744). Zweryfikuj z logów/kodu,
   ustal jak Windows mapuje siatkę PDAF dla tego cropu (offset X/Y siatki względem 5344, krok 320) i obsłuż ten tryb
   (oraz inne realnie używane: wideo 1080p/4K, jeśli dane pozwalają). Bez zgadywania — oprzyj się na tabelach Clark/Windows; gdy czegoś nie da się ustalić, dodaj log diagnostyczny i opisz.
2. Przejaśnienie przy PDAF on: AEC na maksimum (WIN_GAIN_SPLIT requested=32.0 lines=6625 35× w C, 2× w A).
   Podejrzenie: pdafall/pdafbottom (program_pdaf_bottom_lines w imx230_longexp_wrapper.c, tabela linii PDAF) psuje statystyki BG/AEC
   lub zmienia tryb sensora. Znajdź przyczynę i napraw tak, by włączenie PDAF nie zmieniało ekspozycji (porównaj z Windows: jak tam linie PDAF są wyłączane ze statystyk).
3. CAF nie szuka w stronę dali: w obu testach soczewka tylko DAC 790–981 (bliża); pełny zakres 621–1480, dal = mniejsze DAC.
   W A Windows AF stale czeka na siatkę 14×14, a dostaje 8×8 (WAIT_ORIGINAL_WINDOW grid=8x8 expectedGrid=14x14, 22/24).
   Ustal, czemu przemiat/retrigger przy zmianie sceny nie schodzi poniżej ~900 i czy brak siatki 14×14 blokuje decyzję Windows AF; napraw zgodnie z zachowaniem Windows (scene-change retrigger, zakres przemiatania).

## Ograniczenia
- Wszystko za przełącznikami persist.camera.talkman.* (istniejące lub nowe), domyślnie bezpiecznie; nowe propy NIE do system/sepolicy/private/property_contexts.
- ROM ma wyglądać jak stock Lineage — żadnych zmian UI.
- Nie ruszaj blobów stock, nie buduj całego ROM-u, nie używaj adb/telefonu, bez commitów i bez operacji destrukcyjnych.
- Pisz tylko w android-19/device/msft/talkman/camera/ i camera-re14-20261210/.

## Akceptacja
- Łatki jako pliki diff w camera-re14-20261210/patches/ + zmiany w drzewie device.
- Testy offline (jak w camera-re12 pdaf-fix/tests) na rzeczywistych danych z logów: mapowanie siatki 4992×3744, dekodowanie fazy, kierunek ruchu (dal → mniejsze DAC); przechodzą.
- Kompilacja zmienionych plików C przynajmniej składniowo (np. clang -fsyntax-only z nagłówkami z drzewa) bez błędów.
- camera-re14-20261210/README.md po polsku: przyczyna każdego problemu z dowodem, co zmieniono, jakie propy, procedura testu na telefonie (oczekiwane linie logów), ryzyka.

Raport końcowy (krótko): podsumowanie, pliki zmienione, wynik testów/kompilacji, ryzyka i otwarte pytania.
