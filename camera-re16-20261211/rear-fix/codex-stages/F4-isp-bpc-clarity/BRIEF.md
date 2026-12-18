# F4 — kolejka poziom 2: BPC44 i Clarity (pkt 8, 11)

Najpierw przeczytaj ../COMMON.md (zasady, build, regresje, emulator Windows ścieżki A/B) i camera-re16-20261211/KOLEJKA-1do1.md. Graf: z $PROJECT `graphify query "..."` przed grep.
Drzewo zawiera F1, F1b i wcześniejsze etapy F* (nie cofaj ich). OFFLINE: bez adb, flashowania, commitów. Kopie przed edycją do <katalog etapu>/orig/. RAPORT.md po polsku dopisywany po każdym punkcie. Testy wymagające telefonu NIE blokują pracy: opisz je i dopisz do „Testy odłożone” w KOLEJKA-1do1.md. Każda heurystyka: „NIE 1:1 z Windows” + wiersz w LUKI.md. Nowe zachowania za propem persist.vendor.camera.talkman.re16.<nazwa> (domyślnie 0), chyba że to jednoznaczny błąd portu.

## Punkty
1. **BPC44 (luka 20)**: prawdziwa korekcja martwych pikseli w ISP zamiast samego obserwatora; parametry z Windows (qccamcore/DCC), za `re16.bpc44`.
2. **E6 Clarity** (`Icaros:0x10171e48`) w podglądzie: ustal, co liczy, i odtwórz (ISP/GPU podglądu), za `re16.clarity`. Weryfikacja: Unicorn na zapisanych klatkach.

## Wyjście
Build zmienionych modułów (COMMON; przy błędzie Soong socket — Ninja z istniejącego grafu), run-checks.sh etapu + regresje z COMMON + F1 + F1b + E5 + E8 + run-checks wcześniejszych etapów F*. RAPORT: per punkt przyczyna/dowód (adresy Windows, logi), poprawka, prop, 1:1 czy nie, moduły + sha256 (16 zn.), oczekiwane logi, test telefonu. Na końcu „STAN ETAPU”.
