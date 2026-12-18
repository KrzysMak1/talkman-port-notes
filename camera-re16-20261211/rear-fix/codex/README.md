# Lumia 950 · poprawki tylnego aparatu

[Raport](RAPORT.md) zawiera oś czasu migawki, adresy Windows i wyniki weryfikacji. Łaty są już nałożone w `android-19/device/msft/talkman/camera/`. Na czystą kopię bazową można je nałożyć z tego katalogu przez `patch -p1`.

| Łata | Właściwość `persist.camera.talkman.*` | Gdy brak właściwości |
|---|---|---|
| [B5](01-b5-halarc-raw-guard.patch) | `halarcrawguard=1` pomija próbę ARC w HAL, gdy sesja nie ma wewnętrznego kanału RAW | `0` |
| [P0-2](02-p0-run3a-rear-face.patch) | `run3aglue=0` przywraca dyspozytor AEC sprzed zmian RE16. Odczyt przy konstrukcji instancji AEC, więc po zmianie należy ponownie otworzyć sesję | `1` |
| [P0-4](02-p0-run3a-rear-face.patch) | `winrearface=1` podaje ROI twarzy do Windows AEC tyłu. Wymaga detekcji twarzy z aplikacji i `windowsae=2` do zastosowania wyniku | `0` |

Weryfikacja z katalogu `work`:

```sh
python3 camera-re16-20261211/rear-fix/codex/test-routing.py
PYTHONDONTWRITEBYTECODE=1 python3 camera-re16-20261211/rear-fix/codex/test-replay.py
```

Pierwszy skrypt kompiluje wycinki bieżącego kodu hostowym C/C++. Drugi odczytuje logi, korzysta z lokalnej biblioteki Unicorn w `camera-re16-20261211/.pylib` i z istniejących binariów oraz danych testowych portu. [Wyjście testów](tests.log) · [wyjście m](build.log) · [wyjście Ninja](build-ninja.log).

Kompilacja z katalogu `work`:

```sh
build-host/run-ubuntu -C android-19 /bin/bash -lc +  'source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && m -j12 camera.msm8992 libtalkman_windows_af talkman-stock-awbd'
```

W tym środowisku `m` zatrzymało się na gnieździe `path_interposer`. Istniejący graf można wykorzystać poleceniem:

```sh
build-host/run-ubuntu -C android-19 /bin/bash -lc +  'flock -w 60 out/.lock env PATH="$PWD/prebuilts/build-tools/path/linux-x86:$PWD/out/.path:$PATH" prebuilts/build-tools/linux-x86/bin/ninja -f out/combined-lineage_talkman.ninja -j12 camera.msm8992 libtalkman_windows_af talkman-stock-awbd'
```
