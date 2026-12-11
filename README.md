# talkman-port-notes

Research log of the unofficial **LineageOS 19.1 (Android 12L)** port to the **Microsoft Lumia 950**
(`talkman`, RM-1104, Qualcomm MSM8992 / Snapdragon 808).

This repository holds what came out of the work besides the ROM sources: reports, the patches of
each working round, offline analysis tools, reverse-engineering notes about the Windows 10 Mobile
drivers, and the flashing tools. It is a **work in progress**, published to share the work in its
current state, not a finished product. Everything specific to the author's own phone (logs, dumps,
serial numbers and similar) was removed.

Most reports are written in **Polish**; prompts and some reports are in English.

State of this page: 23 December 2026.

**Quick links:** [where to start](#where-to-start) · [main results](#main-results-so-far) ·
[index](#index) · [ROM status](https://github.com/KrzysMak1/android_device_msft_talkman#status-at-a-glance)

## Where to start

| You want to know | Read |
|---|---|
| What works on the phone now | [status table of the device repository](https://github.com/KrzysMak1/android_device_msft_talkman#status-at-a-glance) |
| Every hardware part, checked one by one (3 Dec 2026, Polish) | [RAPORT-SPRZETU-12L-20261203.md](android-19-port/RAPORT-SPRZETU-12L-20261203.md) |
| How the move to Android 12L was done (Polish) | [android-19-port/README.md](android-19-port/README.md) |
| How the Windows camera works inside, with code addresses | [camera-re16-20261211/README.md](camera-re16-20261211/README.md) and its `specs/` |
| How our camera still differs from Windows (17 Dec 2026, Polish) | [ROZNICE-APARAT-vs-WINDOWS.md](camera-re16-20261211/ROZNICE-APARAT-vs-WINDOWS.md) |
| **What to do next in the camera, in order (24 Dec 2026, Polish)** | [PRIORYTETY-APARAT-20261224.md](camera-re16-20261211/PRIORYTETY-APARAT-20261224.md) |
| Camera work queue and test results up to 21 Dec 2026 (Polish) | [KOLEJKA-1do1.md](camera-re16-20261211/KOLEJKA-1do1.md) |
| Why VoLTE does not work | [telephony-20261206](android-19-port/telephony-20261206) and `tel1` to `tel5` |
| Why Android 13 is not possible | [ANDROID-13-PLUS-EBPF-ZRODLA-20261204.md](android-19-port/ANDROID-13-PLUS-EBPF-ZRODLA-20261204.md) |

A report describes the day in its name. When two reports disagree, trust the newer one, and trust
the code repositories over both.

## Main results so far

- **Android 12L on a 3.10 kernel.** Networking runs without eBPF and the app freezer uses cgroup v1.
- **Windows camera algorithms on Android.** Exposure, white balance, autofocus, lens shading, colour
  and Rich Capture run the original Windows math with the phone's own calibration.
- **The lens did not move at first** because its motor had no power in the device tree. After the
  fix, the phase data for PDAF follows the lens
  ([rear-fix/pdaf](camera-re16-20261211/rear-fix/pdaf)).
- **Focus at zoom and in dim light** was reproduced and fixed on the phone (20 Dec 2026).
- **Flash.** The three-LED driver lights the torch in seven levels, but the photo flash with the
  Windows profile still gives no light.
- **VoLTE is closed.** The modem firmware has no IMS profile for the tested carrier and does not accept
  the settings that would add one.

## Related repositories

| Repository | Branch | Role |
|---|---|---|
| [android_device_msft_talkman](https://github.com/KrzysMak1/android_device_msft_talkman) | `lineage-19.1` | Device tree, build and install guides, [CREDITS.md](https://github.com/KrzysMak1/android_device_msft_talkman/blob/lineage-19.1/CREDITS.md) |
| [android_kernel_mmo_msm8994](https://github.com/KrzysMak1/android_kernel_mmo_msm8994) | `lineage-19.1` | Linux 3.10 kernel |
| [talkman_camera_app](https://github.com/KrzysMak1/talkman_camera_app) | `talkman` | "Aparat Lumia" camera app (Open Camera fork) |

The code in those repositories is the current state. The patches here are history: each one was
made against the tree of its time and may not apply to the current branches.

## How a round folder looks

Folders are named `<topic>-<YYYYMMDD>` (the day the round started). Typical contents:

- `README.md` and other `*.md`: findings, decisions, test results;
- `patches/*.patch`: the code changes of that round (device tree, kernel or frameworks);
- `tests/`, `tools/` and loose `*.py`, `*.sh`, `*.c`: offline tests and analysis tools (decoders,
  replays, model checks);
- `prompts/`: task descriptions given to the AI coding agents that did parts of the work;
- `*.asm` files named as evidence in the notes are disassembly excerpts and are not published.

Paths like `work/<round>/...` in the notes refer to these folders; some rounds were not published.
Placeholders `$WORK`, `$PROJECT`, `$HOME`, `<SERIAL>`, `<SHA>` replace private values.

## Index

### Port and ROM

| Folder | Content |
|---|---|
| `android-19-port/` | Move from LineageOS 18.1 to 19.1 (Android 12L): decisions, patches, build and flash-day tools, regression checks |
| `small-20261129/`, `small2-20261129/`, `small3-20261203/` | Small ROM clean-ups, tool tests, post-flash regression checker |
| `vendor-audit/` | Provenance and build checks of vendor files (APN, blob origin) |
| `research/` | Patch checks, Clark blob download helper, APN compatibility |
| `windows-display-20261125/` | Lumia colour profiles from Windows: specification for the Settings page |
| `hotspot-20261103/` | Wi-Fi hotspot (2.4 / 5 GHz) on the 3.10 kernel |
| `lte-plus-20261124/` | LTE+ (carrier aggregation) indicator |

### Telephony

| Folder | Content |
|---|---|
| `tel1-20261206/` | Call state between qcril and Android 12; first VoLTE analysis |
| `tel2-20261206/` | Remaining telephony features; modem IMS / VoLTE state |
| `tel3-20261206/` | IMS settings in modem EFS: DIAG authentication, write tests, write lock |
| `tel4-20261207/` | How Windows 10 Mobile enabled VoLTE on this phone (WMRil, QMI IMS settings) |
| `tel5-20261207/` | Offline EFS2 editor and audit of a modemst backup |

### Camera: Windows camera pipeline (November 2026)

| Folder | Content |
|---|---|
| `camera-feature-restore/`, `camera-resume-20261104/` | Restoring camera features on the ROM; camera enumeration, Camera2, colour |
| `camera-lsc-20261105/` | Original Windows colour matrices and dynamic lens shading on both cameras |
| `camera-coordinate-20261106/`, `camera-autofocus-20261106/`, `camera-af-brightness-20261106/` | Original Windows autofocus: coordinates, histogram input, brightness |
| `camera-ae-inputs-20261107/`, `camera-windows-ae-awb-20261107/` | Exposure inputs; scene lux from the Windows AWB into AF |
| `camera-awb-solver-20261107/`, `camera-wb-presets-20261107/`, `camera-original-wb-consumers-20261107/` | Original Windows auto white balance, presets and their consumers |
| `camera-original-aec-controller-20261107/`, `camera-original-aec-live-20261107/`, `camera-original-aec-actuation-20261108/` | Original Windows exposure controller: calibration, live timing, actuation |
| `camera-parity-20261113/` | Checked camera state and remaining differences from Windows |
| `camera-12l-20261129/` | Camera on the 12L ROM: inventory, comparison with 18.1 |
| `camera-community-refs-20261204/` | Pointers to public Lumia camera repositories used as references |

### Camera: reverse-engineering rounds (RE, from 29.11.2026)

| Folder | Content |
|---|---|
| `camera-re-20261129/` | Image pipeline gaps: LTM, gamma, viewfinder vs ARC contrast |
| `camera-re2-20261129/` | Camera drivers: autofocus (IMX230, BU24210), UI notes |
| `camera-re3-20261130/` | PDAF: IMX230 phase data packing and the Windows NIPS controller |
| `camera-re4-20261130/` | Detail and noise reduction (CPP), flash, Rich Capture, Low Light Fusion, tone |
| `camera-re5-20261130/` | Round 5: source patches and proposals for ROM v17 |
| `camera-re6-20261203/` | Windows AF branches, colour round 2, gain and EIS, posture |
| `camera-re7-20261203/` | A/B test kit, Windows EIS port, front camera, video |
| `camera-re8-20261203/` | Viewfinder contrast and full sRGB matrix, detail 2, EIS warp, tone index |
| `camera-re9-20261204/` | Auto-flash, PDAF round 2, temporal noise, tone index 2 |
| `camera-re10-20261204/` | Black level, BPC and TNR; front camera colour; Hill flash; sensor modes |
| `camera-re11-20261205/` | Quality pass and property catalogue; ARC / HDR speed; sRGB |
| `camera-re12-20261207/` | PDAF: phase metadata from RDI into the Windows AF |
| `camera-re13-20261207/` | HDR render rebase and four known camera fixes |
| `camera-re14-20261210/` | Native IMX230 sensor windows (Windows DCC modes) for stills and viewfinder |
| `camera-re15-20261210/` | PDAF in the native 2496x1872 viewfinder: RAW8 transport fixed, phase format checked against Windows |
| `camera-re16-20261211/` | Rear and front camera towards 1:1 with Windows (details below) |

#### Inside `camera-re16-20261211/`

| Path | Content |
|---|---|
| `specs/`, `v2/specs/` | how each Windows camera block works |
| `rear-fix/pdaf`, `rear-fix/af`, `rear-fix/front`, ... | fixes by topic |
| `rear-fix/codex-stages/E1`-`E8` | ARC stills, front start, AF/AWB/LSC, speed, colour, flash, hardware JPEG |
| `rear-fix/codex-stages/F1`-`F11` | scene fixes, DNG, dead pixels, flash white balance, ARC inputs, stabilisation, ZSL design |
| `rear-fix/codex-stages/W1`-`W12` | install packages, low memory, noise reduction, AF at zoom and in the dark, photo time, ZSL in the app |
| `rear-fix/codex-stages/L1` | flash LEDs |
| `rear-fix/codex-stages/WGRANIE-*` | what was installed together, with the order and the way back |

Each stage folder has a `RAPORT.md`. "Offline" in a report means that the code passed tests on a PC
or in an ARM emulator, not on the phone.

### Flashing

| Folder | Content |
|---|---|
| `flash-route/` | TWRP zip preparation and updater-script checks |
| `tools/` | Backup before flashing, image validation, firmware and ROM verification |

## What is deliberately not here

Phone-specific data (logs, logcat / dmesg, bug reports, screenshots, NVM / OTP / EEPROM /
calibration dumps, modem EFS / NV, partition images, serial numbers, IMEI / IMSI / ICCID, phone
numbers, MAC addresses, Wi-Fi names, local paths), proprietary binaries and firmware (Windows
drivers, Qualcomm / Motorola / Google files, APKs, extracted Windows files), build outputs and
copies of third-party trees. Some scripts expect such inputs (for example an NVM dump or an
extracted Windows driver); you must supply your own, so they will not run as they are.

## Credits

The port builds on the work of many people: LineageOS, the Android4Lumia950 community, archienz,
EpicLPer, hraj9258, giannoccarol, ET-dev-ops, Open Camera and others. The full list with links is in
[CREDITS.md](https://github.com/KrzysMak1/android_device_msft_talkman/blob/lineage-19.1/CREDITS.md)
of the device repository. Much of the analysis and code was done with AI coding agents (Claude,
Codex); the `prompts/` folders show the tasks they were given.

## Licence

See [LICENSE.md](LICENSE.md): documentation CC BY 4.0, tools and scripts Apache-2.0, kernel patches
GPL-2.0, other patches Apache-2.0. Disassembly excerpts are quoted, not relicensed. Third-party
snippets keep their own licences.

## December 2026: `k19-port/`

Reports (Polish) of the 19.1 hardware work: sound (`RAPORT-dzwiek.md`), USB Type-C (`RAPORT-usbc.md`),
kernel fixes (`RAPORT-poprawki.md`), FM tuner (`RAPORT-fm.md`), automatic brightness
(`RAPORT-jasnosc.md`), microSD (`RAPORT-microsd.md`), vibration, gyroscope and GNSS (`RAPORT-pr.md`),
camera app 9670 (`RAPORT-app.md`), charging as in Windows (`RAPORT-ladowanie.md`, `RAPORT-qc.md`),
screen colours (`RAPORT-kolory.md`, `RAPORT-ustawienia-kolorow.md`), the kernel panic when a memory card is
mounted (`RAPORT-mnt.md`) and a review of the Glance patches, which are not in the ROM (`OCENA-glance.md`; the patches as received are in `GLANCE-wynik/src/`, and 0004 needs
the fix named in the review). Not on the phone yet: the step counter (`RAPORT-kroki.md`) and the face fixes of the
camera (`camera-re16-20261211/rear-fix/codex-stages/X1-twarz/`), anti-banding (`…/X2-migotanie/`) and the changes from the
reviewed pull requests (`k19-port/PRZEGLAD-PR-20261224.md`). Each says what was tested on a computer only and what on the phone.
