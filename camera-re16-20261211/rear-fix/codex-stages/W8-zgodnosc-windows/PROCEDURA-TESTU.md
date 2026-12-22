# W8 · testy Opusa po W7
Codex (W8) · próby na telefonie do wykonania. Wszystkie trzy opcje W8 mają domyślną wartość 0.

## Przygotowanie
1. W1 → W2 → W3 → W6 → W4 z W5 → W7. Potwierdzić działanie zdjęcia i kontrolę SELinux W7, zapisać ustawienia i wykonać [wdrożenie W8](deploy/README.md). Sprawdzić sumy, usługi i zdjęcie kontrolne z trzema opcjami 0. Nie zmieniać polityki ani termiki.
2. Dalej skrót **R** oznacza `persist.vendor.camera.talkman.re16.`, a **C** oznacza `persist.camera.talkman.`. Do każdego przebiegu, przy zamkniętym aparacie, używać pełnych nazw. Przykład jednej zmiany na hoście dla pierwszego testu

```bash
R=persist.vendor.camera.talkman.re16.
C=persist.camera.talkman.
adb -s "$LUMIA" shell setprop "${R}afwinbf" 1
adb -s "$LUMIA" shell getprop "${R}afwinbf"
```

3. Każdy blok wykonać osobno w kolejności **0 → 1 → 0**. Pozostałe dwie opcje W8 na 0. Warunki bloku ustawić przed pierwszym 0 i utrzymać do ostatniego 0. Po zmianie odczytać wartości i uruchomić telefon ponownie, żeby usługi wczytały propy. Zachować logi osobno dla każdego przebiegu od otwarcia aparatu. Sprawdzić stan usług i AVC. W razie awarii, czarnego podglądu, powtarzalnych restartów lub przegrzewania przerwać, wrócić na 0 i w razie potrzeby wycofać paczkę.
4. Zdjęcia ze statywu, stałe światło i odległość, bez lampy. Zachować obraz, rozmiar, EXIF, czas, logcat z numerami klatek i stan propów. Brak oczekiwanych wpisów przy 1 oznacza, że test nie potwierdził działania. Po każdym bloku przywrócić ustawienia pomocnicze. Na końcu odtworzyć wszystkie wartości sprzed prób z phone-backup/props-*.txt, w tym brak wartości przez pusty ciąg. Zweryfikować ponowne otwarcie obu kamer.

## 1. R afwinbf · 0 → 1 → 0
Według [W4](../W4-af-zoom/PROCEDURA-TESTU.md) włączyć C windowsaf, windowscaf, afregions, afdiag oraz R afzoom. Utrzymać R afaedark=0 na czas porównania. Tył, 1× jako kontrola, 2× i 4×. Tekst w środku i blisko brzegu, mocny kontrast tuż poza kadrem. Zrobić po trzy próby single i CAF bez dotyku oraz tap na środku i brzegu. Po zdjęciu zmienić zoom i powtórzyć w słabym świetle.

Przy 1 oczekiwać RE16_AF_ZOOM oraz RE16_AF_WINBF dla zoomu >1, następnie ORIGINAL_AF_BEGIN i kolejnych okien. W single pierwsze okno może być wyśrodkowane. Sprawdzić echo 14×14, generation, RE16_AF_BF, ORIGINAL_LENS_ACK i wyniki na zdjęciach. Porównać ostrość celu względem tła, resetów 1×1 i czas do lock. Przy obu 0 wraca reguła W4 bez RE16_AF_WINBF. Odrzucić zmianę przy systematycznym ostrzeniu poza kadrem.

## 2. R vibstep · 0 → 1 → 0
C wincolor=1, R vibrance=1, R yboost=0, R quietpreview=0. AUTO WB i automatyczna korekcja, bez ręcznej macierzy. Obie kamery. Plansza szarości, kolor i skóra. Zmieniać światło stopniowo przez totalQ8=2048 i 4096 w obie strony. Porównywać przy tym samym totalQ8 z RE16_VIBRANCE_STATE, w pierwszych 24 wpisach lub co 120. Zachować wizjer YUV lub PNG.

Oczekiwane winStep kolejno 0,1,0. Przy 1 do 2048 włącznie vib=0,35, dla 2049–4096 vib=0,40, dla 4097–8192 vib=0,30. Przy 0 interpolacja, np. 2049 daje w logu 0,350. Sprawdzić skin, brak migania barw i brak zafarbu. R yboost=1 wyklucza ten test. Nie oceniać SCE40 na podstawie samego zdjęcia z Icaros.

## 3. R arcwinscale · 0 → 1 → 0
Tylny JPEG HAL3 Camera2 bez zamówionego przez aplikację strumienia RAW. C windowsarc=1, C arcpipe=analyzer, R halarczoom=1, R arcgain=1. R arcwin1to1, arcwin3a, arcworker, arcdirect, arcframe3a, archallsc i zsl ustawić na 0. Sprawdzić działanie talkman-icarosd. Nie używać do oceny osobnego renderu z RAW w APK. Wybrać zgłaszane przez kamerę rozmiary 4:3 i 16:9, w tym 640×480, jeśli dostępne. Plansza z punktami przy brzegu, zoom środkowy 1×, 2× i 4×.

Przy 2× i 4× powinien być RE16_HAL_ARC_ZOOM. Tylko przy 1 oczekiwane ARC_ZOOM status=0, RE16_ARC_WINSCALE z zamówionym LowRes i ARC_APPLIED dla tego samego zdjęcia. Porównać kadr z wizjerem, piony, ostrość, UV, czas i EXIF. Przy 0 wraca resampling W6. Przy 1×, na przodzie oraz po osobnym włączeniu arcwin1to1 lub arcworker brak RE16_ARC_WINSCALE. ARC_FALLBACK oznacza obraz natywny i nie zalicza próby skalera.

## 4. Czas zdjęcia
Osobno przy trzech opcjach W8 na 0, zoomie 1× i tej samej konfiguracji zdjęcia sprawdzić R arcworker=0 i 1 zgodnie z W2. W każdym wariancie po trzy otwarcia, po pierwszym zdjęciu cztery następne bez zamykania wizjera. Zbierać press, kolejkę, ARC_REQUEST, RE16_ARC_TIME, ARC_APPLIED i saved oraz worker skip/fallback, linkowania jeśli dostępne, temperaturę, RSS i LMK. Zestawić osobno mediany zimnych i kolejnych ujęć, porównać wynik na planszy. Odłożyć kolejną serię do wyrównania temperatury. Obserwacja 22 → 0 linkowań pochodzi z emulatora. Przygotowanie shaderów przed migawką jest propozycją do kolejnej próby.
