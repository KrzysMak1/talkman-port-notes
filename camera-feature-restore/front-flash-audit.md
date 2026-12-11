# Front and flash audit — 27 October 2026

Scope: offline local sources/stock Windows resources and primary public
references. This agent did not use ADB, flash, modify existing Android sources
or access user photos. Root exclusively owns phone operations.

## Useful changes prepared

A real Ducati sensor driver and an isolated front DTB candidate are ready in
`front-candidate/`. The library is compiled as ARM32 and has25raw-ELF ABI
anchors checked against Clark. It uses original stock0A214000/1DCC register
lists, not an IMX214/OV5693 alias. See its README for exact remaining live
validation, provisional ISP calibration, and reproducible scripts.

Original DCC discovery materially reduces the front driver work:805init writes,
eight49-register mode lists, matching between both stock revisions. The front
needs a new library, proper power ownership and correct CSI2 setup; adding an
XML CameraId alone would not create it in the active Clark daemon.

## Front hardware facts

Root's current read-only measurements reconfirm the author's module identity:
CCI0, SID7 0x10/write0x20, module0x2140/manufacturer0x0A, die0x03BB/manufacturer1.
`register-words.json` in `front-smia-readonly/` contains all captured words.
The nameDucati is established by original DCC names and its embedded comments.
IMX214 is disproved by the die identity and5MP geometry.

The similar BPI HM5040 init sequence shares589of768common register values with
the Ducati DCC;551of662common firmware byte locations also match. This is
useful comparative evidence for the sensor family. It does not override the
measured failure of the HM5040-specific ID register0x2016 to identify this
module. The candidate deliberately retains the real module nameDucati.

Current measuredSMIA gives GRBG Bayer, pedestal64, two lanes, native2600×1952,
gain256/(256-code), code0..240step16, coarse margin9. DCC RAW10 modes use
99.84MHz pixel clocks with9.6MHzMCLK.24MHzMCLK with those DCC PLL lists exceeds
the sensor's reported2GHzPLL limit. DPCM modes4..7 require datatype0x30 and
decode5, and initially remain hidden behind an explicit laboratory property.

The source author's corrected front node uses MCLK2GPIO15, resetGPIO104,
L17VANA, CCI0, CSI2. The old compatible DTB still retains the disabled MTP
camera1 node with unrelatedGPIO94/93 and MCLK1. Enabling that node is wrong.
The isolated transform imports the real node with translated phandles and
disables the separate scanner to avoidGPIO104ownership conflict. Its complete
semantic diff allows only the front node and scanner status; rear/display/
memory/provider identities are checked unchanged.

Physical CSI2 lane permutation and settle were not recoverable from the
available local files. No private schematic exists under the inspected work/
local-resource paths, and the external original archive is currently not
mounted. The candidate values0x4320/mask7/settle0x1b are identified as platform
defaults for controlled hardware testing, not as a schematic measurement.

## Flash and torch

The source already implements a genuine GPIO12torch backend:
`QCameraTorch.cpp` writes only `led:flash_torch`, factoryAPI2.4 exposes standalone
torch, and HAL1 supports off/auto/on/torch. A software strobe lights the same
torch before capture, waits for AEC or its time cap and switches it off when
capture buffers arrive. This is lower-power torch illumination around a photo,
not proof of the Windows synchronized high-currentRGBflash.

The compatible DTB inherited a concrete naming error: label
`led::flash_torch` has two colons, while all userspace paths and permissions use
`led:flash_torch`. Root confirmed the live mismatch, fixed only that label and
generated the separately verified torch DTB88c28f80661ea97dd8a6846d0e64369dea10d0fb4e8e34a2a535c32244268c2a.
This agent did not duplicate or overwrite that shared transform.

Do not bind MotorolaSKY81296 or PMIflash merely to produce flash capabilities.
Local author measurements show `led:torch_0` drives the red notificationLED.
GPIO12goes toN1400TORCH; no confirmed flash-controller I2C identity was present
in the local schematic-derived notes. Existing HAL behavior must be restricted
to the rear when camera1is enabled: the generic `hasTorch()` fallback otherwise
advertises and drives the rear lamp for front camera too.

Full Windows flash parity still requires actual controller identification,
independent channel current/timing/color control, limits and shot synchronization.
The stock MainOS listing contains `Windows/System32/Drivers/qccamflash8992.sys`
and `qccamflashtertiary8992.sys`; they were not included among the extracted
sensor/DCC files. These are the next useful original Windows artifacts to
recover. A GPIOtorch fix alone does not recover adjustableRGBflash or Dynamic
Flash image fusion.

## Primary references used

- [Author device tree, pinned commit](https://github.com/archienz/android_device_msft_talkman/tree/e33ff2c731eacefe9f827f9bd8bc404e4c75c86e): source wiring constraints, measured identities and torch history. Local copies examined directly.
- [BPI-SINOVOIP HM5040 driver, pinned source](https://github.com/BPI-SINOVOIP/BPI-M3-bsp/blob/6fa2901408ffe9facbd25dc4ad41dc2a26736209/linux-sunxi/drivers/media/video/sunxi-vfe/device/hm5040.c): comparative register/firmware layout only; no sensor alias introduced.
- [General Mobile HM5040 source](https://github.com/general-mobile/gm8go-omr1-kernel/blob/875dfeaa0e5434905b20429a794a9c5f42ad4e28/drivers/misc/mediatek/imgsensor/src/common/v1/hm5040_mipi_raw/hm5040mipiraw_Sensor.c): corroborates why0x2016is a distinct part-specific ID check.
- [Himax HM5040 product documentation](https://www.himax.com.tw/products/cmos-image-sensor/image-sensors/hm5040/): general5MP/two-lane capabilities only, not proof of the Lumia die part.
- [Microsoft camera hardware/features](https://blogs.windows.com/devices/2015/10/15/camera-magic-on-microsoft-lumia-950-and-lumia-950-xl/): Windows target includes front5MP, triple-LED ambient-color flash and Dynamic Flash. Those features are not claimed restored by this offline candidate.
- [WOA-Project Talkman driver package definition](https://github.com/WOA-Project/Lumia-Drivers/blob/b5af93f99ea800c28551727df55e57a07ba61a82/definitions/Desktop/ARM32/Internal/950.xml): identifies the dedicated8992rear/tertiary flash driver packages.

The Microsoft service schematic was neither copied into these artifacts nor
published. Original stock resources stay in the user's private workspace.
