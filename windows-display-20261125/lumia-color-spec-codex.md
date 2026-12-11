The sandbox rejected writes to `/tmp`, so I could not create `/tmp/lumia-color-spec.md`. I left the project tree untouched. The Markdown specification follows inline.

I recovered the four-profile UI, the app’s target calculations, and this unit’s Windows panel record. The driver applies nonlinear correction alongside its linear coefficients. The matrices below are reproducible per-unit references, with the decoded factory coefficients reported separately. Exact final Windows hardware coefficients for each profile remain unverified.

# Lumia 950 Color profile specification for Android 12L

Addresses are preferred-image virtual addresses for Thumb-2 code. Offsets are hexadecimal file offsets. `OEM` denotes `Windows/System32/Drivers/oempanel.sys`, read from `36.MainOS.ntfs`. `App` denotes `appx/ColorProfile.exe`. `PRI` denotes `appx/resources.pri`. Registry offsets refer to the `nk` or `vk` cell, including its cell header, in the named hive.

## 1. Windows UI and persistence

### Layout

The modern layout places a swipeable image preview above a combo box and a three-slider panel. The picker order is **Standard, Vivid, Cool, Advanced**, with initial XAML `SelectedIndex=0`. The app can restore a saved selection after initialization. The advanced controls are ordered temperature, tint, saturation. The main page includes the color section, a separate legacy **Adjust** entry, and a screen-adjustment section. The dedicated `ColorProfilePage` hosts the same `ColorProfileControl`. The older Apollo layout exposes two sliders and is gated separately. The app compares the resolved API version with 1.5 when choosing the control layout. This hive has API version 1.9. [PRI `0x7fa0`, `0xa7ac`, `0xb5e4`; App `0x41fdc0`, `0x41fe6e–0x41fe94`, `0x4204c6–0x420586`; SOFTWARE `0x10d6528`.]

| Element | en-US | pl-PL | PRI string offsets, en-US / pl-PL |
|---|---|---|---|
| Page title | COLOR PROFILE | PROFIL KOLORÓW | `0x1fab8` / `0x15f84` |
| Section title | Screen color profile | Profil kolorów ekranu | `0x1fc9c` / `0x161e0` |
| 0 | Standard | Standardowy | `0x1fbe0` / `0x160f8` |
| 1 | Vivid | Żywy | `0x1fbd8` / `0x160f0` |
| 2 | Cool | Chłodny | `0x1fbec` / `0x16104` |
| 3 | Advanced | Zaawansowany | `0x1fbf4` / `0x16110` |
| Temperature | Color temperature | Temperatura kolorów | `0x1fac8` / `0x15f94` |
| Temperature captions, left to right | Warm · Neutral · Cool | Ciepła · Neutralna · Chłodna | `0x1fa04`, `0x1fa84`, `0x1fab0` / `0x15eb0`, `0x15f44`, `0x15f78` |
| Tint | Tint | Odcień | `0x1fa0c` / `0x15eb8` |
| Tint captions, left to right | Green · Neutral · Purple | Zielony · Neutralny · Fioletowy | `0x1faa8`, `0x1fa14`, `0x1fa7c` / `0x15f70`, `0x15ec0`, `0x15f38` |
| Saturation | Color saturation | Nasycenie kolorów | `0x1fadc` / `0x15fac` |
| Saturation captions | Natural · Vivid | Naturalne · Żywe | `0x1fa8c`, `0x1f9fc` / `0x15f50`, `0x15ea8` |
| Legacy color entry | Adjust | Wyreguluj | `0x1faf0` / `0x15fc0` |
| Brightness reset | Reset brightness | Zresetuj jasność | `0x1fa94` / `0x15f5c` |

The modern caption bindings are constructed at `App 0x4201b2–0x4204a4`. The color control and color page contain no reset button. `ResetBrightnessButton`, connection ID 31, belongs to the separate **BrightnessPage**. Selecting Standard is the Windows color-reset equivalent exposed by the picker. [PRI `0xa7ac`, `0xb5e4`, `0xbd4c`; App `0x420ec2–0x420edc`.]

| Advanced control | Bound min–max | Fresh app-local value | XBF snap percentage |
|---|---:|---:|---:|
| Temperature | `0–9000` in slider coordinates | `4500` | `50` |
| Tint | `90–110` in percent, with binary64 upper literal `110.00000000000001` | `100` | `50` |
| Saturation | `0–100` | `25` | `25` |

The slider’s value is bound two-way and its thumb tooltip is disabled. `SnapPercentages` is a separate setting from numeric step frequency. I verified the bounds, snap settings, and evaluation formulas. The runtime pointer and keyboard quantization remains unverified. In particular, the 101 temperature entries below sample the normalized slider domain. The modern XBF does not declare a 100-step temperature slider. [PRI `0x9504`, `0xa7ac`; App `0x42210a–0x422408`, literals `0x4224a4–0x4224bc`; defaults `0x43eafc`, `0x43ed40`, `0x43ef84`.]

The preview uses `1_WXGA_Color.jpg` through `4_WXGA_Color.jpg`. The control has five image slots centered on `CurrentImage`, with `UniformToFill`, horizontal `TranslateX` manipulation, hidden scrollbars, and a 250 ms animation. Index arithmetic wraps the image slots. The executable builds `ms-appx:///Assets/Images/<index>_WXGA_Color.jpg` independently of the profile. Live profile updates affect the display output, including the preview. [PRI `0xa0e0`, `0xa7ac`; App `0x426248`, `0x426dd4–0x426f26`, `0x420f90–0x420fd2`.]

### Registry ownership

`HKLM\SOFTWARE\OEM\Nokia\Display\ColorAndLight` receives the output. The modern apply path evaluates the whole state when the preset or advanced inputs change.

| Input | Direct dependency of the written values |
|---|---|
| Temperature, tint | `UserSettingColorTargetWhite{X,Y,Z}`. Tint has no separate modern HKLM slider value in this path. |
| Saturation | `UserSettingColorTarget{Red,Green,Blue}{X,Y,Z}` and `UserSettingColorSaturationMatrix`, `UserSettingColorSaturationPA`. |
| Preset selection | Supplies temperature, tint, and saturation together, then uses the same target writer. |
| Modern apply | Increments and writes `UserSettingAtomicUpdate` after the color writes. |
| Legacy two-slider layout | Rounds and writes `UserSettingWhitePoint` and `UserSettingColorSaturation`. |

The app saves the Advanced values `Temperature`, `Tint`, and `Saturation` through its storage object. `ColorAndLightProperties` is the source of the Matrix/PA/CIE anchors and max-saturation XYZ values during apply. [App `0x421bf8–0x421cfc`, `0x4219be–0x421a22`, `0x4229b0–0x422e80`, `0x420fc6–0x420fd2`, DWORD and string dispatch `0x43c018`, `0x43c5f8`; local storage names at file offsets `0x6e554`, `0x6e56c`, `0x6e594`.]

## 2. Exact app-side target evaluation

For Advanced, let `v` be temperature slider position, `u` be tint slider position, and `s` be saturation on `0–100`. The preset branch supplies the arguments directly.

| Profile | Temperature argument `T` | Tint multiplier `t` | Saturation argument `s` |
|---|---:|---:|---:|
| Standard | 6500 | 1 | 25 |
| Vivid | 7000 | 1 | 75 |
| Cool | 8300 | 1 | 50 |
| Advanced | Formula below | `u/100` | Slider value |
| Advanced, fresh storage | 6500 | 1 | 25 |

Preset calls load the constants at `App 0x420f30–0x420f60`. The Advanced branch uses half the bound temperature range as its midpoint and scales the two halves differently. [App `0x420e3a–0x420f90`, `0x4221ae–0x4223f6`, `0x43e980`, `0x43ebc4`, `0x43ee08`.]

