# Blokady plików – praca równoległa Codex + Neon (od 19.12.2026)

Zasady (obowiązują obu wykonawców):
1. Zanim edytujesz plik w android-19/** (lub innym współdzielonym miejscu), dopisz wiersz poniżej: `ścieżka | wykonawca | etap | od (godzina)`. Jeśli plik jest już zablokowany przez drugiego wykonawcę – NIE edytuj go; wybierz inną pracę albo zapisz potrzebną zmianę jako łatkę w katalogu swojego etapu (`pending/<plik>.patch`) do zastosowania później.
2. Po zakończeniu etapu (build + testy) usuń swoje wiersze.
3. Każdy build Androida (m/Kati/Ninja) uruchamiaj wyłącznie przez blokadę: `flock $WORK/.android-build.lock <polecenie budowania>`. Nigdy dwa buildy jednocześnie.
4. Nie cofaj ani nie nadpisuj zmian drugiego wykonawcy. Testy regresji (run-checks innych etapów) mogą wykazać zmiany drugiego – opisz je, nie „naprawiaj”.

| plik | wykonawca | etap | od |
|---|---|---|---|
| camera-re16-20261211/rear-fix/codex-stages/F10-architektura-plan/** | Neon | F10 | 10:30 |
