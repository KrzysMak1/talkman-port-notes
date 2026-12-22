# W10 · Codex (W10) · 21.12.2026

## Decyzja i granice zgodności

- [x] W9 zakończony. Punkt wyjścia to W9 na W8 oraz APK 9665 W7. Kopia źródeł w build/opencamera, oryginały w orig. Bez zmian publish-prep.
- [x] Windows wg F10 §25, F11, N5 i N6. AVS 0x4b41bc i 0x4b3e54 przygotowują bufory sekwencji (historia + 5), 0x4ab57c/0x4ab66c ograniczają żądanie do 8. MFT 0x1001b6d0 zamawia historię, 0x1002912c wyłącza UseRawInput dla zwykłej PS/VPS bez NokiaVPSBracketing. Nie ma dowodu stałego pierścienia ośmiu RAW w każdej sesji Windows. qccamcore 0x425794/0x425908/0x425aa0 wiąże historię metadanych z ID klatki. AVS 0x4a8d14 używa czasu spustu lub QPC. ISP 0x46aa44 odejmuje lag w jednostkach 100 ns. 0x40cb70 wybiera minimum modułu różnicy, późniejszy wpis przy remisie, zatrzymanie po aktualizacji do zera od drugiego wpisu. Przy błysku potrzebna jest świeża ekspozycja (0x4a98f0).
- [x] A bliżej sterownika Windows. N5 wymaga osobnego kanału, 8 × 23,85 MiB MIPI10 plus bufory RDI i worker ok. 90 MB. Jawny RAW wymagałby również zachowania spójności powiadomień migawki, JPEG, DNG i CaptureResult. B wybrany dla ARC. W istniejącym ImageReader jedna próbka w toku i do min(2, maxImages−1) ukończonych par RAW16, bez zwiększania maxImages. 5344×3744×2 = 38,16 MiB/obraz bez wyrównania. Cena to rozpakowanie i transfer w czasie podglądu. Przy tej samej długości historii A byłby mniejszy. **NIE 1:1 z Windows**.
- [x] HAL i APK. Zgoda HAL tylko z re16.zsl, re16.zslapp i arcwin1to1. Ustawienie aplikacji domyślnie wyłączone. Tylko Standard ARC, JPEG bez DNG. Wyłączyć wideo, serie, lampę także AUTO, ręczne nastawy, AE-lock, zoom, nieznane ID, brak pamięci. Próbkować podgląd pojedynczo, zatrzymać na spust przed AF. Tag zslTriggerTime lub capture-clock. Nie modyfikować wyników Camera2.
- [x] Ścisłe wiązanie N6 (kamera, czas, VFE, ET, ISO), EXIF W6 i LSC z RAW, temperatura wg N6. Brak spójnej pary oznacza świeży tor lub natywny JPEG.
- [x] Testy wyboru, czasu, nadpisania, pamięci i wykluczeń, JUnit W7, regresje, build Ninja i APK 9666, podpis i kontrola.
- [x] Deploy z W9 i 9665, test transportu na lokalnych plikach, procedura Opusa, LUKI i kolejka, zwolnienie blokad.

## Uściślenia po implementacji

[N4 §1.3](../../neon-tuning/N4-pomoc-F10/DOWODY.md) i [F10](../F10-architektura-plan/PROJEKT.md) rozróżniają żądanie historii, liczbę buforów i LUT ISP do 12. AVS 0x4b41bc uruchamia precapture po otrzymaniu buforów. Zwykła PS może użyć celu wprost, korekcja lag dotyczy wariantu z kompensacją. qccamcore zna też zastępstwo przez niższe ID lub najstarszy rekord. W10 wymaga dokładnego powiązania, gdyż RAW pochodzi z innej kolejki. Odrzucenie brakującego ID chroni przed nieprawidłowym EXIF.

Wspólne wykluczenia N5/F11 obejmują wideo, publiczny DNG, lampę z AUTO i FIRED/PARTIAL, ręczne sterowanie, AE-lock, zoom, wyłączony ZSL, brak metadanych i pamięci. Androidowe warunki, oszczędzanie RAM i obsługa stałego workera są **NIE 1:1 z Windows**. Prywatny RAW tylko do ARC jest jedynym wyjątkiem od zakazu jawnego RAW. Przy braku rezerwacji pozostaje sterowanie arcstill z W7. Szczegóły zmierzone na hoście oraz granice w [raporcie](RAPORT.md).
