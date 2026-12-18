# Port Spec: Full `SRGBMatrix`, Live CCM/WB40 Co-Ownership & Selective Skin Vibrance

**Priority:** P1 (Major visible colour accuracy & natural skin tones in viewfinder, video & non-ARC stills)  
**Decompiled sources:**
- `decomp/qccamcore8992.sys/`: `0048fef8_nips_color_ccm_entry.c`, `00490204_nips_color_ccm_calc.c`, `004b767c_nips_ccm_srgb_core.c`, `0048ffc4_nips_ccm_desat.c`, `0046e674_hw_full_ccm_gen.c`, `0052306c_isp_ccm_scale.c`, `00523134_isp_ccm_update_caller.c`, `005234fc_isp_ccm_pack.c`, `00527d20_isp_wb_pack.c`, `00527e10_isp_wb40_caller1.c`, `00528038_isp_wb40_caller2.c`, `0051c824_isp_cac_wb_copy.c`, `0051cc60_isp_wb_cmd75.c`, `0046370c_dcc_0006_0f_vibrance.c`
- `decomp/qccamisp8992.sys/`: `00419ce4_isp_vfe_cc40_write.c`, `00416790_isp_vfe_wb40_entry.c`, `00424e54_isp_vfe_wb40_write.c`
- `decomp/Icaros.dll/`: `100cf1e8_icaros_vibrance_cfg.c`, `1013ba5c_icaros_skin_vibrance_cpu.c`, `1013bd28_icaros_skin_vibrance_hue.c`, `1013bc84_icaros_vibrance_lut_build.c`, `1013c38c_icaros_vibrance_apply_cfg.c`

---

## 1. Exact Recovered Algorithms

### 1.1 Full `SRGBMatrix`, Dynamic Q-Shift (`q=2/1/0`) & Extra Gain (`2.6x` Cap)
```c
// Step 1: qccamcore8992.sys:0x0046e674 (hw_full_ccm_gen)
// Input: 9 x int32 Q14 full SRGBMatrix from WB+0x624..0x644 (result+0x04 from 0x00490204)
float m[9], max_abs = 0.0f;
for (int i = 0; i < 9; i++) {
    m[i] = (float)srgb_q14[i] * (1.0f / 16384.0f);
    max_abs = fmaxf(max_abs, fabsf(m[i]));
}
uint16_t q_code = 2; // Q9 (shift 9)
if (max_abs > 15.99f) {
    float s = 15.99f / max_abs;
    for (int i = 0; i < 9; i++) m[i] *= s;
    q_code = 0; // Q7
} else if (max_abs > 7.99f) q_code = 0; // Q7
else if (max_abs > 3.99f)   q_code = 1; // Q8
int16_t off_rgb[3] = { -(int16_t)off[0], -(int16_t)off[1], -(int16_t)off[2] };

// Step 2: qccamcore8992.sys:0x0052306c (isp_ccm_scale)
// Residual WB gain (>31.99x overflow stored at shared+0x21278 by 0x00527e10) * extra (+0x4c64)
float extra = fminf(2.6f, shared_gain_4c64 * shared_wb_overflow_21278);
for (int i = 0; i < 9; i++) m[i] *= extra;

// Step 3: qccamcore8992.sys:0x005234fc (isp_ccm_pack) -> VFE CC40 (0x5D0..0x600)
const int perm[9] = {4, 5, 3, 7, 8, 6, 1, 2, 0}; // RGB -> GBR swizzle
int shift = q_code + 7; // q=2->9, q=1->8, q=0->7
for (int i = 0; i < 9; i++)
    vfe_cc40_mat[i] = (int16_t)roundf(m[perm[i]] * (float)(1 << shift));
vfe_cc40_off[0] = off_rgb[1]; // G
vfe_cc40_off[1] = off_rgb[2]; // B
vfe_cc40_off[2] = off_rgb[0]; // R
```

### 1.2 WB40 + CC40 Atomic Co-Ownership (`0x00527e10`, `0x0051c824`, `0x0051cc60`)
- `0x00527e10` computes WB40 `[G, B, R]` gains, caps at `31.99x` (`0x41ffeb85`), and passes any overflow ratio into `shared+0x21278` (which `0x0052306c` multiplies into CCM up to `2.6x`).
- `0x0051c824` copies the shared handoff block `shared+0x21260..+0x2127c` (3× `u16` gains, 3× `u16` offsets, float overflow, enable byte) into the 80-byte WB/CAC packet emitted as ISP cmd `0x75` (`0x0051cc60` -> `qccamisp8992.sys:0x00424e54` -> VFE `0x588..0x598`).
- Because Windows writes **full `SRGBMatrix`** (which includes colour-space transform & WB scaling interplay) atomically alongside WB40 in the same VFE update cycle (`0x00514ce8`/`0x00515af0`), enabling `winsrgb` requires writing both `WB40` (`0x588..0x598`) and `CC40` (`0x5D0..0x600` including `q_code` bits) together in one `MSM_ISP_IOCTL_REG_UPDATE` batch.

