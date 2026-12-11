Task: BLACK LEVEL / PEDESTAL / BPC DOMAIN AND THE CPP TNR CHECK (open items in STAN-APARATU-20261129.md). Output directory: <out>.

Hints:
- hraj9258 measured a per-channel black level and decoded the chromatix black-level and CCM offsets: camera-community-refs-20261204/hraj9258_android_device_msft_talkman/camera/sensors/imx230/chromatix/gen-chromatix-c.py, lines ~60–160. [EXTERNAL-ONLY]; their chromatix donor is imx377, ours is Clark.
- 0AEACA05.dcc has an |ISP_HW_QC| block of about 20 KB: ISO points 20/50/100/300/1000 and gains 1/2/4/8 [EXTERNAL-ONLY].
- ET says W10M never enabled CPP temporal denoise (TNR) (CPP_TNR_FIX_OPTIONS.md) [EXTERNAL-ONLY].

1. From OUR Windows data (DCC ISP_HW_QC, Icaros/WinISP, DFC) establish the Windows black level/pedestal values per gain or ISO and the domain where they are applied, and the BPC thresholds.
2. Compare with what Clark applies on v21: chromatix linearization/black level, BPC, and the VFE register values seen in logs or replay.
3. Verify in OUR Windows binaries whether TNR is used. Check whether our v21/v22 CPP path (detail2 winasf/winwnr=2) enables TNR. If Windows never used it, propose disabling it behind a property.
4. Implement the Windows black level/BPC behind persist.camera.talkman.winblack, default off. Use byte replay where possible.
5. Stay compatible with re8 detail2/colour3/gainstats.
6. Deliver offline tests and a phone plan: dark frames at several ISOs (lens covered), shadow colour cast, hot pixels.
