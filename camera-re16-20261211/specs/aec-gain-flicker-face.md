# Port Spec: AEC Gain-Split, Pre-Stats DG, `Run3A` State Machine, Flicker, Face ROI & Sensor Noise Model

**Priority:** P0 (Fixes DCC 12 brightness hunting, `WIN_GAIN_STATS status=unsettled`, ISO > 1600 stalls, rear face AE, and empirical DNG noise model)  
**Decompiled sources:**
- `decomp/qccamcore8992.sys/`: `004891b0_nips_aec_step.c`, `0048ee84_nips_aec_gain_split.c`, `00539028_isp_combined_dg_desc.c`, `0053c078_isp_stats_pre_dg_caller.c`, `005206d0_isp_channel_gain_split.c`, `00452100_nips_run3a.c`, `004960f0_nips_3a_ctrl_sm.c`, `004923f0_nips_stats_set.c`, `004929b4_nips_stats_post_aec.c`, `0049aca0_nips_flicker_solver.c`, `0048bf84_nips_settings_init.c`, `0048deb4_nips_aec_set_roi.c`, `00499478_nips_awb_face_pack.c`, `00493368_nips_bg_norm1.c`, `00493a2c_nips_bg_norm2.c`, `00459b0c_dcc_0006_06_pedestal.c`, `00449cdc_spatial_pedestal_apply.c`
- `decomp/LumiaDeviceMFT.dll/`: `1002ac90_mft_calc_face_weights.c`, `1002b150_mft_save_face_roi.c`, `10025570_mft_config_face_roi.c`, `1002a754_mft_face_tracker_update.c`

---

## 1. Exact Recovered Algorithms & Contradictions

### 1.1 NIPS AEC Gain Split (`0x0048ee84`) & Combined DG Descriptor (`0x00539028`)
```c
// qccamcore8992.sys:0x0048ee84 (nips_aec_gain_split)
void nips_aec_gain_split(CResults *r, const AecOut *ae, uint32_t isp_dg_cap_q8) {
    if (ae->flash_state == 2) isp_dg_cap_q8 = 0x100; // flash forces 1.0x ISP DG
    uint32_t dg = ae->dg_q8; // ae+0x1c
    if (isp_dg_cap_q8 < dg) {
        r->isp_dg_q8    = (uint16_t)isp_dg_cap_q8;                         // r+0x24
        r->sensor_dg_q8 = (uint16_t)((double)dg * 256.0 / isp_dg_cap_q8);  // r+0x20
    } else {
        r->sensor_dg_q8 = 0x100;                                           // 1.0x
        r->isp_dg_q8    = (uint16_t)dg;
    }
}

// qccamcore8992.sys:0x00539028 (ConvertExposureStatsToNokiaStats)
uint32_t total_dg_q8 = (pre_stats_isp_dg_q8 * sensor_dg_q8) >> 8; // aStats+0x128
// Populate all 3 fields separately:
aStats->total_dg_q8       = total_dg_q8;          // +0x128
aStats->sensor_dg_q8      = sensor_dg_q8;         // +0x12c
aStats->pre_stats_isp_dg  = pre_stats_isp_dg_q8;  // +0x130
// Pending flag with 10-frame watchdog instead of dropping frames:
bool mismatch = (pre_stats_isp_dg_q8 != r->isp_dg_q8) ||
                (sensor_ag_q8 != prog_ag_q8) ||
                (sensor_dg_q8 != prog_sensor_dg_q8) ||
                (sensor_et_us != prog_et_us) ||
                (flash_mode == 2 && !flash_fired);
if (flash_mode == 2 && flash_fired) mismatch = false;
if (mismatch) {
    if (++pending_counter > 10) { mismatch = false; pending_counter = 0; }
} else {
    pending_counter = 0;
}
aStats->last_exposure_pending = mismatch ? 1 : 0; // +0x145 -> Run3A d+0xb2
```
- **Contradictions in Android (`windows_aec/gain_stats.h:25,32,38-47`, `aec_live.c:201-207,216`):**
  1. `gain_stats.h:25` **drops 100% of frames** whenever `sensor_dg_q8 != 256` or `isp->residual_bits != 1.0f`, and returns `isp_gain * 256` instead of `(sensor_dg_q8 * pre_stats_isp_dg_q8) >> 8`. Above `3.99x` DG (ISO 1600+) or during flash (`cap=0x100`), `gain_stats` completely stalls.
  2. `gain_stats.h:38-47` + `aec_live.c:201-207` drops every unsettled frame (requiring 3 consecutive identical frames) instead of submitting every frame with `LastExposurePending` (`d+0xb2`) and a 10-frame watchdog — directly causing `WIN_GAIN_STATS status=unsettled` and viewfinder brightness hunting.
  3. `gain_stats.h:32` allows `isp_gain <= 16.0f`, contradicting `original_aec_engine.h:61` (`hardware+0x14 = 3.99f`).