```text
h = temperature_slider_max / 2 = 4500

T = 4000 + 2500*v/h                 if v < h
T = 6500 + 4500*(v-h)/h             otherwise
t = u/100

X0 = 1.222033e-8*T² - 4.7733618e-13*T³ - 0.00010173395*T + 1.2261649
Z0 = 8.0670181e-13*T³ - 3.0824319e-8*T² + 0.00044977775*T - 0.75517099
target white = (X0/(1/t), 1, Z0/(1/t))
```

For binary parity use the binary64 literals and instruction order at `App 0x43b250–0x43b374`, followed by the two divisions at `0x4229e0–0x4229fc`. The output is serialized through the numeric-to-string path at `0x46835c`. The named white targets computed from those instructions are Standard `(0.9501147191, 1, 1.0875973918)`, Vivid `(0.9490971103, 1, 1.1595803498)`, and Cool `(0.9506970263, 1, 1.3157586069)`.

For each of Matrix, PA, and CIE, independently interpolate that family’s `(L,M,H)` registry anchors.

```text
f(s,L,M,H) = L + (M-L)*(s/50)             for s <= 50
f(s,L,M,H) = M + (H-M)*((s-50)/50)        for s > 50

UserSettingColorSaturationMatrix = round(f_matrix)
UserSettingColorSaturationPA     = round(f_PA)

k = (f_CIE - 100)/100
target primary XYZ = reference primary XYZ + k*(MaxSaturationCIE XYZ - reference primary XYZ)
```

`round` is CRT `round`, resolved through IAT `0x46a224`. The CIE result stays fractional until its use in XYZ interpolation. The reference columns are R `(0.4124,0.2126,0.0193)`, G `(0.3576,0.7152,0.1192)`, B `(0.1805,0.0722,0.9505)`. An older API branch can nudge the Matrix value by one when a write would repeat the old value. The version comparison skips that branch for 1.9. [App `0x422a56–0x422bc6`, `0x422bd2–0x422f28`, `0x420fa2–0x420fc2`, `0x421d2c`; version threshold literal `0x421bf4`.]

### All integer saturation positions

These grouped ranges give every integer result for this unit’s matching `ColorData.bin` record after the OEM driver publishes its anchors. Matrix anchors are `100,100,105`, PA `100,100,102`, CIE `50,150,200`. The corresponding max XYZ columns are R `(0.572543502,0.287765026,0.000585643)`, G `(0.245051533,0.726068735,0.045547768)`, B `(0.183909938,0.063278235,1.070530414)`. [Driver `ColorData.bin` `0x20975–0x209bc`; OEM `0x40df48–0x40e010`, `0x408b30–0x408cc0`; App `0x422a56–0x422d5a`.]

| Output | Complete mapping |
|---|---|
| Matrix | `0–54 → 100`, `55–64 → 101`, `65–74 → 102`, `75–84 → 103`, `85–94 → 104`, `95–100 → 105` |
| PA | `0–62 → 100`, `63–87 → 101`, `88–100 → 102` |
| CIE | `0–50 → 50 + 2s`, `51–100 → 100 + s` |
| Tint | Positions `90, 91, …, 110` correspond to multipliers `0.90, 0.91, …, 1.10`. The white formula also accepts fractional positions. |

The hive snapshot is a second test fixture. It has all nine anchors at `256`, so direct evaluation against the snapshot returns Matrix `256`, PA `256`, and CIE `256` at every position. With the snapshot’s max-saturation values matching the reference columns, this leaves the primary targets at those columns. The fixture’s stored Matrix and PA are both `100`, its stored red is `(0.4123,0.2126,0.0192)`, and its stored white is `(0.95015469,1,1.08825906)`. Use the stored values when reconstructing the fixture and the live anchors when testing a fresh apply. [SOFTWARE `0x10d6760–0x10d6b80`, `0x10d6ee8–0x10d7338`; OEM `0x408b30`; App `0x4229b0`.]

### All normalized temperature positions at neutral tint

For normalized integer position `i` use `v=90i`. This gives `T=4000+50i` for `i≤50` and `T=6500+90(i−50)` above it. Each row below starts at the given index and lists successive `X/Z` pairs. `Y=1` throughout. For other tint positions, apply `X=X0/(1/t)` and `Z=Z0/(1/t)` to the full-precision values. [App `0x420e66–0x420eb2`, `0x43b250–0x43b374`, `0x4229e0–0x4229fc`.]

```text
  0  .9842049/.6023798 .9828769/.6144223 .9815810/.6263597 .9803168/.6381925 .9790840/.6499215 .9778823/.6615472 .9767112/.6730701 .9755705/.6844910 .9744597/.6958104 .9733785/.7070289
 10  .9723265/.7181471 .9713035/.7291657 .9703089/.7400852 .9693425/.7509062 .9684040/.7616294 .9674928/.7722554 .9666088/.7827847 .9657515/.7932179 .9649205/.8035557 .9641156/.8137987
 20  .9633364/.8239475 .9625824/.8340027 .9618534/.8439648 .9611490/.8538345 .9604688/.8636125 .9598125/.8732992 .9591797/.8828953 .9585700/.8924015 .9579831/.9018182 .9574187/.9111462
 30  .9568764/.9203860 .9563557/.9295382 .9558565/.9386035 .9553782/.9475824 .9549206/.9564756 .9544833/.9652836 .9540659/.9740071 .9536681/.9826466 .9532895/.9912028 .9529297/.9996763
 40  .9525885/1.0080676 .9522654/1.0163774 .9519600/1.0246064 .9516721/1.0327550 .9514013/1.0408239 .9511472/1.0488137 .9509094/1.0567250 .9506877/1.0645584 .9504815/1.0723145 .9502907/1.0799940
 50  .9501147/1.0875974 .9498345/1.1010937 .9495993/1.1143491 .9494072/1.1273669 .9492560/1.1401509 .9491435/1.1527044 .9490679/1.1650311 .9490269/1.1771344 .9490184/1.1890179 .9490404/1.2006851
 60  .9490909/1.2121396 .9491676/1.2233848 .9492685/1.2344243 .9493916/1.2452617 .9495346/1.2559004 .9496957/1.2663440 .9498726/1.2765960 .9500633/1.2866599 .9502656/1.2965393 .9504776/1.3062377
 70  .9506970/1.3157586 .9509219/1.3251056 .9511501/1.3342821 .9513796/1.3432918 .9516082/1.3521381 .9518339/1.3608246 .9520546/1.3693548 .9522681/1.3777322 .9524725/1.3859603 .9526656/1.3940427
 80  .9528453/1.4019830 .9530096/1.4097845 .9531563/1.4174510 .9532834/1.4249858 .9533888/1.4323926 .9534703/1.4396748 .9535260/1.4468360 .9535537/1.4538797 .9535513/1.4608095 .9535167/1.4676288
 90  .9534479/1.4743412 .9533428/1.4809502 .9531992/1.4874594 .9530151/1.4938723 .9527885/1.5001923 .9525171/1.5064231 .9521990/1.5125682 .9518320/1.5186311 .9514140/1.5246153 .9509430/1.5305243
100  .9504169/1.5363618
```

The legacy `UserSettingWhitePoint` and `UserSettingColorSaturation` values have `100` in their supported-step fields and `50` in the saved fields. The older driver white-point branch derives an integer factor of `9580+trunc(420p/50)` for `p≤50`, `10000+trunc(470(p−50)/50)` for `50<p<100`, and `10000` on the `p≥100` rejection path. The modern calibration branch takes XYZ from the registry. [SOFTWARE `0x10d6728`, `0x10d67d0`, `0x10d6d58`, `0x10d6d88`; OEM `0x43ed04–0x43ede0`, `0x43eee2–0x43f108`.]

## 3. Panel database, DPP, and Qualcomm programming

### `ColorData.bin`

