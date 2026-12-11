Latest AF deployment (7 November): ../camera-af-brightness-20261106/CONTINUATION.md.
Checkpoint: outputs/camera-af-brightness-20261107. Original AF now consumes real
same-frame global histogram analysis. Protocol3 endpoints; one earlier unplanned
restart is recorded, final independent-lock version passed seven real sessions.
The coordinate bridge described below is unchanged. Do not use old AF wire sizes.

# Newer verified state

Read ../camera-coordinate-20261106/CONTINUATION.md first. Real GET and physical
Camera2 mapping are fixed; original AF/LSC init autostart now passes a planned
ordinary reboot. Older unresolved/init-untested notes below are historical.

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


# Autofocus work, 6 November 2026

## CURRENT LIVE: original Windows single AF, 6 November 2026

This section supersedes the older test-only notes below. The actual original
NIPS single autofocus is NOW ACTIVE globally for rear AF_MODE_AUTO, known
unzoomed central preview viewport, through both Camera1 and standard public
Camera2 preview+YUV sessions. Front remains physically fixed-focus. This is
NOT full Windows parity: auxiliary AE/histogram/motion still use explicit
original constructor defaults; live histogram port is not yet frame-connected;
BF HPF coefficients remain native; CAF, noncentral touch/face, zoom and unknown
viewport paths remain native. YUV-only Camera2 without a preview supplies no
AF viewport and is conservatively native, not falsely treated as full-frame.
Optical comparison photos are deferred at the user's request; do not claim
sharpness/image quality1:1 from AF completion or from offline fixtures.

Phone boot05fb5a0b-52bf-4105-93da-4866e8a0010e unchanged, daemon22959 after
DELIBERATE userspace camera service restarts. No phone reboot or new daemon
crash in this continuation. The ROM-built /vendor/bin/talkman-stock-afd is
running as UID1006, PID22967, via explicit background launch (no reboot).
persist.camera.talkman.windowsaf=1. The init file is installed and packaged,
service talkman-stock-af; boot autostart has NOT been physically tested.
Original boot partition SHA still568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe.
No images flashed; no user photos created, deleted or app photos uninstalled.
Only diagnostic org.lineageos.lumiacameracheck updated toversion7; main camera
APK and org.lineageos.talkmancameraprobe/photos untouched.

Live AND proprietary-source q3a core SHA
f02935f2be480fa39fbc05c0ee957246297bcebcce7dc34725e2b1f7630e2ad3.
Live ROM-built helper SHA
2dd35f001de177e38898b612beef80509002e863debcd817fc639a472282c460.
Live ROM-built worker SHA
344b185d5da1315fab1a40c0a0dac4ab23886c2ef813242262c82caddab32129.
ACK-fixed pre-integration core e81ac4... is preserved in
private/q3a-before-live-trial.so and phone af-live-test/q3a-before-live-trial.so.
`rollback_original_af.py` restores it atomically with feature0 and stops only
verified AF workers; no calibration/boot/userdata changes. Not executed because
current functionality passes. Original0b6606... rollback also remains.

New implementation: af_live_bridge.c, af_geometry.h, build_af_live_bridge.py,
test_af_live_consumer.c, run_af_live_consumer.py, install_production_af.py,
validate_live_original_af.py, verify_original_af_image.py. Canonical files are
in device/msft/talkman/camera/windows_af with Android.mk/init rc. Product modules,
file_contexts camera_exec and system/vendor defaults are added. Build includes
actual new source; Qcore binary is copied into vendor proprietary source.
LIEF leaves original ACK fix in a relocated prologue, adds5 checked helpers
and shifts original text by1000. Never apply old absolute8434 patches blindly
on the integrated binary; canonical ACK tool now recognizes known f02935 hash
as already corrected. Build_af_live_bridge takes the saved pinned e81 core,
not the already integrated input, to avoid double-patching.

Actual native/core details proved this continuation:
- Original full BF pixel count comes from538f58 region_width*region_height;
  virtual GetRegionSize50fe90 reads object+10/+14. Native count per plane is
  one Bayer quarter. Geometry adapts normalized CENTER/SIZE to true sensor ROI,
  uses ISP even-region quantization, and requires ID/grid/ALL plane counts
  before accepting a frame. Example4992x3744: original default .55 window,
  ROI1122/842/2745/2059,14x14, effective196x146=28616pixels,7154 per plane.
