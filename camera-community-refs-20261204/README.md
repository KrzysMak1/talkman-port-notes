# Publiczne repozytoria o aparacie Lumii 950/950 XL: kopie lokalne (4.12.2026)

To płytkie klony **tylko do odczytu**, jako źródło faktów. Nie budujemy ich i nie uruchamiamy ich skryptów. Opracowanie wiedzy jest w `../camera-parity-20261113/full-plan/ZRODLA-ZEWNETRZNE-APARAT-20261204.md`.

| Katalog | Źródło (gałąź) | Licencja | Najważniejsze |
|---|---|---|---|
| `hraj9258_android_device_msft_talkman` | gitlab.com/hraj9258/android_device_msft_talkman (`lineage-18.1-talkman`, `901b039`) | brak pliku | `camera/sensors/imx230/`: `flash_lib_hill.c`, `sensor_lib_imx230.c`, `actuator_lib_talkman.c`, `chromatix/gen-chromatix-c.py`, `af/gen-af-c.py`, README |
| `giannoccarol_android_device_msft_cityman` | github giannoccarol (`lineage-23-cityman`, sparse: camera, camera-sensors, *.md) | brak | `CAMERA-ANDROID13.md`, `README-cityman.md`, `camera-sensors/{hill-flash,imx230,vs6955,front-tuning,rear-tuning,carrera-af,ck71ir}` |
| `ET-dev-ops_Lumia950XL-Camera` | github ET-dev-ops (main) | brak | `reverse-engineering/reports/*.md` (37 raportów z analizy W10M), `reverse-engineering/dcc/` |
| `leojukic03_lumia-iris-notes` | github | brak | `FINDINGS.md` (CSI i regulatory według Windows) |
| `andrew-lE2A_LumiaFaceID` | github | sprawdzić | tęczówka na Androidzie 16 (336 MB) |
| `giannoccarol_cityman-camera` | github | GPL-3.0 | aplikacja Arco (Camera2) |
| `EpicLPer_Lumia950-Camera-Bringup` | github | GPL-2.0 (kod), CC0 (notatki) | notatki z uruchamiania 950 (smia65pp, CSID) |
| `kernel-commits-giannoccarol.txt` | lista commitów aparatu w `giannoccarol/android_kernel_mmo_msm8994` | | m.in. Hill flash: `a44648b956e`, `b3338725837`, `9332bd6100d` |

Jądra (bez klonowania): `giannoccarol/android_kernel_mmo_msm8994` (`lineage-23-cityman`), `Android4Lumia950/android_kernel_mmo_msm8994` (`lineage-21.0`), `hraj9258/android_kernel_mmo_msm8994`.

Odświeżenie: `git -C <katalog> pull --depth 1` (tylko po decyzji, nie automatycznie).