### 1.3 Selective Skin Vibrance (`DCC 0006/0F` + `Icaros.dll:100cf1e8/1013bd28`)
```c
// Icaros.dll:0x100cf1e8 — gain-indexed strength lookup (TRUNCATED shift, not rounded!)
uint32_t total_gain_q8 = (ag_q8 * dg_q8) >> 8;
float vib_str  = interp_u16(iColorVibranceGainStep, iColorVibranceStrength, total_gain_q8);
float skin_str = interp_u16(iColorVibranceGainStep, iColorSkinVibranceStrength, total_gain_q8);

// Icaros.dll:0x1013bd28 — post-gamma YCbCr radial chroma boost with Q2 skin mask
float u = (float)(U - mid), v = (float)(V - mid); // mid = 128 for 8-bit
int r = min((int)(sqrtf(u*u + v*v) + 0.5f), max_r);
float delta = (vibrance_lut[r] - r) * vib_strength;
if (u <= 0.0f && v >= 0.0f) { // Q2 skin quadrant
    float cos_u = u / fmaxf((float)r, 1.0f);
    if (cos_u >= -0.8192f && cos_u <= -0.3420f)       // 110..145 deg core skin
        delta *= core_skin_factor;                    // default 0.2f
    else if ((cos_u > -0.3420f && cos_u <= -0.2588f) || // 105..110 deg
             (cos_u >= -0.8660f && cos_u < -0.8192f))   // 145..150 deg
        delta *= edge_skin_factor;                    // default 0.8f
}
float r_new = r + delta;
U_out = mid + r_new * (u / fmaxf((float)r, 1.0f));
V_out = mid + r_new * (v / fmaxf((float)r, 1.0f));
```

---

## 2. Confirmed Contradictions in Android
1. **`windows_lsc/original_color_math.h:29-30` vs `qccamcore8992.sys:0x0048fef8`**: Passes a 5th stack arg `mode` (`COLOR_ORIGINAL_STILL_MAGIC` vs `VIEW_MAGIC`), but `0x0048fef8` takes only 4 args and ignores `r2` and stack arg 5.
2. **`windows_color/windows_color_bridge.c:199-223` vs `0x0046e674/0x0052306c/0x005234fc`**: Uses `plainSRGBMatrix` in fixed Q7 with Clark's native WB40 instead of full `SRGBMatrix` + dynamic `q=2/1/0` + `2.6x` WB-overflow gain + atomic WB40/CC40 update.
3. **`windows_color/windows_saturation.h:6-35` & `windows_color_bridge.c:214-222,249` vs `0x0046370c` & `Icaros.dll:100cf1e8/1013bd28`**:
   - Applies post-gamma YBoost saturation (`128->88`) into **pre-gamma linear RGB CCM** using **BT.601 gamma-domain** weights (`0.299/0.587/0.114`), and leaks that distorted matrix into Camera2 public `colorCorrectionTransform` (`state+0xcec`).
   - Rounds `(ag*dg+128)/256` instead of Windows truncating `(ag*dg)>>8`.
   - Omits YBoost dark/mid/bright saturation bands and YCbCr skin-hue protection (`105°..150°`).

---

## 3. DCC Sources
- **DCC `0006` subblock `0x02` (CCM):** rear `0AEACA05.dcc` file `0x2a229` (761 B); front `0A214000.dcc` file `0x01225` (603 B).
- **DCC `0006` subblock `0x0f` (Vibrance + YBoost + Gamma):** rear file `0x2ea92` (970 B); front file `0x0bd06` (920 B).
  - Vibrance struct offsets (`0x0046370c`): `+0x64` `NbGain`, `+0x68` `GainStep[]`, `+0x6c` `ColorVibranceStrength[]`, `+0x70` `ColorSkinVibranceStrength[]`.
  - YBoost struct offsets: `+0xa8` count, `+0xac` `TotGainKneesTable`, `+0xcc/+0xd0/+0xd4` Dark/Mid/BrightSatTable, `+0xd8/+0xd9` Dark/BrightSatThr.

---

## 4. Concrete Code Mapping (Android Files to Change)
1. **`windows_color/windows_color_bridge.c` + `windows_lsc/original_color_math.h`**:
   - Promote `CCV3/CCS3` full `SRGBMatrix` (`result+0x04`) with dynamic `q_code` (`Q9/Q8/Q7`) and GBR swizzle `{4,5,3,7,8,6,1,2,0}` into atomic VFE CC40 + WB40 write; clamp WB40 at `31.99x` and roll overflow into CCM (capped at `2.6x`).
   - Remove dead 5th `mode` arg in `original_color_math.h:30`.
2. **`windows_color/windows_saturation.h` & `windows_color_bridge.c:214-249`**:
   - Stop mutating Camera2 `colorCorrectionTransform` (`state+0xcec`) with `winsat`.
   - Move selective skin vibrance into a post-gamma YUV/GPU/C2D pass (or VFE SCE40 approximated with Q2 skin-sector exclusion `105°..150°`), using truncating `(ag_q8 * dg_q8) >> 8`.

---

## 5. Offline Verification (Unicorn Harness)
Run: `python3 camera-re16-20261211/tests/test_color_ccm_vibrance.py`

**Verified Golden Outputs (Emulating `qccamcore8992.sys:0x005234fc` on D65 CCM, offsets `[-4,-2,-6]`):**
- `q=2` (Q9, 1.0×): `GBR_mat = [742, -102, -128, -282, 819, -26, -333, -77, 922]`, `GBR_off = [-2, -6, -4]`
- `q=1` (Q8, 2.5×): `GBR_mat = [928, -128, -160, -352, 1024, -32, -416, -96, 1152]`, `GBR_off = [-2, -6, -4]`
- `q=0` (Q7, 5.0×): `GBR_mat = [928, -128, -160, -352, 1024, -32, -416, -96, 1152]`, `GBR_off = [-2, -6, -4]`
- Skin mask (`0x1013bd28`): 100° -> `1.0`, 107° -> `0.8`, 115°/130° -> `0.2`, 147° -> `0.8`, 160° -> `1.0`.
