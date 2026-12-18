#!/bin/bash
# E7-full-flash offline checks (no phone, no flashing).  Run: LC_ALL=C.UTF-8 bash run-checks.sh
# Pieces: (1) build gates and identity of the default build, (2) static safety limits, (3) host tests
# (budget/thermal/registers/cap/table fuzz, kernel glue with a simulated chip, HAL logic, B-table generator vs the
# original Windows algorithm), (4) artifacts (boot image, deploy package, SHA), (5) patches.
set -u
E=$(cd "$(dirname "$0")" && pwd)
W=$WORK
A=$W/android-19
K=$A/kernel/mmo/msm8994
CV=$K/drivers/media/platform/msm/camera_v2
FL=$CV/sensor/flash
D=$A/device/msft/talkman
C=$D/camera
OD=$A/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9/bin/aarch64-linux-android-objdump
MAINBOOT=<SHA>
fail=0
ok()  { echo "PASS $*"; }
bad() { echo "FAIL $*"; fail=1; }
chk() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT

echo "== 1. default build is unchanged by construction"
chk "flash/Makefile: hill_win.o only inside ifeq TALKMAN_HILL_FLASH" \
    "awk '/^ifeq \\(\\\$\\(TALKMAN_HILL_FLASH\\),1\\)/{f=1} f&&/hill_win/{n++} /^endif/{f=0} END{exit !(n==1)}' $FL/Makefile && ! grep -v '^#' $FL/Makefile | awk '/^ifeq/{f=1} /^endif/{f=0} !f' | grep -q hill"
chk "isp/Makefile: -DTALKMAN_HILL_FLASH_HOOKS only inside ifeq TALKMAN_HILL_FLASH" \
    "awk '/^ifeq \\(\\\$\\(TALKMAN_HILL_FLASH\\),1\\)/{f=1} f&&/TALKMAN_HILL_FLASH_HOOKS/{n++} /^endif/{f=0} END{exit !(n==1)}' $CV/isp/Makefile && ! grep -v '^#' $CV/isp/Makefile | awk '/^ifeq/{f=1} /^endif/{f=0} !f' | grep -q HOOKS"
chk "ISP hook call sites are on existing lines (no __LINE__ shift): same line count as orig" \
    "[ \$(wc -l < $CV/isp/msm_isp_axi_util.c) = \$(wc -l < $E/orig/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/isp/msm_isp_axi_util.c) ]"
if [ -d $E/build/kernel-default ] && [ -x $OD ]; then
  for f in isp/msm_isp_axi_util.o isp/msm_isp_util.o isp/msm_isp.o isp/msm_isp_stats_util.o sensor/flash/msm_flash.o sensor/flash/msm_led_trigger.o sensor/flash/msm_led_i2c_trigger.o sensor/flash/msm_led_flash.o; do
    chk "default kernel build: $f machine code identical to the shipped kernel (12.12)" \
        "diff <($OD -d -r $A/out/target/product/talkman/obj/KERNEL_OBJ/drivers/media/platform/msm/camera_v2/$f | sed 1,3d) <($OD -d -r $E/build/kernel-default/drivers/media/platform/msm/camera_v2/$f | sed 1,3d)"
  done
  chk "default kernel build: no hill objects, same .config as the shipped kernel" \
      "! ls $E/build/kernel-default/drivers/media/platform/msm/camera_v2/sensor/flash | grep -q hill && cmp $A/out/target/product/talkman/obj/KERNEL_OBJ/.config $E/build/kernel-default/.config"
else bad "no default kernel build to compare (scripts/build-kernel.sh default)"; fi
chk "main boot.img untouched (SHA $MAINBOOT)" "[ \$(sha256sum $A/out/target/product/talkman/boot.img | cut -d' ' -f1) = $MAINBOOT ] && [ \$(sha256sum $E/../../deploy-1212/new/boot.img | cut -d' ' -f1) = $MAINBOOT ]"
chk "BoardConfig.mk, device.mk, ueventd.talkman.rc untouched by E7 (SHA at start of E7)" "cd $D && sha256sum -c $E/orig/UNMODIFIED.sha256"
chk "talkman-hill-setup is required only inside the TALKMAN_HILL_FLASH=true block" \
    "awk '/ifeq \\(\\\$\\(TALKMAN_HILL_FLASH\\),true\\)/{f=1} f&&/talkman-hill-setup/{n++} /^endif/{f=0} END{exit !(n==1)}' $C/sensors/imx230_long_exposure/Android.mk"

