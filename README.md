# talkman-port-notes

Research log of an unofficial port of **LineageOS 19.1 (Android 12L)** to the
**Microsoft Lumia 950 XL (`talkman`, Snapdragon 810 / msm8994)**.
This is a work in progress, not a finished ROM: the repository publishes the
notes, per-round patches, offline analysis tools and flashing tools that
came out of the work, cleaned of anything specific to the author's phone.

## Related repositories (branch `lineage-19.1` where applicable)

- Device tree: https://github.com/KrzysMak1/android_device_msft_talkman
- Kernel: https://github.com/KrzysMak1/android_kernel_mmo_msm8994
- Camera app: https://github.com/KrzysMak1/talkman_camera_app

Credits for upstream projects, community work and firmware sources are
listed in `CREDITS.md` of the device repository; this repository only
reuses their ideas and cites them in the individual notes.

## Layout

One folder per working round, named `<topic>-<YYYYMMDD>` (date the round was
started; `camera-re*` are the numbered camera reverse-engineering rounds,
`tel*` telephony/VoLTE rounds). Typical contents of a round folder:

- `README.md` / `*.md`: reports, findings, continuation notes (mostly in
  Polish; some English);
- `patches/*.patch`: the code changes of that round against the device,
  kernel or frameworks trees;
- `tests/`, `tools/`, top-level `*.py` `*.sh` `*.c`: offline tests and
  analysis tools (decoders, replays, model checks);
- `*.asm`: short disassembly excerpts used as evidence (each about 20 KB or
  less, instructions only). There are about 950 such short excerpts of Windows
  driver disassembly (~3.9 MB in total), quoted for interoperability research.

Other folders: `android-19-port/` (port notes, patches, tools, flash-day
scripts), `flash-route/` and `flash-12l-*/` (flashing and TWRP-zip
preparation tools), `tools/` (loose flashing / verification scripts),
`research/`, `vendor-audit/` (provenance and audit notes).

Paths like `work/<round>/...` in the notes refer to the folders of this
repository (some rounds were not published).

## Round index

- `android-19-port/` - Przejście ROM-u Lumii 950 na LineageOS 19.1 / Android 12L (25.11.2026)
- `camera-12l-20261129/` - Aparat na 12L v15: inwentarz i stan (29.11.2026)
- `camera-ae-inputs-20261107/` - Current deployment: camera-ae-inputs-20261107
- `camera-af-brightness-20261106/` - Current camera deployment — 7 November 2026
- `camera-autofocus-20261106/` - Newer verified state
- `camera-awb-solver-20261107/` - Original AUTO AWB deployment, 7 November 2026
- `camera-community-refs-20261204/` - Publiczne repozytoria o aparacie Lumii 950/950 XL: kopie lokalne (4.12.2026)
- `camera-coordinate-20261106/` - CURRENT deployed camera state, 6 November 2026
- `camera-feature-restore/` - Active continuation state, 28 Oct2026
- `camera-lsc-20261105/` - Live camera continuation — 5 November 2026
- `camera-original-aec-actuation-20261108/` - Oryginalny regulator ekspozycji — Lumia 950, 8 listopada 2026
- `camera-original-aec-controller-20261107/` - Aparaty Lumia950 — oryginalna kalibracja przy ręcznej i długiej ekspozycji
- `camera-original-aec-live-20261107/` - Aparat Lumia950 — dokładny czas ekspozycji w oryginalnym AWB i AF
- `camera-original-wb-consumers-20261107/` - Continuation
- `camera-parity-20261113/` - Lumia 950 — zapis sprawdzonego stanu aparatu, 13 listopada 2026
- `camera-re-20261129/` - Lumia 950 RM-1104 · analiza offline, 29.11.2026
- `camera-re10-20261204/`
- `camera-re11-20261205/`
- `camera-re12-20261207/`
- `camera-re13-20261207/`
- `camera-re14-20261210/` - RE14 — natywne okna IMX230 dla ROM-u v26
- `camera-re15-20261210/` - RE15 — PDAF w natywnym wizjerze DCC 12 (10.12.2026)
- `camera-re2-20261129/`
- `camera-re3-20261130/` - Lumia 950 RM-1104 · PDAF i ostrość · 30.11.2026
- `camera-re4-20261130/`
- `camera-re5-20261130/` - Lumia 950 RM-1104 · aparat · runda 5
- `camera-re6-20261203/`
- `camera-re7-20261203/`
- `camera-re8-20261203/`
- `camera-re9-20261204/`
- `camera-resume-20261104/`
- `camera-wb-presets-20261107/` - Exact continuation
- `camera-windows-ae-awb-20261107/` - Deployment: original global AWB lux into AF, 7 November 2026
- `flash-route/`
- `hotspot-20261103/` - COMPLETED — 2026-11-03
- `lte-plus-20261124/` - LTE+ w ROM-ie Lumii 950 (24.11.2026)
- `research/`
- `small-20261129/`
- `small2-20261129/` - Do zlecenia Codexowi 30.11 (limit do 01:03)
- `small3-20261203/`
- `tel1-20261206/`
- `tel2-20261206/`
- `tel3-20261206/`
- `tel4-20261207/`
- `tel5-20261207/`
- `tools/`
- `vendor-audit/` - APN build compatibility: LineageOS 18.1 and moving vendor/apn
- `windows-display-20261125/` - Lumia 950 Color profile specification for Android 12L

## What is deliberately NOT here

Phone-specific data (logs, logcat/dmesg, bugreports, screenshots, NVM / OTP /
EEPROM / calibration dumps, modem EFS/NV, partition images, serial numbers,
IMEI/IMSI/ICCID, phone numbers, MAC addresses, Wi-Fi names, coordinates,
local paths and user names), proprietary binaries and firmware (Windows
drivers, Qualcomm / Motorola / Google blobs, APKs, extracted Windows files),
build outputs and copies of third-party trees. Paths in
the notes use `$WORK`, `$PROJECT` and `$HOME` placeholders and some scripts
refer to input files (for example a private NVM dump or an extracted Windows
driver) that you must supply yourself; they will not run as-is.

## Licence

See `LICENSE.md`: documentation CC BY 4.0, tools and scripts Apache-2.0, kernel patches
GPL-2.0, other patches Apache-2.0. Disassembly excerpts are quoted, not relicensed.
Third-party snippets keep their own licences.
