# W8 · Plan wdrożenia zgodności Windows · Codex (W8)

20.12.2026. [Zakres i ograniczenia](BRIEF.md). Punktem wyjścia są aktualizacje w [mapie](../../neon-p3/LUKI.md), W4, W5, W6 §9–13 i integracja W7. Numeracja mapy. Kolejność według wpływu na obraz. „Offline” dotyczy wskazanej funkcji przy znanych wejściach. „Telefon” oznacza brak konkretnej obserwacji. Wszystkie takie części pozostają **NIE 1:1 z Windows**.

| Priorytet i luka | Offline, metoda | Telefon, brakujący dowód |
|---|---|---|
| 1 · 9,10,32 AF po zoomie, single, tap, CAF | W4 nadpisuje wynik 0x48b500 → 0x48b9d8. Porównać okna ARM z mostkiem i usunąć nadpisanie za propem. Sprawdzić reset po CAF_SWEEP. | echo BF 14×14 i ostrość przy granicy, op21 z EIS, ruch PDAF i wznowienie po still |
| 1 · 9,10 ciemność i ruch | W5 ma progi ARM 0x4e56bc i automat 0x4962b8. Sprawdzić zastępstwo distance i źródło +40. | Przy native nie ma wyniku NIPS. Potrzeba BF, BG, BHIST, ACK obiektywu i SOF z jednej sesji AEDARK. |
| 2 · 1,2,5 migotanie, SensorDG, długie ET | Sprawdzić pending 0x539028 i DG 0x48ee84 względem E3. Limit przodu P2. | ISP queue nie podaje klatki zastosowania, potrzebny PIX i odczyt ekspozycji z matrycy przy rampie i lampie. |
| 2 · 3,4,7 AE z AWB i twarzami | 0x4960f0, 0x4977b8, 0x48deb4, odróżnić tryby AUTO i flagi F2/E3 | PP Clark, BG/BE i twarz z tej samej klatki, przejście VF→still |
| 3 · 6–8,11–12,25,30 AWB/LSC ARC | N6 0x10102f42, 0x4d5420, przejrzeć wejścia i DCC12 | historia A→B→A, FA, EV, WB ręczny, HDR/FnF/LLF, powiązanie RAW z SOF i temperaturą |
| 3 · 13–16 CCM, YBoost, Clarity i gamma | F4/F7 0x538884, Icaros 0x1013bd28, 0x10171e48, sprawdzić kolejność i ISO | WB/CC w PIX, NV12 przed i po enkoderze, rozdział VF BT.601 i wideo BT.709 |
| 3 · 17–20 ToneIdx, LTM, LA40, BPC/BCC | sprawdzić 0x4747e0, 0x476b08 i 0x471500 względem N1 oraz dostępność osi ET | SOF zatrzaśnięcia banku DMI i efektywna rampa AG × czas |
| 4 · 21–24, N1-8 CPP ASF/WNR/TNR | N1/W3 0x46d9bc, 0x475664, 0x46fd48, sprawdzić skalę <0,7 i 24 B ruchu. CMCD 0x449cdc poza CPP. | aktywacja TNR w ETW, zakres ABI Clark, artefakty CDS, DPCM i ruch na obu kamerach |
| 5 · 26 Analyzer i JPEG | odtworzyć z Icaros/Arc i qccamcore wymiary, wątki, zależności, porównać z workerem i zaproponować skrócenie | czas ciepły/zimny, LMK, taktowanie i temperatura, bez podnoszenia limitów |
| 6 · 25,28,30 zoom ARC, DNG i start przodu | sprawdzić 007_Scaler, F3, W6 i W7 | CSI/SOF przy DCC 11↔16, 12↔17, pomiar BlackLevel i NoiseProfile na sparowanym DNG/JPEG |
| 6 · 27,29 EIS, OIS, Hill | P3 0x5578f8, F6 0x409dc0, F9 bloki 14–19 | synchronizacja gyro i enkodera, ruch optyki, impuls LED, red-eye i standby |
| 6 · 31,33–35 start, obciążenie i CPU | E2 licznik 0x4038a8 i F2, sprawdzić granice | pierwsze klatki, koszt sesji, enkodera i cpuset po W7 |

## Realizacja
- [x] Graf domyślny → src → full z projekt, LOCKS i przegląd raportów.
- [x] AF. Test różnicowy tests/ dla Windows i C, wariant 0, granice ROI, brak poprawnego BF, reset. Aktualizacja mapy.
- [x] AE i kolor. Sprawdzić źródła, dla odtwarzalnych różnic test Unicorn → port → powtórzenie i mapa.
- [x] Szum i CPP. Zweryfikować możliwości adaptera i wejścia.
- [x] Czas. Udokumentować wywołania, koszt i propozycję do A/B.
- [x] Pozostałe pozycje i uzasadnienia sprzętowe.
- [x] Ninja przez flock, regresje, paczka po W7, próba awarii i rollback offline, PROCEDURA-TESTU.md. Zwolnić własne blokady. Kolejka i znacznik dopiero po zamknięciu zakresu.
