Task: SPEED, SECOND PASS — THE REAL HOTSPOTS (master plan item 4.2). Output directory: <out>.

The first pass (camera-re11-20261205/speed, README) only removed 20 ms polling, a gain of about 0.1%. Its own findings name the real costs:
- App side, after the daemon reply: ARC_APPLIED +1.1 s and HDR_APPLIED +6.0 s. Causes in LumiaWindowsArc.java: inJustDecodeBounds, a single-threaded NV12 UV swap, NV21→JPEG, a JPEG→Bitmap→scale→JPEG round trip when sizes differ, and copyExif through a temporary file.
- HDR artistic runs two full separate workers (Natural + Artistic). Each maps the PE/CRT, loads DCC/NVM/FE9D and re-sends the RAW triple to Icaros: about 14 s each.
- Worker startup costs (PE mapping, CRT, calibration loading) are paid on every shot.

Goal: cut wall-clock time substantially, behind persist.camera.talkman.arcfast=2 (keep 1 = the first pass, 0 = old).
1. App side:
   - remove redundant decode/encode passes;
   - multi-threaded or NEON UV swap;
   - a direct YUV→JPEG path with the hardware encoder where the output stays identical, or within a stated tolerance where it cannot;
   - in-memory EXIF instead of the temporary file;
   - skip the JPEG→Bitmap→JPEG round trip when the size already matches.
   Do NOT change the image the user gets beyond what you prove.
2. Daemon/worker:
   - a persistent, pre-warmed worker or a zygote-style fork after PE/CRT/calibration load, with safe re-init per session;
   - run Natural and Artistic HDR from ONE prepare where Icaros supports multiple outputs (prove with Unicorn on our Icaros.dll), or run them in parallel on separate cores when RAM allows;
   - keep the same temperature sample for both outputs (temp2 compatibility).
3. Prove output equality with replay tests on the same inputs: byte-identical for the daemon side; for the app side, byte-identical JPEG or the documented tolerance.
4. Offline per-stage benchmarks and a phone timing plan (the markers from the first pass, the same scenes).
5. Compatible with temp2, the speed first pass and any pending patch touching windows_arc or lumia-camera-app (flash2 Aparat 9657). App versionCode 9658 if you change the app; keep the 163+ unit tests passing.
