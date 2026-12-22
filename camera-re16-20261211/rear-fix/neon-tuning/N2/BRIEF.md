# N2 (Neon) — natywne tryby IMX230 tyłu jak w Windows (pozycja 13 Twojego rankingu)

Katalog roboczy: $WORK. Katalog etapu: camera-re16-20261211/rear-fix/neon-tuning/N2/ (RAPORT.md, orig/, tests/, logs/, modules.sha256, run-checks.sh, pending/).

## Przeczytaj najpierw
- Swoje badanie i N1: rear-fix/neon-tuning/TUNING-WIN-vs-NASZ.md (pozycja 13, sekcja czujnika/trybów), rear-fix/neon-tuning/N1/RAPORT.md.
- Zasady: rear-fix/codex-stages/COMMON.md (z sekcją „Praca równoległa”) i rear-fix/LOCKS.md.
- Stan: camera-re16-20261211/KOLEJKA-1do1.md (punkt 6 i „Testy odłożone”), rear-fix/neon-p3/LUKI.md, raporty F1–F9 (codex-stages/*/RAPORT.md). Istniejący prop re16.nativemodes – ustal, co już robi.
- Graf: z $PROJECT `graphify query "..."` przed grep.

## Zadanie
Tył IMX230 domyślnie używa 7 trybów Clarka; Windows ma tryby 0xFF00..0xFF11 z DCC (przód ma już 8 trybów 1:1). Za istniejącym/rozszerzonym `re16.nativemodes` (domyślnie 0) odtwórz brakujące tryby Windows tyłu (m.in. 2× center-crop, RAW14 iHDR, jeśli sensor/sterownik na to pozwala), z dowodem: tablice rejestrów z DCC/qccamrearsensor (adresy), emulator A, porównanie z naszymi tablicami. Jeśli tryb wymaga zmian w jądrze – łatka w N2/pending/ (kernel/** NIE edytuj). Każde odstępstwo: „NIE 1:1 z Windows” + LUKI.md.

## Równoległość
Codex robi teraz F10 (dokument projektowy, katalog F10-architektura-plan/). Blokuj swoje pliki w LOCKS.md (Neon, N2), nie edytuj zablokowanych przez Codexa, build tylko przez `flock $WORK/.android-build.lock …`, nie cofaj zmian F1–F9/N1.

## Wyjście
Build, testy hosta, N2/run-checks.sh, regresje (COMMON + F1…F9 + N1). RAPORT.md po polsku dopisywany po każdym kroku, moduły + sha256 (16 zn.), oczekiwane logi, testy telefonu → „Testy odłożone” w KOLEJKA-1do1.md, nowy wiersz N2 w harmonogramie, „STAN ETAPU”. Zwolnij blokady.
Bez adb/telefonu, flashowania, commitów; nie wysyłaj materiałów Microsoft na zewnątrz.
