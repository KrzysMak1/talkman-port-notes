# F3 — kolejka poziom 2: DNG i pomiar workera (pkt 7, 9, 10)

Najpierw przeczytaj ../COMMON.md (zasady, build, regresje, emulator Windows ścieżki A/B) i camera-re16-20261211/KOLEJKA-1do1.md. Graf: z $PROJECT `graphify query "..."` przed grep.
Drzewo zawiera F1, F1b i wcześniejsze etapy F* (nie cofaj ich). OFFLINE: bez adb, flashowania, commitów. Kopie przed edycją do <katalog etapu>/orig/. RAPORT.md po polsku dopisywany po każdym punkcie. Testy wymagające telefonu NIE blokują pracy: opisz je i dopisz do „Testy odłożone” w KOLEJKA-1do1.md. Każda heurystyka: „NIE 1:1 z Windows” + wiersz w LUKI.md. Nowe zachowania za propem persist.vendor.camera.talkman.re16.<nazwa> (domyślnie 0), chyba że to jednoznaczny błąd portu.

## Punkty
1. **E9a**: pomiar czasu workera ARC (rozbicie: start procesu, ładowanie Icaros/DLL, init GPU/EGL, kompilacja shaderów, Feed/render, JPEG/memfd). Instrumentacja za `re16.arcdiag` (bez kosztu przy 0); offline zmierz to samo w replayu F1b (Unicorn+Mesa) i wpisz tabelę. Plan E9b–E9d w PLAN-GPU-ARC.md uzupełnij o wyniki.
2. **K1**: `dngwin` — AG/DG z dokładnych wartości klatki (rejestry sensora / metadane HAL), zamiast szacowania z ISO.
3. **I5/K2**: DNG przodu (rekord dngwin dla camera=1, CFA GRBG, BlackLevel, mapa LSC z F1b jako OpcodeList2 jeśli zgodne z Windows).

## Wyjście
Build zmienionych modułów (COMMON; przy błędzie Soong socket — Ninja z istniejącego grafu), run-checks.sh etapu + regresje z COMMON + F1 + F1b + E5 + E8 + run-checks wcześniejszych etapów F*. RAPORT: per punkt przyczyna/dowód (adresy Windows, logi), poprawka, prop, 1:1 czy nie, moduły + sha256 (16 zn.), oczekiwane logi, test telefonu. Na końcu „STAN ETAPU”.
