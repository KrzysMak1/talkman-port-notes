# Zadanie: ROI dotyku ignorowane w AF po tapnięciu (Lumia 950, port Windows AF na Android)

## Objaw (log z telefonu: logs/T3-tap.logcat.txt, afroimap=1, afdiag=1)
Po tapnięciu `ORIGINAL_AF_BEGIN mode=single ... ROI=560/420/1372/1029 ... touch=1 requested=1298/568/535/656`.
ROI użyte przez silnik to zawsze domyślne wyśrodkowane okno (560/420/1372/1029 w 2496x1872),
mimo że `touch=1` i `requested=` zawiera poprawnie zmapowany prostokąt dotyku
(mapowanie HAL3 TALKMAN_ROIMAP 4992x3744→2496x1872 działa). Tapnięcie w róg kadru i tak ostrzy środek.
Ciekawostka: w starszym logu po zakończeniu single, następny `ORIGINAL_AF_BEGIN mode=continuous`
już ma ROI=1688/228/499/655 (z dotyku) — czyli dotyk dochodzi, ale za późno / nie do single.
Log tworzony jest w src/af_live_bridge.c:306 (funkcja begin()); `g` to geometria okna, `s->roi` to dotyk.

## Wymagania z RE Windows
Windows: okno dotyk/twarz 20×35% kadru (DCC 0AEACA05 blok AF, `../v2/specs/af-posture-esp-and-tapaf.md`,
`../specs/af-pdaf-caf.md`), auto 55×55%, siatka 14×14. Single AF po dotyku ma liczyć FV z okna dotyku.

## Gdzie pracować
- Edytuj TYLKO pliki w `src/` (kopia `device/msft/talkman/camera/windows_af`). `orig/` = oryginał, nie ruszaj.
- Nie dotykaj logiki CAF/NIPS retrigger (robi to inny wykonawca).
- Znajdź, dlaczego geometria `g` dla single nie bierze `s->roi` (kolejność: ROI ustawiane po begin? warunek
  roi_active? zła klatka/generacja?). Potwierdź w kodzie, nie zgaduj.

## Wymagania
- Minimalna zmiana; AF single po dotyku używa okna dotyku (przycięte do kadru, rozmiar zgodny z Windows
  20×35% jeśli żądanie ma inny rozmiar — opisz decyzję). Brak dotyku = jak dotąd.
- C, ARM32 Android, -Wall -Wextra -Werror. Sprawdź składnię hostowym cc -fsyntax-only (stuby dozwolone).
- Na koniec: `diff -ruN orig src > patches/01-touch-roi.patch` i `README.md` po polsku: przyczyna (plik:linia),
  zmiana, spodziewany log na telefonie (ROI w ORIGINAL_AF_BEGIN mode=single = okno dotyku), ryzyka.
