Task: PRODUCER OF THE REAL WINDOWS (WinCore) TONE INDEX FOR wingammaauto/winltmalgo. Output directory: <out>.
Owner approved this follow-up on 4.12.2026.

Starting point (read fully first): camera-re8-20261203/toneidx/ (README.md, src/, patches/01-wintoneidx-consumers.patch, tools/replay.py, evidence/replay.json).
- PROVEN there: the index is produced in the WinCore AEC controller, `aec_process_calculate_lux_index` (VA 0x64054C/0x640F64, file 0x22854C/0x228F64). The F32 is stored at qc+0x80E0. Formula: lux = max(0, F32(base) + log10f(F32(defaultTarget)/mean) / 0x1.a4a672p-7f), published = trunc_i32(lux). There is a 10-entry history (writer 0x6447F4, delay +0xBC = 3 frames). The gamma and LTM consumers were byte-matched by Unicorn replay.
- Consumer side is DONE: with persist.camera.talkman.wintoneidx=1, windows_gamma looks for the optional export `talkman_windows_aec_tone_sample_v1` in the already loaded libtalkman_windows_af.so. It validates profile, session, SOF, source frame, generation and time, and otherwise falls back to the Clark proxy.
- MISSING: nothing produces that sample. Our worker (android-19/device/msft/talkman/camera/windows_aec/, original_aec_engine.h, aec_live.c) runs only the original NIPS AEC (0x488524 → 0x4891B0). NIPS does not carry WinCore's exposure-table row (base), its region-weighted luma (mean) or its history.

Goal: implement the producer, with path 1 first and path 2 only as a fallback.
1. PATH 1 (preferred, closest to 1:1): run the original WinCore lux-index computation in the same worker that already runs the original NIPS code. Feed it the real inputs available on Android: BG/BHIST stats, the sensor program, and the gain and integration time actually applied. Determine exactly which WinCore state must be initialised or kept per frame, in particular the exposure-table row matching the applied exposure and the tuned table for profile and mode. Prove the computation with Unicorn replay against the original code. Show whether the shadow state can drift from the exposure applied by NIPS/Clark, and how you keep it synchronised. Publish the sample via `talkman_windows_aec_tone_sample_v1` exactly in the format the re8 consumer validates: profile, session, SOF, source frame, generation, value range, time, with the 10-frame history and the delay of 3.
2. PATH 2 (only if path 1 is impossible, and say why): re-implement the formula with the WinCore exposure table and luma weighting taken from the Windows tuning data. Mark everything that is approximation.

Constraints:
- Keep it behind persist.camera.talkman.wintoneidx (code default off). I will set it ON in v22.
- Stay compatible with the re8 toneidx consumer patch and with re8 gainstats, which also touches windows_aec. Read both and do not conflict with either.
- Use the existing Unicorn harnesses and tools from re8 toneidx and from earlier rounds (camera-re4, re7).
- Tests: host tests for the producer, a replay matrix like re8 (both sensors, levels, history wrap, delay, gain thresholds) and ARM32 compile of changed units. Run `patch --dry-run --fuzz=0` against the current tree and against the tree with the re8 patches applied.
- In the README, give the phone test plan (logcat markers such as indexSource=windows and windowsSourceFrame, scenes, DCIM/LumiaCameraTest) and separate PROVEN from INFERRED.