`OEM` checks `dbdn` at `+4` and version `0x00030000` at `+8`. The first record-directory entry begins at `0x28`. The entry count at `0x24` is 24 in the app copy and 40 in the driver copy. For entry at `d=0x28+12i`, read three little-endian DWORDs `(id, auxiliary, relativeWords)`. Its record offset is `d+12+4*(relativeWords−1)`. The first record DWORD gives the record length in words, inclusive. The next DWORD gives the number of words to skip after the length field before parsing sections. The checksum is the sum of section bytes through the record end, including padding. The loader matches the low ID byte, middle-byte revision ceiling and third-byte variant, with an `FE/FE` fallback. [OEM `0x4074de–0x4074f8`, `0x407568–0x4076c8`, `0x40e12c`; both database headers `0x00–0x27`.]

**Unit identification.** Driver record index 36 has packed ID `0x00fe00dd`, directory entry `0x1d8`, record span `[0x1c5fc,0x209cc)`, and payload start `0x1c608`. Its byte sum is **1,310,111**, exactly the stored `ColorCalibrationChecksum`. The app copy has no corresponding ID. The app contains a package-file migration path, while the OEM driver contains both the system and shared-data paths. [Driver `ColorData.bin` `0x1d8`, `0x1c5fc–0x209cb`; SOFTWARE `0x10d73a0`; App file offsets `0x6d1e8`, `0x6d234`, `0x6d250` and function `0x4347f8`; OEM file offsets `0x34d80`, `0x34dde`.]

The matched record has one section with 4,337 words, flags `2`, and 11 items. Each item begins with a byte tag. Most tags use a single unaligned `u16` byte length followed by payload. Tags 2 and 4 use three channel lengths and payloads in succession. [OEM `0x40e15e–0x40e210`, `0x40d36c–0x40d48e`; driver `ColorData.bin` `0x1c608`.]

| Tag | File offset of tag | Decoded content |
|---:|---:|---|
| 1 | `0x1c614` | `0x108` bytes, 3 output channels × 11 little-endian 64-bit packed PCC fields |
| 2, 4 | `0x1c71f`, `0x1c846` | Gamma segment arrays, 16 triples of `u16` per channel on this record |
| 5 | `0x1c96d` | Five float32 IGC parameters, including `2.4` at `0x1c980` |
| 6, 7 | `0x1c984`, `0x1e217` | 262 and 104 records of six float32 values, with RGB stimulus followed by XYZ |
| 9 | `0x1ebda` | Float32 value `300`; parser converts it to an unsigned integer used in mode selection |
| 10 | `0x1ebe1` | `0xc00` bytes, gain data read by a separate table parser |
| 11 | `0x1f7e4` | `0x84` bytes, 3 × 11 float32 matrix/polynomial coefficients |
| 12 | `0x1f86b` | `0x1104` bytes, 33 × 33 four-byte entries |
| 8 | `0x20972` | Matrix, PA, CIE anchors, max-saturation XYZ, and three trailing fields `90,100,2.2` |

Parser dispatch and field evidence are at `OEM 0x40e210–0x40e432`, `0x40d9d4`, `0x40da7c`, `0x40db84`, `0x40dd24`, `0x40df48`, and `0x40a41c`. Tag 8 publishes the nine anchors as DWORDs and XYZ values as strings via `0x408b30`.

### DPP format and measured data

The driver reads an `0xe0`-byte header, requires magic `0xacc aead5` written as the concatenated hex value `0xACCAEAD5` at `+0x14`, and checks `u16(+8)≥4`. The DWORD at `+4` is the record count. Records begin at the byte offset in DWORD `+0`. The respective file sizes are `224+44×20=1104` and `224+16×20=544`. A record is `u32 RGB, f32 X, f32 Y, f32 Z, u32 condition`, with red in the low byte of RGB. [OEM `0x4081b4–0x40835e`, `0x406390–0x4063e4`; DPP files `0x00–0x17`, `0x48–0x7b`, `0xe0` onward.]

Both headers contain **target** R/G/B at `0x48–0x6b`, target white `(0.950150013,1,1.088259101)` at `0x6c–0x77`, and float32 `2.200000048` at `0x78`. The measured primaries and white come from the records. The reader pulls the header targets into its internal target fields at `OEM 0x40831e–0x40835e`, and target selection is implemented at `0x405cdc` and `0x405d9c`.

| Stimulus at condition `0x1ffff` | Pure XYZ, record offset | Linear XYZ, record offset |
|---|---|---|
| Black | `(0.030762,0.029663,0.001907)` `0x158` | `(0.045349,0.033737,0.009064)` `0xe0` |
| Red | `(193.345093,98.303802,-0.056046)` `0xe0` | `(194.549850,98.892090,-0.042648)` `0xf4` |
| Green | `(96.753326,261.642303,15.622437)` `0xf4` | `(96.249588,260.231415,15.568558)` `0x108` |
| Blue | `(64.706635,24.752121,379.934509)` `0x108` | `(64.718445,24.734192,379.949890)` `0x11c` |
| White | `(323.723053,346.721649,367.957825)` `0x1e4` | `(324.100067,346.933563,367.972534)` `0x16c` |

The pure file also contains grayscale and lower-condition records. The driver tries the test names before production names and has both provisioned DPP and `C:\DPP` paths. [DPP pure file `0x16c–0x44f`; OEM `0x40795c`, `0x408008`, `0x408460`, `0x408918`.]

### Transform stages

1. **Targets and calibration fit.** `OEM` consumes the app’s atomic update and reads the 12 target floats. `CmSetColorCalibrationDataToDataMembers` extracts measurements, normalizes XYZ, calls the XYZ-to-RGB conversion and normalization functions, then builds correction coefficients and output LUTs. The paths include a polynomial fit with 11 terms per output channel. The fit, cached coefficient handling, and amplitude constraints are visible in `0x40b640`, `0x40c004`, and `0x40c340`. Exact runtime branch selections, fitted values, and normalization for all presets were not established. [OEM `0x43eee6–0x43f104`, `0x405cdc`, `0x405d9c`, `0x406194`, `0x40a25c`, `0x40ac28`, `0x40ad58`, `0x40b03c`, `0x40b414`.]
2. **Linear saturation.** The OEM matrix-saturation path uses `S(m)=mI+(1−m)1·lᵀ`, with `m=Matrix/100`, `l=(0.2126699984,0.7151600122,0.0721689984)`. It applies `S` on the input side of the extracted linear PCC coefficients, and repacks signed low-18-bit Q15 values. It bypasses this multiplication at Matrix `100`. [OEM `0x406ff4–0x407098`, `0x40900c–0x409094`, `0x409184`, `0x409b58`, `0x409c54`.]
3. **Nonlinear correction.** PCC has seven additional coefficients per output channel beyond the constant and linear RGB terms. The OEM packer scales these fields separately. It also generates/selects IGC and output-gamma tables, and submits separate saturation/contrast-add controls clamped to `−100…100`. The type-5 IGC generator and type-8/PA path are distinct from matrix saturation. A separate gamut command path exists. The exact live ordering and hardware units of every nonlinear term and gamut control remain unverified. [OEM `0x4098d4–0x409a10`, `0x40c004`, `0x40d5f4`, `0x406f44`, `0x406e72–0x406f00`, `0x40f33c–0x40f7d4`, `0x40fa1c`.]
4. **Qualcomm boundary.** `OEM` packages correction data and calls a display callback at `0x40e654–0x40e6be`. QCDX has callback and fallback paths for PCC, IGC, and gamma. Its PCC fallback reads a `0x108`-byte object and copies 3 × 11 coefficient pairs. Registry fallback is under `SOFTWARE\QCOM\Drivers\DxKMD\Miniport\Calibration\Default`; that subkey is absent in this hive. There are additional `DISP_CALIBRATION.PROVISION` and `\Device\qcdispcaldriver` paths. No `qcdispcaldriver` service was present in the active control set. The supplied `DisplaySettingsHandlers.dll` is 188,416 zero bytes from `0x0` and supplies no code evidence. [QCDX `0x465f4c`, `0x473890`, `0x473c2c`, `0x4796a4`, `0x47d6cc`, `0x47d97c`, `0x47dd20`; SOFTWARE `0x10d94d8`; SYSTEM `0x100e88`.]

