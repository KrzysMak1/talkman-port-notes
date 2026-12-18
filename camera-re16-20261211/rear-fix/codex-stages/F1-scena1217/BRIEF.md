# F1-scena1217 — naprawa problemów z testu w scenie 17.12 (wieczór, ciepłe światło żarowe ~2800 K, lampa OFF)

Najpierw przeczytaj ../COMMON.md (zasady, build, testy regresji, emulator Windows ścieżki A/B) i stosuj je w całości.
Graf: z $PROJECT `graphify query "..."` przed grep (domyślny), `--graph graphify-out-src/graph.json` dla jądra/HAL.
Dane z telefonu (tylko czytaj): camera-re16-20261211/phone/scene-1217/ — WYNIKI-1217.md, props-1217.txt, katalogi serii z logcat.txt, JPEG, DNG.
Na telefonie jest stan E8b (E1–E5 + E7 + E8b). Pracujesz na bieżącym drzewie android-19 (zawiera E1–E8b); kopie przed edycją do F1-scena1217/orig/.
OFFLINE: bez adb, bez flashowania, bez commitów. RAPORT.md po polsku dopisywany po każdym punkcie.
Kolejność: P1 → P2 → P3. Każdy punkt: przyczyna z dowodem (linie logu, adresy Windows), poprawka, test hosta, „1:1 / NIE 1:1 z Windows”, wiersz w LUKI.md.

## P1. Offsety sRGB (E5) nie działają: zawsze `off=000/000/000`
Dowód: we wszystkich seriach (A-wszystko, C-bez-awbmode5, FA-przod-wszystko) `RE16_SRGB_IOCTL … off=000/000/000`, a linii `WIN_SRGB_IOCTL` jest 0 (natywny blok CC40 Clarka nigdy nie jest widziany w liście ioctl), np.:
`RE16_SRGB_IOCTL fd=54 sensor=0 … mode=full q=1 wbApp=1 ccApp=0 … off=000/000/000`
E5 (E5-la40-color/RAPORT.md §A) zakładał: brak natywnego bloku → lista nie jest ruszana. Tymczasem lista jest patchowana z off=0 (czerń podniesiona).
Zadanie: ustal, czemu natywny CC40 nie trafia do parsera (inna ścieżka ioctl / offset rejestru / nie ten fd / sRGB wyłącza natywny zapis?) i czemu fallback zapisuje 0. Poprawka: prawidłowe offsety (natywne Clarka albo z Windows `0x46e674` CCM+0x10/0x14/0x18 → `0x5234fc`), a gdy nieznane — nie nadpisywać słów 9..11. Rozszerz tests/srgb-offsets-test.c o przypadek „brak natywnego bloku” odtworzony z prawdziwego logu.

## P2. `re16.awbmode5=1` daje silnie turkusowy PODGLĄD tyłu w ciepłym świetle (zdjęcie ARC poprawne)
Dowód: A (awbmode5=1): `ORIGINAL_AWB_APPLIED … CCT=2003 gainsQ8=256/315/1047 … windowsMode=5`; C (awbmode5=0): `ORIGINAL_AWB_SOLVER windowsMode=0 … CCT=2820 gainsQ8=328/256/669`. Porównanie: phone/scene-1217/porownanie-A-C-B.jpg.
Właściciel ma teraz awbmode5=0. Zadanie: ustal w Unicornie (0x4977b8 → 0x4b9570, ten sam BG/BHIST co w logu, jeśli da się odtworzyć), czym jest preset 5 w Windows i kiedy Windows go używa. Jeśli to nie jest tryb AUTO — usuń mapowanie AUTO→5 (albo zostaw tylko dla jawnego presetu) i udokumentuj. Jeśli jest AUTO — znajdź, czego brakuje (wejście sensora, limit CCT, profil), że daje 2003 K przy ~2800 K.

## P3. Przód: silny zielono-turkusowy odcień (luka 30 / I1) niezależny od propów E1–E5
Dowód: FA (wszystko) i FB (bez nowych) wyglądają tak samo (porownanie-przod-FA-FB.jpg). FA: `ORIGINAL_AWB_APPLIED profile=1 CCT=2810 gainsQ8=256/310/702`, `RE16_SRGB_STATE sensor=1 mode=full q=2 wb=1.0000/1.2070/2.7344 cc0=44a/fa3/ea2`, cc=44a/fa3/ea2/d83/4aa/fd3/ca2/f82/6f4.
Dane: FA-przod-wszystko/arc-dump-front.packet (RAW), arc-dump-front-metadata.kurre, dngwin-meta-front.bin, IMG_*.dng/.jpg, logcat.txt. Procedura analizy luki 30: E2-front-start/RAPORT.md.
Zadanie: rozbij łańcuch przodu (RAW → WB → CCM → gamma → JPEG) i wskaż etap, który daje zielono-turkus: zmierz neutralne pole (biała kartka) na każdym etapie, porównaj z oryginałem Windows (Icaros/ARC w Unicornie na tym samym pakiecie, ścieżka A). Typowe podejrzenia do sprawdzenia: zbyt duże wzmocnienie B (2,73×) przy 2800 K, CCM przodu z niewłaściwego profilu / niewłaściwej temperatury, kolejność kanałów Bayera (OV5670? sprawdź), brak odjęcia czerni przed WB (powiąż z P1). Poprawka za propem `re16.frontcolor` (domyślnie 0), chyba że to jednoznaczny błąd.

## Wyjście
- Build modułów zmienionych (komenda z COMMON.md), run-checks.sh etapu F1 + regresje z COMMON.md + E5/E8 run-checks — muszą przejść.
- RAPORT.md: moduły do wgrania (ścieżki + sha256 16 zn.), propy, oczekiwane linie logu, procedura sprawdzenia na telefonie (ta sama scena wieczorna, ciepłe światło).
- Na końcu „STAN ETAPU: zakończony / niedokończone: …”.
