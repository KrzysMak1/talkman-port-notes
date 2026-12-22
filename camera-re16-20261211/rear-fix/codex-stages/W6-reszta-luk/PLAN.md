# W6 — plan wykonania offline, Codex (W6), 20.12.2026

Źródła w BRIEF.md, zasady w ../COMMON.md i ../../LOCKS.md. Kolejność w obrębie grup według wpływu i kosztu. N oznacza Neon lub jego zastępstwo Sonnet-agy. **Neon bierze 2, 3 i 12**, pracuje wyłącznie w camera/windows_gamma, windows_color, windows_aec i we własnym W6/neon/ (tam raport, testy, orig, paczka, fragment do LUKI). Bez edycji HAL, sensor_ack, wspólnych dokumentów i skryptów. Codex scala wyniki. Każdy przed edycją wpisuje blokadę. Android tylko Ninja z grafu pod flock .android-build.lock. Bez telefonu, commitów, zmian kernel/** i APK. Zmiany działania opt-in re16.* (0). Każda partia ma kopię, dowód, test hosta, weryfikację modułów, wpis raportu i macierzy. Najpierw problemy z prób i przeglądów, potem różnice w torze.

|Lp.|Problem|Źródło|Wpływ|Koszt|Offline / granica|Pliki|Kto|
|---|---|---|---|---|---|---|---|
|1|CDS przy masce 0x20000 bez tnrwin, test snapshot|W3, N1|bloki, regresja VF|mały|tak, obraz wymaga telefonu|QCamera3HWI.cpp, N1/test_n1_partb.py|Codex|
|2|sRGB off=000, WB cap, kolizje SCE/chromaoff/vibrance/YBoost i LTM|W1, F1/F7, N1|kolor, czerń|średni|tak, ustalić po logach i zabezpieczyć realne konflikty|windows_gamma, windows_color|N|
|3|AEC invalid crop info, źródło statystyk po zoomie|AFZOOM, AEDARK, W4/5|AE, ROI|średni|tak, ustalić źródło i poprawić adapter jeśli dotyczy|windows_aec|N|
|4|trap push/SHA, W2 po W3, rollback|przegląd Opusa|brak aparatu|mały|tak, atrapa|W2/W3/deploy/*.sh, W6/deploy|Codex|
|5|v1 przed v2, ZSL i worker na 3.10, ghosting, AF zoom i ciemność|W1 X4/X8, W2–5|zdjęcie, ostrość|mały|sprawdzić regresje W2–5, obraz i LMK wymagają telefonu|testy N5/N6/W1–5, meminfo|Codex|
|6|AVC connectto i vendor_default_prop|X1–X8|brak ARC przy enforcing|duży|tak, zawęzić do APK, enforcing wymaga telefonu|sepolicy, pending/|Codex|
|7|czas zapisu ok. 10 s, A53|X1–X8, E4, F2, W2|czas|średni|rozkład i sprawdzenie camcpu/arcworker, ciepły pomiar wymaga telefonu|logi, init, windows_arc|Codex|
|8|CCI ACK, EXIF flash ZSL bez meta, temp przed connect, maska 127|W1, N6b|błędna klatka, EXIF|średni|tak, aplikacja jako łatka|sensor_ack, windows_arc, HAL3, pending|Codex|
|9|zoom HAL3 poza ARC, dynamiczne 1×/2×|W4, N2|kadr|duży|analiza i poprawki HAL, zmiana trybu CSI w locie wymaga telefonu|QCamera2/HAL3, sensors|Codex|
|10|EIS held/vm/fps, raportowanie trybu|L27|skoki wideo|średni|sprawdzić aktualny adapter i HAL, osie wymagają telefonu|eis, HAL3|Codex|
|11|historia 3A, start, twarze, AF, DNG, ARC|L1–12,25,28,30–32, F1b–F3/F8/N6|ekspozycja, barwy|duży|zweryfikować aktualne braki, przypisanie SOF do RAW wymaga telefonu|HAL3, sensor_ack, windows_arc, testy|Codex|
|12|różnice ISP w tym LA40, ToneIdx, BPC/BCC, wideo BT.709|L13–20, E5/F4/F7/N1|szum, kolor|duży|przejrzeć pozostałe po 2–3, skorygować dowiedzione błędy offline|windows_gamma, windows_color, windows_aec|N|
|13|CPP, TNR, Clarity, tryby DPCM, OIS, lampa, wideo, wydajność|L21–24,26,29,33–35, N1/N2/F4–6/F9|detal, stabilność|duży|audyt różnic, testy toru HW wymagają telefonu|raporty, testy, moduły CPP|Codex|
|14|utrwalenie propów, Living Images, podnoszenie prądów LED|kolejka 5/23/20|termika|—|decyzja właściciela, poza zmianami|bez zmian|Codex|

Odbiór obejmuje brak regresji przy prop=0, błąd transportu i SHA, nieznaną bazę HAL, brak metadanych i ponowne otwarcie sesji. Numery L odpowiadają tabeli i późniejszym aktualizacjom LUKI.md. Późniejsze dowody mają pierwszeństwo przed historycznymi wpisami.
