# Deployment: original global AWB lux into AF, 7 November 2026

Work: work/camera-windows-ae-awb-20261107. Immutable checkpoint target:
outputs/camera-scene-lux-20261107. Base: outputs/camera-ae-inputs-20261107.
Do not overwrite prior checkpoints. User wants actual global front/rear1:1;
controlled photographs deferred until end. No agents used; no user positioning
requested. This is global lux arithmetic, NOT a complete AEC/AWB replacement.

Helper1a45dd1a43fe8b2561c1aea8ca3bcee3e434c3eed398f2b3e0daee48fee0fd6a.
Worker5db15b928c970a95ab00b232ad1fbc38801a0e0a9cfb74f044954168bad5599e.
Sensor wrapper9a8993ba... unchanged. Qcoref02935, OEM74965, interfacefeb92 and
HAL4ae892 unchanged. Bootf54c5980-81c5-4926-8ead-e3787a544629 unchanged;
planned service restart leaves daemon17047 and worker17045. No phone reboot.

Canonical additions: camera/windows_af/original_scene_lux.h; modifications to
af_protocol.h, original_af_worker.c, af_live_bridge.c. README/changes updated.
Original AWB4977b8 ->4b9570 ->4ba81c calculates GLOBAL histogram means at
4ba9ac..4baa8e. Those means use each normalized CDF's integer weighted mean
rounded by count/2 before division, then float32 average of the three means.
Original4be27c(out r0, exposure_gain_us r1, debug r2, aperture s0, mean s1)
does aperture^2 * mean / ((exposure_gain_us/1e6)*8), retaining original float
instruction order. Header invokes the original instructions, not a guessed
calibration constant. Original48efa4 rounds lux+0.5f to signed int for AE20+0.
Original AWB adapter+364 LUT/+368 count provides fixed rear190/front240,
times original0.01f. Both owner-calibrated DCCs have one physical aperture.

Protocol4: request20592B unchanged; BFoffset344, histogram16488. Flag64 requires
flags4+32 and BF command2. reserved[0] is nonzero <=INT32_MAX gain-weighted
exposure_us; reserved[1/2] stayzero. Reply112B appends lux_valid/lux_level to
old104B. Reject version3/malformed flags/zero, excessive or unflagged duration.
Install/rollback both helper and worker together; do not run old helper scripts.

Helper uses accepted fresh typed AEC plus fresh version1 sensor snapshot with
same exact requested Q8 gain. Compute effective_us=exposure_us*AGQ8*DGQ8/65536
in uint64, matching original4522ea..452332 fixed-point domain. Frame-exact BF
histogram supplies CDFs. Worker replaces AE20[0] only on successful original
lux calculation. Other AE20 fields and196B brightness analysis stay unchanged.
In unavailable cases and initial reset, constructor lux300 remains explicit.
No continuous background lux cache is claimed. q's AEC log describes the
default input BEFORE worker replacement; ORIGINAL_AF_LUX reports actual result.
Native lux_idx is never reinterpreted as physical lux. Histogram frame is
verified; exposure remains latest AEC/register PROGRAM association, not a proven
I2C ACK or sensor-applied frame. No independent illuminance/optical comparison.

verify_scene_lux.py compares152 native-vs-Unicorn cases for both real owner
NVMs/DCCs:16 recorded histograms per sensor plus3 explicit software edge cases,
four exposure fixtures. Includes original CStatistics histogram normalizer,
unmodified4ba9ac..4baa92 mean/lux block and independent float scalar checks.
472416 bytes match. Test executables never access hardware or production socket.
test_lux_transport + run_transport private worker use measured histogram replay,
explicit BF/lens/WB/exposure SOFTWARE fixtures. verify_transport.py independently
executes original PE histogram/lux/AF, compares61 complete replies/6832bytes,
13bad requests rejected. test_native_consumer uses private socket/fixture MCT
port1234 to test real vendor ACK failure and missing-stats watchdog.

validate_live.py standard5cases plus2extended, no photos saved. Strict repeated
C1 callbacks follow their own ORIGINAL_AF_BEGIN and terminal states; C2 holds
15locked frames. Entries original_global_AWB_lux retain measured live results.
No original focus result is converted into success. Monitor saves bounded full
logcat/kernel and boot/service PID samples; no observed restart != proof of
long-term stability. Previous user-confirmed unplanned reboot and unknown root
cause are documented in the base checkpoints.

Build: work/build-host/run-ubuntu m libtalkman_windows_af talkman-stock-afd
vendorimage. verify_image.py compares22 image/live payloads against base,
fsck, owner NVM and unchanged system image. Known actuator ELF hash difference
is inherited; exact profile bytes were previously verified. Do not overwrite it.
rollback_pair.py restores prior helper3718c79... and workerd027347... together,
retaining current sensor wrapper/NVM/boot. Prepared, not run.

Remaining original Windows work includes full region/chromatic AWB solver,
AEC controller/applied-frame association, target distance/flash/motion inputs,
BF HPF, CAF/face/zoom/binned viewports and full spatial/tone/NR/sharpening path.
Do not claim this update transfers the full automatic exposure or WB calibration.
