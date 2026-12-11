# Original AUTO AWB deployment, 7 November 2026

User wants real front/rear Windows1:1, globally and in the camera application.
Controlled photographs are deferred until the end. No agents used. Work:
work/camera-awb-solver-20261107. Base immutable checkpoint:
outputs/camera-scene-lux-20261107. New target: outputs/camera-awb-solver-20261107.
Do not overwrite previous checkpoints or claim complete optical/calibration parity.

Canonical camera/windows_awb contains original engine/worker/protocol, bridge,
init rc, hash-pinned stats ELF patcher and stdlib ELF reader. README describes
actual ABI/math, guarded scope and remaining limitations. device.mk,
sepolicy/file_contexts, vendor.prop and extract-files.sh package/start the pair.
Front ducati adds a read-only register PROGRAM snapshot; its calculator/eight
register bytes are unchanged. All AF modules, rear sensor, original color/LSC,
qcore/OEM/interface/HAL and boot remain unchanged from the base.

Original full AUTO: ctor497048, grid normalizer493368(void), histogram493a2c,
input4942ac, solver4977b8. Output112 bytes at adapter+8, CCT+24, fullRGB+44/48/52,
limitedsensorRGB+0/4/8, luxfloat+72, responses/weights also preserved in tests.
Original engine451778 defaults sensor gain cap1.0 ->Q8=256; bridge applies full
ISP gains. Previewcontrol1. Missing Windows scene/flash/control inputs are not
invented. Actual owner NVM and original DCC are checked by identity before use.

BG parser ISP44 is248872 bytes, header36, arrays3888u32 R/B/Gr/Gb sums/counts.
Saturation extensionflag at3cc24 mustzero; only normalprefix124452 sent. Original
normalizer descriptor uses separate greens,8-bit domain, sum/count stride1/2.
Each completed MCT stats header contains frame+8/mask+c; BG ptr+a0/size3cc28,
BHIST ptr+dc/size10008, four256-bin planes at0/4000/8000/c000. No opaque driver
or ION reads. Known rear5344x3744/front1296x972 paths verified with real frames.

Native MCT callback14509; init1524d/deinit15219. patch_stats_awb.py accepts
original909282cbcc2b6565859bf10eff7f839f318c0f3b589d05d675976241f7860cc1
or exact patchedae3b79054459c96c5826acd84cb122d0091c8d7dad22d46833746511efb2bdc3.
Two entry redirects and332 bytes of zero RX padding preserve ALL other bytes
except RXsize8B. No new segment, address relocation, GOT/PLT, dependency,
ARM unwind/note or AF event220d1 change. Actual native MCT init/deinit passes12
cycles with private helper. Re-extraction is idempotent; no extra Python deps.

MCT kind2/down0=sensor;11=AEC (floatgain+4,lines+8,seconds+7c,LED+60/useLED+68);
12/up=AWB floatRGB+8/12/16,CCT+20,wb_mode+24 nativeAUTO0. Kind1/down/type5
Q3A/AWB payload root/category words at0/8 are0/1; header+12 is0 for Camera1
live updates and1 for cached/Camera2 controls; op+16=2mode or4lock, value+20.
Both native disassembly/source and public Camera2 stages verify this mapping.
Manual modes, flash and unsupported/stale data retain native outputs.

Asynchronous single math actor owns its sockets outside the registry mutex.
Each port queues only latest copied genuine stats. Session epochs invalidate
in-flight replies on stop/manual/reuse. An isolated SOFTWARE MCT consumer
stops only its PRIVATE original-math worker, verifies native forwarding17us,
stale-epoch rejection and132-byte original reply equivalence after reconnect.
Do not send software test inputs to production sockets. Earlier synchronous
trial caused some existing20ms AF histogram joins to miss; strict unchanged
AF tests pass with async actor. AF helper/worker did not change.

AF and AWB use latest AEC + actual quantized sensor register PROGRAM snapshot,
not proven same-exposure-applied frame or I2C ACK. AWB requires matching lines,
current stream epoch and fresh AEC; it does not assert exact original requested
Q8 gain identity for front. Frame-exact BG/BHIST is proven. A queued frame may
be dropped under load; Windows temporal cadence/control reconstruction remains
incomplete despite bit-identical math for supplied sequences.

Protocol1: request128596, reply132, magic31425757. Original full output112 and
normalized-grid FNV are compared for80 fixtures (rear32/front48),10560bytes.
Both run12 reset/replay cycles with stable allocation counts. Fifteen invalid
requests per sensor are rejected before original math. Front snapshot55 cases
compare actual old/new sensor libraries and all eight register writes.

Deployment happened first in property2 shadow, then property1 apply. Copies of
all original changed files are in private/rollback. New helper revisions are
in helper-installations.json. Do not rerun install_shadow.py on an installed ROM.
Normal reboot was announced and tested; persistent-boot.json has old/new boot
UUID and automatic init services. Current serial<SERIAL> only; always use -s.
No partition flashing/wipe, user image saving or NVM mutation this work.

One pre-deployment diagnostic GDB attempt caused original mm-qcamera-daemon17047
SIGABRT after native EOT_SYNC/AXI start timeout/no SOF; liboemcamera+afe1 aborted.
Phone boot did NOT change. GDB timing causation is unproven. Logs retained in
private/daemon-abort. No debugger used for subsequent real integration tests.
Planned service restarts and one planned Android reboot are separately recorded.
Prior user-reported unplanned reboots remain unresolved; finite stable tests
are not a guarantee of long-term stability.

Known inherited metadata defect: Camera2 AWB_LOCK reportsfalse/state2 during
actual locked gains, on the original baseline too. The WB probe verifies23
stable locked-frame comparisons, not a correct metadata flag. Do not claim
this defect is fixed. Manual presets and flash WB are still native. Full
Windows AEC/applied-frame mapping, CAF/face/zoom paths, original frame controls
and full spatial/tone/noise/sharpen processing remain. New source README and
CURRENT.md describe scope honestly. This checkpoint is a rollback/resumption
artifact, not a twenty-stage substitute for requested implementation.
