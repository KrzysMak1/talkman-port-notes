# Current camera deployment — 7 November 2026

Supersedes camera-coordinate-20261106 for AF helper/worker only. Read the older
coordinate continuation for the unchanged GET20 and physical-window mapping.
Current work: work/camera-af-brightness-20261106. Final checkpoint location:
outputs/camera-af-brightness-20261107. Do not overwrite completed checkpoints.

Final helper4003ece4dda192f340bda7aa035f408248155170a6b49a7940503cd838538bf9.
Worker d027347a70bd650c4381aac31a6980fcfefc7c04fff9349e30318b09842c3d71.
Qcore f02935... unchanged, OEM74965... interfacefeb92... HAL4ae892... unchanged.
AF protocol3: request20592B, BF offset344 unchanged, appended histogram4104B
at16488. Reply104B unchanged; reserved is FNV of original196B measured analysis
when flag32 is supplied. Flags2 and32 are mutually exclusive;32 requires BF.
Canonical sources: device/msft/talkman/camera/windows_af. Product build via
work/build-host/run-ubuntu; m libtalkman_windows_af talkman-stock-afd vendorimage.
Do not install the old P/build_af_live_bridge.py's helper: it is old wire ABI.
Its pinned qcore f02935... hooks remain correct and are unchanged.

Actual donor stats module909282cb... AF-port callback at220d1, port+40;
private port at+3c/reserved identity+0. Native AF set23/callback object+5968 is
that actual MCT port. Verify callback dli_fname BEFORE treating opaque ID as a
pointer; software consumers use1234 and must never be dereferenced. The port
callback offset/prefix/module are verified, then original pointer restored on
AF destruction. Unknown callbacks stay native. No new prebuilt patch required.

MCT event ABI: kind+0(1control/2module),identity+4,direction+8(1downstream),
subtype+12,data pointer+20. Module12 is AWB, measured floatR/G/B at data+8.
Module26 is stats: extension+8 points to completed heap stats header.
Header+8 frame,+c mask,20B entries starting+10. BHIST10 entry+d8 type,+dc ptr,
+e0 capacity,+e4 used must both10008. Heap4planes R/B/Gr/Gb capacity4096words
each, actual first256bins perplane at0/4000/8000/c000, bin count+10000=256.
Separate same-frame BF-only mask900 and AE/BHIST698 events were measured live.
Parser19174 happens before frame identity is finalized; no ptrace/GDB needed.

Independent per-port cache8frames, exact BF frame/session, max200ms age.
WB is latest actual session AWB update, max500ms age at histogram receipt,
converted to Q8 responses256G/R,256G/B and frozen with that histogram. This is
NOT a Windows AWB solver or verified exact exposure-applied WB. Stream on/off
and AF destruction clear cache; epoch prevents joining across transitions.
AF thread waits at most20ms for the separate same-frame histogram event.
Only the independent measurement mutex is released during that wait; controller
mutex stays held, preserving AF-object ownership. Observer NEVER takes the AF
controller mutex and invokes native handlers outside all our locks. Independent
registry lifetime avoids event-vs-AF-memset races. AFhelper sources execute no
driver/ION mappings or raw actuator writes; original bounded MCT ACK stays intact.

Original histogram engine is now constructed in isolated AF worker. Flag32
executes original normalization493a2c/WB4ba768/combine4ad930/analysis4ae0dc;
196B result goes into original48b500, then48b9d8 as before. This is explicit
global analysis: both CDF domains use measured whole-frame histogram, not an
invented Windows spatial/BG/face-weighted histogram. Missing inputs retain
explicit original constructor defaults. AE20[300,0,0,0,0]/motion remain defaults.
BF HPF native; CAF/manual/zoom/face and non-full viewport native where guarded.
Do not call this full optical, AEC/AWB or Windows image-processing parity.

Watchdog correction: six-second no-valid-input deadline refreshed on an accepted
original BF call, separate20s whole-search cap. Consecutive invalid_frames is
independent of total frames, so long valid searches neither timeout at6s nor
republish bootstrap config on every settling frame. Real low-light full sweep
did exceed6s and terminate itself with state5, without forced success.
Diagnostic APK only updated12->13 (C1 AF wait22s/overall60s). Its old3.5s limit
incorrectly advanced while original AF was still running. Main APK unchanged.
Test runner filters real AF log PID, excluding isolated fixture's expected errors.
Front is fixed focus: Camera2CheckActivity, not Camera2AFCheckActivity.

Tests: cache1064 assertions; native private IPC61frames +9rejected packets;
independent original PE61replies/60histogram analyses/6344bytes bit-identical;
actual vendor consumer uses PRIVATE fixture worker/socket, validates ACK failure
and missing-statistics recovery, never production socket/HAL. Host concurrency
test includes actual observer and proves delivery with AFmutex held, same-frame
join, epoch reset, unlocked original callbacks and restore before AF memset.
Live5cases plus extended2cases pass, both public APIs/modules, real motor ACKs,
public color/LSC metadata, no photos saved. Image verifier20payloads/fsck0 and
owner NVM hashes match. Boot568229... and system.img4324c... unchanged.

Important: one spontaneous full-phone restart CONFIRMED BY USER during the
first final-counter/shared-lock trial. Oldboot ae1941ec... -> current
f54c5980-81c5-4926-8ead-e3787a544629. No pstore or last-kmsg, no new camera
tombstone, generic bootreason=reboot. Do not assert identified root cause.
Captured private/unplanned-reboot and host continuous-monitor logs. Then removed
actual AF-vs-ISP lock-order hazard (see final independent mutex design above).
Final daemon5677/worker678 remain stable across seven real cases; boot/init had
already automatically started both AF and LSC workers. No deliberate reboot
or boot/kernel/partition change in this work. Monitoring state records distinguish
the planned camera daemon restart on helper install from a phone reboot.

Installer helper-installs.json tracks every pinned update; pair-installation.json
is earlier v3 version, so final helper hash comes from latest after_pair entry.
rollback_pair.py restores PRIOR v2 helper4013... AND worker344b... together,
leaving f029 qcore, coordinate HAL/OEM/interface, calibration/boot/data unchanged.
Rollback is prepared, never run. Vendor remountedRO, root/SELinux settings not
changed. No tests/debuggers left running after checkpoint. User deferred optical
photos until end; don't repeatedly request positioning during offline work.