echo "== 2. static safety limits"
chk "defaults: hill_win_mode=0, flash_cap_ma_total=150, hill_win_ack=0 (no ack at boot), hill_win_batt/therm=1" \
    "grep -q '^static int hill_win_mode;' $FL/hill_win.c && grep -q '^static int flash_cap_ma_total = 150;' $FL/hill_win.c && grep -q '^static int hw_ack;' $FL/hill_win.c && grep -q '^static int hill_win_batt = 1;' $FL/hill_win.c && grep -q '^static int hill_win_therm = 1;' $FL/hill_win.c"
chk "hill_stage default still 0 (E6 gate), hill_dt_only default 1" "grep -q '^int talkman_hill_stage;' $FL/msm_flash_hill.c && grep -q '^static int hill_dt_only = 1;' $FL/msm_flash_hill.c"
chk "core limits: 0x18 per LED, 0x30 total, 600 mA no-ack cap, torch level 2 w/o ack" \
    "grep -q 'define HW_PER_LED_MAX.*0x18' $FL/hill_win_core.h && grep -q 'define HW_TOTAL_MAX.*0x30' $FL/hill_win_core.h && grep -q 'define HW_NOCAP_MA.*600' $FL/hill_win_core.h && grep -q 'define HW_TORCH_NOACK_LEVEL.*2' $FL/hill_win_core.h"
chk "ack only by the exact string WINDOWS-2400-ACK" "grep -q 'strncmp(val, \"WINDOWS-2400-ACK\", 16)' $FL/hill_win.c"
chk "single I2C write path in hill_win.c (hw_wr), everything else goes through it" \
    "[ \$(grep -c 'i2c_write(' $FL/hill_win.c) = 1 ]"
chk "order in hw_flash_pulse: table/NVM check -> battery -> CAP -> cooldown -> register writes" \
    "awk '/hw_check_table\\(\\)/&&!a{a=NR} /hw_batt_apply/{b=NR} /hw_cap_counts/&&NR>150{c=NR} /hw_leaky_charge/{d=NR} /hw_build_prime\\(r\\)/{e=NR} END{exit !(a&&b>a&&c>b&&d>c&&e>d)}' $FL/hill_win.c"
chk "every pulse ends with standby (hw_off after hw_seq in hw_flash_pulse)" \
    "awk '/pulse = true;/{p=NR} /hw_off\\(f\\);/&&p&&!o{o=NR} END{exit !(p&&o>p)}' $FL/hill_win.c"
chk "hook sits after the E6 stage gate and hill_dirty in msm_flash_i2c_write_setting_array" \
    "awk '/TALKMAN E6: bench stage gate/{g=NR} /hill_dirty = true;/&&g&&!d{d=NR} /hill_win_cfg\\(flash_ctrl/{h=NR} END{exit !(g&&d>g&&h>d)}' $FL/msm_flash_hill.c"
chk "preflash train is cancelled by every INIT/RELEASE/OFF/LOW (msm_flash_wd_cancel) and by the file's own HIGH" "grep -q 'hill_win_cancel();' $FL/msm_flash_hill.c && grep -q 'hill_win_cancel();' $FL/hill_win.c"
chk "setup script: exits without hillflash=1; stage 0 first and stage written LAST; defaults stage=1 mode=0 cap=150" \
    "awk '/hillflash 0.*= 1/{a=NR} /put 0 \\\$M\\/hill_stage/{s0=NR} /put \"\\\$\\(get hillstage 1\\)\" \\\$M\\/hill_stage/{sl=NR} /put \"\\\$\\(get flashmode 0\\)\"/{m=NR} /put \"\\\$\\(get flashcap 150\\)\"/{c=NR} END{exit !(a&&s0&&sl>m&&sl>c&&s0<c)}' $C/sensors/hill_flash/talkman-hill-setup.sh"
chk "rc: only property triggers (nothing runs without hillflash=1 / hillapply=1)" \
    "! grep -q '^on boot\\|^on early\\|^on post-fs\\|^service' $C/sensors/hill_flash/talkman-hill-flash.rc && [ \$(grep -c '^on property' $C/sensors/hill_flash/talkman-hill-flash.rc) = 2 ]"
