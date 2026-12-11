Task: NAPRAWA PDAF NA SERIO — żeby ostrość łapała dal jak w Windows. Output: <out>. Baza łatek: drzewo v22. Praca offline; weryfikację na telefonie robi Claude.

KONTEKST (udowodnione 7.12 na telefonie, patrz camera-12l-20261129/af-diag-20261207/DIAGNOZA.md + logi):
- Aktuator sprawny (pełny przemiat 621–1480). Problem to martwy PDAF.
- Stockowy parser `imx230_parse_PDAF_stats` (w ZAMKNIĘTYM blobie /vendor .../mm-camera-sensor) loguje `missing configuration: cal:0 settings:0` — nie ma wgranej kalibracji ani ustawień PDAF. Bloku nie przekompilujemy.
- Nasz demon loguje `TalkmanWindowsAF: PDAF_DIVERT used=0 capacity=21376 usable=0` oraz `PDAF2_RDI ... used=0` z REALNYMI danymi (hex=0015555555... / 1928067919...). Bufor fazy RDI DOCIERA, ale nie jest konsumowany.
- A/B na telefonie: najlepszy stan = nasza nakładka Windows AF ON + PDAF OFF (bo śmieciowy PDAF szkodzi). Po naprawie PDAF ma realnie poprawiać dal.

ŹRÓDŁA I DANE:
- Nasz AF (edytujemy): android-19-port/fixes-20261129-orig/v22/android-19/device/msft/talkman/camera/windows_af/{af_live_bridge.c, af_pdaf_wire.h, af_measure_event.h}.
- Zrzuty RDI/PDAF z pomiarów v22: camera-12l-20261129/smoke-v22-trace/ (raw/, logcat.txt, series.log) i camera-12l-20261129/measure-v22/ (A-pdafall0, C-pdafall1-cfg22 itd.). Dzisiejsze: af-diag-20261207/{pdafinit.txt, aflog2.txt}.
- Wcześniejsze prace PDAF: camera-re9-20261204 (pdaf2), camera-re10-20261204/pdafall. Plan: camera-parity-20261113/full-plan/PLAN-PELNY-APARAT-20261205.md pkt 1.1.
- Czujnik IMX230, RDI: CID1 DT 0x36 cfg 0x23, klatki 5344×2, wzór 10-bit; capacity bufora 21376 B.

CELE:
1. Z realnych zrzutów RDI ustalić DOKŁADNY format linii PD: długość, offset, pakowanie (10-bit), układ pikseli lewy/prawy (phase-L/phase-R), gdzie w buforze 21376 B są dane a gdzie wypełniacz (0x5555). Udokumentować rozpakowanie, zweryfikować na kilku zrzutach.
2. W TalkmanWindowsAF: zużyć bufor (used>0), rozpakować piksele PD, policzyć różnicę fazy → defocus (kierunek + wielkość), zmapować na ruch soczewki i domknąć pętlę ostrości (dosterowanie do pozycji z PDAF, a nie samo kontrastowe błądzenie). Oprzeć się o istniejące ścieżki w af_live_bridge.c.
3. Zbadać stock `cal:0 settings:0`: skąd blob oczekuje kalibracji (OTP/EEPROM czujnika) i tabeli settings (plik konfiguracyjny/chromatix). Jeśli da się DOSTARCZYĆ plik kalibracji/ustawień, żeby stockowa ścieżka ruszyła — udokumentować jak; jeśli nie — zostajemy przy własnej konsumpcji RDI. Nie edytować blobu.
4. Wszystko za przełącznikiem prop do A/B (np. ponowne pdaf=1 z nowym konsumentem RDI; podać dokładne propy). Domyślnie bezpiecznie: do czasu potwierdzenia PDAF OFF.
5. Offline: testy jednostkowe rozpakowania PD i obliczenia defocus NA PRAWDZIWYCH zrzutach RDI (nie syntetyku), kompilacja ARM/ARM64 jak reszta windows_af, patch --dry-run na v22. README po polsku z DOKŁADNĄ procedurą testu na telefonie dla Claude (uruchom aparat, propy, co w logach ma się zmienić: used>0, ruch soczewki w stronę sceny) i oczekiwanym efektem (dal łapie ostrość).

Nie zmieniać IMEI/identyfikatorów. Nie ruszać modemu. To praca tylko aparatu.