### Relevant registry dump

| Hive key | Values | Cell evidence |
|---|---|---|
| `SYSTEM\Select` | `Current=1`, `Default=1`, `LastKnownGood=1`, `Failed=0` | `0xfe30` |
| `ControlSet001\Services\QCDX` | `ImagePath=\SystemRoot\System32\drivers\qcdxkm8994.sys`, `Start=3`, `Type=1`, `ErrorControl=0`, `Owners=[qcdx_ffu8994.inf]` | `0x100e88`, `0x100f28–0x1010f8` |
| `QCDX\Parameters\Wdf` | `WdfMajorVersion=1`, `WdfMinorVersion=15` | `0x4c7218` |
| Display class `{4d36e968-e325-11ce-bfc1-08002be10318}\0000` | `DriverVersion=11.18.1078.53`, `DriverDate=6-8-2016`, `InfSection=QCDX_Inst`, `MatchingDeviceId=ACPI\QCOM246F`, `InstalledDisplayDrivers=[qcdx11um8994 ×3]`, `UserModeDriverName` and `UserModeDriverNameWow=[qcdx11um8994.dll ×3]`. Driver description is Qualcomm Adreno 430. Hardware chip and adapter strings are Adreno 418. | `0x2c8478`, `0x2c8520–0x2c8aa8` |
| `Enum\ACPI\QCOM246F\0` | `Service=QCDX`, class instance `0000`, `FirmwareIdentified=1`, `VideoID={1E0709BF-133C-11E6-9C87-806E6F6E6963}`. Its `Control\Video\{VideoID}\Video` key references `QCDX`. | `0x460068`, `0x5a3748`, `0x43c408` |
| `Services\MmoPanel` | `ImagePath=\SystemRoot\System32\drivers\oempanel.sys`, `Start=3`, `Type=1`. In `Parameters\Settings`, `COLOR_GoldenPhone=0`, `HwPlatform=2`, `AD_CalibrationA/B/C/D=18/95/0/0`, `AD_MaxIterations=64`, `AD_RegsInUse=0`, `AD_StrengthLimit=128`, `AD_TFilterControl=5`. | `0xed1f8`, `0x4b9bf8–0x4b9e60` |
| `SOFTWARE\QCOM\Drivers\DxKMD\Miniport` | `DISPLAY\HDCPOverride=0`, `PanelOverride\Width=1440`, `PanelOverride\Height=2560` | `0x10d94d8` and child keys |

## 4. Numerical validation for this unit

**Decoded factory data.** The first three linear coefficients per channel in the matched database PCC block give the following row-major linear part. This is the static block at `Drivers/ColorData.bin 0x1c617–0x1c71e`. `OEM 0x409b58–0x409c4e` supplies the sign extension and divisor.

```text
 0.74542236  0.20446777  0.03421021
 0.01528931  0.95788574  0.01245117
 0.01266479  0.08328247  0.94692993
```

**Calculated reference matrices, hypothesis.** These model linear RGB to panel RGB from the unit’s measured DPP primaries. They are test vectors for the linearized Android design. They omit OEM polynomial fitting, range constraints, LUTs, and PA. Cool and Vivid entries above unity make range handling material to the result. Inputs are `linearDispCalProd.bin` records `0xe0`, `0xf4`, `0x108`, `0x11c`, `0x16c`, the app targets from §2, and the saturation matrix at `OEM 0x40900c`.

Construct `A` from the three measured primary XYZ columns after subtracting measured black and dividing by `(Ywhite−Yblack)`. Construct `C` from the three target XYZ columns after normalizing each column to `Y=1`. Solve `Cg=W` for target white `W`, then compute `A⁻¹ C diag(g) S(m)`. The rows below multiply an RGB column vector.

```text
Standard / Advanced with fresh app-local defaults     Matrix=100 PA=100 CIE=100
 0.72653622  0.17904241  0.03260469
 0.00558966  0.87887183  0.00147119
 0.01748190  0.07290068  0.86648010

Vivid                                                 Matrix=103 PA=101 CIE=175
 0.91286546 -0.01388621  0.01390920
-0.00814996  0.90855163 -0.01108411
-0.00164550 -0.00351427  1.02760348

Cool                                                  Matrix=100 PA=100 CIE=150
 0.77991705  0.06131314  0.02509364
 0.00014127  0.89959609 -0.00624808
 0.00819026  0.03567863  1.12099405

Saved hive state                                     Stored Matrix=100 PA=100
 0.72640351  0.17902381  0.03263124
 0.00566982  0.87878050  0.00147238
 0.01738864  0.07289311  0.86718545
```

An exact Windows validation vector requires the actual PCC payload, active IGC and output-LUT payloads, and PA/gamut state for each named preset at a fixed brightness. The corresponding static trace points are `OEM 0x4069cc` for current matrices/LUTs and `0x40e654` for submission. The computed references cannot establish 1:1 hardware parity.

## 5. Android 12L design proposal

- **Settings.** Add **Color profile** under Display. Reproduce the four entries, strings, order, and Advanced slider visibility from §1. Keep an independent saved Advanced tuple so selecting a preset preserves it. Use the four preview assets through the normal display pipeline so the same transform covers the image and the rest of the screen. Preserve the distinction between color profile and brightness reset. [PRI `0xa0e0`, `0xa7ac`, `0xbd4c`; App `0x421bf8`, `0x426248`.]
- **Per-unit provisioning.** A privileged device component should read the DPP FAT volume at the task-supplied `/dev/block/mmcblk0p1`, verifying the partition identity before access. Mount read-only or use a read-only FAT reader. Load `MMO/Display/pureDispCalProd.bin` and `MMO/Display/linearDispCalProd.bin`, validate magic, header length, version, count, bounds, and finite values, then pass validated data to the display pipeline. Keep factory data outside Settings app access. The image’s FAT BPB is at `0.DPP.fat 0x0b–0x23`; file paths and checks are at `OEM 0x40795c`, `0x4081b4`. The block-device mapping is supplied by the task and was not checked on a running Android handset.
- **Linear transform composition.** Add a device-gated controller in `ColorDisplayService` and a dedicated `DisplayTransformManager` level, proposed **275**. Store the homogeneous 4×4 in Android’s column-major format. The manager multiplies by ascending level, making the relative product `Night Light × Extra Dim × Lumia profile` for column vectors. Keep the existing Night Light `100`, Extra Dim `250`, and inversion `300` levels. Use a linear compositor path and verify SurfaceFlinger and HWC agree on the working gamut. [Local `DisplayTransformManager.java:48–68,185–217,242–251`; `ColorDisplayService.java:650–695`; `ReduceBrightColorsTintController.java:58–75`; `SurfaceFlinger.cpp:5306`; `HWComposer.cpp:663–670`.]
- **Nonlinear stages and acceptance.** Put panel-space polynomial or LUT correction and PA in a validated hardware post-processing stage or equivalent renderer. Keep the per-profile part in the same coordinate system as the profile transform. Validate at a fixed brightness with Night Light and Extra Dim toggled independently and together. Compare a gray ramp, RGB and secondary-color ramps, and color patches against the Windows payloads and panel output. The target formulas and linear references above can be tested immediately. Enable a claim of exact reproduction after the Windows fit, hardware stage order, fixed-point conversion, and runtime slider quantization have been verified. [OEM `0x406194`, `0x4098d4`, `0x40f33c`; QCDX `0x47d6cc`, `0x47d97c`, `0x47dd20`.]
[2026-11-25T14:09:22.469Z] Turn completed.

