# W11 · plan i inwentaryzacja · Codex (W11)

21.12.2026. Punkt odniesienia to ostatnia aktualizacja każdego zagadnienia w LUKI, W9 §8 i W10. Wiersze historyczne opisują też usterki usunięte od P3. Scalono powtórzenia pod ID pierwotnej luki, bez traktowania kolejnych opisów jako nowych usterek. [Indeks wierszy tabel źródłowych](indeks.tsv) (numery sprzed dopisku W11). Koszt względny M mały, S średni, D duży. Wpływ od 3 (widoczny na zdjęciu lub blokuje wykonanie) do 1. „Tak” oznacza zamknięty zakres decyzji z dostępnymi wejściami. Naprawy integracji z recenzji mają osobne testy kontraktu Androida.

|ID|Obszar i otwarte zagadnienie|Offline i brakujące dane|Koszt|Wpływ|
|---|---|---|---|---|
|25 R1–4,6|MLS HAL, uprawnienia workera EGL, transport W9 i typ pliku|tak dla analizy i transakcji, enforcing na sprzęcie|S|3 dostępność|
|8,25 R5,7|v10 LSC po czasie, rozłączne błędy|tak, replay FD|M|3 rogi i fallback|
|25,26 R8–11|obcy RAW po timeout, zegar migawki i EXIF, pamięć|tak dla obsługi domen i callbacków, fizyczny czas osobno|S|3 wybór zdjęcia|
|7,8,12,25|Preset do solvera LSC z RAW przy potwierdzonym WB z N6 i W8 (wykryte w trakcie R5)|tak dla 1–4, 0x4977b8 i 0x4d5420|S|3 kolor rogów|
|14a|winsat, Q8 z AG i DG, czysta macierz Camera2 bez Vibrance/sRGB|tak dla iloczynu i rozdzielenia CCM od efektu, Icaros 0x100cf1e8|M|3 kolor|
|14b|YBoost, osobny mnożnik nasycenia po etapie CPU na obu kamerach|tak dla 0x1013bc84, brak dowodu kolejności osobnej korekcji|S|3 kolor|
|1,2|gain_stats DG, pending i watchdog przy długim ET oraz błysku|nie, Embedded Data, rzeczywisty PIX i fired|D|3 migotanie|
|3,6|AWB wewnętrzny i samodzielny, IIR i skip|nie, harmonogram metadanych BG/BE|S|3 kolor|
|4,7|ROI twarzy AE/AWB, 7 slotów, TTL, crop PP|nie, współrzędne po PP, zanik i op21|S|3 portret|
|5,8,30|limity FE9B i baza ISO przodu, CAMIF i zafarb|nie, RAW z obu trybów, pomiar winiety|S|3 ekspozycja|
|8,11,12|LSCA 17×13, IIR i histereza, non-original AWB, DCC12|nie, score RGBC i ciąg SOF|D|3 kolor brzegów|
|8,25|AWB/CCM, ton, RI, HDR/LLF/FnF i zimny Analyzer|nie, wejścia każdej ekspozycji i historia sensora|D|3 still|
|9,10|CAF po still, mode 2, ruch, PDAF, ciemność|nie, AE+40, ACK i echo BF|S|3 ostrość|
|9,32|zoom, tap, crop wideo i reset 1×1|nie, PP/EIS i BF skuteczny w VFE|S|3 ostrość|
|13|WB40+CC40, platforma i cap, stare trójki|nie, para rejestrów i SOF|S|3 kolor|
|14c|SCE40, Clarity i kolejność YBoost|nie, R16 przed draw i NV12 po ISP|D|3 detal|
|15,16,18|gamma czasowa i bazowa, ToneIdx przy AE native|nie, settings+0x70 i Y16 źródłowe|D|3 ton|
|17,N1-5|LTM HDR, stripe dual VFE, blokada w VF|nie, aktywne banki DMI|D|3 cienie|
|19|MICOPT, LA40 i synchronizacja fizyczna|nie, PIX i bank dla SOF|S|3 kontrast|
|20,N1-6|BPC/BCC, ABCC i maska 0x440|nie, AG × ET zastosowane w ISP, lista wad|D|3 szum|
|21–23,N1-7|ASF override 0,7, WNR, 6 węzłów i wspólne Cb/Cr|nie, skala per strumień i pakiet CPP|D|3 szum/halo|
|21–23,N1-8|TNR, CDS, ruch 24 B|nie, ETW oraz UV klatek|D|3 smużenie|
|25,28|CCI shift 0–7, N+2, ISP DG, temperatura i EXIF|nie, zatrzaśnięcie i czas czujnika|D|3 jasność|
|25,32|LowRes, HAL3 v4 i proporcje 4:3/16:9|nie, kadr Camera2 i plansza|S|3 geometria|
|26 A1|ring RAW HAL i aplikacji, lag, wykluczenia, presja gralloc|nie, rzeczywiste czasy, LMK|D|3 migawka|
|26 A2/A3|GPU, prewarm, Feed, termika, heartbeat i nadzorca|nie, zimna i ciepła sesja na Adreno|S|3 gotowość|
|26 A4|JPEG sprzętowy, kodowanie CPU, zapis asynchroniczny i precapture|nie, oś zdarzeń enkodera i APK|D|3 czas|
|29 E7|Hill prime/stop, NVM, limit, termika, torch i prąd|nie, pomiar optyczny i elektryczny|D|3 światło|
|29 F6|B-table zredukowana, widmo i AWB OFF/fired|nie, widmo i powiązanie LED, pełna tabela wymaga innego ABI|D|3 kolor|
|29 F6/F9|AUTO 393, preflash, red-eye i Dynamic Flash|nie, lux faktyczny, SOF i impulsy|D|3 lampa|
|27,H2|EIS held, znaki gyro, DIS, OIS BU24210|nie, czas prezentacji, odpowiedź optyki|D|3 stabilność|
|N2/13|INCK, DPCM, crop 11↔16 i 12↔17, HFR, iHDR Clark|nie, CSI i PLL fizyczne|D|3 geometria|
|7|preset 5 dla ręcznego WB|nie, wybór UI Windows|S|2 odcień|
|22,23|wybór ról specjalnych i ASF przodu|nie, aktywny profil 0x508fbc|S|2 detal|
|24,28|CMCD tylko VST/DNG, NoiseProfile i BlackLevel, AsShotNeutral, OpcodeList2|nie, para DNG i RAW wg ISO i temperatury|S|2 RAW|
|N1-2,14|BT.709 limited po rozwidleniu VF|nie, wejście enkodera i zakres|D|2 wideo|
|30|orientacja, lustro wizjera i wideo|nie, porównanie planszy|M|2 kadr|
|31|start obu kamer, drop i Native → Windows|nie, pierwsze 10 SOF|S|2 start|
|33|videostart i powrót do zdjęć|nie, czas pierwszej próbki|S|2 start|
|diag,34,35|quietpreview, camcpu, cpuset i maski|nie, RSS, termika i klastry|M|1 CPU|

