# RE15 - IMX230 PDAF cell format: Windows binaries vs our decoder (10.12.2026)

Static RE only (no phone). Sources: `qccamrearsensor_primarySMIApp8992.sys` (rear sensor driver, VA = file image base 0x400000),
`LumiaDeviceMFT.dll` (VAs 0x1003xxxx), stock Clark `libmmcamera_mot_imx230.so` (file offsets), existing `.asm` evidence in
`camera-re3-20261130/evidence/`, plus device data from R15 logs and old RAW10 frames. Scripts: `tests/re_pd/` (`run.sh`, output in `run-output.txt`).

## 1. Verdict

**Our decode is CORRECT (matches Windows and stock Clark bit for bit).** Confidence: high (about 95%) for the bit layout, signedness,
units (1/16 px) and invalid sentinel; medium-low for the physical interpretation (a constant positive offset of about +85 is present in
BOTH legacy RAW10 and DCC 12 data, see section 6). The "phase does not follow DAC" symptom is NOT caused by field decoding. No corrected
formula exists to try; the correlation was re-run (section 7) and is unchanged.

## 2. Evidence from the binaries

**Windows producer** `cam_drv_SMIApp_interpret_frame_stats` VA 0x40EC80 (only for type 0x0A + sensor id 0xEACA, checks at 0x40EC9E-0x40ECB0):
- 0x40ECBA: tests global flag at 0x831F54. Flag == 0: loop 0x40ECC2 `ldr r3,[r8],#5 ; str r3,[r7],#4` copies 4 of every 5 source bytes
  (byte 5 of each group is discarded, never inspected) until the 772 B output (buffer 0x83A8F0, alloc `mov r7,#0x304` at 0x412624) is full.
  Flag != 0: 0x40ECD8-0x40ECDC plain `memcpy` of the same length from an 8-bit line.
- The same flag selects line length in bytes: 0x411330 and 0x41540A do `r = w + (w<<2) >> 2` (w*5/4) only when flag == 0. So flag 0 = 10-bit-packed
  PD line (5 B per 4 B cell, legacy RAW10 modes), flag != 0 = byte-per-sample PD line (4 B per cell, DPCM/RAW8 modes such as our DCC 12).
  Both give the SAME 772 B (4 B header + 192 x 4 B) to the consumers. Who sets the flag was not found statically (BSS, no store literal).
- Consequence: Windows itself consumes the 4-byte-per-cell stream we see in DCC 12 with the same decoder as for RAW10. p4 carries no data.

**Windows consumer** `LumiaDeviceMFT.dll` 0x100325E4-0x10032616 (loop over 192 cells, stride 4, 0x300 bytes):
```
ldrb r3,[r1,#8]            ; p0  -> confidence (stored as U32, raw 0..255)
ldrb r2,[sl+r0,#0xa]       ; p2
ldrb r3,[r1,#9]            ; p1
lsls r3,r3,#2 ; orr r2,r3,r2,lsr #6   ; code = (p1<<2) | (p2>>6)   (10 bit)
bfc r3,#0,#9 ; cmp r3,#0x200          ; code in 0x200..0x3FF -> negative: code | 0xFFFFFC00
cmn r3,#0x200 -> store 0              ; sign-extended -512 (code 0x200) is mapped to phase 0 (invalid)
```
p2[5:0], p3 and p4 are never read. Sony call 0x1003D32C / 0x1003D58C; the sentinel is tested again at 0x1003D806 (`cmn r3,#0x200`) before the
defocus is computed (units: raw / 8192, 0x100326C4). Phase goes into Sony unmodified: no offset, no scaling, no bias term anywhere in
0x10032580-0x10032700 or 0x1003D750-0x1003D858 (affine tables are zeroed, per RE3).

**Stock Clark** `imx230_parse_PDAF_stats` (file 0x1A9C): header = byte0 (0x1BC0) and byte1>>6 (0x1BCE); cell k at `base + 5*(k+1)`;
0x1C22 `ldrb [r2,#5]` confidence, 0x1C26/0x1C28 `ldrb [r2,#6]`,`[r2,#7]`, 0x1C2A `lsrs #6`, 0x1C2C `orr ... lsl #2`, **0x1C30 `sbfx r2,r2,#0,#10`**
= signed 10 bit. On Sony failure the cell is set to phase 0xFFFFFE00 (-512), conf 0 (0x1C6C-0x1C7A). Same formula, 5-byte groups because Clark
sees the unrepacked RAW10 plane.

## 3. Decoded layout (per cell, 4 bytes after repack)

| bits | field | note |
|---|---|---|
| p0[7:0] | confidence, unsigned 8 bit, 0 = invalid | max seen 255 |
| p1[7:0] , p2[7:6] | phase = signed 10 bit, `(p1<<2)\|(p2>>6)` | unit 1/16 px (Clark q3a scales by 1/16), range clamped to +-480 |
| p2[5:0] = 0b010101 (0x15) | constant padding | 6 bits |
| p3 = 0x55 | constant padding byte | |
| p4 = 0x55 (RAW10 only) | constant stuffing byte | dropped by Windows |

So a cell is a 3-byte record [conf8 | phase10 | pad6=010101] followed by 0x55 filler to 4 B (and a second 0x55 to 5 B in RAW10). Invalid cell =
`00 80 15 55` (conf 0, phase code 0x200). Header (4 B) = `00 15 55 55` in all data; Clark keeps byte0 and byte1>>6 (both 0 here), our decoder ignores them.