- AF config IDs are the requesting SOF (nativectx5984), not independent nonces:
  AF port also schedules frames with them. Preserve native BF-scale mask3;
  disabling scale stalls synchronized AF delivery even though main BF is valid.
  Initial two unsuccessful trials did not move the lens or crash the phone;
  fixed SOF+scale handling yields real inputAccepted1 and successful moves.
- Native af_util_update_focus_status updates outgoing fields, NOT objc/+10.
  Maintain those current/previous caches explicitly. Native status1 focused,
  2 unknown/not-focused,3 scanning; use actual native pack/output paths.
- Actual pinned AF enum:11=CANCEL,12=BESTSHOT,13=ROI,14=no-op. Other downloaded
  headers shift these. Camera2 repeats unchanged scene0/mode2 controls; they
  must NOT cancel NIPS. A current noncentral native ROI disables the guarded
  path; do not override real touch focus with the central window.
- Real motor callback uses exact physical DAC621..1481, not index. Only success
  updates physical feedback; keep native0..999 compatibility index separate.
- Windows single mode may restart after failure when held controls are fed
  repeatedly. Android bridge latches both original state4 success and5 failure
  in phase3 until cancel/new trigger. Never turn failure into success. Phase2
  restores native geometry; six-second SOF watchdog handles missing statistics.

Tests: original-af-live-validation.json has7 PASS: rear single, manual-auto,
repeat, frontCamera1, publicCamera2 AF with standard preview+YUV, rearCamera2
calibration, frontCamera2 calibration. Real original commands and state4 lead
Camera1success=true and publicCamera2 FOCUSED_LOCKED4. All use real sensor BF
and actual hardware acknowledgements. Camera2 lock held15 further YUV frames
without any lens movement: original-af-camera2-lock-validation.json. This tests
API/control behavior, not optical accuracy. An intermediate noisy/low-light
run returned original state5; latch fixed its unintended automatic restart.
The diagnostic reports real focused=false on a failed result, never fakes it.

The additional Camera2AFCheckActivity uses TextureView preview+YUV and captures
no photographs. A YUV-only test lacked an AF viewport and remained native;
that known unsupported case is preserved in camera2-af-routing.log. The original
Camera2CheckActivity was restored, so its usual calibration checks stay intact.

Actual native library/actual original-worker isolated fixture passes: original
14x14 geometry, delayed generation and wrong-pixel rejection, seventeen ACKed
software lens moves, native focus status, failed ACK recovery, six-second SOF
watchdog, and repeated unchanged native controls. No hardware in that fixture.
Current run_af_live_consumer --existing-worker uses the resident production
math worker; test actuator callback is recording-only. Care after reboot:
property0 can stop the init-managed worker; rerun with appropriate lifecycle.

Built system.img and vendor.img successfully (build-original-af-images.log).
image-validation-original-af/verification.json checks17 vendor payloads,
read-only fsck both images, and actual system.img build.prop default1. Original
Windows color/LSC/BLC payload hashes remain unchanged. Image SHAs are in that
report; neither image was flashed. Save completed state in the newest output
checkpoint, retaining the older camera-af-live and camera-af-analysis checkpoints.


## Latest continuation: histogram/AF analysis port

Current phone boot remains05fb5a0b-52bf-4105-93da-4866e8a0010e; camera daemon
is now10646. Live production camera binaries and required boot SHA are unchanged.
No new production payload installed in this continuation. New source is preserved
in device/msft/talkman/camera/windows_af, compiled from that canonical directory,
and tested in isolated temporary processes. No worker/debugger remains running.

IMPORTANT correction to older research notes below: the last argument to
48b500 is NOT49 luma cells. AEC adapter+194/+258 is196bytes:35float histogram
statistics, then validity/integer results. OriginalAF reads +4=p97.07,
+14=p05,+18=mean; face alternatives use+2c/+3c/+40 and+54/+64/+68. Exact
six-percentile order is99.32%,97.07%,90%,80%,50%,5%. `original_ae_analysis.h`
and private protocolv2 now preserve that layout and original constructor
sentinels, instead of treating metadata as floats. Version1 is rejected.
Reset/control-only packets clear Bayer-channel availability so original4b6318
cannot reuse a previous receive buffer despite input.valid=0. This matters:
4b6318 checks channel pointers/counts rather than the top-level validity flag.

