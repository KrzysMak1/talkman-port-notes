Task: WINDOWS (W10M) SENSOR-MODE AND FRAME-LENGTH POLICY. Output directory: <out>.

External hint, to verify against OUR qccamrearsensor/W10M binaries and 0AEACA05.dcc: section 2.3 of ZRODLA-ZEWNETRZNE-APARAT-20261204.md and camera-community-refs-20261204/ET-dev-ops_Lumia950XL-Camera/reverse-engineering/reports/SENSOR_MODE_SELECTION.md and V054B_MODE_SWITCH_PLAN.md. The claimed W10M policy:
- photo 4:3 uses DCC 3, 4992×3744;
- photo 16:9 uses DCC 2, 5344×3008;
- preview and video use binned DPCM modes with the lowest pixel clock that covers the request (DCC 11/12);
- 1080p30 HQ uses DCC 13 crop; 1080p60 uses DCC 10;
- W10M computes the frame length (0x0340) per mode and frame interval: max(active+86, 234), and 2549 lines for 30 fps in DCC 4.

1. Map our current Clark/longexp mode table (imx230_long_exposure, sensor lib descriptors, windowsgeometry) to the DCC modes.
2. Show which mode each request uses on v21: 4:3 photo, 16:9 photo, preview, 1080p, 4K, 60 fps. Use the v21 smoke logs.
3. List every difference from W10M (resolution, binning, DPCM, frame length, fps), each labelled [OWN-PROVEN] or [EXTERNAL-ONLY].
4. Implement the Windows policy behind persist.camera.talkman.winmodes (default off). Keep the descriptor/ABI safety checks from re5/re8.
5. Stay compatible with pdaf2, gainstats and the new pdafall task (camera-re10-20261204/pdafall, if present when you start). All of these touch the same wrapper, so keep your patch separate and apply-test it in both orders.
6. Offline tests: descriptor ABI and frame-length math.
7. Phone plan: per request, check New Res ID, fps, still resolution, CAMIF errors and image comparison.
