# Port Spec: CPP Sharpening (ASF 9×9), Wavelet NR (WNR), BPC44 & Front Camera CPP

**Priority:** P1 (Major visible sharpness, halo control, grain & dark-frame hot-pixel quality in viewfinder, video, non-ARC stills & front camera)  
**Decompiled sources:**
- `decomp/qccamcore8992.sys/`: `00507fdc_cpp_asf_entry.c`, `005081dc_cpp_asf_orch.c`, `00508b0c_cpp_asf_calc.c`, `005085f0_cpp_asf_helper1.c`, `005091bc_cpp_asf_helper2.c`, `00503a7c_cpp_trigger_interp.c`, `00506dd4_cpp_wnr_entry.c`, `005066f4_cpp_wnr_orch.c`, `005062c4_cpp_wnr_calc.c`, `0052b4dc_isp_bpc44_config.c`, `0052ae4c_isp_bpc44_caller.c`, `00460a18_dcc_0006_0b_sharpen.c`
- `decomp/Icaros.dll/`: `100cebc4_icaros_sharpen_cfg.c`, `100ed4ac_icaros_sharpen_2d_lut.c`, `100ed1f8_icaros_sharpen_1d_lut.c`, `1010c8b0_icaros_sharpen_cpu.c`, `100b0694_icaros_wnr_noiseprofile.c`

---

## 1. Exact Recovered Algorithms

### 1.1 Two Distinct Sharpening Pipelines in Windows
1. **Qualcomm CPP 9×9 ASF (`qccamcore8992.sys:0x00508b0c`, `0x005085f0`, `0x005091bc`):** Used for live viewfinder, video, and non-ARC paths. Reads **6-region Chromatix ASF 9×9** (stride `0x9b0`, trigger pairs at `+0x13f4/+0x13f8`), NOT DCC `0006/0B`.
   ```c
   // 0x00503a7c: 12-point piecewise linear trigger finder (even idx=lerp, odd idx=plateau)
   // 0x005085f0: zoom/downscale sharpness multiplier (min=+0x6178, max=+0x617c, maxFactor=+0x6180)
   float scale_factor(float zoom_ratio, float z_min, float z_max, float max_f) {
       if (zoom_ratio <= z_min) return max_f;
       if (zoom_ratio <= 1.0f)  return lerp(max_f, 1.0f, (zoom_ratio - z_min) / (1.0f - z_min));
       if (zoom_ratio <  z_max) return lerp(1.0f,  0.0f, (zoom_ratio - 1.0f) / (z_max - 1.0f));
       return 0.0f;
   }
   // 0x005091bc: packs 4 symmetric kernels + 5x256 LUTs (LUT1/LUT5 = 255 - round(v*256), LUT4 scaled by scale*32)
   // Low-scale override: if (*(float*)(this+0x25c4) < 0.7f), overrides out+0x0a=10000 and 30B ROM table DAT_005dd3b0
   ```
2. **Icaros CPU/GPU Sharpen (`DCC 0006/0B`, `qccamcore:0x00460a18` -> `Icaros.dll:0x100cebc4` -> `0x1010c8b0`):** Used for ARC stills.
   ```c
   // 0x100cebc4: 2D power LUT by (AG_q8, DG_q8) + 1D tables by total_gain_q8 = (AG_q8*DG_q8 + 0x80) >> 8
   // Produces 7 parameters: Power, Radius, Texture, Clarity, Threshold, HaloLimit, StrengthLimit
   // 0x1010c8b0: defaults tex=128, clar=128, thr=32, halo=(pow>>2)+32
   int16_t w_smooth = ((256 - tex) * pow * 12) >> 8;
   int16_t w_tex    = (tex * pow * 12) >> 8;
   int16_t w_clar   = (clar * pow * 12) >> 8;
   int16_t halo_lim = 4 * halo;
   int16_t coring   = 2 * thr;
   ```

### 1.2 CPP Wavelet Noise Reduction (`0x00506dd4`, `0x005062c4`) & `iWNRNoiseProfile` (`Icaros:0x100b0694`)
```c
// 0x00506dd4: 6 Chromatix WNR regions (stride 0xe0), enable gate trig <= *(tuning+0x0c)
// trigger mode *(tuning+0x10): 0 = lux (int32 +0x1c/+0x20), 1 = gain (float +0x14/+0x18)
// 0x005062c4: converts 48 interpolated floats + 2 chroma L4 floats (+0xe4/+0xe8) to CPP HW:
const float subband_k[4] = {1.0f/9.0f, 1.0f/9.0f, 1.0f/9.0f, 1.0f/4.0f};
for (int plane = 0; plane < 3; plane++) {
    for (int lvl = 0; lvl < 4; lvl++) {
        hw_wt[plane][lvl]   = round((1.0f - w) * 16.0f);
        hw_edge[plane][lvl] = round((64.0f/3.0f) / (sqrtf(soft / 1.31f) * noise) * subband_k[lvl] * 1024.0f);
        hw_thr[plane][lvl]  = min(0xfff, round(scale * noise * 16.0f));
    }
}
// Level 4: Y=0; Cb/Cr thr = min(0xfff, round(in[0xc4] * noise_c * 8)), wt = round((1 - in[0xc8]) * 16)
```