[2026-11-25T14:09:22.483Z] Final output
The sandbox rejected writes to `/tmp`, so I could not create `/tmp/lumia-color-spec.md`. I left the project tree untouched. The Markdown specification follows inline.

I recovered the four-profile UI, the app’s target calculations, and this unit’s Windows panel record. The driver applies nonlinear correction alongside its linear coefficients. The matrices below are reproducible per-unit references, with the decoded factory coefficients reported separately. Exact final Windows hardware coefficients for each profile remain unverified.

# Lumia 950 Color profile specification for Android 12L

Addresses are preferred-image virtual addresses for Thumb-2 code. Offsets are hexadecimal file offsets. `OEM` denotes `Windows/System32/Drivers/oempanel.sys`, read from `36.MainOS.ntfs`. `App` denotes `appx/ColorProfile.exe`. `PRI` denotes `appx/resources.pri`. Registry offsets refer to the `nk` or `vk` cell, including its cell header, in the named hive.

## 1. Windows UI and persistence

### Layout

The modern layout places a swipeable image preview above a combo box and a three-slider panel. The picker order is **Standard, Vivid, Cool, Advanced**, with initial XAML `SelectedIndex=0`. The app can restore a saved selection after initialization. The advanced controls are ordered temperature, tint, saturation. The main page includes the color section, a separate legacy **Adjust** entry, and a screen-adjustment section. The dedicated `ColorProfilePage` hosts the same `ColorProfileControl`. The older Apollo layout exposes two sliders and is gated separately. The app compares the resolved API version with 1.5 when choosing the control layout. This hive has API version 1.9. [PRI `0x7fa0`, `0xa7ac`, `0xb5e4`; App `0x41fdc0`, `0x41fe6e–0x41fe94`, `0x4204c6–0x420586`; SOFTWARE `0x10d6528`.]

| Element | en-US | pl-PL | PRI string offsets, en-US / pl-PL |
|---|---|---|---|
| Page title | COLOR PROFILE | PROFIL KOLORÓW | `0x1fab8` / `0x15f84` |
| Section title | Screen color profile | Profil kolorów ekranu | `0x1fc9c` / `0x161e0` |
| 0 | Standard | Standardowy | `0x1fbe0` / `0x160f8` |
| 1 | Vivid | Żywy | `0x1fbd8` / `0x160f0` |
| 2 | Cool | Chłodny | `0x1fbec` / `0x16104` |
| 3 | Advanced | Zaawansowany | `0x1fbf4` / `0x16110` |
| Temperature | Color temperature | Temperatura kolorów | `0x1fac8` / `0x15f94` |
| Temperature captions, left to right | Warm · Neutral · Cool | Ciepła · Neutralna · Chłodna | `0x1fa04`, `0x1fa84`, `0x1fab0` / `0x15eb0`, `0x15f44`, `0x15f78` |
| Tint | Tint | Odcień | `0x1fa0c` / `0x15eb8` |
| Tint captions, left to right | Green · Neutral · Purple | Zielony · Neutralny · Fioletowy | `0x1faa8`, `0x1fa14`, `0x1fa7c` / `0x15f70`, `0x15ec0`, `0x15f38` |
| Saturation | Color saturation | Nasycenie kolorów | `0x1fadc` / `0x15fac` |
| Saturation captions | Natural · Vivid | Naturalne · Żywe | `0x1fa8c`, `0x1f9fc` / `0x15f50`, `0x15ea8` |
| Legacy color entry | Adjust | Wyreguluj | `0x1faf0` / `0x15fc0` |
| Brightness reset | Reset brightness | Zresetuj jasność | `0x1fa94` / `0x15f5c` |

The modern caption bindings are constructed at `App 0x4201b2–0x4204a4`. The color control and color page contain no reset button. `ResetBrightnessButton`, connection ID 31, belongs to the separate **BrightnessPage**. Selecting Standard is the Windows color-reset equivalent exposed by the picker. [PRI `0xa7ac`, `0xb5e4`, `0xbd4c`; App `0x420ec2–0x420edc`.]

| Advanced control | Bound min–max | Fresh app-local value | XBF snap percentage |
|---|---:|---:|---:|
| Temperature | `0–9000` in slider coordinates | `4500` | `50` |
| Tint | `90–110` in percent, with binary64 upper literal `110.00000000000001` | `100` | `50` |
| Saturation | `0–100` | `25` | `25` |

The slider’s value is bound two-way and its thumb tooltip is disabled. `SnapPercentages` is a separate setting from numeric step frequency. I verified the bounds, snap settings, and evaluation formulas. The runtime pointer and keyboard quantization remains unverified. In particular, the 101 temperature entries below sample the normalized slider domain. The modern XBF does not declare a 100-step temperature slider. [PRI `0x9504`, `0xa7ac`; App `0x42210a–0x422408`, literals `0x4224a4–0x4224bc`; defaults `0x43eafc`, `0x43ed40`, `0x43ef84`.]

The preview uses `1_WXGA_Color.jpg` through `4_WXGA_Color.jpg`. The control has five image slots centered on `CurrentImage`, with `UniformToFill`, horizontal `TranslateX` manipulation, hidden scrollbars, and a 250 ms animation. Index arithmetic wraps the image slots. The executable builds `ms-appx:///Assets/Images/<index>_WXGA_Color.jpg` independently of the profile. Live profile updates affect the display output, including the preview. [PRI `0xa0e0`, `0xa7ac`; App `0x426248`, `0x426dd4–0x426f26`, `0x420f90–0x420fd2`.]

### Registry ownership

`HKLM\SOFTWARE\OEM\Nokia\Display\ColorAndLight` receives the output. The modern apply path evaluates the whole state when the preset or advanced inputs change.

| Input | Direct dependency of the written values |
|---|---|
| Temperature, tint | `UserSettingColorTargetWhite{X,Y,Z}`. Tint has no separate modern HKLM slider value in this path. |
| Saturation | `UserSettingColorTarget{Red,Green,Blue}{X,Y,Z}` and `UserSettingColorSaturationMatrix`, `UserSettingColorSaturationPA`. |
| Preset selection | Supplies temperature, tint, and saturation together, then uses the same target writer. |
| Modern apply | Increments and writes `UserSettingAtomicUpdate` after the color writes. |
| Legacy two-slider layout | Rounds and writes `UserSettingWhitePoint` and `UserSettingColorSaturation`. |

The app saves the Advanced values `Temperature`, `Tint`, and `Saturation` through its storage object. `ColorAndLightProperties` is the source of the Matrix/PA/CIE anchors and max-saturation XYZ values during apply. [App `0x421bf8–0x421cfc`, `0x4219be–0x421a22`, `0x4229b0–0x422e80`, `0x420fc6–0x420fd2`, DWORD and string dispatch `0x43c018`, `0x43c5f8`; local storage names at file offsets `0x6e554`, `0x6e56c`, `0x6e594`.]

## 2. Exact app-side target evaluation

For Advanced, let `v` be temperature slider position, `u` be tint slider position, and `s` be saturation on `0–100`. The preset branch supplies the arguments directly.

| Profile | Temperature argument `T` | Tint multiplier `t` | Saturation argument `s` |
|---|---:|---:|---:|
| Standard | 6500 | 1 | 25 |
| Vivid | 7000 | 1 | 75 |
| Cool | 8300 | 1 | 50 |
| Advanced | Formula below | `u/100` | Slider value |
| Advanced, fresh storage | 6500 | 1 | 25 |

Preset calls load the constants at `App 0x420f30–0x420f60`. The Advanced branch uses half the bound temperature range as its midpoint and scales the two halves differently. [App `0x420e3a–0x420f90`, `0x4221ae–0x4223f6`, `0x43e980`, `0x43ebc4`, `0x43ee08`.]