## 4. Fixed bits (0x15 / 0x55): data check
- Binned DCC 12 (R15 grids, 2194 frames, 421,248 cells): p3 == 0x55 in 100%, p2[5:0] == 0x15 in 100%, p2[7:6] takes all four values.
- Legacy RAW10 (342 distinct frames from 19 logs, strictly well-formed ones 13,919 valid cells): p4 == 0x55 in 100%, **also in cells with valid phase/conf**
  (e.g. `30 fb d5 55 55`, `17 13 d5 55 55`). So the "four 10-bit words W = MSB8<<2 | LSB2" idea is ruled out: LSB2 is always `01`, no information.
- Only 18 bits per cell vary (p0, p1, p2[7:6]); any alternative decode has to be a different split of these 18 bits.

## 5. Why the split (conf 8 | phase s10) is right (no live lens needed)
1. `conf == 0` iff `phase code == 0x200` in 421,248 / 421,248 cells (295,780 + 125,468, zero exceptions). p0 and p1[7] are statistically independent
   (MI = 0.00000 bit) so p0 is a separate full 8-bit field; no 9-bit confidence / 11-bit phase straddling p0 LSB.
2. Phase is hard-clamped to |W| <= 480 (0 of 125,468 valid cells beyond; 763 at -480, 213 at +480).
3. Lattice hole: W == 16 (mod 32) NEVER occurs (also -16, 48, ... ; 268 empty (p1,q) combos), with pile-ups at 15 and 17 - same in legacy RAW10 data
   (hole present there too). It is a property of the sensor's sub-pixel estimator and proves the LSB is exactly p2[6] and the field is contiguous with p1.
4. Spatial-coherence scan (independent of lens; `tests/re_pd/smooth.py`): Pearson r of horizontally adjacent cells over all (start,len,signed) fields
   of the 18-bit stream: confidence p0 = 0.30; phase field starting exactly at p1[7] signed = 0.263; starting one bit earlier (11-bit incl. p0 LSB) 0.03;
   one bit later 0.18; all other starts <= 0.07. Optimum = our boundaries.
5. Dispersion falls with confidence (sd(W) = 198 @ conf 1-3, 113 @ 4-15, 77 @ 16-63, 59 @ 64-127, 52 @ 128-199).
6. Per-cell median phase map (`map.py`) is spatially smooth (real scene signal), not noise.

## 6. What the data say about the "positive phase" symptom (not a decode issue)
- High-confidence phases are concentrated at +70..+120 in BOTH formats: DCC 12 conf>=230 median 95 (IQR 77..113, n=1230); legacy RAW10 conf>=230
  median 81 (IQR 52..103, n=1985). Same signed 1/16 px unit, scene and mode independent. Either a constant sensor offset of about +5 px that the
  Windows path also does not remove (no offset in MFT/Sony/NIPS code, section 2), or a similar defocus in all captures. Not resolvable statically.
- Owner's rear OTP (768 B, `camera-feature-restore/rear-nvm-readonly`): nvm[1]=0x1A, nvm[2]=0x08, so the "NVM config data" flag (nvm[2]&0x10, per
  the community Ghidra notes for the sibling SMIApp driver, `NVM config write8` loop at 0x4165xx) is NOT set: no OTP-derived sensor register writes
  (e.g. PD offset/gain) exist for this module. That lead is closed (by analogy to the tertiary driver, not re-verified in the rear loop).
- Response to lens: within short windows (40 frames, DAC dither +-15) the median phase slope is 0.04 +- 0.07 W/DAC (distance run) and -0.14 (motor run);
  expected from NVM slopes is about 0.6..1 W/DAC, i.e. ruled out at that amplitude. Lag scan of the DAC (-10..+10 frames) shows no hidden sync offset
  (best |slope| 0.15). A pooled slope of 0.66 in the distance run is scene drift, not lens response. Whole-run mean phase by DAC bucket is flat in the
  motor run (80.6 @720, 86.3 @740, 87.5 @760, 84.0 @780, 93.5 @900).

## 7. Re-run of correlation with the (unchanged) decode
- `bitfield_scan.py` on grid-motor: best median per-cell r = 0.07 (bits[8:+6..+12] signed, our field), all other fields <= 0.07.
- Confidence-gated (conf >= 32/64/128), frame-mean phase vs DAC: motor r = 0.16/0.15/0.14, distance r = 0.51/0.48/0.50 (scene drift confounded);
  per-cell median r = 0.00/-0.09/0.20 (motor), 0.18/0.15/0.18 (distance). No decode variant (9/10/11-bit, conf-weighted) changes the picture.

## 8. Remaining unknowns / live test
Decode needs no test. The AF problem is physical/config: (a) controlled static sweep (flat textured target, AF off, manual DAC 620..1000 in steps of
20, 30 frames each, `pdafgrid=1`): check that median high-confidence phase crosses 0 and has slope about 0.6..1 W/DAC; the DAC of the zero crossing vs
contrast peak gives the constant offset; (b) same sweep in legacy RAW10 (Res 0) for comparison; (c) PD ROI registers 3150..3156 in binned modes
(RE14 model unverified; valid cells only ~27% of grid). If the offset is real, a per-mode phase bias term in `af_pd_clark_defocus` would be the
fix, to be measured, not guessed.

External (not from the binaries): Sony IMX PDAF docs describe confidence + signed phase difference with 4 fractional bits, which agrees with the above.
