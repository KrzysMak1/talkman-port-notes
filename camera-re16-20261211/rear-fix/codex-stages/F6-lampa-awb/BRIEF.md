# F6 — kolejka poziom 2: lampa → AWB (pkt 14, część offline pkt 13/20)

Najpierw przeczytaj ../COMMON.md (zasady, build, regresje, emulator Windows ścieżki A/B) i camera-re16-20261211/KOLEJKA-1do1.md. Graf: z $PROJECT `graphify query "..."` przed grep.
Drzewo zawiera F1, F1b i wcześniejsze etapy F* (nie cofaj ich). OFFLINE: bez adb, flashowania, commitów. Kopie przed edycją do <katalog etapu>/orig/. RAPORT.md po polsku dopisywany po każdym punkcie. Testy wymagające telefonu NIE blokują pracy: opisz je i dopisz do „Testy odłożone” w KOLEJKA-1do1.md. Każda heurystyka: „NIE 1:1 z Windows” + wiersz w LUKI.md. Nowe zachowania za propem persist.vendor.camera.talkman.re16.<nazwa> (domyślnie 0), chyba że to jednoznaczny błąd portu.

## Punkty
1. Windows przekazuje (RG,BG) lampy do AWB; nasz port AWB nie ma wejścia flash. Odtwórz wejście (adresy z qccamcore/qccamflash), podłącz do `talkman-stock-awbd` i mostka AWB dla zdjęcia z lampą E7, za `re16.flashawb`.
2. Przygotuj offline wszystko pod próby lampy (E7-full-flash/PROCEDURA-TESTU.md): kontrola spójności propów, skrypt pomiarów; same próby → „Testy odłożone”.
3. Lampa B-table: oceń możliwość pełnego LUT zamiast wyboru wiersza (≤220 wpisów), próg AUTO z Windows zamiast hipotezy 250 — jeśli da się ustalić offline.

## Wyjście
Build zmienionych modułów (COMMON; przy błędzie Soong socket — Ninja z istniejącego grafu), run-checks.sh etapu + regresje z COMMON + F1 + F1b + E5 + E8 + run-checks wcześniejszych etapów F*. RAPORT: per punkt przyczyna/dowód (adresy Windows, logi), poprawka, prop, 1:1 czy nie, moduły + sha256 (16 zn.), oczekiwane logi, test telefonu. Na końcu „STAN ETAPU”.
