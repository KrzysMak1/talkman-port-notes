# Port Spec: Front Camera (Ducati `0A214000.dcc`) & ARC/DNG Pipeline (`Icaros.dll`)

**Priority:** P2 (Front viewfinder/video sharpness & NR parity, ARC RAW gain split & dynamic DNG tags)  
**Decompiled sources:**
- `decomp/Icaros.dll/`: `10171e48_icaros_clarity_face.c`, `100e2384_icaros_dng_neutral.c`, `100e259c_icaros_dng_blacklevel.c`, `100e294c_icaros_dng_noiseprofile.c`, `1019d1a8_icaros_dng_set_cdcc_nvm.c`, `1014fbd0_icaros_sensor_temp.c`
- `decomp/qccamcore8992.sys/`: `0046370c_dcc_0006_0f_vibrance.c`, `00460a18_dcc_0006_0b_sharpen.c`, `0044a4fc_blc_4ch_pedestal.c`, `00449cdc_spatial_pedestal_apply.c`
- `decomp/qccamrearsensor_primarySMIApp8992.sys/`: `004112e8_rear_temp_read.c`, `004063bc_rear_temp_report.c`

---

## 1. Front Camera (`0A214000.dcc`) Gaps & DCC Map
Exact block `0x0006` (`file 0x011b0`, 45 237 B, 18 subblocks) offsets for Ducati (`0x2140`):
| Subblock | Feature | `0A214000.dcc` File Offset | Size | Current Android Status |
|---|---|---:|---:|---|
| `0x02` | CCM (`SRGBMatrix`/`plain`) | `0x01225` | 603 B | Ported (`plainSRGBMatrix` only; full `SRGBMatrix` pending `winsrgb`) |
| `0x03` | LSC (7× 41×31 + lux/gain) | `0x01480` | 35 679 B | Ported (`winfrontlsc=1`), bypasses lux table (`lux=-1.0f`) |
| `0x04` | AWB (28 pts + NVM) | `0x09fdf` | 1 479 B | Ported (`windowsawb=1`), affected by `exposure[2]`/`controls` bugs |
| `0x05` | AEC (`iFaceRoiWeight=60`) | `0x0a5a6` | 110 B | Ported (`windowsae=2` + `winfrontface=1`) |
| `0x06` | Pedestal + Noise Model | `0x0a614` | 1 266 B | Scalar BLC ported (`66->64`); `0x00449cdc` noise model unported |
| `0x0a` | NR / WNR | `0x0aef1` | 310 B | **Missing** — viewfinder/video uses donor `ov5693` CPP |
| `0x0b` | Sharpen | `0x0b027` | 176 B | **Missing** — viewfinder/video uses donor `ov5693` CPP |
| `0x0f` | Vibrance / YBoost / Clarity (`iClarityAmount=30`, `iClarityFacePercentage=50`) | `0x0bd06` | 920 B | Only in ARC stills (`Icaros.dll:0x10171e48`); VF/video lacks Clarity/skin protection |

---

## 2. ARC & DNG Contradictions
1. **`windows_arc/talkman_icaros_dng.c:87,91-99` vs `Icaros.dll:100e2384/100e259c/100e294c`:**
   - Custom C writer hardcodes `BlackLevel = 64` and `AsShotNeutral = {7619/10000, 1, 5192/10000}`, ignoring live AWB gains and dynamic BLC (`0x0044a4fc`), and uses static single-unit rear matrices (`QCamera2/HAL3/talkman_dng_profile.h:26`, rejecting front camera).
   - `Icaros.dll` reads live `AsShotNeutral` (`0xc628`), dynamic `Lin.BlackLevel` (`0xc61a`), `NoiseProfile` (`100e294c`), and CDCC+NVM per-unit `Calibration1/2` (`1019d1a8`).
2. **`windows_arc/talkman_icarosd.c:44,49-83,387-397`:**
   - `derive_gains()` splits ISO via Clark `libmmcamera_mot_imx230_clark.so` (`iso/50.0f`), instead of actual confirmed sensor AG/DG (`sensor_ack`) and Windows base ISO 80.
   - Live 3A handoff (`talkman_3a_live`) is wired only to legacy `Default` pipe (`run_child`), not `Analyzer`/`HDR`/`FnF` (`run_pipe_z`).
3. **Native-mode ARC conflict (RE14):** Under `nativemodes=1` JPEG-only sessions, HAL skips full-RAW allocation, depriving ARC of RAW frames unless an internal RAW stream is kept active.
4. **Sensor Temperature (`sensor_ack/sensor_temperature.inc:177-184` vs `qccamrearsensor:0x004112e8/0x004063bc`):**
   - Windows reads IMX230 `0x013a` via CSI embedded ISL lines (`DAT_0083a4bc=0x13a`) and outputs signed `int8_t` °C — matching `sensor_temperature.inc`'s `int8_t` cast (provided ISL interpreter adds zero offset).

---

## 3. Concrete Code Mapping
1. **`windows_arc/talkman_icaros_dng.c:87-99`**: Populate `AsShotNeutral` from frame AWB gains and `BlackLevel` from `0x0044a4fc`; compute `NoiseProfile` via `0x00449cdc`.
2. **`windows_arc/talkman_icarosd.c:49-83`**: Feed confirmed `sensor_ack` `(AG_q8, SensorDG_q8, ISPDG_q8)` into Icaros instead of re-deriving via Clark `iso/50.0f`.
3. **Front CPP (`ov5693` replacement)**: Extract Ducati CPP ASF/WNR tables from `qccamfrontsensor_secondarySMIApp8992.sys` and wire into front `winasf`/`winwnr` overlay.
4. **`QCamera2/HAL3/QCamera3HWI.cpp:1515-1554`**: Preserve ARC internal full-RAW channel when `nativemodes=1` is active on JPEG-only sessions.
