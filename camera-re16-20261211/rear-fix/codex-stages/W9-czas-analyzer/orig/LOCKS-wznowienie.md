# Blokady plików – praca równoległa Codex + Neon (od 19.12.2026)

Zasady (obowiązują obu wykonawców):
1. Zanim edytujesz plik w android-19/** (lub innym współdzielonym miejscu), dopisz wiersz poniżej: `ścieżka | wykonawca | etap | od (godzina)`. Jeśli plik jest już zablokowany przez drugiego wykonawcę – NIE edytuj go; wybierz inną pracę albo zapisz potrzebną zmianę jako łatkę w katalogu swojego etapu (`pending/<plik>.patch`) do zastosowania później.
2. Po zakończeniu etapu (build + testy) usuń swoje wiersze.
3. Każdy build Androida (m/Kati/Ninja) uruchamiaj wyłącznie przez blokadę: `flock $WORK/.android-build.lock <polecenie budowania>`. Nigdy dwa buildy jednocześnie.
4. Nie cofaj ani nie nadpisuj zmian drugiego wykonawcy. Testy regresji (run-checks innych etapów) mogą wykazać zmiany drugiego – opisz je, nie „naprawiaj”.

| plik | wykonawca | etap | od |
|---|---|---|---|
| android-19/device/msft/talkman/camera/windows_arc/talkman_arc_worker_mgr.inc | Codex (W9) | W9 | 16:57 |
| android-19/device/msft/talkman/camera/windows_arc/talkman_arc_worker_protocol.h | Codex (W9) | W9 | 16:57 |
| android-19/device/msft/talkman/camera/windows_arc/talkman_icaros_worker.c | Codex (W9) | W9 | 16:57 |
| android-19/device/msft/talkman/camera/windows_arc/rom/talkman-icaros-worker | Codex (W9) | W9 | 16:57 |
| android-19/device/msft/talkman/camera/QCamera2/HAL3/talkman_arc_hal.cpp | Codex (W9) | W9 | 16:57 |
| camera-re16-20261211/rear-fix/neon-tuning/N5-worker-zsl/build-persistent-worker.sh | Codex (W9) | W9 | 16:57 |
| camera-re16-20261211/rear-fix/neon-p3/LUKI.md | Codex (W9) | W9 | 16:57 |
| camera-re16-20261211/KOLEJKA-1do1.md | Codex (W9) | W9 | 16:57 |

> **UWAGA dla W1 (Opus 20:25):** przed nałożeniem `N6/pending/kernel-cci-sof-ack.patch` zamień `ktime_get_ns()` na `ktime_to_ns(ktime_get())` (jądro 3.10 go nie ma), a w `opencamera-arcwin1to1.patch` ogranicz `queryFrontStrictMatchAsync()` do `features & 128`. Szczegóły: `codex-stages/W1-paczka-wdrozenia/BRIEF.md`, sekcja „Uwagi z ponownego przeglądu N6b”.
