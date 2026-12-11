# IMX230: real exposure limits and restoration path

Audit27.10.2026, exclusively offline. Baseline patched sensor ELF SHA256 `11bc13a4c1434c67c5ee0818d1bca497daeaf7dc3381fc01b7130dcd99d88fbb`. No caps, source HAL, phone or build was changed by this audit.

## Why HAL reports657.770600ms

`sensor_open_lib` Thumb0x10d9 returns the embedded structure at VA0x6008. Confirmed layout agrees with `front-candidate/ducati_clark_abi.h`, not the old pointer-based SDK header:

- AEC at struct+0x63c: min_gain1, max_gain126.78125, max_analog_gain8, max_linecount65515 (VA0x6650/file0x5650).
- Output registers are width034c, height034e, line_length0342, frame_length0340; integration0202, gain0204, margin20.
- Seven modes at+0xc70,56B stride. Full sensor mode0:5344×4016, line6024, frame4150, vt600MHz; mode1:5344×4016, line6024, frame4200, vt360MHz. HFR mode4:1336×752,6024,842,600MHz,120fps, mode2.
- `65515*6024/600000000=0.657770600s` exactly explains the HAL cap. Slow mode's one line is16.733333µs, explaining minimum0.016733ms. These are timing-derived limits, not UI flags.
- AEC maximum126.78125×baseISO50 gives6339.0625, matching advertised maxISO6339. The gain calculator independently limits analog gain8 and sensor digital gain, then returns residual ISP digital gain above its internal total. Raising maxISO to12800 alone would not prove better physical sensitivity or Windows processing.

Machine-readable extraction: `long-exposure-evidence.json`; reproducer:`audit-long-exposure.py`.

## Exact callback and caller evidence

`reference/parity-clark-calculate-fill-thumb.txt` is real Thumb disassembly, not ARM mis-decoding. Original calculate0x10e8 accepts gain inr0, uint32 line count inr1, pointerr2. It stores line count unchanged at result+4, and result is24B: registergain+0,line+4,sensordigital+8,realsensorgain+12,realdigital+16,ISPdigital+20. Original fill0x125c accepts gain,digital,line,FLL inr0–r3; luma,hdr,setting onstack, setting at originalSP+8. It writes14 records: FLL0340/0341, coarse0202/0203, analog0204/0205 and four digital gains020e–0215. Coarse andFLL high/low bytes use only low16bits. **There is no0x3028 write**, so caps-only extension wraps exposure.

The selected `libmmcamera2_sensor_modules.so` caller is independently disassembled in `reference/parity-sensor-modules-thumb.txt`:

-0x1a1ea–0x1a204 loads calculate fromsensor+0x1630 and passes uint32 lines. Resultline goes through state+0x20 without16bit truncation.
-0x1b590–0x1b5aa expands frame length to line_count+margin when needed, using32bit state.
-0x1b5b6 allocates0x15e0=5600B, exactly700 records of8B; descriptor is20B.
-0x1b5ec–0x1b608 loads fill fromsensor+0x1634, passes the seven arguments, with gain/digital/line/FLL as expected.
-0x1b60e–0x1b61e validates size1..700.0x1b68a writes the returned array.0x1b6e2 frees the original buffer. Therefore adding three records inside the existing allocation is supported; replacing the pointer with static memory would be wrong.
- Original library group_on/group_off are one register each:0104=1/0, respectively. Generic write function0x1a798 forwards one array under a mutex; it does not add those group registers.

## Primary evidence for extending actual integration

The manufacturer's published [Meizu IMX230 Sharp driver](https://github.com/meizuosc/m685/blob/b3b275a55d62afd3006604ec05a9cb5fc674c692/drivers/misc/mediatek/imgsensor/src/mt6797/imx230sharp_mipi_raw/imx230sharpmipiraw_Sensor.c#L626) contains `set_shutter()` programming0x3028 with shifts1–7, dividing coarse integration by the corresponding2^shift, adjusting FLL/line length, and resetting0x3028 to0 for normal exposures. Local archived source:`reference/meizu-official-imx230sharp.c`, lines626–742. This is direct manufacturer code for the same sensor family, not proof of register behavior on the exact Lumia module. It does not justify borrowing0x3100 from another Sony sensor.

## Candidate and remaining proof

`long-exposure-candidate/` has an opt-in wrapper that dlopens a separately named original sensor blob and checks exact ARM32 offsets/pointers. It is disabled by default, unbuilt and not installed. Only after explicit lab opt-in does it hook fill and raise the matching max_linecount as one inseparable change. It emits real0x3028 plus scaled coarse/FLL under group hold; it does not fake metadata. See its README for detailed constraints.

Before testing a normal ROM: prove short-exposure pass-through; read actual0x3028 support/state on this module; test800ms/1s/2s/4s with real timing and image changes; verify transition back toauto and stream-stop/reopen; account for exposure-induced frame delays/ISP timeouts; keep HDR separate. Metadata EXIF presently needs independent ABI repair, so requested values/EXIF cannot yet be treated as measured exposure proof. The root operator decides staging, build and controlled phone tests.