Captured16 real ISP44 Bayer histograms from each sensor, four256-bin planes
R,B,Gr,Gb. Producer isp_pipeline44_parser_bhist_stats19174 uses4*4096-element
capacity arrays, actual bin count256 at+10000; output record size10008.
Original493a2c normalizes these via CStatistics into three RGB CDFs (combines
and balances Gr/Gb, reduces to256bins and original count domain). Original
4ad930 projects RGB CDFs with explicit original WB gains4ba768; original
4ae0dc produces the actual AE analysis/result block. The current helper is
explicitly GLOBAL histogram only. Its CDF inputs are the same measured global
CDF, not a claim of complete Windows spatial/face/BG metering. The real full
AEC call also uses4adb28/4adc24 and spatial Bayer grid data; do not omit that
and call it full3A parity. Native8bitcurr_luma is NOT a replacement for this.

`original_histogram_engine.h`, `test_original_histogram.c`,
`verify_original_histogram.py`:64 measured-histogram/WB fixture cases, six
software edge cases and eight invalid-input cases PASS;335088 native ARM
output bytes equal independent execution of the original PE. Six percentile
interpolations and mean also checked with independent float32 scalar math.
Report `original-global-histogram-native-vs-Unicorn.json`. WB fixtures are
explicit; not captured frame-matched AWB. No exposure or motor output.

`run_af_transport_v2.py`:three60frame software-lens scenarios (constructor
defaults, measured-global-histogram analysis, and an explicit bright-analysis
software fixture using the front histogram as rear AF input),14 invalid packets each,
stale BF rejection PASS. Canonical worker compiled and retested. Exact
original48b500+48b9d8 sequence matches all61 IPC replies/6344bytes against
independent original PE execution: `original-AF-analysis-transport-native-vs-Unicorn.json`,
SHA034bd4b20ec1d079f747522e6d29128878de3c2e59cbc393a653872e16357376.
This is not a real optical/focus accuracy test. Front remains fixed-focus.

Acquisition incidents:two camera-daemon crashes occurred during the initial
debugger captures, before ARM/Thumb breakpoint handling was corrected. No
phone reboot occurred. A later read attempt hit ptrace-inaccessible ION
memory and detached without crashing the daemon. The final capture explicitly
forces Thumb and reads parsed heap data at the named producer return, not
ION mappings; both16-frame captures and all later tests retain daemon10646.
`capture_native_histogram.py`, private/histogram-{rear,front}/capture-state.json.
Post-recovery live Camera1 rear AF, manual-auto AF, front preview and both
public Camera2 calibration checks PASS (`native-af-ack-live-validation.json`).

Next actual integration boundary remains live original BF ROI/config generation
acknowledgement and frame-associated AE/BG/motion inputs. Current source is
ready for further integration, not a complete production Windows AF replacement.
Full original AWB/AEC, spatial LSCA/lux, tone/NR/sharpening and RAW-only dynamic
metadata also remain incomplete; do not claim100% Windows parity.

User asks for original Windows autofocus 1:1, with eventual optical tests at the
end. Do not claim parity. No agents, no fastboot boot, no partition flashing,
no user photograph creation/deletion, no app uninstall or main APK replacement.

## Installed and verified now

Only a checked native AF acknowledgement fix is newly installed globally:
`/vendor/lib/libmmcamera2_q3a_core.so` SHA256
`e81ac4f8703566250936e819b2810b4fb015115aaae53b21799f4ea07e221b6f`.
Original SHA was `0b6606ae3841022738ed86bed78db2cd2095092d9694f320b7e784c44890cbc7`.
Rollback original is `private/native-q3a-before-ack.so` and on the phone
`/data/local/tmp/talkman-calibration-20261106/native-af-ack.original`.
Native direct-DAC move acknowledgement previously ignored callback failure.
Two instruction sites now preserve the callback result and gate the DAC update.
Same 24-byte stack/unwind semantics; no ELF relayout, dependencies or offsets
changed. Canonical tool is `device/msft/talkman/camera/windows_af/patch_native_af_ack.py`.
The proprietary source blob is patched too; baseline extraction requires
reapplying this tool afterwards, as described by the canonical README.