```text
h = temperature_slider_max / 2 = 4500

T = 4000 + 2500*v/h                 if v < h
T = 6500 + 4500*(v-h)/h             otherwise
t = u/100

X0 = 1.222033e-8*T² - 4.7733618e-13*T³ - 0.00010173395*T + 1.2261649
Z0 = 8.0670181e-13*T³ - 3.0824319e-8*T² + 0.00044977775*T - 0.75517099
target white = (X0/(1/t), 1, Z0/(1/t))
```

For binary parity use the binary64 literals and instruction order at `App 0x43b250–0x43b374`, followed by the two divisions at `0x4229e0–0x4229fc`. The output is serialized through the numeric-to-string path at `0x46835c`. The named white targets computed from those instructions are Standard `(0.9501147191, 1, 1.0875973918)`, Vivid `(0.9490971103, 1, 1.1595803498)`, and Cool `(0.9506970263, 1, 1.3157586069)`.

For each of Matrix, PA, and CIE, independently interpolate that family’s `(L,M,H)` registry anchors.

```text
f(s,L,M,H) = L + (M-L)*(s/50)             for s <= 50
f(s,L,M,H) = M + (H-M)*((s-50)/50)        for s > 50

UserSettingColorSaturationMatrix = round(f_matrix)
UserSettingColorSaturationPA     = round(f_PA)

k = (f_CIE - 100)/100
target primary XYZ = reference primary XYZ + k*(MaxSaturationCIE XYZ - reference primary XYZ)
```

`round` is CRT `round`, resolved through IAT `0x46a224`. The CIE result stays fractional until its use in XYZ interpolation. The reference columns are R `(0.4124,0.2126,0.0193)`, G `(0.3576,0.7152,0.1192)`, B `(0.1805,0.0722,0.9505)`. An older API branch can nudge the Matrix value by one when a write would repeat the old value. The version comparison skips that branch for 1.9. [App `0x422a56–0x422bc6`, `0x422bd2–0x422f28`, `0x420fa2–0x420fc2`, `0x421d2c`; version threshold literal `0x421bf4`.]

### All integer saturation positions

These grouped ranges give every integer result for this unit’s matching `ColorData.bin` record after the OEM driver publishes its anchors. Matrix anchors are `100,100,105`, PA `100,100,102`, CIE `50,150,200`. The corresponding max XYZ columns are R `(0.572543502,0.287765026,0.000585643)`, G `(0.245051533,0.726068735,0.045547768)`, B `(0.183909938,0.063278235,1.070530414)`. [Driver `ColorData.bin` `0x20975–0x209bc`; OEM `0x40df48–0x40e010`, `0x408b30–0x408cc0`; App `0x422a56–0x422d5a`.]

| Output | Complete mapping |
|---|---|
| Matrix | `0–54 → 100`, `55–64 → 101`, `65–74 → 102`, `75–84 → 103`, `85–94 → 104`, `95–100 → 105` |
| PA | `0–62 → 100`, `63–87 → 101`, `88–100 → 102` |
| CIE | `0–50 → 50 + 2s`, `51–100 → 100 + s` |
| Tint | Positions `90, 91, …, 110` correspond to multipliers `0.90, 0.91, …, 1.10`. The white formula also accepts fractional positions. |

The hive snapshot is a second test fixture. It has all nine anchors at `256`, so direct evaluation against the snapshot returns Matrix `256`, PA `256`, and CIE `256` at every position. With the snapshot’s max-saturation values matching the reference columns, this leaves the primary targets at those columns. The fixture’s stored Matrix and PA are both `100`, its stored red is `(0.4123,0.2126,0.0192)`, and its stored white is `(0.95015469,1,1.08825906)`. Use the stored values when reconstructing the fixture and the live anchors when testing a fresh apply. [SOFTWARE `0x10d6760–0x10d6b80`, `0x10d6ee8–0x10d7338`; OEM `0x408b30`; App `0x4229b0`.]

### All normalized temperature positions at neutral tint

For normalized integer position `i` use `v=90i`. This gives `T=4000+50i` for `i≤50` and `T=6500+90(i−50)` above it. Each row below starts at the given index and lists successive `X/Z` pairs. `Y=1` throughout. For other tint positions, apply `X=X0/(1/t)` and `Z=Z0/(1/t)` to the full-precision values. [App `0x420e66–0x420eb2`, `0x43b250–0x43b374`, `0x4229e0–0x4229fc`.]

```text
  0  .9842049/.6023798 .9828769/.6144223 .9815810/.6263597 .9803168/.6381925 .9790840/.6499215 .9778823/.6615472 .9767112/.6730701 .9755705/.6844910 .9744597/.6958104 .9733785/.7070289
 10  .9723265/.7181471 .9713035/.7291657 .9703089/.7400852 .9693425/.7509062 .9684040/.7616294 .9674928/.7722554 .9666088/.7827847 .9657515/.7932179 .9649205/.8035557 .9641156/.8137987
 20  .9633364/.8239475 .9625824/.8340027 .9618534/.8439648 .9611490/.8538345 .9604688/.8636125 .9598125/.8732992 .9591797/.8828953 .9585700/.8924015 .9579831/.9018182 .9574187/.9111462
 30  .9568764/.9203860 .9563557/.9295382 .9558565/.9386035 .9553782/.9475824 .9549206/.9564756 .9544833/.9652836 .9540659/.9740071 .9536681/.9826466 .9532895/.9912028 .9529297/.9996763
 40  .9525885/1.0080676 .9522654/1.0163774 .9519600/1.0246064 .9516721/1.0327550 .9514013/1.0408239 .9511472/1.0488137 .9509094/1.0567250 .9506877/1.0645584 .9504815/1.0723145 .9502907/1.0799940
 50  .9501147/1.0875974 .9498345/1.1010937 .9495993/1.1143491 .9494072/1.1273669 .9492560/1.1401509 .9491435/1.1527044 .9490679/1.1650311 .9490269/1.1771344 .9490184/1.1890179 .9490404/1.2006851
 60  .9490909/1.2121396 .9491676/1.2233848 .9492685/1.2344243 .9493916/1.2452617 .9495346/1.2559004 .9496957/1.2663440 .9498726/1.2765960 .9500633/1.2866599 .9502656/1.2965393 .9504776/1.3062377
 70  .9506970/1.3157586 .9509219/1.3251056 .9511501/1.3342821 .9513796/1.3432918 .9516082/1.3521381 .9518339/1.3608246 .9520546/1.3693548 .9522681/1.3777322 .9524725/1.3859603 .9526656/1.3940427
 80  .9528453/1.4019830 .9530096/1.4097845 .9531563/1.4174510 .9532834/1.4249858 .9533888/1.4323926 .9534703/1.4396748 .9535260/1.4468360 .9535537/1.4538797 .9535513/1.4608095 .9535167/1.4676288
 90  .9534479/1.4743412 .9533428/1.4809502 .9531992/1.4874594 .9530151/1.4938723 .9527885/1.5001923 .9525171/1.5064231 .9521990/1.5125682 .9518320/1.5186311 .9514140/1.5246153 .9509430/1.5305243
100  .9504169/1.5363618
```

The legacy `UserSettingWhitePoint` and `UserSettingColorSaturation` values have `100` in their supported-step fields and `50` in the saved fields. The older driver white-point branch derives an integer factor of `9580+trunc(420p/50)` for `p≤50`, `10000+trunc(470(p−50)/50)` for `50<p<100`, and `10000` on the `p≥100` rejection path. The modern calibration branch takes XYZ from the registry. [SOFTWARE `0x10d6728`, `0x10d67d0`, `0x10d6d58`, `0x10d6d88`; OEM `0x43ed04–0x43ede0`, `0x43eee2–0x43f108`.]

## 3. Panel database, DPP, and Qualcomm programming

### `ColorData.bin`