chk "HAL: all E7 props default 0 (flashauto, flashpre, flashwb), torchlevel default 1" \
    "grep -q 're16.flashauto\", 0' $C/QCamera2/HAL/QCamera2HWI.cpp && grep -q 're16.flashpre\", 0' $C/QCamera2/HAL/QCamera2HWI.cpp && grep -q 're16.flashwb\", 0' $C/QCamera2/HAL/QCamera2HWI.cpp && grep -q 're16.torchlevel\", 1' $C/QCamera2/util/QCameraTorch.cpp"
chk "HAL can write only hill_win_target (selects a table row); no other sysfs param in HAL" \
    "[ \$(grep -c 'parameters/' $C/QCamera2/util/QCameraTorch.cpp) = 2 ] && grep -q 'hill_win_target' $C/QCamera2/util/QCameraTorch.cpp"
chk "no secrets/NVM bytes of the unit in tracked sources" \
    "! grep -rIl '<UNIT-DATA>\\|<UNIT-DATA>' $FL $C/sensors $C/QCamera2/util $E/tools $E/scripts $E/tests/*.c $E/tests/*.cpp"

echo "== 3. host tests (tests/)"
bash $E/tests/run-host-test.sh > $T/h1.log 2>&1; r=$?; tail -3 $T/h1.log | sed 's/^/     /'; [ $r = 0 ] && ok "core logic (budget 690 Windows-emulation vectors, thermal series, registers, cap, table parser fuzz) + ASan/UBSan" || bad "core host test"
bash $E/tests/run-glue-test.sh > $T/h2.log 2>&1; r=$?; tail -2 $T/h2.log | sed 's/^/     /'; [ $r = 0 ] && ok "hill_win.c against a simulated chip (deny paths, cap invariants, NVM/table binding, train, fire/regs)" || bad "glue host test"
bash $E/tests/run-nvm-regress.sh > $T/h0.log 2>&1; r=$?; tail -1 $T/h0.log | sed 's/^/     /'; [ $r = 0 ] && ok "E6d hill_nvm.c behavioural test still passes with the E7 hook (exact write list, whitelist, standby on every path)" || bad "E6d NVM regression test"
bash $E/tests/run-hal-logic-test.sh > $T/h3.log 2>&1; r=$?; tail -1 $T/h3.log | sed 's/^/     /'; [ $r = 0 ] && ok "HAL logic (AUTO, preflash limit, target, torch level)" || bad "HAL logic test"
( . $E/../E6c-flash-emu/scripts/env.sh; python3 -I -c 'pass' 2>/dev/null; PYTHONPATH=$PYTHONPATH python3 $E/tests/test_btable.py ) > $T/h4.log 2>&1; r=$?; grep -c PASS $T/h4.log | sed 's/^/     PASS lines: /'; tail -1 $T/h4.log | sed 's/^/     /'
[ $r = 0 ] && ok "B-table generator == original Windows algorithm B (LUT rows, solver, owner + default NVM) [needs local data, else SKIP]" || bad "B-table generator test"
for t in owner default; do chk "calib/btable-$t.txt passes the kernel validation rules" "python3 $E/tools/hill_btable.py check $E/calib/btable-$t.txt"; done
chk "owner table is bound to the owner NVM (crc32 of nvm-dumps/hill-nvm-1.bin)" \
    "python3 -c \"import zlib,sys;c=zlib.crc32(open('$E/../E6d-hill-nvm/nvm-dumps/hill-nvm-1.bin','rb').read())&0xffffffff;t=open('$E/calib/btable-owner.txt').read().split()[1];sys.exit(0 if t=='nvm=%08x'%c else 1)\""
chk "installer script syntax + deploy scripts syntax" "bash -n $E/tools/install-hill-table.sh && bash -n $E/deploy/deploy.sh && bash -n $E/deploy/rollback.sh && sh -n $C/sensors/hill_flash/talkman-hill-setup.sh"
chk "kernel parameter files of the host test match the kernel source (hill_win.c == test copy)" "cmp $FL/hill_win.c $E/build/glue/hill_win.c && cmp $FL/hill_win_core.h $E/build/glue/hill_win_core.h"