Native real-library tests initialize real AF tuning and chromatix providers,
use recording callbacks, and prove six successful DAC positions, failed DAC
position retention, and four unchanged relative success/failure cases.
`native-af-{original,fixed,installed}-consumer-test.log`, `native-af-ack-installation.json`.
Actual live Camera1 rear AF, manual ratio50 -> auto -> AF, front preview, and
rear/front public Camera2 preview/calibration metadata all PASS. No photos saved.
`native-af-ack-live-validation.json`. Camera services deliberately restarted
once to load the library: daemon14783 -> **7511**, not a phone reboot.
Boot ID still **05fb5a0b-52bf-4105-93da-4866e8a0010e**. Required boot partition
SHA reverified **568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe**.
Two canonical LSC init workers remain running; lscdiag/windiag0. Battery100%25.5C.
The temporary AF worker6452 and its owned test socket have been stopped/removed.
No debugger attached (TracerPid0), no AF init service installed.

New vendor.img built successfully. `image-validation/verification.json` verifies
the filesystem and13 camera payloads, including the patched core and unchanged
Windows color/LSC/worker hashes. Image NOT flashed. Previous full calibrated
checkpoint `$PROJECT/archiwum/aparat/wyniki/camera-calibration-live-20261106` remains intact; the newer
AF checkpoint is `$PROJECT/archiwum/aparat/wyniki/camera-af-live-20261106`.

## Original Windows algorithm: real execution, not yet active for applications

Original owner CTuning and full NIPS AF controller execute natively on ARM in
isolated fixture/worker processes. Files `af_oracle.py`, `original_af_engine.h`,
`original_af_worker.c`, `af_protocol.h`, `native_af_abi.h`, `af_lens_command.h`.
`build_original_af.py --worker/--client/--command/--native-consumer/--replay`.
Worker takes an explicit `/data/vendor/camera/talkman-af-test-*` temporary socket,
checks peer UID0/1006 and original owner NVM/DCC hashes, drops to camera UID,
never opens camera/actuator nodes or issues motor commands. NOT installed in init.
Protocol transports original-domain optional inputs explicitly; missing AE/analysis/
motion inputs use labelled original constructor defaults. This is not optical
parity, and NOT enough to claim a complete production port. ROI type mapping is
not established; protocol rejects nonzero roi_type. No global NIPS AF hook yet.

Independent real-input comparison:100 real18x14 BF frames,50400 normalized green
values,204800 output bytes bit-identical native ARM vs Unicorn.
`original-AF-real-input-native-vs-Unicorn.json` is explicitly a subpath replay
with constructor-default auxiliary inputs and no motor outputs.
Full original call sequence48b500 THEN48b9d8, with the requested next grid fed
back into a software sensor fixture:60x96B bit-identical, native vs Unicorn.
`original-AF-full-frame-native-vs-Unicorn.json`, SHA
`98cacfe90b91b37030fd218045b476f99163e1b16923570a90178f575e26c853`.
Synthetic contrast peak1100 yields original chosen1114, status4. This is NOT a
measured optical error or proof of real-world focus accuracy. Isolated IPC
software closed loop60 frames PASS and12 invalid packets rejected; see
`native-af-transport-test.log`. Direct command ABI test6 owner DAC positions,
failure propagation,6 invalid rejects PASS; no hardware callback in those tests.

## Critical original details and corrections

Original qccamcore8992.sys base0x400000; Owner converter482848(IQ6,AF21,NVM,0,0).
AF tuning at converted+1f8,88B; u16+74..82 =621,901,1190,1300,1481.
Adapter48b200, initialize48b310, destroy48b41c. Controller at adapter+4,
statistics at+8, scratch at+c. Real search core4e3fd4. Full per-frame adapter
48b500(adapter,active,input,flash,settings,AE20,controls,AEanalysis), followed by
**48b9d8(adapter,settings)**. Omitting that second call misses dynamic hardware
metering-window feedback. Functions+9c..b0 and+b8..cc expose windows/grids.
The statistics allocator capacity/bootstrap is18x14, NOT a fixed operational
geometry! The full default fixture asks14x14 after its first frame. Follow the
actual returned grid and region count rather than upsampling8x8 or forcing252.
48b9d8 calls4b6454 to resize statistics arrays; old-count inputs are rejected.
The private stats array rows are vertical, columns horizontal, buffer+38,
element-count+4. NativeBF+0 is **config_id**, not validity/mask: exact native
ISP44 producer187c2 copies stats_params+b58 ->BF+0. Generation acknowledgement
must be respected when programming new windows. Native ISP parser expects a
larger5e90B BF record; our bounded3f10B prefix contains only needed sums/FV/counts.

