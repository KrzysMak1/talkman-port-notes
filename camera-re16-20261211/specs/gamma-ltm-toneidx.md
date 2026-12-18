# Port Spec: WinCore Tone/Lux Index, LTM (All 6 Banks + HW Regs), Temporal/Base Gamma & Live LA40

**Priority:** P1 (Major visible contrast, shadow/highlight dynamic range & tone consistency in viewfinder & video)  
**Decompiled sources:**
- `decomp/qccamcore8992.sys/`: `0063c9e8_wincore_bg_luma_inner.c`, `0064054c_wincore_aec_lux_index.c`, `00640f64_wincore_aec_lux_index_inner.c`, `00648778_wincore_exp_table_load.c`, `006447f4_wincore_tone_ring_write.c`, `00526014_isp_ltm_config.c`, `005265c0_isp_ltm_strength.c`, `005267f0_isp_ltm_pack.c`, `005259e4_isp_ltm_init_update.c`, `0052c4e0_isp_base_gamma_select.c`, `0052c308_isp_base_gamma_downsample.c`, `0052c5d4_isp_base_gamma_gain.c`, `0048bba8_nips_temporal_gamma.c`, `004b6a30_nips_gamma_iir.c`, `0048f41c_nips_gamma_public.c`, `0048f1b8_nips_contrast_lut_build.c`, `00524ccc_isp_la_config.c`, `00524f58_isp_la_pack.c`, `005326b0_isp_contrast_configurer.c`

---

## 1. Exact Recovered Algorithms

### 1.1 WinCore Tone / Lux Index & Why NIPS Exceeded 394 Rows (`0x0064054c`, `0x00648778`)
- `0x00648778` loads 394 exposure rows (`chromatix+0x7e2e`), stepping by exact **`1.03x` (`log10(1.03) = 0.012837225`)** from `{gain_q8=256, lines=1}` to `{gain_q8=12800 (50x), lines=2116}`.
- From row 260 onward, `lines` is capped at **`2116`** (30 fps in the Chromatix reference sensor mode), so `max_table_prod = 12800 * 2116 = 27,084,800`. NIPS exceeds this whenever FPS < 30 or active `line_time < ref_line_time`.
- **Exact continuous algorithm (`0x0063c9e8` + `0x0064054c`):**
  ```c
  // 1. BG 64x48 -> 16x16 luma (missing pixels filled with 255):
  //    y = (((Gb + Gr) >> 1) * 0x4b2 + R * 0x264 + B * 0xe9) >> 11
  float avg_luma = fmaxf(1.0f, mean_256(y));
  uint8_t def_target = *(uint8_t *)(chromatix + 0xc07c); // NOT hardcoded 50!

  // 2. Normalized exposure product -> continuous exp_idx (extends past row 393):
  double norm_prod = (double)gain_q8 * (double)coarse_lines * (T_line_cur / T_line_ref);
  float exp_idx;
  if (norm_prod <= 27084800.0) {
      exp_idx = lookup_394_row_table(norm_prod);
  } else {
      exp_idx = 393.0f + (float)(log10(norm_prod / 27084800.0) / 0.012837225);
  }

  // 3. 10-slot lag-3 ring (0x006447f4): pick newest slot.frame <= cur_frame - 3
  float lagged_idx = ring_lookup(cur_frame - 3);
  float lux_idx = fmaxf(0.0f, lagged_idx + log10f((float)def_target / avg_luma) / 0.012837225f);
  ```

