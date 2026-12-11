Latest AF deployment (7 November): ../camera-af-brightness-20261106/CONTINUATION.md.
Checkpoint: outputs/camera-af-brightness-20261107. Original AF now consumes real
same-frame global histogram analysis. Protocol3 endpoints; one earlier unplanned
restart is recorded, final independent-lock version passed seven real sessions.
The coordinate bridge described below is unchanged. Do not use old AF wire sizes.

# CURRENT deployed camera state, 6 November 2026

Supersedes the unresolved-coordinate and untested-init notes in earlier
camera-autofocus/camera-original-af-roi checkpoints.

Root cause of zero RAW_DIMENSION: the kernel camera_v4l2_g_ctrl reserves
G_CTRL+14 for G_SESSION_ID. Frozen Clark MCT also uses private14 for GET parms.
Actual syscall returned rc0/value1, never a sensor response. Native MCT field
IDs/offsets were already correct. Deferred retries cannot solve this collision.

Matched userspace bridge: mm_camera_get_parms sends private GET20. Pinned MCT
liboemcamera changes one byte at0x622a (movs r4,#14 ->#20) only in GET dispatch.
SET14, stream GET19, capability GET7 and the real kernel session-ID control
remain unchanged. Canonical camera/compat/patch_getparm_dispatch.py recognizes
092c3525... original /74965e9b... patched; unknown donors rejected without edits.
extract-files.sh reapplies it idempotently. The native original dispatcher AND
copyback were tested with a recording sink and clearly labeled software data.
Real phone then returns4992x3744 rear and2592x1944 front. No fake measurement.

Mapper: actual centered unbinned Windows readouts use physical origins,
not proportional stretching over the full RAW active array. Recognized rear
4992x3744 ->origin176/0;5344x3008 ->origin0/368. Other/binned readouts keep legacy
scaling, front remains identity in the measured mode. Out-of-window rectangles
are intersected rather than shifted, using64-bit endpoints. Test executable
uses the real mapper:17 cases. LOCAL_UNINSTALLABLE_MODULE=true; absent in image.

Four real public Camera2 regions map exactly to native CAMIF. Left/right original
Windows BF windows equal independent Camera1 requests, before AND after reboot.
Actual public4:3 crop Rect(176,0-5168,3744). The1280x720 preview uses4992x3744
sensor with ISP crop0/468/4992/2808; it correctly remains native AF because
the original AF guard excludes this non-full viewport. Do not claim full video/
zoom/CAF/optical parity from coordinate tests.

Live hashes:
- liboemcamera.so: 74965e9b7864f195b4236138c452b098333ba74793397d0e2a54c889d11bfec8
- libmmcamera_interface.so: feb92f21f28795d00885ab9b2b92d122171bb27158a8b621836c38b4454327ce
- hw/camera.msm8992.so: 4ae8927556906f9fe51c2bf81fd391e25245b769746e41a10d3d26e9f80e7d17
- Windows AF helper4013b9c84433a7ece7240d81f3c091420c448b5ae4579b2b2b1b5614a6b0efb3
- AF worker344b185d5da1315fab1a40c0a0dac4ab23886c2ef813242262c82caddab32129
- Qcore unchangedf02935f2be480fa39fbc05c0ee957246297bcebcce7dc34725e2b1f7630e2ad3

One planned ordinary reboot: old boot05fb5a0b-52bf-4105-93da-4866e8a0010e ->
newae1941ec-0eb6-4127-afec-855386505b61,44.2seconds. Boot partition unchanged SHA
568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe.
Init starts AF worker678, both LSC workers679/680, all camera UID/domain,
without manual launch. init.svc.talkman-stock-af=running, AF property1.
Camera daemon612 remains stable through twelve postboot sessions.
SELinux permissive as before; no policy/enforcement setting changed.
Diagnostic APK version12 only; main APK/data unchanged. No new photographs.

Reports: getparm-alias-live-trial.json, mapped-region-crosscheck*.json,
postboot-regression-validation.json (7cases), postboot-regions-validation.json
(5sessions), planned-reboot-result.json, wide-preview-validation.json,
patch-guard-validation.json, image-validation/verification.json (20payloads).
The native transport test is a recording fixture, NOT a measured sensor test.

Rollback_coordinates.py restores all three preceding userspace libraries as
a matched set, preserving original AF helper/worker, calibration, boot and data.
It has not been run. Both previous checkpoints remain intact. Kernel source and
boot were not changed, vendor mount restored RO, no debugger or temporary test process left.

Original full Windows auxiliary AE/histogram/motion still constructor defaults;
BF HPF native, CAF/manual/zoom/face remain native where guarded. Full AE/AWB,
spatial tuning, tone/NR/sharpening and RAW-only dynamic metadata are incomplete.
Controlled optical photos deferred by user; never claim100% Windows parity.
Care: after reboot the AF worker is init-managed. Old fixture scripts that
toggle windowsaf0 stop that service; do not reuse them assuming a manual worker.

Latest private checkpoint: outputs/camera-coordinate-20261106.

