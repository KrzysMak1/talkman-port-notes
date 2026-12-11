Task: QUALITY AND UNIVERSALITY PASS + PROPERTY CATALOGUE (master plan items 8.1 and 8.2). Output directory: <out>.

Scope: all camera code that is in the tree from earlier rounds, plus every pending patch for v22 (re8, re9, re10). This round only REVIEWS and FIXES; it adds no new features.

1. Audit, per area (sensor wrapper / longexp, windows_aec, windows_af/PDAF, windows_gamma/LTM, windows_color/lsc, windows_arc/icarosd, sensor_ack/temperature, HAL3 changes, Aparat app, kernel camera patches):
   - values hard-coded from ONE unit (calibration, DCC-derived numbers, black levels, mode geometry, VT clocks). Known example: camera-re10-20261204/modes/src/.../winmodes.c model_fll() hard-codes DCC window heights and VT clocks;
   - assumptions about module ID/revision, RM variant (RM-1104/1105/1118), DCC file name, flash IC, that are not detected at runtime;
   - missing safe fallback when hardware or data differ; regressions when a property is off;
   - missing provenance/licence/authorship headers; missing offline tests.
   Deliver the audit as a table in README: file, line, problem, severity, fix.
2. Fix everything of severity high/medium:
   - read per-unit data from the phone's own DCC/NVM/OTP (re-use the project DCC decoders);
   - select the DCC by module ID and revision;
   - detect the hardware and fall back cleanly.
   Deliver fixes as SEPARATE follow-up patches per original task (e.g. 10-modes-dcc-params.patch on top of modes/01). Test each in both orders with the patches it touches, and with patch --dry-run --fuzz=0 on v21 + the original patch.
3. Property catalogue (8.2): one document listing EVERY persist.camera.talkman.*, persist.debug.lumia.*, persist.camera.* and debug.* switch used by the camera stack and app. For each: meaning, values, code default, v21 value, planned v22 value, dependencies/conflicts (for example winasf vs detail/sharpeniso; cppreproc=0; the kernel temperature sampler off), required build flag/kernel patch, and the related round/README. Generate it from the sources with a script (tools/), so it can be regenerated.
4. Offline tests for all fixes (tests/offline.sh). The quality bar from common rules applies to your own code too.