### 1.3 ISP BPC44 Bad Pixel Correction (`0x0052b4dc`, `0x0052ae4c`)
- `0x0052b4dc`: clamps `fmax` (`hw+6`) to `[1, 255]`, `fmin` (`hw+8`) to `[1, max(1, fmax - 1)]`, copies 8 `u16` hot/cold pixel thresholds to `hw+0x0a..0x18`.
- Windows low-light BPC44 (`32/64`, `20/2×4`) vs Clark snapshot (`64/64`, `0/0×4`) and video (`54/64`, `10/1×4`) — currently diagnostic-only (`winblack=1`).

---

## 2. Independent Re-Verification & Confirmed Gaps in Android (P1 Audit)
1. **`QCamera2/HAL3/TalkmanIsoSharpness.h:6-35` & `QCamera3HWI.cpp:7079-7109` (REVISED — DO NOT CHANGE BASE ISO TO 80):**
   - `TalkmanIsoSharpness.h:8` uses `{50, 100, 200, 400, 1600, 3200}` -> `{90, 80, 70, 70, 60, 50}` **intentionally**, because Clark's `ANDROID_SENSOR_SENSITIVITY` public ISO domain is **base-50** (`1x = ISO 50`, `2x = ISO 100`, ..., `64x = ISO 3200`; confirmed in `windows_aec/aec_live.c:391-394`), so base-50 already aligns gain-for-gain with Windows factory base-80 (`80..5120`). Changing it to 80 would introduce a `1.6x` ISO offset bug.
   - `QCamera3HWI.cpp:7098` gating `sharpeniso` to `ANDROID_CONTROL_AE_MODE_OFF` and `!talkmanCppTuningEnabled("persist.camera.talkman.winasf")` is intentional fallback behaviour: AUTO AE sharpening lives in CPP Chromatix, not HAL3 manual sensitivity.
2. **Rear CPP ASF 9×9 & WNR (`vendor/msft/talkman/talkman_cpp_chromatix.c` — missed in initial RE16 pass):**
   - `vendor/msft/talkman/Android.mk:137-156` ALREADY wraps 12 `libchromatix_mot_imx230_cpp_*` modules (`0x884c`-byte Clark payload in `talkman_cpp_chromatix_data.S`) gated by `persist.camera.talkman.winasf=1|2` and `winwnr=1|2`.
   - Verified struct offsets in `talkman_cpp_chromatix.c` match `qccamcore8992.sys` exactly: `ASF_CONTROL=0x13f0`, `ASF_ROWS=0x13f4`, `ASF_STRIDE=0x9b0`, `WNR_CONTROL=0x6fbc`, `WNR_ROWS=0x6fc0`, `WNR_STRIDE=0xe0`.
   - **Confirmed gap:** `winasf=1`/`winwnr=1` heuristically rescale Clark donor rows from DCC `0006/0B`+BM3D; `winasf=2`/`winwnr=2` apply synthetic donor-row fits (`still_asf_fit`/`vf_asf_fit`/`still_wnr_fit`/`vf_wnr_fit`, leaving Cb/Cr WNR unpatched) rather than raw Windows 6-region tables from `qccamrearsensor_primarySMIApp8992.sys`.
3. **Front camera CPP (`vendor/msft/talkman/talkman-camera-xml.mk:140-148`, donor `ov5693`):**
   - Front viewfinder/video still uses unpatched Motorola `ov5693` CPP prebuilts (no wrapper equivalent to `talkman_cpp_chromatix.c`).
4. **ISP BPC44 (`libmmcamera_isp_bpc44.so` / `vendor/msft/talkman/talkman_ltm_chromatix.c`):**
   - Currently read-only observed via `persist.camera.talkman.winblack=1` (`windows_gamma/blacklevel_ioctl_observer.h`).
   - `qccamcore8992.sys:0x0052ae4c:34-36` reads BPC44 `fmax/fmin` + 8×`u16` hot/cold thresholds from ISP Chromatix (`+0x3ca0..0x3cb3`), and `talkman_ltm_chromatix.c` ALREADY wraps `libchromatix_mot_imx230_{snapshot,default_video}`.

