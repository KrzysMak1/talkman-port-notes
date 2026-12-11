# CURRENT LIVE: single-AF regions and public metadata, 6 November 2026

Supersedes central-only scope and hashes below. Original NIPS single AF now
accepts one ordinary/touch rectangle in native CAMIF coordinates for a known
unzoomed viewport. The bridge sends the requested rectangle, not the donor's
expanded BF window. Windows calculates its own14x14 default/spot geometry;
real fresh matching configuration/pixel counts are required after every change.
Changing/resetting ROI releases a lock; repeated identical controls preserve it.
Face/multiple ROI, CAF/manual/zoom/unknown viewport remain native.

Canonical af_live_bridge.c matches tested development source. Six independent
original-PE geometries (center, left/right/top/bottom/edge) match the actual
vendor consumer + resident original worker. All simulated-lens cases complete
at physical1114. roi-native-consumer.log and exact ROM-built
roi-ROM-native-consumer.log. Previous ACK/recovery/SOF watchdog tests also pass
(roi-baseline-consumer.log). Software fixtures do not prove optical quality.

original-af-roi-live-validation.json:5 on-phone sessions PASS, real sensor BF
and real motor ACKs. Camera1 left->right->default gives three AF outcomes;
Camera2 tests four regions and holds the actual outcome15 extra YUV frames.
Failed focus is reported as failure. original-af-roi-regression.json:7 more
PASS: central/repeat/manual-auto, frontCamera1, rearCamera2AF, both public
Camera2 color/LSC calibration previews. No saved photographs or controlled
optical comparison.

Public native HAL fix: publish RGB tone curves only with2..512 points (native
buffer capacity). Valid-but-empty provider curves previously made Android
TonemapCurve/getKeys throw "red size must be at least4". No replacement curve
is invented. Both cameras now enumerate complete live result keys (61 rear,
60 front), retaining real color and17x13 LSC maps. This is metadata validity,
not Windows tone processing.

UNRESOLVED Camera2 coordinates: RAW_DIMENSION GET returns0x0, leaving the legacy
mapper uninitialized. Public active width5344 differs from native AF4992.
OEM get_pointer_of for MAX_DIMENSION48/RAW_DIMENSION49 matches compiled offsets
b10f4/b10fc. A bounded post-SOF GET retry also returned zero and was rolled back
in binary AND source before installing the separate tone-metadata fix.
Trial source/log/report are retained, NOT deployed. Public crop.roimap tags
are unavailable in these sessions. Do not claim exact Camera2 tap/zoom mapping.

Live helper SHA4013b9c84433a7ece7240d81f3c091420c448b5ae4579b2b2b1b5614a6b0efb3.
Live HAL SHA08222ce9ff8e617a1b31a1e81bca25b6f9324a573fbd1cbfa64d8190e0e28982.
Qcore f02935..., worker344b185..., PID22967 UID1006, feature1 unchanged.
Boot05fb5a0b-52bf-4105-93da-4866e8a0010e unchanged; daemon19131 after deliberate
userspace service restarts. No spontaneous daemon/phone reboot this continuation,
no debugger (TracerPid0), no image flash/kernel change on phone. Required boot
SHA568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe unchanged.
Only diagnostic APK updated toversion10 without data removal; main APK unchanged.
Init autostart remains untested after reboot.

rollback_original_af_roi.py restores preceding central Windows AF helper and
preceding HAL, preserving worker/calibration/boot/user data. Not executed.

Actuator CRT/link layout differs between live and image. Independent
actuator-provider-equivalence.json proves4896 profile bytes identical and both
real exported functions return that data; other CRT code is not claimed equal.
Existing live provider preserved. The earlier camera-original-af-live checkpoint
was completed and94 files checksummed; its partial save stopped at this mismatch.

New vendor.img built and actual image verified (18 payloads, read-only fsck0).
Actual system.img property/default checked unchanged. Neither image flashed.
Auxiliary AE20/histogram/motion still constructor defaults; BF HPF native.
Full Windows AE/AWB, CAF, spatial image tuning, RAW dynamic calibration and
optical comparison remain incomplete. No100% Windows parity claimed.
Latest checkpoint: outputs/camera-original-af-roi-20261106.

