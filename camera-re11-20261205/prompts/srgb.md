Task: FULL WINDOWS sRGB COLOUR PATH (winsrgb, master plan item 3.4). Output directory: <out>.

Facts:
- camera-re8-20261203/colour3/README.md: Windows writes WB through CAC BEFORE CCM. The CCM bytes match (9464 B). The live write is not deployed because the v21 interface only passes a plain matrix.
- camera-re10-20261204/frontcol/README.md: the v21 bridge passes Clark a plainSRGBMatrix with separate AWB gains. Windows applies the full matrix composition.
- Code: android-19/device/msft/talkman/camera/windows_color/, windows_lsc/ (linear_isp_bridge.c, full_wb_worker.c), HAL3 / ISP ioctl observers.

Goal: deliver the Windows composition (WB via CAC, then CCM, in Windows order and register format) to the real ISP for rear and front, preview and still, behind persist.camera.talkman.winsrgb (default off).
1. Design the interface extension from our bridge/worker to the ISP write: which Clark module and command, how to keep Clark's own AWB/CCM from overwriting it, and per-frame synchronisation.
2. Prove the register payloads byte-for-byte against the Windows packers with Unicorn replay (re-use the colour3 harness).
3. Make it compatible with colour3 (wincolourdiag), frontcol (winfrontcolour) and the existing winsat/winlscgain paths. Define precedence clearly.
4. Use the universal approach: matrices and illuminant tables come from the phone's own DCC (rear 0AEACA05-type, front 0A214000-type), selected by module ID and revision.
5. Deliver offline tests and a phone A/B plan: ColorChecker under 3 illuminants, ΔE versus the Windows reference photos where available.