---

## 3. DCC & Binary Table Sources
- **Rear DCC `0AEACA05.dcc`:** `0006/0A` NR (file `0x2d8cd`, 454 B), `0006/0B` Sharpen (file `0x2da93`, 244 B), `0006/11` & `0x12` BM3D/WNR (files `0x2ee5c`, `0x2ef7c`).
- **Front DCC `0A214000.dcc`:** `0006/0A` NR (file `0x0aef1`, 310 B), `0006/0B` Sharpen (file `0x0b027`, 176 B).
- **Sensor driver Chromatix CPP blocks:** `qccamrearsensor_primarySMIApp8992.sys` file `0x47aa8` (CPP block), `0x48e9c` (ASF 6 regions, stride `0x9b0`), `0x4ea68` (WNR 6 regions, stride `0xe0`); `qccamfrontsensor_secondarySMIApp8992.sys` (front CPP block).

---

## 4. Precise Implementation Plan (Next Pass — Requires Binary ABI Verification)

### Step A — Byte-Level ABI Verification (Offline Python + Unicorn)
1. **Rear CPP (`0x884c` Clark vs `qccamrearsensor_primarySMIApp8992.sys` at `0x47aa8`):**
   - Diff every sub-struct boundary inside the `0x9b0`-byte ASF 9×9 region (trigger pairs `+0x00/+0x04`, 4 symmetric filter kernels, 5×256 LUTs, zoom-scale floats at `+0x6178/+0x617c/+0x6180` read by `0x005085f0`) and the `0xe0`-byte WNR region (`+0x00..+0xdf`: trigger control/mode/thresholds, 48 floats + chroma L4 `+0xe4/+0xe8` read by `0x00506dd4`/`0x005062c4`).
   - Run `0x005085f0` (zoom scale) and `0x005062c4` (WNR HW packing with `subband_k = {1/9, 1/9, 1/9, 1/4}`) in Unicorn on both Clark donor bytes and extracted Windows bytes to confirm zero field shift/endian/struct-version mismatch.
2. **Front CPP (`ov5693` prebuilts vs `qccamfrontsensor_secondarySMIApp8992.sys`):**
   - Measure exact payload size of Clark's `libchromatix_ov5693_cpp_*.so` and locate its ASF 9×9 / WNR offsets; compare against Ducati's CPP block in `qccamfrontsensor_secondarySMIApp8992.sys`.
3. **BPC44 Chromatix Offset (`libchromatix_mot_imx230_{snapshot,default_video}.so`):**
   - Confirm whether Clark's ISP Chromatix places BPC44 (`fmax/fmin` + 8×`u16` thresholds) at the same `+0x3ca0..0x3cb3` offset as `qccamcore:0x0052ae4c`, or locate Clark's exact offset by matching the known `winblack=1` observed values (`snapshot: 64/64, 0/0×4`; `video: 54/64, 10/1×4`) against the `.so` payload.

### Step B — Minimal Gated Implementation (After Step A Passes)
1. **Rear raw 6-region ASF/WNR (`vendor/msft/talkman/talkman_cpp_chromatix.c`):**
   - Add `persist.vendor.camera.talkman.re16.cpp` (default OFF for A/B) or `winasf=3`/`winwnr=3` mode that copies the verified raw 6-region ASF 9×9 (`6 * 0x9b0` B + zoom fields `+0x6178..+0x6180`) and 6-region WNR (`6 * 0xe0` B + chroma L4, including Cb/Cr planes) directly into the wrapped `0x884c` buffer.
   - Verify offline via host-compiled test + Unicorn `0x005085f0`/`0x005062c4`/`0x005091bc`.
2. **Front CPP wrapper (`vendor/msft/talkman/talkman_front_cpp_chromatix.c` + `Android.mk`):**
   - Mirror `talkman_cpp_chromatix.c` for `libchromatix_ov5693_cpp_{video,preview,snapshot,liveshot}`, gated behind `persist.vendor.camera.talkman.re16.frontcpp` (default OFF).
3. **BPC44 Chromatix patch (`vendor/msft/talkman/talkman_ltm_chromatix.c`):**
   - Patch verified BPC44 low-light thresholds (`fmax=64, fmin=32`, hot/cold `20/2×4`, validated against Unicorn `0x0052b4dc`) inside the existing `libchromatix_mot_imx230_{snapshot,default_video}` wrappers, gated behind `persist.vendor.camera.talkman.re16.bpc44` (default OFF), avoiding any ELF binary patch on `libmmcamera_isp_bpc44.so`.
   - Verify on device with `persist.camera.talkman.winblack=1` (`ISP_BLACK_WRITE block=BPC44`).