`OEM` checks `dbdn` at `+4` and version `0x00030000` at `+8`. The first record-directory entry begins at `0x28`. The entry count at `0x24` is 24 in the app copy and 40 in the driver copy. For entry at `d=0x28+12i`, read three little-endian DWORDs `(id, auxiliary, relativeWords)`. Its record offset is `d+12+4*(relativeWords−1)`. The first record DWORD gives the record length in words, inclusive. The next DWORD gives the number of words to skip after the length field before parsing sections. The checksum is the sum of section bytes through the record end, including padding. The loader matches the low ID byte, middle-byte revision ceiling and third-byte variant, with an `FE/FE` fallback. [OEM `0x4074de–0x4074f8`, `0x407568–0x4076c8`, `0x40e12c`; both database headers `0x00–0x27`.]

**Unit identification.** Driver record index 36 has packed ID `0x00fe00dd`, directory entry `0x1d8`, record span `[0x1c5fc,0x209cc)`, and payload start `0x1c608`. Its byte sum is **1,310,111**, exactly the stored `ColorCalibrationChecksum`. The app copy has no corresponding ID. The app contains a package-file migration path, while the OEM driver contains both the system and shared-data paths. [Driver `ColorData.bin` `0x1d8`, `0x1c5fc–0x209cb`; SOFTWARE `0x10d73a0`; App file offsets `0x6d1e8`, `0x6d234`, `0x6d250` and function `0x4347f8`; OEM file offsets `0x34d80`, `0x34dde`.]

The matched record has one section with 4,337 words, flags `2`, and 11 items. Each item begins with a byte tag. Most tags use a single unaligned `u16` byte length followed by payload. Tags 2 and 4 use three channel lengths and payloads in succession. [OEM `0x40e15e–0x40e210`, `0x40d36c–0x40d48e`; driver `ColorData.bin` `0x1c608`.]

| Tag | File offset of tag | Decoded content |
|---:|---:|---|
| 1 | `0x1c614` | `0x108` bytes, 3 output channels × 11 little-endian 64-bit packed PCC fields |
| 2, 4 | `0x1c71f`, `0x1c846` | Gamma segment arrays, 16 triples of `u16` per channel on this record |
| 5 | `0x1c96d` | Five float32 IGC parameters, including `2.4` at `0x1c980` |
| 6, 7 | `0x1c984`, `0x1e217` | 262 and 104 records of six float32 values, with RGB stimulus followed by XYZ |
| 9 | `0x1ebda` | Float32 value `300`; parser converts it to an unsigned integer used in mode selection |
| 10 | `0x1ebe1` | `0xc00` bytes, gain data read by a separate table parser |
| 11 | `0x1f7e4` | `0x84` bytes, 3 × 11 float32 matrix/polynomial coefficients |
| 12 | `0x1f86b` | `0x1104` bytes, 33 × 33 four-byte entries |
| 8 | `0x20972` | Matrix, PA, CIE anchors, max-saturation XYZ, and three trailing fields `90,100,2.2` |

Parser dispatch and field evidence are at `OEM 0x40e210–0x40e432`, `0x40d9d4`, `0x40da7c`, `0x40db84`, `0x40dd24`, `0x40df48`, and `0x40a41c`. Tag 8 publishes the nine anchors as DWORDs and XYZ values as strings via `0x408b30`.

### DPP format and measured data

The driver reads an `0xe0`-byte header, requires magic `0xacc aead5` written as the concatenated hex value `0xACCAEAD5` at `+0x14`, and checks `u16(+8)≥4`. The DWORD at `+4` is the record count. Records begin at the byte offset in DWORD `+0`. The respective file sizes are `224+44×20=1104` and `224+16×20=544`. A record is `u32 RGB, f32 X, f32 Y, f32 Z, u32 condition`, with red in the low byte of RGB. [OEM `0x4081b4–0x40835e`, `0x406390–0x4063e4`; DPP files `0x00–0x17`, `0x48–0x7b`, `0xe0` onward.]

Both headers contain **target** R/G/B at `0x48–0x6b`, target white `(0.950150013,1,1.088259101)` at `0x6c–0x77`, and float32 `2.200000048` at `0x78`. The measured primaries and white come from the records. The reader pulls the header targets into its internal target fields at `OEM 0x40831e–0x40835e`, and target selection is implemented at `0x405cdc` and `0x405d9c`.

| Stimulus at condition `0x1ffff` | Pure XYZ, record offset | Linear XYZ, record offset |
|---|---|---|
| Black | `(0.030762,0.029663,0.001907)` `0x158` | `(0.045349,0.033737,0.009064)` `0xe0` |
| Red | `(193.345093,98.303802,-0.056046)` `0xe0` | `(194.549850,98.892090,-0.042648)` `0xf4` |
| Green | `(96.753326,261.642303,15.622437)` `0xf4` | `(96.249588,260.231415,15.568558)` `0x108` |
| Blue | `(64.706635,24.752121,379.934509)` `0x108` | `(64.718445,24.734192,379.949890)` `0x11c` |
| White | `(323.723053,346.721649,367.957825)` `0x1e4` | `(324.100067,346.933563,367.972534)` `0x16c` |

The pure file also contains grayscale and lower-condition records. The driver tries the test names before production names and has both provisioned DPP and `C:\DPP` paths. [DPP pure file `0x16c–0x44f`; OEM `0x40795c`, `0x408008`, `0x408460`, `0x408918`.]

### Transform stages

1. **Targets and calibration fit.** `OEM` consumes the app’s atomic update and reads the 12 target floats. `CmSetColorCalibrationDataToDataMembers` extracts measurements, normalizes XYZ, calls the XYZ-to-RGB conversion and normalization functions, then builds correction coefficients and output LUTs. The paths include a polynomial fit with 11 terms per output channel. The fit, cached coefficient handling, and amplitude constraints are visible in `0x40b640`, `0x40c004`, and `0x40c340`. Exact runtime branch selections, fitted values, and normalization for all presets were not established. [OEM `0x43eee6–0x43f104`, `0x405cdc`, `0x405d9c`, `0x406194`, `0x40a25c`, `0x40ac28`, `0x40ad58`, `0x40b03c`, `0x40b414`.]
2. **Linear saturation.** The OEM matrix-saturation path uses `S(m)=mI+(1−m)1·lᵀ`, with `m=Matrix/100`, `l=(0.2126699984,0.7151600122,0.0721689984)`. It applies `S` on the input side of the extracted linear PCC coefficients, and repacks signed low-18-bit Q15 values. It bypasses this multiplication at Matrix `100`. [OEM `0x406ff4–0x407098`, `0x40900c–0x409094`, `0x409184`, `0x409b58`, `0x409c54`.]
3. **Nonlinear correction.** PCC has seven additional coefficients per output channel beyond the constant and linear RGB terms. The OEM packer scales these fields separately. It also generates/selects IGC and output-gamma tables, and submits separate saturation/contrast-add controls clamped to `−100…100`. The type-5 IGC generator and type-8/PA path are distinct from matrix saturation. A separate gamut command path exists. The exact live ordering and hardware units of every nonlinear term and gamut control remain unverified. [OEM `0x4098d4–0x409a10`, `0x40c004`, `0x40d5f4`, `0x406f44`, `0x406e72–0x406f00`, `0x40f33c–0x40f7d4`, `0x40fa1c`.]
4. **Qualcomm boundary.** `OEM` packages correction data and calls a display callback at `0x40e654–0x40e6be`. QCDX has callback and fallback paths for PCC, IGC, and gamma. Its PCC fallback reads a `0x108`-byte object and copies 3 × 11 coefficient pairs. Registry fallback is under `SOFTWARE\QCOM\Drivers\DxKMD\Miniport\Calibration\Default`; that subkey is absent in this hive. There are additional `DISP_CALIBRATION.PROVISION` and `\Device\qcdispcaldriver` paths. No `qcdispcaldriver` service was present in the active control set. The supplied `DisplaySettingsHandlers.dll` is 188,416 zero bytes from `0x0` and supplies no code evidence. [QCDX `0x465f4c`, `0x473890`, `0x473c2c`, `0x4796a4`, `0x47d6cc`, `0x47d97c`, `0x47dd20`; SOFTWARE `0x10d94d8`; SYSTEM `0x100e88`.]

