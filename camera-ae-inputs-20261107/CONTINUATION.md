# Current deployment: camera-ae-inputs-20261107

Base immutable checkpoint: outputs/camera-af-brightness-20261107. Current work:
work/camera-ae-inputs-20261107. New checkpoint: outputs/camera-ae-inputs-20261107.
Do not overwrite earlier checkpoints. No kernel/boot/userdata changes or reboots.
User wants actual global front/rear Windows parity; controlled photos deferred.

Final AF helper3718c79c0f67ce1d9a2644545f4d92268dac091ddf0ba89e81af3f8a4b8aeeae.
Final sensor wrapper9a8993ba5fda06e7195a720c71e4b16c8f751b3ffbd508ac82df5592c96a4154.
Worker d027347a70bd650c4381aac31a6980fcfefc7c04fff9349e30318b09842c3d71 unchanged.
Protocol3 unchanged. Qcore f02935, OEM74965, interfacefeb92, HAL4ae892 unchanged.
Boot f54c5980-81c5-4926-8ead-e3787a544629; final daemon13584, worker678.
Installation reports distinguish planned camera-service restarts from phone boot.

Canonical production files added/changed: camera/windows_af/original_af_ae.h,
af_live_bridge.c; camera/sensors/imx230_long_exposure/gain_snapshot.h and
imx230_longexp_wrapper.c. README and changes.md describe actual scope.

AE20 exact layout: uint32 lux+0, uint32 exposure_us+4, uint16 analogQ8+8,
byte converged+a, pad+b, int16 distance+c, auxiliary byte+e, pad+f, uint32 flash+10.
Original4526a8..4526e6 transfer,447420 named R.AEC serializer. Original48efa4
sets CResults+1930 from AWB LuxLevelFloat+48, adding0.5 and truncating. First
word is not FPS or native lux_idx. Original AWB/lux solver remains unported.
Disassembly evidence under analysis/. Use actual original math, never invent lux.

Native pinned AF type17+8 settled,+28 float requested gain,+36 float exposure
seconds, available after successful original set. Snapshot freshness200ms.
Sensor export talkman_sensor_gain_snapshot_v1 uses32B versioned struct/mutex.
Unmodified original calculator result paired with analog/digital regs and
line_count at successful fill. Preserve requested Q8 separately:232/256 original
sensor calculations had quantized components whose product differed from request.
Do not undo this into a tolerance or reinterpret total gain as analog gain.
Consumer requires same requested Q8 and fresh timestamp. Some updates safely
carry only exposure/converged if snapshot request is different. Live fields7
proves analog forwarding, fields3 is explicit unavailable analog. This is latest
requested AEC/register-program evidence, not sensor hardware ACK or frame tagging.
Existing color/LSC getter semantics stay unchanged; register writes unchanged.

Critical callback fix: native af_util_update_focus_status at8ad8 always sets
done for status1/2, regardless of third argument. Repeated phase3 publishing let
Camera1 receive an old callback before new ORIGINAL_AF_BEGIN. In phase3 now
clear output, retain native current/previous status, pack without done event.
Terminal state log precedes publication. Strict real Camera1 validator requires
two new starts, two respective original state4/5 decisions and two later results.
Camera2 validates15 subsequent locked preview frames. Never force success.

Tests: build_tests.py builds standalone ARM software consumers only; no device
nodes or production socket. verify_ae_pack.py compares370 typed blocks against
original Windows instructions (117 recorded native AEC messages, explicit gain
software fixtures plus rejection cases). run_transport.py + verify_transport.py
compare61 complete original calls/60hist analyses/6344reply bytes,9bad packets.
test_sensor_snapshot.c loads actual original sensor calculator and candidate
wrapper in an isolated process, compares256calcs and28672register bytes,
checks legacy exports and invalidates unknown pair. Never opens hardware.
test_native_consumer.py uses a private worker/socket and syntheticBF/lens,
tests real vendor library failed ACK and6s missing-stats watchdog.

validate_live.py does5actual preview cases; --extended two; --smoke repeated AF.
No photo saving. It excludes private fixture PID logs from production checks.
First helper-only deployment logs retained in first-deployment/. Final monitor
is private/final-monitor/; earlier private/continuous-monitor/ must not be confused
with the final installation. Reports contain exact IDs, samples and test bounds.

Build via work/build-host/run-ubuntu: m libtalkman_windows_af
libmmcamera_mot_imx230_longexp vendorimage. verify_image.py checks22payloads,
fsck, unchanged system image, owner NVM and original sensor against base image.
Known live-vs-build actuator ELF hash difference is inherited and its exact
profile bytes were previously verified; never overwrite it incidentally.

rollback_pair.py restores base helper4003ece4... and sensor efdb9de4... together,
keeping existing worker v3 and calibration intact. Requires current hashes and
no active camera client. Checkpoint rollback directory is self-contained. Not run.

Full AEC/AWB, AWB-derived lux, distance/aux/flash/motion inputs, BF HPF parity,
CAF/zoom/face/binned viewport and full Windows spatial/tone/NR/sharpening remain
incomplete. No optical parity claim. Previously user-confirmed spontaneous reboot
is documented in the base checkpoint; no root cause proven. No reboot observed
in this bounded validation does not prove long-term stability.
