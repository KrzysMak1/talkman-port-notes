Task: SPEED UP ARC / FnF / HDR PROCESSING WITHOUT CHANGING THE OUTPUT (master plan item 4.2). Output directory: <out>.

Current times on v19/v21:
- single ARC about 6.6 s;
- FnF about 11–12 s;
- HDR artistic about 33–37 s.
Sources: camera-12l-20261129 smoke/README and all-fixes-v19-20261203. Pipeline: android-19/device/msft/talkman/camera/windows_arc/ (talkman-icarosd, original Icaros code paths, workers) and the app side in lumia-camera-app.

1. Build an offline benchmark harness that runs the same pipeline stages on recorded inputs (existing RAW/DNG from earlier rounds; nothing new from the phone) and reports per-stage times. Use host emulation or ARM32 cross-built micro-benchmarks, and explain how host numbers map to the Snapdragon 808 (2×A57 + 4×A53).
2. Find the hotspots: CPU-only Icaros stages, single-threaded loops, redundant JPEG/bitmap conversions, synchronous I/O, sleeps/polls, waiting on temperature or AE samples, and the HDR artistic path specifically.
3. Optimise. Ranked options: remove waits and redundant conversions, multi-thread on the 6 cores, NEON for hot loops, the Adreno 418 GPU (GLES 3.1 compute) where the result can stay bit-identical.
   - The OUTPUT MUST STAY BYTE-IDENTICAL, or within a stated tolerance where Windows itself is non-deterministic. Prove it with comparison tests on the same inputs.
   - Keep every change behind persist.camera.talkman.arcfast (default off).
   - Fall back to the current path on any error.
4. Stay compatible with temp2 (ARC temperature worker) and the pending patches touching windows_arc.
5. Deliver an expected speed-up table and a phone timing plan (logcat markers per stage; the same scenes for before and after; photos only in DCIM/LumiaCameraTest).