### Relevant registry dump

| Hive key | Values | Cell evidence |
|---|---|---|
| `SYSTEM\Select` | `Current=1`, `Default=1`, `LastKnownGood=1`, `Failed=0` | `0xfe30` |
| `ControlSet001\Services\QCDX` | `ImagePath=\SystemRoot\System32\drivers\qcdxkm8994.sys`, `Start=3`, `Type=1`, `ErrorControl=0`, `Owners=[qcdx_ffu8994.inf]` | `0x100e88`, `0x100f28–0x1010f8` |
| `QCDX\Parameters\Wdf` | `WdfMajorVersion=1`, `WdfMinorVersion=15` | `0x4c7218` |
| Display class `{4d36e968-e325-11ce-bfc1-08002be10318}\0000` | `DriverVersion=11.18.1078.53`, `DriverDate=6-8-2016`, `InfSection=QCDX_Inst`, `MatchingDeviceId=ACPI\QCOM246F`, `InstalledDisplayDrivers=[qcdx11um8994 ×3]`, `UserModeDriverName` and `UserModeDriverNameWow=[qcdx11um8994.dll ×3]`. Driver description is Qualcomm Adreno 430. Hardware chip and adapter strings are Adreno 418. | `0x2c8478`, `0x2c8520–0x2c8aa8` |
| `Enum\ACPI\QCOM246F\0` | `Service=QCDX`, class instance `0000`, `FirmwareIdentified=1`, `VideoID={1E0709BF-133C-11E6-9C87-806E6F6E6963}`. Its `Control\Video\{VideoID}\Video` key references `QCDX`. | `0x460068`, `0x5a3748`, `0x43c408` |
| `Services\MmoPanel` | `ImagePath=\SystemRoot\System32\drivers\oempanel.sys`, `Start=3`, `Type=1`. In `Parameters\Settings`, `COLOR_GoldenPhone=0`, `HwPlatform=2`, `AD_CalibrationA/B/C/D=18/95/0/0`, `AD_MaxIterations=64`, `AD_RegsInUse=0`, `AD_StrengthLimit=128`, `AD_TFilterControl=5`. | `0xed1f8`, `0x4b9bf8–0x4b9e60` |
| `SOFTWARE\QCOM\Drivers\DxKMD\Miniport` | `DISPLAY\HDCPOverride=0`, `PanelOverride\Width=1440`, `PanelOverride\Height=2560` | `0x10d94d8` and child keys |

## 4. Numerical validation for this unit

**Decoded factory data.** The first three linear coefficients per channel in the matched database PCC block give the following row-major linear part. This is the static block at `Drivers/ColorData.bin 0x1c617–0x1c71e`. `OEM 0x409b58–0x409c4e` supplies the sign extension and divisor.

```text
 0.74542236  0.20446777  0.03421021
 0.01528931  0.95788574  0.01245117
 0.01266479  0.08328247  0.94692993
```

**Calculated reference matrices, hypothesis.** These model linear RGB to panel RGB from the unit’s measured DPP primaries. They are test vectors for the linearized Android design. They omit OEM polynomial fitting, range constraints, LUTs, and PA. Cool and Vivid entries above unity make range handling material to the result. Inputs are `linearDispCalProd.bin` records `0xe0`, `0xf4`, `0x108`, `0x11c`, `0x16c`, the app targets from §2, and the saturation matrix at `OEM 0x40900c`.

Construct `A` from the three measured primary XYZ columns after subtracting measured black and dividing by `(Ywhite−Yblack)`. Construct `C` from the three target XYZ columns after normalizing each column to `Y=1`. Solve `Cg=W` for target white `W`, then compute `A⁻¹ C diag(g) S(m)`. The rows below multiply an RGB column vector.

```text
Standard / Advanced with fresh app-local defaults     Matrix=100 PA=100 CIE=100
 0.72653622  0.17904241  0.03260469
 0.00558966  0.87887183  0.00147119
 0.01748190  0.07290068  0.86648010

Vivid                                                 Matrix=103 PA=101 CIE=175
 0.91286546 -0.01388621  0.01390920
-0.00814996  0.90855163 -0.01108411
-0.00164550 -0.00351427  1.02760348

Cool                                                  Matrix=100 PA=100 CIE=150
 0.77991705  0.06131314  0.02509364
 0.00014127  0.89959609 -0.00624808
 0.00819026  0.03567863  1.12099405

Saved hive state                                     Stored Matrix=100 PA=100
 0.72640351  0.17902381  0.03263124
 0.00566982  0.87878050  0.00147238
 0.01738864  0.07289311  0.86718545
```

An exact Windows validation vector requires the actual PCC payload, active IGC and output-LUT payloads, and PA/gamut state for each named preset at a fixed brightness. The corresponding static trace points are `OEM 0x4069cc` for current matrices/LUTs and `0x40e654` for submission. The computed references cannot establish 1:1 hardware parity.

## 5. Android 12L design proposal

- **Settings.** Add **Color profile** under Display. Reproduce the four entries, strings, order, and Advanced slider visibility from §1. Keep an independent saved Advanced tuple so selecting a preset preserves it. Use the four preview assets through the normal display pipeline so the same transform covers the image and the rest of the screen. Preserve the distinction between color profile and brightness reset. [PRI `0xa0e0`, `0xa7ac`, `0xbd4c`; App `0x421bf8`, `0x426248`.]
- **Per-unit provisioning.** A privileged device component should read the DPP FAT volume at the task-supplied `/dev/block/mmcblk0p1`, verifying the partition identity before access. Mount read-only or use a read-only FAT reader. Load `MMO/Display/pureDispCalProd.bin` and `MMO/Display/linearDispCalProd.bin`, validate magic, header length, version, count, bounds, and finite values, then pass validated data to the display pipeline. Keep factory data outside Settings app access. The image’s FAT BPB is at `0.DPP.fat 0x0b–0x23`; file paths and checks are at `OEM 0x40795c`, `0x4081b4`. The block-device mapping is supplied by the task and was not checked on a running Android handset.
- **Linear transform composition.** Add a device-gated controller in `ColorDisplayService` and a dedicated `DisplayTransformManager` level, proposed **275**. Store the homogeneous 4×4 in Android’s column-major format. The manager multiplies by ascending level, making the relative product `Night Light × Extra Dim × Lumia profile` for column vectors. Keep the existing Night Light `100`, Extra Dim `250`, and inversion `300` levels. Use a linear compositor path and verify SurfaceFlinger and HWC agree on the working gamut. [Local `DisplayTransformManager.java:48–68,185–217,242–251`; `ColorDisplayService.java:650–695`; `ReduceBrightColorsTintController.java:58–75`; `SurfaceFlinger.cpp:5306`; `HWComposer.cpp:663–670`.]
- **Nonlinear stages and acceptance.** Put panel-space polynomial or LUT correction and PA in a validated hardware post-processing stage or equivalent renderer. Keep the per-profile part in the same coordinate system as the profile transform. Validate at a fixed brightness with Night Light and Extra Dim toggled independently and together. Compare a gray ramp, RGB and secondary-color ramps, and color patches against the Windows payloads and panel output. The target formulas and linear references above can be tested immediately. Enable a claim of exact reproduction after the Windows fit, hardware stage order, fixed-point conversion, and runtime slider quantization have been verified. [OEM `0x406194`, `0x4098d4`, `0x40f33c`; QCDX `0x47d6cc`, `0x47d97c`, `0x47dd20`.]
