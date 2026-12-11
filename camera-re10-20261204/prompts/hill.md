Task: IMPLEMENT THE HILL REAR FLASH DRIVER PATH, AS A SEPARATE-IMAGE PROPOSAL. Output directory: <out>.

Start from camera-re9-20261204/flash2/HILL.md and its evidence/hill-*.txt. They contain the register map verified in OUR qccamflash8992.sys:
- ID 0x16 read at 8-bit 0x60, with 0x50 as the alternative address;
- init 02=C0 03=C0 04=C0 05=19 06=00 07=00 08=06;
- flash program in 02/03/04, with 05=19/D9/99 by mode.
External references (code reuse with attribution is allowed, see Licences in common rules; hill2 will do the full merge with the GPL-2.0 kernel driver):
- section 2.1 of ZRODLA-ZEWNETRZNE-APARAT-20261204.md;
- camera-community-refs-20261204/hraj9258_android_device_msft_talkman/camera/sensors/imx230/flash_lib_hill.c (comments: daemon filter group_id 16, msm_flash FLASH_DRIVER_I2C, struct offsets in libmmcamera2_sensor_modules.so);
- giannoccarol hill-flash README and kernel commits a44648b956e, b3338725837 and 9332bd6100d (listed in camera-community-refs-20261204/kernel-commits-giannoccarol.txt).

Deliver:
1. A kernel+DT patch, separate and clearly named, for msm_flash over CCI master 0:
   - ID check before any write, a hard HIGH watchdog, and OFF on error, close and suspend;
   - GPIO 12 ownership;
   - torch path for INIT/LOW without tables;
   - no change to the current flash when the variant is off.
2. libflash_hill.so written from scratch against the struct offsets that OUR Clark libmmcamera2_sensor_modules.so actually reads. Verify every offset in our binary. Levels follow Windows: preflash/torch low and main high. Derive the levels from our Windows driver/DFC where possible, otherwise state the external values (2/7) as [EXTERNAL-ONLY].
3. Sensor library changes so that flash_name selects hill only when persist.camera.talkman.hillflash=1 (or the build flag you choose; state which).
4. The LED white point and flux ratio for the chromatix and AWB with flash. Use our own Windows data if available; the external Hill gains (1.9231, 1.0, 1.6750) are [EXTERNAL-ONLY].
5. Offline tests: ARM32 compile, a struct-offset test against our binary, a unit test of the register sequences, and an aarch64 kernel object compile like the earlier rounds.
6. A safety-first phone plan: torch first at the lowest level, ID read, register readback, then preflash and main. Abort criteria.
Stay compatible with flash2 patches 01–03.
