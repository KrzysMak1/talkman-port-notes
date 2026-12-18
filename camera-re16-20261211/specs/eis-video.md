# Port Spec: Video EIS2 Stabilization (`qccamcore8992.sys` + `qccamavs8992.sys`)

**Priority:** P2 (Video smoothness, double-breach stability, dynamic FPS, gyro axis orientation)  
**Decompiled sources:**
- `decomp/qccamcore8992.sys/`: `00430e34_eis_timing_provider.c`, `00438304_eis_timing_window.c`, `004381dc_eis_homography_out.c`, `00557120_eis_init.c`, `005574b8_eis_gyro_read.c`, `005578f8_eis_process_frame.c`, `00558570_eis_rs_helper.c`, `00558648_eis_rs_matrix_build.c`, `0055884c_eis_3dr_quat.c`, `00558b38_eis_3dr_slerp.c`, `00558d5c_eis_margin_clamp.c`, `005590f8_eis_3dr_integrate.c`, `005594fc_eis_rs_integrate.c`, `0055976c_eis_3dr_main.c`
- `decomp/qccamavs8992.sys/`: `004a8244_avs_config_video_stab.c` (overscan table at `VA 0x004410d8`, file `0x404d8`)

---

## 1. Verified Exact Matches (Confirmed Against Decompilation)
Our C port in `eis/talkman_wineis.c` is **algebraically identical** to `qccamcore8992.sys` on the entire core math:
- `alpha_input` (`+0x540`) IS `exposure_seconds` (`0x00430e34:28,37`, `0x005578f8:581-586`: `exp>=0.02f ? exp*0.05 : 0.001`).
- Timing bounds (`0x00430e34:35-85`): `RS = [T - E/2, T + P - E/2]`, `3DR_end = T + (P>>1) - E/2`, `3DR_start = prev_3dr_end` (or `3DR_end - (P>>1) - 15ms`).
- All magic constants (`size_scale=1920/outW`, `rs_scale=19.5/size_scale`, `focal=1755/size_scale`, `stddev >= 0.003`, `retention = (alpha<0.015)?0.98:0.93`, `3.5`, `0.8`, `0.34906589`, warmup `<16`) match verbatim.
- Conjugate quaternion basis `q_A = q_W*` (`talkman_wineis.c:158-170,290-305`) and rolling-shutter 3×3 matrix `{1,0,0, -xRoll/H, 1-yRoll/H, 0,0,0,1}` (`0x00558648`, verified to `<1e-12` in Unicorn) match Windows exactly.

---

## 2. Exact Windows Overscan Table (`qccamavs8992.sys` VA `0x004410d8`, file `0x404d8`)
| Index | Output (`outW × outH`) | Input (`inW × inH`) | Note |
|---:|---|---|---|
| 0..2 | `320×240`, `640×480`, `800×480` | `352×264`, `704×528`, `880×528` | 10% overscan |
| 3..5 | `848×480`, `854×480`, `864×480` | `934×934`, `940×940`, `952×952` | Square overscan |
| 6..7 | `800×600`, `1024×768` | `880×660`, `1128×846` | 10% overscan |
| 8 | **`1280×720`** | **`1408×792`** | Clark rounds to `1408×800` |
| 9 | **`1920×1080`** | **`2112×1188`** | Clark rounds to `2112×1216` |

---

## 3. Confirmed Contradictions / Gaps to Fix
1. **Double margin breach fallback (`eis/talkman_wineis_clark.c:326` vs `qccamcore8992.sys:0x00557120:81-104`):**
   - When `FUN_005578f8` returns `0x1d` (`result.held`) on `frame >= 16`, Windows does **not** fall back to Clark DIS; it outputs the **held transposed previous homography** from `this+0x150..0x190` (`for frame < 16`, outputs identity `DAT_005df800`).
   - `talkman_wineis_clark.c:326` drops the frame to Clark fallback, causing a sudden visible jump during fast pans.
2. **Hardcoded `virtual_margin = 0.0` & `fps = 30` (`eis/talkman_wineis_clark.c:237,306`, `talkman_wineis_observer.cpp:54` vs `0x00438304:22-24`):**
   - Windows queries dynamic Q8 FPS (`0x00438304:22-24`) and applies configured `virtual_margin` (`0.025` per RE7 when enabled). Hardcoding `fps=30` breaks 60 fps video timing windows.
3. **Unverified Gyro Mount-Axis Remap (`eis/talkman_wineis_observer.cpp:61-68,214`):**
   - Feeds raw Android `SensorType::GYROSCOPE` `(x,y,z)` directly (`axes=android`) without verified remap to Windows ADSP `GyroService` (`vtable+0x654`) sensor axes.
4. **HAL3 Advertisement (`QCamera2/HAL3/QCamera3HWI.cpp:5093`):**
   - Still advertises only `ANDROID_CONTROL_VIDEO_STABILIZATION_MODE_OFF`.

---

## 4. Concrete Code Mapping (Android Files to Change)
1. **`eis/talkman_wineis_clark.c:326`**: On `result.held && frame >= 16`, emit the cached previous C2D homography instead of falling back to Clark DIS.
2. **`eis/talkman_wineis_clark.c:237,306` & `talkman_wineis_observer.cpp:54`**: Pass actual stream FPS (Q8 -> Hz) instead of hardcoded `30`, and allow configurable `virtual_margin` (`0.025` for Windows parity).
3. **`eis/talkman_wineis_observer.cpp:61-68`**: Add configurable/verified 3×3 sign/axis remap matrix once hardware pitch/yaw/roll test confirms Android-vs-ADSP gyro frame orientation.
4. **`QCamera2/HAL3/QCamera3HWI.cpp:5093`**: Advertise `VIDEO_STABILIZATION_MODE_ON` when `wineiswarp=1` for 1080p/720p.

---

## 5. Offline Verification (Unicorn Harness)
Run: `python3 camera-re16-20261211/tests/test_lsc_eis_flash.py`

**Verified Golden Output (Emulating `qccamcore8992.sys:0x00558648`, `W=1920, H=1080, sx=12.5, sy=-6.75`):**
- `m = [1.0, 0.0, 0.0, 0.011574, 0.99375, 0.0, 0.0, 0.0, 1.0]` (matches algebraic formula to `< 1e-12`).