### 1.2 LTM Full Blending, 6 DMI Banks & HW Registers (`0x00526014`, `0x005265c0`, `0x005267f0`)
```c
// 0x00526014: Blend ALL 5 int32 tuning fields when *(int*)(chroma+0xe49c) != 0
float w = *(float *)(chroma + 0xe4c8); // A/B blend weight
int gts        = (int)(chroma_A.gts        * w + chroma_B.gts        * (1-w) + 0.5f); // +0x04
int gain_start = (int)(chroma_A.gain_start * w + chroma_B.gain_start * (1-w) + 0.5f); // +0x08
int gain_end   = (int)(chroma_A.gain_end   * w + chroma_B.gain_end   * (1-w) + 0.5f); // +0x0c
int dlux_start = (int)(chroma_A.dlux_start * w + chroma_B.dlux_start * (1-w) + 0.5f); // +0x10
int dlux_end   = (int)(chroma_A.dlux_end   * w + chroma_B.dlux_end   * (1-w) + 0.5f); // +0x14

float gain_f = fmaxf(0.0f, (gain_end/256.0f - gain) / (gain_end/256.0f - gain_start/256.0f));
float dlux   = (prev_lux > 0.0f) ? fabsf(lux - prev_lux) : 0.0f;
float lux_f  = (dlux_end - clamp(dlux, dlux_start, dlux_end)) / (float)(dlux_end - dlux_start);
float raw    = (gts * fminf(gain_f, lux_f)) / 256.0f;
if (frames >= 20 && !settled) strength = 0.1f * raw + 0.9f * prev_strength;
else                          strength = raw;
```
- `0x005265c0` packs **6** static/scaled tables from `qccamcore8992.sys` `.rdata`:
  - Scaled by `strength`: **MC** (`VA 0x005dda20`, file `0x1dcc20`, 65 dw) & **SS** (`VA 0x005dd790`, file `0x1dc990`, 65 dw) packed as `(v[i]&0xfff) | (((v[i+1]-v[i])<<12)&0x7fffff)`.
  - Static copied verbatim: **SC** (`VA 0x005dd548`, file `0x1dc748`, 64 dw), **WT** (`VA 0x005dd648`, file `0x1dc848`, 64 dw), **MS** (`VA 0x005dd8d8`, file `0x1dcad8`, 64 dw), and **18-dw spatial mask** (`VA 0x005dd748` or `0x005dd9d8`, files `0x1dc948`/`0x1dcbd8`, selected by `*(shared+0x21104)`).

### 1.3 Temporal Gamma (`0x0048bba8`) & Base Gamma (`0x0052c4e0`, `0x0052c308`)
- `0x0048bba8:36-43`: when `normalized_flag == 0`, computes `f = powf(2.0f, ev)`. **If `*(uint8_t *)(descriptor + 0x0c) == 0 && ev >= 0.0f`, negates `f = -f`**!
- `0x0052c308`: `512 -> 256` (not 64) 2-pass smoothed downsampler (`*4` -> 2 passes of `(x[i-1]+x[i+1])>>1` preserving endpoints `in[0]*4` and `in[511]*4` -> `>>4`).
- `0x0052c4e0`: checks `*(uint8_t *)(chroma + 0x4204)` — if non-zero, runs **gain-triggered** gamma (`0x0052c5d4`) instead of lux thresholds (`chroma+0x4210..+0x4224`).

### 1.4 Live Contrast / LA40 (`0x00524ccc`, `0x00524f58`, `0x0048f1b8`)
```c
// 0x00524ccc (live mode): 256-entry 3A ContrastLUTY -> 64 bins of 4
for (int b = 0; b < 64; b++) {
    uint32_t avg_q10 = 0;
    for (int k = 0; k < 4; k++) {
        int x = b * 4 + k;
        avg_q10 += (x == 0) ? 1024 : ((uint32_t)lut256[x] << 10) / x;
    }
    la_q10[b] = clamp(avg_q10 >> 2, 0x300, 0xff5); // 0.75x .. 3.989x
}
// 0x00524f58: pack 64 entries in VFE40 24-bit split format
for (int i = 0; i < 64; i++) {
    uint32_t y = la_q10[i];
    int32_t d = clamp(((i < 63) ? (int32_t)la_q10[i+1] : 0x400) - (int32_t)y, -2048, 2047);
    packed[i] = ((y & 0xfff) >> 4) | (((d & 0xff0) | (((y & 0xf) | ((d & 0xf) << 4)) << 12)) << 4);
}
```

