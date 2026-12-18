# F1b — zielono-turkusowy JPEG przodu (luka 30 / I1): znaleźć przyczynę

Najpierw przeczytaj ../COMMON.md (zasady, build, regresje, emulator ścieżki A/B) i ../F1-scena1217/RAPORT.md §P3 (co już zmierzono i wykluczono). Graf: z $PROJECT `graphify query "..."` przed grep.
Dane (tylko czytaj): camera-re16-20261211/phone/scene-1217/FA-przod-wszystko/ (arc-dump-front.packet RAW, arc-dump-front-metadata.kurre, dngwin-meta-front.bin, IMG_20261217_185646.jpg/.dng, logcat.txt), FB-przod-bez-nowych/, porownanie-przod-FA-FB.jpg.
OFFLINE: bez adb, flashowania, commitów. Kopie przed edycją do F1b-front-turkus/orig/. RAPORT.md po polsku dopisywany na bieżąco.

## Co wiadomo z F1
- Odcień daje Analyzer ARC (still), nie podgląd ISP. Bayer GRBG potwierdzony, czerń 64/66, WB Icarosa 2742 K, Q8 256/321/702, CCM przodu.
- Model RAW→LSC→WB→CCM→gamma daje neutralną kartkę (150/150/146), a JPEG ma 110/118/95 i 88/119/98: dużo niższe R/G i B/G niż model. Rozjazd jest więc PO modelu: zastosowanie siatki LSC na GPU, ColorCube, konwersja do YUV, kontrast/chroma albo nasza warstwa D3D11→GLES.
- Pełny replay w Unicornie staje na `Icaros:0x100b7c98 → D3D11CreateDevice`.

## Zadanie
1. Odtwórz tor GPU na hoście: na telefonie shadery DXBC Microsoftu (57 szt.) idą przez prywatną warstwę D3D11→GLES z HLSLcc (camera-parity-20261113/gamma/private_d3d11_gles.h i powiązane źródła; znajdź grafem). Zbuduj hostowy replay (np. ta sama warstwa + EGL/GLES z Mesy llvmpipe/surfaceless, albo podpięcie tej warstwy pod Unicorn zamiast d3d11.dll) i przepuść pakiet FA. Zrzuć bufory pośrednie po każdym przebiegu shadera, zmierz kartkę (ROI z F1 RAPORT) na każdym etapie i wskaż pierwszy etap, który psuje neutralność.
2. Sprawdź szczególnie: format/kolejność kanałów tekstur (RGBA vs BGRA, R16 vs R16F, sRGB vs UNORM), stałe bufory (layout cbuffer, packing float4), układ siatki LSC 33×25 i jej orientację/lustro dla przodu, ColorCube (rozmiar, oś, interpolacja), macierz RGB→YUV (BT.601 vs 709, full vs limited), swizzle UV w NV12/NV21.
3. Porównaj z tyłem (tył wychodzi neutralnie w tej samej scenie: phone/scene-1217/A-wszystko) — różnica konfiguracji/tekstur przód vs tył to mocna wskazówka.
4. Jeśli przyczyna leży w naszej warstwie (port) — popraw jako błąd (uzasadnij, bez propa). Jeśli w danych/konfiguracji przodu — poprawka za `re16.frontcolor` (istnieje z F1, domyślnie 0). Bez ręcznego strojenia macierzy pod jedno zdjęcie.
5. Jeśli bez telefonu nie da się rozstrzygnąć: dodaj diagnostykę za `re16.arcdiag` zrzucającą bufory pośrednie GPU dla jednego stilla przodu i opisz test w RAPORT (trafi do „Testy odłożone” w KOLEJKA-1do1.md).

## Wyjście
Build zmienionych modułów (COMMON; przy błędzie Soong socket – Ninja z istniejącego grafu), run-checks.sh F1b + regresje z COMMON + F1 + E5 + E8 (asercje SHA E8 dotyczące icarosd zaktualizuj, jeśli zmieniasz ten plik). RAPORT: przyczyna z dowodem (etap, wartości ROI przed/po), poprawka, 1:1 czy nie, moduły + sha256 (16 zn.), oczekiwane logi, procedura telefonu. Na końcu „STAN ETAPU”.
