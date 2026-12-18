# F7 — kolejka poziom 3: heurystyki koloru (pkt 15, 16, 17)

Najpierw przeczytaj ../COMMON.md (zasady, build, regresje, emulator Windows ścieżki A/B) i camera-re16-20261211/KOLEJKA-1do1.md. Graf: z $PROJECT `graphify query "..."` przed grep.
Drzewo zawiera F1, F1b i wcześniejsze etapy F* (nie cofaj ich). OFFLINE: bez adb, flashowania, commitów. Kopie przed edycją do <katalog etapu>/orig/. RAPORT.md po polsku dopisywany po każdym punkcie. Testy wymagające telefonu NIE blokują pracy: opisz je i dopisz do „Testy odłożone” w KOLEJKA-1do1.md. Każda heurystyka: „NIE 1:1 z Windows” + wiersz w LUKI.md. Nowe zachowania za propem persist.vendor.camera.talkman.re16.<nazwa> (domyślnie 0), chyba że to jednoznaczny błąd portu.

## Punkty
1. **E1**: pełna krzywa YBoost z maską skóry (Icaros `0x1013bd28/0x1013c0cc` i powiązane) zamiast liniowego vibrance SCE40.
2. **E2**: LUT LA40 przypięty do konkretnej klatki zamiast przekazywania przez plik (getter `0x2e8` ↔ `results+0x1a74` — potwierdź).
3. **D3**: cap WB z możliwości sterownika (`0x452100`/`0x539028`) zamiast 4096 Q8.
Weryfikacja w Unicornie na danych sceny 13.12/17.12.

## Wyjście
Build zmienionych modułów (COMMON; przy błędzie Soong socket — Ninja z istniejącego grafu), run-checks.sh etapu + regresje z COMMON + F1 + F1b + E5 + E8 + run-checks wcześniejszych etapów F*. RAPORT: per punkt przyczyna/dowód (adresy Windows, logi), poprawka, prop, 1:1 czy nie, moduły + sha256 (16 zn.), oczekiwane logi, test telefonu. Na końcu „STAN ETAPU”.