Windows CStatistics490ab4 sizebe8; GetAFInput4943e8. Physical lens+2dc and busy
byte+2e0 become input+44/+48. Never feed -1 or an unacknowledged target.
Input pixels+4, block-count byte+8; four physical native planes map to logical
original slots R0,B4,Gr2,Gb3. No fabricated combined G. Original4b6318 performs
(GrFV64+GbFV64)>>8 and (GrSum32+GbSum32)>>8. Original mode0=single,1=continuous,
2=manual, verified original software experiments; AFSettings+48 appears zoom
in window math, not a proven aspect-ratio field. Viewport settings338..344,
zoom348 are copied by48d610 to AFSettings+38..48. AFSettings+54/64 are optional
motion validity, floats+58..60/+68..70 from CSettings358..374. Need prove
actual live units/axes and mapping; do not invent gravity/posture data.
AE20 is CResults+1930, NOT CStatistics+1930 (out of bounds). Default300,0,0,0,0;
caller4526a8 fills+4 from CResults14, +8u16 from1c, +abyte42, +cu16 from48,
+ebyteb5d, +10 from34. Remaining semantic mapping needs original serializers.
AEanalysis is AEC adapter+194 or+258. Original4891b0 copies AEC core+5e0/+51c.
Original4ae0dc generates140bytes of floats and appends integer results.
4af17c calculates exposure target; it does not generate a49-cell luma grid.
`4e6348` posture consumes AFSettings extra motion scratch, NOT AE20. Carefully
track nested AAPCS stack offsets; earlier hypotheses confused these pointers.

## Exact Android ABI, tested with actual native library

af_process16791 has THREE args(stats*,out*,object*), outputc90B/context12628B.
stats+14 points nativeBF:config_id0,h4,v8,use_maxbytec; sum10,sharp64fd0,
counts2f50; Grsum7f0,GrFV1f90,Grcount3730. Header native channel order R,B,Gr,Gb.
Native current index object+10d4; mode+3d5c; config3c18, grid+ec/+f0.
Current physical=621+floor(860*(999-index)/1000). Original windows movement is
physical DAC; do not substitute a native index or lose range-end precision.
Native af_get_parameters type1=current,2=default,3=status,4=config,5=mode.
AFsetParameters types from actual TBH/trace:6=start,9=mode,17=AE,18=sensor,
21=crop,23=movement callback. Payload union starts+8, not+4. Trace and asm saved.
Original native MCT callback is object+596c, portcookie+5968. Output frame0,
result4,type8=16, move structure+3c, camera_id+c8c. Actual move has current-index
word+c, use_DAC+10, pos[47]+14, delay_us[47]+72, count+d0, totald4. Public headers
do NOT match this variant. `native_af_abi.h` has checked layouts.20ms ->20000us.
`af_lens_command.h` calls the real callback and propagates failure, never marks
an uncompleted movement as complete. Its eventual bridge still needs actual
frame/config generations and native state/lifecycle/ROI mapping.

## Debugging and fixture notes

Host /usr/bin/gdb supportsARM; phone/system/bin/gdbserver exists. Captures are
local loopback50399, bounded scripts auto-detach; **break *af_process**, not
`break af_process` (GDB otherwise skips prologue and argument registers change).
Old basee624e000 applied only to daemon14783; read fresh maps for daemon7511.
GDB8.3 detach reports Remote connection closed to modern host GDB, exit1; the
server says Detaching and TracerPid0; cleanup verified this. No persistent BP.
Temporary debugger grid changes were session-memory-only, released with camera.
`capture_native_af.py --trace` starts a real Camera1 AF request and records
100 frames/input controls, but its grid experiment forces18x14 for ABI work.
No user photographs are captured. The unbuilt af_trace.c is NOT installed.

Native standalone consumer test must preload real `/system/lib/libsensor.so`
via LD_PRELOAD (dlopen RTLD_GLOBAL alone did not resolve Motorola dependency).
LD_LIBRARY_PATH=/vendor/lib:/system/lib. Native AF failure handling requires
real tuning/chromatix initialization (types2,1,3,23); the initial incomplete
fixture had two own-process SIGSEGVs due null fixture tuning/global data. Fixed
fixture now tests complete success/failure branches. Camera daemon and boot ID
did not change from those isolated fixture errors; preserve the logs as test
history, do not diagnose them as spontaneous phone/production camera crashes.
All tests are isolated or use real framework preview without saved images.