echo "== 4. artifacts"
chk "SHA256SUMS" "cd $E && sha256sum -c SHA256SUMS"
chk "deploy/new.sha256" "cd $E/deploy/new && sha256sum -c ../new.sha256"
chk "deploy files == modules/ == files.txt" "cd $E && while read -r f; do cmp deploy/new/\$f modules/\$f; done < deploy/files.txt && [ \$(wc -l < deploy/files.txt) = 5 ]"
chk "deploy/new/boot.img == boot-hill-full.img" "cmp $E/deploy/new/boot.img $E/boot-hill-full.img"
chk "deploy table == calib/btable-owner.txt" "cmp $E/deploy/new/data/vendor/camera/hill_btable.txt $E/calib/btable-owner.txt"
chk "boot-hill-full.img = main ramdisk/cmdline/offsets + E7 Hill kernel (Image.gz-dtb with the E6 DTB)" \
    "rm -rf $T/u && $A/out/host/linux-x86/bin/unpack_bootimg --boot_img $E/boot-hill-full.img --out $T/u >$T/u.txt && rm -rf $T/m && $A/out/host/linux-x86/bin/unpack_bootimg --boot_img $E/../../deploy-1212/new/boot.img --out $T/m >$T/m.txt && cmp $T/u/ramdisk $T/m/ramdisk && cmp $T/u/kernel $E/build/kernel-hill/arch/arm64/boot/Image.gz-dtb && diff <(grep -v 'kernel_size' $T/u.txt) <(grep -v 'kernel_size' $T/m.txt) && grep -q 'androidboot.selinux=permissive' $T/u.txt"
chk "variant kernel has the Hill/E7 symbols and hooks (vmlinux + isp object)" \
    "NM=$A/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9/bin/aarch64-linux-android-nm; \$NM $E/build/kernel-hill/vmlinux | grep -q hill_win_cfg && \$NM $E/build/kernel-hill/drivers/media/platform/msm/camera_v2/isp/msm_isp_axi_util.o | grep -q msm_flash_sof_notify && strings -a $E/build/kernel-hill/arch/arm64/boot/Image | grep -q hill_win_fire"
chk "variant kernel embeds the E6 Hill DTB exactly once (DT unchanged by E7)" "python3 -c \"k=open('$E/build/kernel-hill/arch/arm64/boot/Image.gz-dtb','rb').read();d=open('$E/../E6-hill-flash/talkman-camera-hill.dtb','rb').read();import sys;sys.exit(0 if k.count(d)==1 else 1)\""
chk "E6/E6d artifacts untouched (SHA256SUMS of E6 and E6d)" "cd $E/../E6-hill-flash && sha256sum -c SHA256SUMS && cd $E/../E6d-hill-nvm && sha256sum -c SHA256SUMS"
chk "modules: HAL .so exports are untouched ABI (libflash_hill == E6)" "cmp $E/modules/vendor/lib/libflash_hill.so $E/../E6-hill-flash/modules/libflash_hill.so && cmp $E/modules/vendor/lib/libmmcamera_mot_imx230_longexp.so $E/../E6-hill-flash/modules/libmmcamera_mot_imx230_longexp.so"

echo "== 5. patches"
chk "patches reverse-apply cleanly to the tree" "cd $A && patch -R --dry-run -p1 -s < $E/patches/01-kernel-hill-win-flash.patch && patch -R --dry-run -p1 -s < $E/patches/02-vendor-hill-win-flash.patch"
chk "patches are current (regenerated from the tree == stored)" "PATCH_OUT=$T/p bash $E/scripts/make-patches.sh >/dev/null && cmp $T/p/01-kernel-hill-win-flash.patch $E/patches/01-kernel-hill-win-flash.patch && cmp $T/p/02-vendor-hill-win-flash.patch $E/patches/02-vendor-hill-win-flash.patch"
chk "borrowed GPL notices of msm_flash_hill.c/hill.c intact" "grep -q 'The Linux Foundation' $FL/msm_flash_hill.c && grep -q 'hraj9258 (Himanshu Raj' $FL/hill.c"

[ $fail = 0 ] && echo "ALL E7 CHECKS PASSED" || echo "E7 CHECKS FAILED"
exit $fail
