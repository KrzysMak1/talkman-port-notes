# camera-re14 — natywne tryby sensora jak w Windows + AF/AE (ROM v26), 10.12.2026

## Cel (decyzja właściciela)
Tylny aparat (IMX230, talkman) ma używać TYCH SAMYCH natywnych trybów sensora co Windows 10 Mobile,
a nie czytać 5344×3744 i przycinać/skalować w ISP. Na nich AF (z PDAF) i AE mają działać jak w Windows.

Docelowa mapa (wg camera-re10-20261204/modes/README.md — sprawdź źródła i oznaczenia OWN-PROVEN/EXTERNAL-ONLY):
- zdjęcie 4:3: DCC 3 = 4992×3744, okno sensora [176,136..5167,3879], RAW10, bez binningu
- zdjęcie 16:9: DCC 2 = 5344×3008, okno [0,504..5343,3511]
- wizjer 4:3: DCC 12 = 2496×1872, binning 2×2 (wizjer 16:9 / 1080p: DCC 11/13 2672×1504 — ustal z dowodów)
- 1080p30: DCC 13; 1080p60: DCC 10; 4K: crop/skalowanie DCC 13 (EXTERNAL-ONLY — opisz, nie zgaduj)
Źródło parametrów trybów: lokalny 0AEACA05.dcc / qccamrearsensor_primarySMIApp8992.sys (rejestry okna, PLL VT/OP,
FLL/LL, binning, DPCM, linie PDAF 3121/3123) — wszystko w camera-re10-20261204/ (modes/, pdafall/) i camera-re9-20261204/pdaf2/.

## Etap 1 (ten przebieg)
1. Natywne tryby dla zdjęcia 4:3 (DCC 3), 16:9 (DCC 2) i wizjera (DCC 12, oraz właściwy tryb wizjera 16:9),
   z wyborem trybu zależnym od żądania strumieni jak w Windows (selektor PE 0x4049A4: proporcje, maska operacji, wymiary, fps).
   Przełączanie wizjer→zdjęcie przy przechwyceniu tak jak w Windows (albo udokumentuj, czemu inaczej).
   Punkty wpięcia: sensors/imx230_long_exposure/ (winmodes.c, windows_geometry.c, wrapper), QCamera2/TalkmanWindowsSizes.h,
   QCamera3HWI.cpp, a w jądrze kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/ tylko jeśli konieczne (CSID/VC/DT).
2. PDAF w każdym natywnym trybie: siatka fazy (początek, krok, Y0) wyliczona z okna danego trybu i tabel Clark/Windows,
   af_pd_rdi_layout i warunek w windows_af/af_live_bridge.c obsługują te tryby. Dziś faza jest odrzucana
   (PDAF_DIVERT used=965 usable=1, ale PDAF_SHADOW=0, PDAF_NIPS=0 — aparat zgłasza 4992×3744, kod zna tylko 5344).
3. AE: przy PDAF on obraz przejaśniony — AEC na maksimum (WIN_GAIN_SPLIT requested=32.0 lines=6625 35× vs 2× bez PDAF).
   Podejrzenie: pdafall/pdafbottom (program_pdaf_bottom_lines) — linie PDAF w statystykach BG/AEC albo zmiana trybu.
   Naprawić tak, jak Windows wyłącza linie PDAF ze statystyk.
4. CAF: soczewka w obu testach tylko DAC 790–981 (bliża); zakres 621–1480, dal = mniejsze DAC. Windows AF czeka na siatkę
   14×14, a dostaje 8×8 (WAIT_ORIGINAL_WINDOW grid=8x8 expectedGrid=14x14). Retrigger przy zmianie sceny i przemiat jak w Windows.
   Siatki/statystyki AF mają odpowiadać natywnemu trybowi wizjera.
Etap 2 (tylko plan w README): wideo 1080p30/60 i 4K na natywnych trybach.

Dowody z telefonu (v25): camera-12l-20261129/af-ab-v25-20261210/ (WYNIK.md, A-pdaf-off.logcat.txt, C-pdaf-on.logcat.txt).
Wcześniejsze rundy: camera-re12-20261207/pdaf-fix/README.md, camera-re13-20261207/, camera-re3-20261130/evidence/.

## Ograniczenia
- Wszystko za przełącznikami persist.camera.talkman.* (np. rozszerz winmodes lub nowy natywemodes), domyślnie OFF,
  wyłączenie = dzisiejsze zachowanie. Nowych propów NIE dodawać do system/sepolicy/private/property_contexts.
- ROM ma wyglądać jak stock Lineage, bez zmian UI. Nie ruszać blobów stock (wolno je łatać w pamięci przez istniejące wrappery, jak dotąd).
- Bez budowania całego ROM-u, bez adb/telefonu, bez commitów, bez operacji destrukcyjnych.
- Pisz tylko w: android-19/device/msft/talkman/camera/, android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/ (gdy konieczne), camera-re14-20261210/.
- Nie zgaduj wartości rejestrów: tylko z dowodów; brakujące dane → log diagnostyczny + opis w README.

## Akceptacja
- Diffy w camera-re14-20261210/patches/ + zmiany w drzewie.
- Testy offline: tabele trybów vs bajty DCC, selektor trybu dla typowych żądań, mapowanie siatki PDAF per tryb,
  dekodowanie fazy na danych z logów, kierunek ruchu (dal → mniejsze DAC). Przechodzą.
- Zmienione pliki C/C++ przechodzą przynajmniej clang -fsyntax-only z nagłówkami z drzewa (jądro: sprawdź tak, jak się da bez pełnej budowy).
- camera-re14-20261210/README.md po polsku: tryby (tabela Windows vs v26), przyczyny problemów 2–4 z dowodem, zmiany, propy,
  procedura testu na telefonie z oczekiwanymi liniami logów, ryzyka, plan etapu 2.

Raport końcowy (krótko): podsumowanie, pliki, wyniki testów/kompilacji, ryzyka, otwarte pytania.