### 1.2 `CNips3A::Run3A` State-Machine Glue (`0x00452100`) & Flicker (`0x0049aca0`)
```c
// qccamcore8992.sys:0x00452100:222-241 — Exact ISP DG cap selection
uint32_t cap_q8;
switch (*(uint32_t *)(d + 0x3c)) {
    case 0: case 1: case 3: cap_q8 = *(uint32_t *)(s + 0x3a0); break;
    case 2: case 4: case 6: case 7:
        cap_q8 = *(uint8_t *)(s + 0x328) ? *(uint32_t *)(s + 0x394) : *(uint32_t *)(s + 0x38c);
        break;
    default: cap_q8 = *(uint32_t *)(s + 0x39c); break;
}
```
- **Contradictions in Android (`windows_aec/original_aec_engine.h:165,168,177-178`):**
  1. Line `177` omits the `switch(d+0x3c)`, using `s+0x38c/0x394` even for preview/VF stages `{0,1,3}` where Windows uses `s+0x3a0`.
  2. Line `168` erroneously clears `d+0xb4 = 0` after AWB (`Run3A:136-140` never clears it).
  3. Line `165` omits incrementing `d+0x88, 0x8c, 0x98, 0x9c` and writing `d+0xb2 = LastExposurePending` and `d+0xb6`.
  4. Line `178` omits post-AEC updates (`d+0x88 = 0`, `d+0x6c++`, `if(d+0xb4) d+0x84++`, `d+0xb4 = *(u8*)(aec+0x16c)`, `d+0xaf = 0`), post-AEC `0x004960f0(d, r+8)`, **`0x004929b4(st, aec+0x258, aec+0x194)`** (zone metering feedback to `CStatistics`), the 2nd AEC pass (`d+0xb1 || d+0xaf`), and the NIPS flicker detector `0x0049aca0` (writing `r+0xb40`).

### 1.3 Face Tracker (`LumiaDeviceMFT.dll:1002ac90/1002b150/10025570` + `qccamcore:0048deb4`)
- **Contradictions (`windows_aec/front_face.h:9,40-41,76,149`, `aec_live.c:85,220`, `original_aec_engine.h:149-152`):**
  - `front_face.h:9` caps at `7` faces (dropping all if `>7` in `aec_live.c:85`) vs MFT's `10` slots (`1002ac90:37-46`).
  - `front_face.h:40-41` invents a `250 ms` tracking timeout vs MFT's persistent boolean `*(this+0x11c)`.
  - `front_face.h:149` & `aec_live.c:220` restrict face ROI to front camera (`profile==1`), whereas MFT `10025570` routes face ROI on **both** rear and front cameras to AF, AEC, and AWB (skipping AF/AEC only when touch-ROI lock `s+0x1e0` is active).
  - `original_aec_engine.h:149-152`: `param_4=1` in `0x0048deb4` is the face-ROI flag that *yields* if touch-lock `s+0x1e0==1` (does not override it).
  - `aec_live.c:379` rejects rear `lines > 65515u`, contradicting `aec_live.c:95` (`max_linecount == 398407u` long-exposure cap).

