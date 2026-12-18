# Port Spec: LSC Lux-Priority Strength, AWB Arguments/Modes, Hill 3-Channel Flash & DNG Encoder

**Priority:** P1 (Fixes AWB `exposure`/`controls` bugs, LSC 19 pp low-light vignetting error, Hill flash calibration, and DNG per-shot neutral/black-level)  
**Decompiled sources:**
- `decomp/qccamcore8992.sys/`: `004d5420_lsc_per_frame.c`, `004d697c_lsc_cct_select.c`, `004d6f88_lsc_strength_interp.c`, `00458f10_lsc_caller.c`, `004d579c_lsc_post_pass.c`, `00497048_nips_awb_ctor.c`, `004977b8_nips_awb_frame.c`, `00496768_nips_awb_set_mode.c`, `004b9570_nips_awb_core_solver.c`, `005393f8_isp_flash_packet.c`
- `decomp/qccamflash8992.sys/`: `00409a00_hill_init.c`, `00409c8c_hill_program_flash.c`, `00406b1c_hill_thermal_budget.c`, `0040756c_hill_validate_params.c`, `00409f44_hill_nvm_read.c`, `00408878_hill_nvm_parse.c`, `004089f4_hill_nvm_expand.c`, `004087dc_hill_reg6_bits.c`, `00408450_hill_reg7_pulse.c`
- `decomp/Icaros.dll/`: `100e2384_icaros_dng_neutral.c`, `100e259c_icaros_dng_blacklevel.c`, `100e294c_icaros_dng_noiseprofile.c`, `1019d1a8_icaros_dng_set_cdcc_nvm.c`

---

## 1. Exact Recovered Algorithms & Contradictions

### 1.1 AWB `exposure[2]` & `controls[0..1]` Bugs (`0x004977b8`, `0x004b9570`)
- **Contradiction AWB-1 (`windows_awb/original_awb_engine.h:64-65` vs `qccamcore8992.sys:0x004977b8:130-139`):**
  - Android passes `exposure[2] = {0, (uint32_t)effective}` as `param_4`.
  - `0x004977b8` **NEVER reads `param_4[1]`**! It reads `param_4[0]` as a **centi-scaled F-number** (`* 0.01f`, fallback `**(uint16_t**)(adapter+0x364)*0.01f`, default `2.2f`) and passes it to `0x004b9570` (`param_1`). Thus `effective` is dead and Lumia 950's f/1.9 (`190`) aperture is replaced by fallback.
- **Contradiction AWB-2 (`windows_awb/windows_awb_bridge.c:231` vs `0x004977b8:71-103,140,191-201`):**
  - `controls[0]` (`*param_5`): `bVar20 = (*param_5 == 0)`. Hardcoding `.preview_control = 1` sets `bVar20 = false`, enabling the flash-spectrum branch (`0x004977b8:140`), passing `0` as arg 4 to `0x004b9570`, and skipping `*(adapter+0xc8) = *(adapter+0xb8)`.
  - `controls[1]` (`*(int*)(param_5+4)`): `0` or `5` activates frame-skipping (`min_skip=2, max_skip=20` after `run_count >= 8`).
  - Mode `5` is unmapped in `windows_awb_bridge.c:96`; `0x004977b8:129` passes face ROIs via `0x00499478(adapter, settings[+0xb8], settings[+0xb4])`, which our standalone AWB worker omits.

### 1.2 LSC Lux-Priority Strength Chain (`0x004d5420:163-255`, `0x00458f10`, `0x004d6f88`)
```c
// Priority chain in qccamcore8992.sys:0x004d5420 (t = *(core+0xf4))
float strength = 0.70f;
if (lux >= 0.0f && t->lux_cnt && t->lux_keys && t->lux_vals) {
    uint16_t k = (uint16_t)min(65535u, (uint32_t)(lux + 0.5f));
    strength = lsc_strength_interp(k, t->lux_cnt, t->lux_vals, t->lux_keys) * 0.01f;
} else if (gain_q8 >= 0 && t->gain_cnt && t->gain_keys && t->gain_vals) {
    uint16_t k = (uint16_t)min(65535u, (uint32_t)gain_q8);
    strength = lsc_strength_interp(k, t->gain_cnt, t->gain_vals, t->gain_keys) * 0.01f;
} else if (lux >= 0.0f) {
    // Fallback lux table: {0, 100, 500} -> {50%, 60%, 70%}
    strength = lsc_strength_interp((uint16_t)min(65535u, (uint32_t)(lux + 0.5f)), 3, {50,60,70}, {0,100,500}) * 0.01f;
} else if (gain_q8 >= 0) {
    // Fallback gain table: {512 (2x), 2048 (8x)} -> {70%, 50%}
    strength = lsc_strength_interp((uint16_t)min(65535u, (uint32_t)gain_q8), 2, {70,50}, {512,2048}) * 0.01f;
}
```
- **Contradiction (`windows_lsc/full_wb_worker.c:26`, `native_lsc_worker.c:196`):** Hardcoding `lux = -1.0f` completely bypasses Priority 1 (DCC `0006/03` lux table: rear `0..1000 -> 40..75%`, front `65..85%`) and Priority 3, causing up to **19+ percentage-point vignetting strength error** in low-light low-gain scenes (e.g., tripod shots: `70%` instead of `51%`). Passing `arg4=0, arg5=0, arg7=0` also disables illuminant-score map hysteresis (`0x004d697c`) and `0x004d579c` post-pass.
- `0x00458f10:97-115`: Windows obtains real `lux` from NIPS global scene lux (`0x0049f978`) and optional RGBC sensor (`0x004d7068`).

