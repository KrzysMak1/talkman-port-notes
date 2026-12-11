Task: PDAF IN EVERY SENSOR MODE, AS WINDOWS DOES. Output directory: <out>.

Facts (camera-re9-20261204/pdaf2/README.md, lines 21–36, and evidence/dcc-and-clark-tables.txt):
- Our local 0AEACA05.dcc writes 3121=01 and 3123=01 in block 0000. ALL 18 mode tables ff00–ff11 write 3123=01, including the photo modes 5344×3008 and 4992×3744 and the binned 2672×1504 and 2496×1872.
- Our re5 lab path writes 3123=1 only in Clark mode 2 (video), and 3123=0 in the other six tables. Rear photos (mode 0) therefore never have PDAF lines.
- External, unverified: W10M programs CSI CID1 DT 0x12 and CID2 DT 0x36 with cfg 0x22. Clark writes cfg (decode<<4)|3, i.e. 0x23 (ET reports CSI_RECEIVER_REGISTER_SPEC.md and REAR_SENSOR_CSI_PROGRAMMING.md).

Goal: match Windows. Bottom embedded/PDAF lines enabled in every rear mode (3121/3123 like the DCC), the PDAF flag and stream for each mode, correct CSID/RDI config, and the observer decoding phase from photo and preview modes, not only video.
- Property-gated: new property persist.camera.talkman.pdafall, code default off.
- Keep a safe fallback to contrast AF.
- Stay compatible with pdaf2 (diag patches), gainstats and the re5 lab path, which all touch imx230_long_exposure/imx230_longexp_wrapper.c. Apply-test your patch on top of them in both orders.
- Assess the risk to CSI/CAMIF (the existing 0xa28 errors), bandwidth and IOMMU per mode.
- If the CSID cfg 0x22 vs 0x23 difference matters, deliver it as a separate kernel patch.
- Phone A/B plan per mode: photo 4:3, photo 16:9, preview, video. Markers to check: PDAF_DIVERT used>0, RDI CID pkts>0, no new CAMIF/IOMMU errors.