Zgodne elementy 1,5,6,9,11,15,16 rozpatrywane wyłącznie w zakresie otwartych zależności. N1-1,3,4,9 zamknięte w opisanych konfiguracjach. Living Images, utrwalenie przełączników i prądy ponad limit pozostają decyzjami właściciela.

## Wykonanie

- [x] Inwentaryzacja przed kodem. Grafy w kolejności domyślny, src, full.
- [x] R1–4,6. Ustalić użycie gniazd i AVC. Testy polityki oraz lokalnego przerwania podmiany W9.
- [x] R5,7–11. Testy FD, callbacków, czasu, APK na kopii W10. Ninja i podpis 9667.
- [x] 14a i 14b. Porównanie ARM i C z obiema kalibracjami, przełączniki domyślnie 0.
- [x] Procedura pomiarów uzupełniających, paczka po W10, testy transportu, regresje, kolejka i zwolnienie blokad.
- [x] R1,2,6 · polityka i init przeszły testy na hoście.
- [x] R5,7,10 · ASan/UBSan i próby obu kamer.
- [x] 14a · satq8, 2054 przypadki ARM.
- [x] 7,8,12,25 · dodatkowa luka wykryta przy śledzeniu v10. Przed W11 ARC N6 podawał preset do Icaros, ale arc_compute_lsc zerował windows_mode. Sprawdzono wyłącznie jawne presety 1–4 z potwierdzonymi metadanymi. Koszt S, wpływ 3 na kolor rogów. Test binarnego demona i 0x4977b8 na A/FA, 8/8 siatek identycznych.