### 1.3 Hill 3-Channel Flash (`qccamflash8992.sys` + `qccamcore:0x005393f8`)
- **ISP 16B packet (`0x005393f8:299-312`):** `{u32 FlashState, i8 FlashPower (0..100), u32 PulseUs (-1=default), u8 HighPower, u8 AssistLight, u8 PreFlashIndex}`.
- **Validator (`0x0040756c`):** rejects `power > 100`; modes 1/2 clamp `pulse_us` to `[1000, 80000]` (`-1 -> 80000`), mode 3 to `[1000, 40000]` (`-1` rejected); post-adjusts `type==1 -> +4000 us`, `type==2 && pulse>40000 -> -1000 us`.
- **Programming (`0x00409c8c`):** `reg2..4 = LED1..3`; `reg5 = {0:0x19, 1:0xd9, 2:0x99}`; `I_total = (led1+led2+led3)*50 mA` sets `reg6` bits `[2:1]` (`<=1750:0, <=1900:2, <=2050:4, >2050:6 | 0x004087dc()`); `reg7 = 0x00408450(pulse_us/1000)`; `reg8 = (cfg[0x1b]==0 ? 0xe0 : 0) | 7`.
- **Thermal budget (`0x00406b1c`):** 64-bit heatload in 100 ns ticks (`cost_ms*10000`), 1:1 linear decay; if `heatload > budget + 800 ms`, locks cooldown (`+1600 ms` penalty).
- **NVM (`0x00409f44`, `0x004089f4`):** 4×16 B I2C pages (`0x10..0x4f`, 7 ms delay each) expanded to 1608 B (`0x648`) calibration struct.

### 1.4 DNG Encoder (`Icaros.dll:100e2384/100e259c/100e294c` vs `windows_arc/talkman_icaros_dng.c`)
- **Contradiction (`windows_arc/talkman_icaros_dng.c:87,91-99`):** Hardcodes `BlackLevel = 64` and `AsShotNeutral = {7619/10000, 1, 5192/10000}` with static single-unit matrices (`QCamera2/HAL3/talkman_dng_profile.h`). In Windows, `Icaros.dll` (`100e2384`/`100e259c`/`100e294c`/`1019d1a8`) populates per-shot `AsShotNeutral` (`0xc628`) from live AWB gains, dynamic `Lin.BlackLevel` (`0xc61a`) from `0x0044a4fc`, per-unit `Calibration1/2` from CDCC+NVM, and `NoiseProfile` from `0x00449cdc`.

---

## 2. DCC Sources
- **LSC `0006/03`:** rear `0AEACA05.dcc` file `0x2a522` (9701 B, 8 grids 20×15 + lux/gain tables); front `0A214000.dcc` file `0x01480` (35679 B, 7 grids 41×31).
- **AWB `0006/04`:** rear file `0x2cb07` (1479 B); front file `0x09fdf` (1479 B).
- **Flash DFC:** `06002000.dfc` (`0x4ee`), `FE000700.dfc` (`0x1b5`).

---

## 3. Concrete Code Mapping (Android Files to Change)
1. **`windows_awb/original_awb_engine.h:64-65` & `windows_awb_bridge.c:231`**:
   - Pass `{190, 0}` (centi-F-number `1.90` rear, or front F-number) in `param_4[0]` instead of `{0, effective}`.
   - Verify & align `controls[0]` (`0` for normal preview, `1` for flash) and `controls[1]` (non-zero to disable unintended frame-skipping); forward face ROIs to `0x00499478`.
2. **`windows_lsc/full_wb_worker.c:26` & `native_lsc_worker.c:196`**:
   - Pass real NIPS global scene lux (already computed in `windows_af/original_scene_lux.h` / `AWB+0xAE20`) instead of `-1.0f`.
3. **`windows_arc/talkman_icaros_dng.c:87-99`**:
   - Compute per-shot `AsShotNeutral` from live AWB gains `(1/R_gain, 1.0, 1/B_gain)` and dynamic `BlackLevel` from `linear_isp_bridge` (`0x0044a4fc`).
4. **Hill Flash (`hill2` branch)**: Match `0x0040756c` pulse validation (`+4000/-1000 us`), `0x00406b1c` thermal budget (`800/1600 ms`), and `0x004089f4` 64 B -> 1608 B NVM decode.

---

## 4. Offline Verification (Unicorn Harness)
Run: `python3 camera-re16-20261211/tests/test_lsc_eis_flash.py`

**Verified Golden Outputs:**
- `0x004d6f88` LSC fallback lux `{0,100,500}->{50,60,70}%`: `lux=10 -> 51%` vs gain-fallback `70%` (**+19 pp error** from `lux=-1.0f`).
- `0x0040756c` Hill flash validator:
  - `(type=0, mode=1, power=50, pulse=-1)` -> `ret=1, pulse=80000`
  - `(type=1, mode=2, power=100, pulse=50000)` -> `ret=1, pulse=54000`
  - `(type=2, mode=2, power=80, pulse=60000)` -> `ret=1, pulse=59000`
  - `(type=1, mode=3, power=100, pulse=50000)` -> `ret=1, pulse=44000`
  - `(type=1, mode=3, power=50, pulse=-1)` -> `ret=0` (rejected)