---

## 2. Confirmed Contradictions in Android
1. **`windows_gamma/windows_tone_index.c:19`**: `dlsym("talkman_windows_aec_tone_sample_v1")` is **not exported** anywhere in `windows_aec/aec_live.c`, so `wingammaauto` and `winltmalgo` silently fall back to Clark's `exp_idx`.
2. **`windows_gamma/original_gamma_engine.h:31,60-65` vs `qccamcore8992.sys:0x0048bba8:36-43`**: `descriptor` is zero-initialized (`descriptor[0x0c] == 0`), causing `0x0048bba8` to negate `powf(2.0f, 0.0f)` to **`-1.0f`** at `adapter+8`.
3. **`windows_gamma/windows_ltm_algo.h:10,19-22` & `windows_ltm_hook.c:145,154,213-229` vs `0x00526014/0x005265c0/0x005267f0`**: Hardcodes 4 of 5 blended tuning fields, only replaces 3 of 6 DMI banks (missing MS/WT/18-dw spatial mask + HW regs), and adds a 250 ms reset that breaks `<4 fps` low-light LTM.
4. **`windows_gamma/windows_base_gamma.h:21-37` vs `0x0052c4e0`**: Hardcodes `118/157/354/394` for both sensors and ignores `chromatix+0x4204` gain-triggered mode (`0x0052c5d4`).
5. **`windows_aec/original_tone_shadow.h:59-64` & `tone_shadow.h:33-53`**: Hardcodes `TONE_TARGET=50`, uses one unnormalized rear 394-row table, and clamps at 393 instead of `1.03x` log extension.

---

## 3. Concrete Code Mapping (Android Files to Change)
1. **`windows_aec/aec_live.c` + `windows_aec/tone_shadow.h`**: Export `talkman_windows_aec_tone_sample_v1`, read `def_target` from Chromatix `+0xc07c`, add `T_line_cur/T_line_ref` normalization + continuous `log10/0.012837225` extension past row 393.
2. **`windows_gamma/original_gamma_engine.h:31`**: Set `e->descriptor[0x0c] = 1` (or match `Run3A`'s exact descriptor flags) so `powf(2.0f, ev)` is not negated at `ev >= 0`.
3. **`windows_gamma/windows_ltm_hook.c` + `windows_ltm_luts.h` + `windows_ltm_algo.h`**: Blend all 5 LTM tuning fields, add MS (`0x1dcad8`), WT (`0x1dc848`), and 18-dw spatial mask (`0x1dc948`/`0x1dcbd8`) DMI banks, remove 250 ms timeout reset.
4. **`windows_gamma/windows_base_gamma.h`**: Read thresholds from `chromatix+0x4210..0x4224` and support `chromatix+0x4204` gain-trigger mode.
5. **New `windows_gamma/windows_la_bridge.c`** (optional P2): Feed `0x0048f1b8` `ContrastLUTY` into VFE40 LA40 using `0x00524f58` packing (fixing Clark LA40's `cmd_len=4` DMI bug).

---

## 4. Offline Verification (Unicorn Harness)
Run: `python3 camera-re16-20261211/tests/test_ltm_gamma_tone.py`

**Verified Golden Outputs:**
- `0x0052c308` (`512->256` sRGB 12-bit ramp): `out[0,1,2,127,254,255] = [0, 54, 95, 745, 1021, 1023]`.
- `0x00524f58` (LA40 24-bit split pack, 64/64 bit-exact): bins `[0,1,31,63]` = `['0xc00030', '0xcc0030', '0xc40047', '0xe2fb44']`.
- Tone index continuous extension: Night 15 fps `(50x, 4232L)` -> `exp_idx = 416.4` (vs clamped `393.0`), `lux_idx(luma=25) = 439.9`.
