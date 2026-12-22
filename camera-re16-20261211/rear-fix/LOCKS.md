# Blokady plików – praca równoległa Codex + Neon (od 19.12.2026)

Zasady (obowiązują obu wykonawców):
1. Zanim edytujesz plik w android-19/** (lub innym współdzielonym miejscu), dopisz wiersz poniżej: `ścieżka | wykonawca | etap | od (godzina)`. Jeśli plik jest już zablokowany przez drugiego wykonawcę – NIE edytuj go; wybierz inną pracę albo zapisz potrzebną zmianę jako łatkę w katalogu swojego etapu (`pending/<plik>.patch`) do zastosowania później.
2. Po zakończeniu etapu (build + testy) usuń swoje wiersze.
3. Każdy build Androida (m/Kati/Ninja) uruchamiaj wyłącznie przez blokadę: `flock $WORK/.android-build.lock <polecenie budowania>`. Nigdy dwa buildy jednocześnie.
4. Nie cofaj ani nie nadpisuj zmian drugiego wykonawcy. Testy regresji (run-checks innych etapów) mogą wykazać zmiany drugiego – opisz je, nie „naprawiaj”.

| plik | wykonawca | etap | od |
|---|---|---|---|
| android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/Makefile | Codex (L2) | L2 | 18:44 |
| android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/msm_sensor.c | Codex (L2) | L2 | 18:44 |
| android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash/hill_win.c | Codex (L2) | L2 | 18:44 |
| android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash/hill.c | Codex (L2) | L2 | 07:41 |
| android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash/hill_win.h | Codex (L2) | L2 | 18:44 |
| android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash/hill_sensor.h | Codex (L2) | L2 | 18:44 |
| android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash/msm_flash_hill.c | Codex (L2) | L2 | 18:44 |
| android-19/device/msft/talkman/camera/sensors/hill_flash/talkman-hill-setup.sh | Codex (L2) | L2 | 18:44 |
| android-19/device/msft/talkman/camera/QCamera2/HAL/QCamera2HWI.cpp | Codex (L2) | L2 | 18:44 |
| android-19/out/target/product/talkman/vendor/bin/talkman-hill-setup.sh | Codex (L2) | L2 | 18:44 |
| android-19/out/target/product/talkman/vendor/lib/hw/camera.msm8992.so | Codex (L2) | L2 | 18:44 |

> **UWAGA dla W1 (Opus 20:25):** przed nałożeniem `N6/pending/kernel-cci-sof-ack.patch` zamień `ktime_get_ns()` na `ktime_to_ns(ktime_get())` (jądro 3.10 go nie ma), a w `opencamera-arcwin1to1.patch` ogranicz `queryFrontStrictMatchAsync()` do `features & 128`. Szczegóły: `codex-stages/W1-paczka-wdrozenia/BRIEF.md`, sekcja „Uwagi z ponownego przeglądu N6b”.
