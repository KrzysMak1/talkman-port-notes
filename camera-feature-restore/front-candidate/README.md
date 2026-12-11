# Ducati front camera candidate — offline, 27 October 2026

This directory contains a **new real sensor library**, not a renamed OV5693 or
IMX214 driver. It programs the original Nokia Ducati sensor using its stock
Windows DCC init and resolution lists. It has not yet been installed or tested
on the phone. Parent/root owns every ADB operation.

## Ready artifacts

- `libmmcamera_ducati.so`: ARM32, linked against the already built LOS18.1
  bionic/cutils/log libraries. See `build-validation.json` for SHA and inputs.
- `ducati_lib.c`, `ducati_clark_abi.h`, `ducati_dcc_tables.h`, `Android.mk`.
- `talkman-front-ducati-candidate.dtb`: derives from the verified single-colon
  torch DTB. Only `/soc/qcom,cci@fda0c000/qcom,camera@1` and scanner `status`
  change. All other bytes/properties, old phandles, memory reservations and
  rear camera properties are checked unchanged. See `front-dtb-manifest.json`.
- `libmmcamera2_sensor_modules-ducati-candidate.so`: **separate** copy of the
  exact Clark module blob; its unused `ov5693` sensor list literal becomes
  `ducati`. This selects the new genuine Ducati library. No alias sensor DLL
  is created. Source SHA is enforced before transformation.
- `provisional-isp-dependencies.json`: eight existing Clark OV5693 chromatix
  files, 415,936 bytes total, used under their actual names for initial ISP
  bring-up. These are **not Ducati calibration**. No Windows IQ block has
  been converted to Android chromatix.

Reproduce offline:

```sh
python3 work/camera-feature-restore/front-candidate/extract-ducati-dcc.py
python3 work/camera-feature-restore/front-candidate/verify-clark-layout.py
python3 work/camera-feature-restore/front-candidate/build-candidate.py
python3 work/camera-feature-restore/front-candidate/patch-loader-list.py
python3 work/camera-feature-restore/front-candidate/make-front-dtb.py
```

The isolated builder writes only this directory. The Android makefile is for
later integration at an Android source path; no source tree was edited here.

## Facts established by stock data and live read-only measurements

Root captured the current phone's registers in
`../front-smia-readonly/register-words.json`, after rechecking the module ID
across power cycles. CCI master0 / SID7 `0x10` / 16-bit register addressing
responds with module `0x2140` at `0x0000`, die `0x03bb` at `0x0016`.

The actual front is GRBG (SMIA pixel order0), has black pedestal64 and a native
2600×1952 array. Original modes crop four pixels per edge to2592×1944 or bin
to1296×972. CSI lane mode1 means two data lanes. Exposure margin is9 lines;
gain is `256/(256-code)`, with code0..240 in steps16. This is read from the
sensor's own gain coefficients, not inferred from the similar HM5040 driver.

**MCLK must be9.6MHz for these DCC PLL lists.** The live limits are PLL input
6..12MHz, PLL output≤2000MHz, VT pixel clock≤168MHz. DCC modes0..3 use
PLL multiplier208, predivide1, VT sysdivide2, pixeldivide10. At9.6MHz that
gives1996.8MHz PLL and99.84MHz VT. Applying these lists at the scanner's24MHz
would produce4992MHz PLL and exceed the reported limit. DCC mode4 gives
168MHz VT exactly at9.6MHz.

Cold `EXTCLK_FREQUENCY_MHZ=0x0600` is the register reset value, not an observed
AP clock measurement. The candidate supplies an actual9.6MHz clock and writes
the standard9.6MHz Q8.8 descriptor `0x099a`.

Modes0..3 output uncompressed RAW10. Modes4..7 output **DPCM10→8**, with the
measured CSI DPCM datatype0x30, and require CAF decode mode5. DPCM modes are
disabled initially; `persist.camera.ducati.dpcm=1` exposes them for a distinct
hardware test. Do not describe them as ordinary RAW10 on the wire.

The original DCC contains805 init writes and eight49-register resolution
lists. All register lists are byte-identical between0A214000 and0A214001.
The trailing zero record is excluded as a terminator. DCC block5 overrides
read-only limits in the Windows driver; **it is not sent as I2C writes**.

## Integration details and verification still required

The original compatible DTB's disabled camera1 is an MTP description with
wrongMCLK1 and GPIO94/93. It must never simply be enabled. The candidate imports
the author's corrected Talkman camera1 node: MCLK2GPIO15, resetGPIO104,
L17VANA2.8V, CCI0, CSI/CSIPHY2. It adds the measured `ducati` module identity
and9.6MHz power sequence. Scanner is disabled in this candidate because it
otherwise requestsGPIO104 at probe and holds the front in reset.

Physical lane mapping and settle remain unverified. The initial explicit
candidate is assignment0x4320 / mask0x7 / settle0x1b, based on the platform
two-lane defaults, **not a recovered Microsoft routing fact**. They are
adjustable before camera load via these laboratory properties:

```text
persist.camera.ducati.lanes
persist.camera.ducati.mask
persist.camera.ducati.settle
```

Values accept hexadecimal strings. The DTB does not add a CSID2 lane override,
so the kernel does not silently replace that library setting. Property changes
take effect when the sensor library is reloaded in the daemon.

Eight provisional chromatix dependencies must be installed under their actual
names for the candidate to load. Optical metadata not established by local
evidence remains zero; frontF2.4 is from Microsoft's specifications. ISP color,
noise, lens shading, lens focal length and field-of-view need proper Ducati
calibration before release. The chosen OV5693 tables do not establish parity
with Windows image quality.

Current GPIO torch fallback is board-wide in `QCameraParameters` and
`QCamera2Factory`. Before exposing camera1, restrict this fallback to rear
facing capability / camera0 and ensure front opening/closing does not send
rear lamp status under camera1. Ducati's real slave data advertises no flash.

Validate first: `ducati probe succeeded`, exactly two real camera devices with
front facing identity, CSI2 ECC/CRC counters, actual preview frames, front JPEG
decoded at the selected size and a new saved file, rear regression capture,
switching both ways, then cold reboot. A successful offline build or probe
alone is not a working front camera.

## ABI boundary

Clark uses an inline ARM32 SDK struct with five32-byte slave names. The older
pointer-based `hal-reference/includes/sensor_lib.h` and2017single-name SDK are
both incompatible. The minimal header here names only required fields and
zeroes vendor extensions. C static assertions verify every used field offset;
`verify-clark-layout.py` checks25anchors against the actual selected Clark
sensor ELF, including the two callback locations and20/56/140-byte records.
Live daemon validation remains necessary for unnamed extensions and runtime
assumptions. Do not replace an ABI failure with a sensor alias.
