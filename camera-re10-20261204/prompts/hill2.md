Task: HILL FLASH, SECOND PASS — ADOPT THE GPL-2.0 KERNEL DRIVER WITH ATTRIBUTION. Output directory: <out>.

OWNER DECISION (4.12.2026): Codex MAY copy and adapt GPL-2.0 kernel code for the Hill flash, with full attribution. Keep authorship in file headers and add an entry to a credits file in the kernel tree, in the style of the upstream commits. The owner later extended this to all community code: the port is for personal use only.

Sources (local, read-only, GPL-2.0 Linux kernel code):
- camera-community-refs-20261204/hraj9258-kernel-talkman-cam-clean/bb9466cbe5d.patch: hraj9258 (Himanshu Raj), Hill over CCI with an off timeout and a heat budget, written for the Lumia 950 TALKMAN (torch.dtsi, msm_flash.c/h, hill.c, msm_flash_sync.h, msm_camsensor_sdk.h).
- camera-community-refs-20261204/giannoccarol-kernel-hill/{a44648b956e,b3338725837,9332bd6100d,3efa8fbada4}.patch: giannoccarol's version of the same driver, the part-ID check before any I2C flash write, the cityman DT, and the credits.
- For context only, not for this task: other talkman camera kernel commits in hraj9258-kernel-talkman-cam-clean/ (csid RDI, CAMIF geometry and black level, actuator ABI, ISP event bitmask).
- The libflash_hill.c userspace library from hraj9258 (camera-community-refs-20261204/hraj9258_android_device_msft_talkman/camera/sensors/imx230/flash_lib_hill.c) MAY be adopted with attribution (owner decision: personal use). Compare it with our first-pass library and keep the better one, verifying offsets against OUR Clark binary.

Inputs from the first pass: camera-re10-20261204/hill/ (README, patches) and camera-re9-20261204/flash2/HILL.md (register map verified in OUR qccamflash8992.sys).

Steps:
1. Compare the first-pass kernel patch with hraj9258/giannoccarol hill.c and msm_flash changes: correctness, ID check, watchdog/heat budget, OFF on error/close/suspend, GPIO 12 ownership, torch path.
2. Produce the best combined kernel+DT patch for OUR talkman kernel (android-19/kernel/mmo/msm8994), adopting the GPL-2.0 code where it is better. Verify every register value against OUR Windows driver evidence and mark any difference.
3. The variant stays off unless enabled. State the exact DT/property switch.
4. Check that our own libflash_hill (first pass) matches the kernel ABI the adopted driver expects.
5. Run offline tests: aarch64 compile of the changed kernel objects (like earlier rounds) and the existing unit tests. Run patch --dry-run --fuzz=0 against v21, and together with pdaf2/pdafall/temp2 kernel patches, which touch other camera_v2 files.
6. In the README, list the attribution and an updated safety-first phone plan.
- Quality bar from common.txt applies: as if public. The ID check must cover both the 0x60 and the 0x50 address, with a clean fallback when there is no Hill IC. Do not hard-code levels measured on one unit if our Windows driver derives them.
- UPDATE 5.12: the first pass (camera-re10-20261204/hill) is COMPLETE and verified: all tests pass and the patches dry-run on v21. Its vendor patch conflicts with pdafall/modes in imx230_longexp_wrapper.c/Android.mk. Claude resolved this in android-19-port/v22-integracja/hill-02-wrapper-mk-po-stosie.patch (read that README). Build on the first pass: compare it with the GPL-2.0 community driver, improve it where the community code is better, and deliver hill2 patches as deltas ON TOP OF hill/01 and hill/02 (and the integration rebase), with tests.
