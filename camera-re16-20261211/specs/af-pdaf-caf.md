# Port Spec: AF Posture, PDAF (IMX230 + MFT/NIPS) & CAF Scene-Change

**Priority:** P0 (#1 user-visible issue — AF worse than Windows)  
**Decompiled sources:**
- `decomp/qccamcore8992.sys/`: `0048b310_nips_af_posture_set.c`, `004e6348_nips_af_posture_comp.c`, `004b5bc4_nips_caf_entry.c`, `004e3fd4_nips_caf_sm1.c`, `004e53bc_nips_caf_sm2.c`, `004e5f48_nips_caf_pdaf_jump.c`, `004e4274_nips_caf_retrig2.c`, `004f26f0_nips_caf_rgb_grid.c`, `00493188_nips_pdaf_import.c`, `004f1dd4_nips_pdaf_consumer.c`, `004749d8_hw_bf_hpf_gen.c`, `00474d00_hw_bf_thresh_map.c`
- `decomp/qccamrearsensor_primarySMIApp8992.sys/`: `00411064_rear_pdaf_roi_caller.c`, `00417028_rear_pdaf_roi_write.c`, `0040ec80_rear_pdaf_repack.c`, `004192d4_rear_otp_pdaf_type1.c`
- `decomp/LumiaDeviceMFT.dll/`: `10032804_mft_pdaf_cal_setup.c`, `10032514_mft_pdaf_cell_decode.c`, `1003d32c_sony_pd_defocus_main.c`, `1003d58c_sony_pd_defocus_interp.c`, `1003d874_sony_pd_knot_defocus.c`

---

## 1. Confirmed Contradictions & Root Causes

### 1.1 Posture Accelerometer Z-Axis Sign Inverted (180° Bug -> -220 DAC Error)
- **Windows (`qccamcore8992.sys:0x0048b310`, `0x004e6348`, `0x004b5bc4:110-117`):**
  - `span = (uint32_t)((upward_macro - macro) * (iPostureCompensationPercentage / 100.0f))` (`1300 - 1190 = 110` DAC on Lumia 950 NVM).
  - `0x004e6348` averages `accel.z` (in `g`, clamped to `[-1.0, +1.0]`) and computes:
    ```c
    float z = clamp(mean_z, -1.0f, 1.0f);
    int shift = (int)((float)posture->span * z);
    posture->delta = -shift;                           // +0x18
    int adj = posture->ref_dac + shift;                // +0x0c + shift
    if (abs(posture->adjusted_dac - adj) > 1)
        posture->adjusted_dac = clamp(adj, 0, posture->max_dac);
    ```
  - `0x004b5bc4:110-117` shifts limits by `-posture->delta = +span * z`: pointing the rear lens **UP** requires higher DAC (`macro + 110 = 1300`), which requires **`mean_z = +1.0f`** (Windows Phone gravity convention).
- **Android contradiction (`windows_af/af_posture.h:54-58`):**
  - Android `SensorType::ACCELEROMETER` reports **negative Z (`-9.81 m/s² -> -1.0f`)** when the rear lens points UP (screen down), yet `af_posture.h:58` assigns `xyz[2] = z` without negating. This moves the lens **backwards** by 110 DAC (total **220 DAC error** vs Windows).
  - Also in `windows_af/original_af_worker.c:183-185`: when `requested_sensor == 1` and an external caller supplies `TALKMAN_AF_ACCEL_VALID`, `live_accel == 0` clears `0x358` before `0x48d610`.

### 1.2 PDAF: Missing IMX230 Init/Mode Registers + WIDE/FULL Coordinate Offset Bug
- **Verified bit-for-bit identical (ruled out as cause of +80..+95 constant offset & flat DAC slope):**
  - Repack (`0x0040ec80`), cell decode (`0x10032514`), EACA OTP type-1 48 BE U16 slopes (`0x004192d4` + `0x10032804`), knots `x = 432 + 640*c`, `y = 408 + 640*r`, and NIPS consumer (`0x00493188` + `0x004f1dd4`, `conf >= 230`, `target = physical - min_defocus`).
- **Missing IMX230 PDAF Hardware Registers (`0AEACA05.dcc` block `0x0000` @ file `0x000479`, block `0xff0b` @ `0x00135d`):**
  - Android runs Motorola Clark's init table and `sensors/imx230_long_exposure/winmodes_native.inc:99-109,157-159` only overlays `0x3a21..0x3a39`, `0x3121=1`, `0x3123=1`, `0x31b0=0`, `0x3150..56`.
  - It **omits** the Windows IMX230 PDAF engine registers present in `0AEACA05.dcc` block `0x0000` (and `0x31e0` from mode blocks `0xff0b`/`0xff0a`/`0xff02`):
    | Register | Windows DCC `0x0000` Value | Role |
    |---|---|---|
    | `0x3198` | `0x0f` | PDAF correlation/engine control |
    | `0x31a0..0x31a3` | `0x04, 0x03, 0x02, 0x01` | PDAF filter/tap weights |
    | `0x31a8` | `0x18` | PDAF search/shift range |
    | `0x31e0`, `0x31e1` | `0x03`, `0xff` | PDAF engine enable/mask (also in `0xff0b`!) |
    | `0x31e4` | `0x02` | PDAF calculation mode |
    | `0x7300` | `0x00` | IMX230 SPC / PD gain-map bank control |
    | `0x0101` | Dynamic (`0x00411064:30-35`) | Mirror/Flip — must match Windows orientation so L/R PD polarity is not inverted |
- **Coordinate Offset Bug (`windows_af/af_pdaf.h:334-360`):**
  - For non-native layouts `AF_PD_LAYOUT_WIDE` (5344×3008, crop `y=504`) and `AF_PD_LAYOUT_FULL` (4992×3744, crop `x=176, y=136`), `af_pd_window_defocus_q14` omits `mode->x` / `mode->y` (504 px Y error in WIDE, 176/136 px in FULL), and `af_pd_window_valid` (`:344`) clips WIDE against 4016 instead of 3008.

### 1.3 CAF State Machine, `controls` Bitmask & RGB History Starvation
- **RGB scene-change algorithm (`qccamcore8992.sys:0x004f26f0`):**
  ```c
  // Grid h (+0x4e, max 108) x v (+0x50, max 81), RGB888
  luma[y][x] = 0.299f * R + 0.578f * G + 0.114f * B;   // exact 0.578
  // 1D H/V projections (0x004f2ecc), smoothed by 5-tap Gaussian:
  // k = {0.15247f, 0.22184f, 0.25138f, 0.22184f, 0.15247f} (0x004f2be8)
  // 1D shift (0x004f2fcc, max_shift=10): short-term (proj[0] vs proj[2]) & long-term (proj[0] vs locked ref)
  ```
- **CAF PDAF jump (`0x004e5f48`) & retrigger (`0x004e4274`):**
  - State `0x13` (19) calls `0x004e5f48` **only when `controls & 2` (`param_7[1]`) is passed** (`0x0048b500:150` -> `0x004e53bc:114-120`). If `|target - cur_dac| < 6`, marks converged (`*param_6 = 1`); else clamps target to `[far, near]`.
  - Retrigger `0x004e4274`: checks `|pdaf_delta| >= 50` (`0x32`) AND `luma_diff <= thresh && stability >= 0.7f`.
- **Android contradictions:**
  1. `windows_af/af_live_bridge.c:513` vs `:282`: `:513` sets `q.controls = s->runmode == 2 ? 4u : 0u` unconditionally without checking `af_video_enabled()`, toggling VideoCapture mode mid-session.
  2. `windows_af/af_live_bridge.c:282,511-513`: `controls & 2` is **never set** (blocks PDAF jump path `0x004e5f48` in CAF state `0x13`).
  3. `windows_af/af_live_bridge.c:479-482,504-509`: drops frames during motor settling (`busy` never passed as `1`) and drops `pending_terminal` settled frame, starving `0x004f26f0`'s 2-frame RGB history (`proj[0]` vs `proj[2]`).
  4. `windows_af/af_bf_hpf.h:9-19`: matches 22-tap HPF (`0x004749d8`) exactly, but keeps Clark donor FV min/max thresholds instead of Windows `0x280` (640) (`0x004749d8:31-50`, mapped by `0x00474d00`).

---

## 2. DCC Sources & Constants
- **Rear DCC (`0AEACA05.dcc`):**
  - Block `0x0000` (file `0x000479`, 1182 B): IMX230 PDAF init regs (`0x3198, 0x31a0..31a3, 0x31a8, 0x31e0, 0x31e1, 0x31e4, 0x7300, 0x3121, 0x3123`).
  - Block `0x0021` (file `0x001972`, 83 B): AF tuning parameters (`iPostureCompensationPercentage = 100`).
  - Block `0x0006` subblock `0x0c` (file `0x02db87`, 27 B): HW AF config.
  - Mode blocks `0xff02` (file `0x000b8f`), `0xff0a` (`0x00127f`), `0xff0b` (`0x00135d`): contain `0x31e0 = 0x03`, `0x3a21..0x3a39`, `0x3123 = 0x01`.
  - Owner NVM binary directory (`0x004192d4`): entry type `1`, 96 B = 48 BE `uint16_t` slopes (`8×6` knots at `432+640c`, `408+640r`).

---

## 3. Concrete Code Mapping (Android Files to Change)
1. **`windows_af/af_posture.h:54-59`**: Negate accelerometer axes to match Windows Phone gravity convention: `xyz[0] = -x; xyz[1] = -y; xyz[2] = -z;`.
2. **`windows_af/original_af_worker.c:183-185`**: Preserve caller-supplied `TALKMAN_AF_ACCEL_VALID` when `live_accel == 0`.
3. **`sensors/imx230_long_exposure/winmodes_native.inc:99-109,153-161`**:
   - Allow `0x31e0` in `native_dcc_register()`.
   - Overlay the missing Windows `0x0000` PDAF registers (`0x3198=0x0f, 0x31a0..0x31a3={4,3,2,1}, 0x31a8=0x18, 0x31e0=0x03, 0x31e1=0xff, 0x31e4=0x02, 0x7300=0x00`) when `phase != 0`, and verify `0x0101` matches Windows flip/mirror.
4. **`windows_af/af_pdaf.h:334-360`**: Add `mode->x` and `mode->y` offsets in `af_pd_window_defocus_q14` for `WIDE`/`FULL` layouts; clip WIDE against `3008` instead of `4016`.
5. **`windows_af/af_live_bridge.c:282,479-515`**:
   - Gate `:513` on `af_video_enabled()`.
   - Propagate `controls |= 2` when PDAF is active so CAF state `0x13` enters `0x004e5f48`.
   - Pass frames with `busy = 1` during lens moves instead of dropping them, so `0x004f26f0` maintains continuous 2-frame RGB motion history.
6. **`windows_af/af_bf_hpf.h`**: Apply Windows BF threshold `0x280` (from `0x004749d8` / `0x00474d00`).

---

## 4. Offline Verification (Unicorn Harness)
Run: `python3 camera-re16-20261211/tests/test_af_posture_pdaf.py`

**Verified Golden Outputs (Emulating `qccamcore8992.sys:0x004e6348`):**
| `meanZ (g)` | Windows `adjusted_dac` (`ref=1190, span=110`) | Windows `delta` | Note |
|---:|---:|---:|---|
| `-1.00` | `1080` | `+110` | Android bug when lens points UP (`-220` DAC error!) |
| `-0.50` | `1135` | `+55` | |
| `0.00` | `1190` | `0` | Horizontal |
| `+0.50` | `1245` | `-55` | |
| `+1.00` | `1300` | `-110` | Correct Windows lens UP (`upward_macro`) |