### 1.4 Temperature-Bracketed 5-Coefficient Sensor Noise Model (`0x00459b0c`, `0x00449cdc`)
- `0x00449cdc` (previously thought to be spatial pedestal) is actually the **official Windows sensor noise model**, called by `0x00459b0c` with `g = (SensorDG_q8 * AG_q8) >> 8` and `temp = (int8_t)sensor_temp_C`:
  ```c
  // Bracket temp in table+0x4e8 (int8 temps[count]), coeffs at +0x4ec (5 x int32 per bracket)
  int64_t P1(int32_t c[5], uint32_t g) { return ((int64_t)c[0] * g >> 4) + c[1]; }
  int64_t P2(int32_t c[5], uint32_t g) {
      int64_t t1 = ((int64_t)c[2] * g) >> 10;
      return ((t1 * g) >> 7) + (((int64_t)c[3] * g) >> 7) + c[4];
  }
  // Linearly interpolate P1 and P2 between lower/upper temp brackets via 0x0044b2fc
  ```
- Directly replaces the empirical single-unit photon-transfer fit in `QCamera2/HAL3/talkman_noise_model.h:23-48`.

---

## 2. DCC Sources
- **Rear (`0AEACA05.dcc`) / Front (`0A214000.dcc`):**
  - Block `0x0006` subblock `0x05` (AEC): rear file `0x2d0ce` (110 B), front file `0x0a5a6` (110 B; `iFaceRoiWeight=60`, `iHighlightTargetFace=192`).
  - Block `0x0006` subblock `0x06` (Pedestal + Noise Model): rear file `0x2d13c` (788 B), front file `0x0a614` (1266 B).

---

## 3. Concrete Code Mapping (Android Files to Change)
1. **`windows_aec/gain_stats.h` & `windows_aec/aec_live.c:201-216`**:
   - Compute `total_dg_q8 = (sensor_dg_q8 * pre_stats_isp_dg_q8) >> 8`; allow `sensor_dg_q8 >= 256`.
   - Replace the 3-identical-frame drop filter with `LastExposurePending` (`d+0xb2`) + 10-frame watchdog matching `0x00539028`.
   - Pass all three DG fields (`+0x128/+0x12c/+0x130`) into `CStatistics`.
2. **`windows_aec/original_aec_engine.h:164-179`**:
   - Implement exact `switch(*(u32*)(d+0x3c))` cap selection (`s+0x3a0` for `{0,1,3}`).
   - Remove erroneous `ae_w8(d, 0xb4, 0)`; add `d+0x88/8c/98/9c/b2/b6`, post-AEC `0x004960f0`, `0x004929b4`, 2nd AEC pass, and `0x0049aca0` flicker call.
3. **`windows_aec/front_face.h` & `aec_live.c:85,220,379`**:
   - Expand face cap from 7 to 10; remove invented 250 ms timeout; enable rear camera face ROI routing (AEC + AWB + AF); fix `lines > 65515u` cap to respect `max_linecount`.
4. **`QCamera2/HAL3/talkman_noise_model.h`**: Replace empirical fit with `0x00449cdc` DCC `0006/06` coefficients + live IMX230 temperature.

---

## 4. Offline Verification (Unicorn Harness)
Run: `python3 camera-re16-20261211/tests/test_aec_gain_split.py`

**Verified Golden Outputs (Emulating `qccamcore8992.sys:0x0048ee84` & `0x00449cdc`):**
| Case (`cap=0x03fc`) | Req `DG_q8` | Win `ISP_DG_q8` | Win `Sens_DG_q8` | Current `gain_stats.h:25` |
|---|---:|---:|---:|---|
| ISO 800 (`DG=2.0x`) | `0x0200` | `0x0200` | `0x0100` | OK |
| ISO 1600 (`DG=3.98x`) | `0x03fc` | `0x03fc` | `0x0100` | OK |
| ISO 3200 (`DG=8.0x`) | `0x0800` | `0x03fc` | `0x0202` | **DROPPED!** |
| Flash (`DG=2.5x, flash=2`) | `0x0280` | `0x0100` | `0x0280` | **DROPPED!** |

Noise model `0x00449cdc` golden vectors (`T=[20,50]`, `c20=[16,100,1024,128,50]`, `c50=[32,200,2048,256,100]`):
- `(gain=256, T=20°C)` -> `P1=356, P2=818`
- `(gain=256, T=35°C)` -> `P1=534, P2=1227`
- `(gain=1024, T=35°C)` -> `P1=1686, P2=13899`
