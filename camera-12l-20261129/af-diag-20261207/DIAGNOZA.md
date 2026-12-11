# Diagnoza błędu ostrości (AF) na v22 — 7.12.2026

Objaw właściciela: ostre tylko z bliska; po przeniesieniu na daleką scenę obraz zostaje rozmyty, nie przeostrza; bliski obiekt znów ostry.

## Fakty z telefonu (logcat, org.lineageos.lumiacamera, mm-camera pid 659)
1. **Aktuator się rusza i ma pełny zakres.** Świeży start: pozycje soczewki 901→756→…→1480→…→621→901 (min 621, max 1480). Soczewka NIE jest zablokowana na bliży — mechanicznie sprawna, robi pełny przemiat kontrastowy przy starcie.
2. **PDAF martwy, poziom 1 (stock):** `imx230_parse_PDAF_stats: missing configuration: cal:0 settings:0` — 302 razy / ~14 s. Brak wgranej kalibracji i ustawień PDAF dla IMX230. Zero udanych parse.
3. **PDAF martwy, poziom 2 (nasz demon):** `TalkmanWindowsAF: PDAF_DIVERT used=0 capacity=21376 usable=0` oraz `PDAF2_RDI ... used=0` z realnym `hex=0015555555... / 1928067919...`. Bufor fazy RDI dociera, ale nie jest konsumowany (used=0). Zgodne z pomiarem v22 (bytesused=0).

## Wniosek
Bez działającego PDAF ostrość opiera się wyłącznie na kontraście (CAF). CAF przemiata przy starcie, ale nie przeostrza wiarygodnie przy zmianie sceny bliska→daleka → „daleko rozmyte". 

Podejrzenie dodatkowe: v22 ma `pdafmotor=1` + łatkę `15-pdaf-confirmed-lens`, które wymuszają pozycję „potwierdzoną PDAF". Skoro PDAF daje śmieci (used=0), mogą psuć czysty CAF względem v21.

## Dwa tory naprawy
- A/B od ręki (odwracalne, persist-propy): wyłączyć pdafmotor i wymuszanie confirmed-lens, zostawić czysty CAF; właściciel ocenia bliska↔daleka. Jeśli pomaga — to potwierdza, że PDAF-forcing szkodzi.
- Właściwa naprawa (Codex): (1) wczytać kalibrację+ustawienia PDAF IMX230 (OTP/EEPROM + tabela settings), żeby stock parser dał cal:1 settings:1; (2) konsumpcja bufora RDI w TalkmanWindowsAF (used>0) z poprawnym formatem/offsetem; (3) sprawdzić retrigger CAF przy zmianie sceny. Dane do analizy: smoke-v22-trace/ oraz ten katalog.

Logi: aflog2.txt, aftrace2.txt, pdafinit.txt (ten katalog).

## Wynik A/B na telefonie (7.12, właściciel ocenia scenę)
- v22 (wszystko ON, PDAF wymusza pozycję): najgorzej (objaw: dal rozmyta).
- Wariant A (PDAF OFF: pdaf/pdafall/pdafmotor/pdafbottom=0; nakładka Windows AF ON): "trochę lepiej" — NAJLEPSZY.
- Wariant B (dodatkowo windowsaf/windowscaf/afposture/afframe=0, czysty stock CAF): "nawet gorzej".
WNIOSEK: nakładka Windows AF pomaga; śmieciowy PDAF szkodzi. Najlepszy użytkowo stan = Windows AF ON + PDAF OFF. Docelowo: naprawić PDAF (cal/settings + konsumpcja RDI), potem włączyć z powrotem. Do czasu naprawy PDAF powinien być domyślnie OFF w ROM.
Uwaga: zmiany to tylko persist-propy w pamięci; przeżyją do reboota, ale nie są trwałe w ROM. Oryginał: /tmp af-before.txt (pdaf=1 pdafall=1 pdafmotor=1 pdafbottom=1 reszta=1).
