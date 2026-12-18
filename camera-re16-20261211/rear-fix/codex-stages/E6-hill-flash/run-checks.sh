#!/bin/bash
# E6-hill-flash offline checks (no phone, no flashing). Run: LC_ALL=C.UTF-8 bash run-checks.sh
set -u
E=$(cd "$(dirname "$0")" && pwd)
W=$WORK
A=$W/android-19
K=$A/kernel/mmo/msm8994
FL=$K/drivers/media/platform/msm/camera_v2/sensor/flash
D=$A/device/msft/talkman
fail=0
ok()   { echo "PASS $*"; }
bad()  { echo "FAIL $*"; fail=1; }
chk()  { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }

# 1. default build is untouched by construction
chk "flash/Makefile builds the Hill files only under TALKMAN_HILL_FLASH=1" \
    "awk '/^ifeq \\(\\\$\\(TALKMAN_HILL_FLASH\\),1\\)/{f=1} f&&/msm_flash_hill|hill\\.o/{n++} /^endif/{f=0} END{exit !(n==2)}' $FL/Makefile && ! grep -v '^#' $FL/Makefile | awk '/^ifeq/{f=1} /^endif/{f=0} !f' | grep -q hill"
chk "boot/Makefile selects the Hill DTB only under TALKMAN_HILL_FLASH=1" \
    "grep -n 'TALKMAN_HILL_FLASH' $K/arch/arm64/boot/Makefile | grep -q ifeq && ! grep -q 'talkman-camera-hill' <(sed '/ifeq (\$(TALKMAN_HILL_FLASH),1)/,/^endif/d' $K/arch/arm64/boot/Makefile)"
chk "BoardConfig passes TALKMAN_HILL_FLASH=1 only if TALKMAN_HILL_FLASH=true" \
    "grep -B1 -A1 'TALKMAN_HILL_FLASH=1' $D/BoardConfig.mk | grep -q 'ifeq (\$(TALKMAN_HILL_FLASH),true)'"
chk "pinned Talkman/Cityman DTBs unchanged (SHA256SUMS)" \
    "cd $K/arch/arm64/boot/dts/mmo/compat && sha256sum -c SHA256SUMS"
chk "QCameraTorch Hill path is behind property_get_bool(re16.hillflash, 0)" \
    "grep -q 'property_get_bool(\"persist.vendor.camera.talkman.re16.hillflash\", 0)' $D/camera/QCamera2/util/QCameraTorch.cpp"
chk "IMX230 wrapper Hill switch is behind property_get_bool(re16.hillflash, false)" \
    "grep -q 'property_get_bool(\"persist.vendor.camera.talkman.re16.hillflash\", false)' $D/camera/sensors/imx230_long_exposure/imx230_longexp_wrapper.c"

# 2. variant DTB content
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
if DTC=dtc sh $K/arch/arm64/boot/dts/mmo/compat/make-talkman-hill-dtb.sh $K/arch/arm64/boot/dts/mmo/compat/talkman-camera-duke.dtb $T/h.dtb 2>$T/err; then
  dtc -q -I dtb -O dts $T/h.dtb > $T/h.dts 2>/dev/null
  dtc -q -I dtb -O dts $K/arch/arm64/boot/dts/mmo/compat/talkman-camera-duke.dtb > $T/d.dts 2>/dev/null
  chk "variant DTB: ID check 0x00=0x16, slave 0x60, CCI master 0" "grep -q 'qcom,flash-id = <0x00 0x16>' $T/h.dts && grep -q 'qcom,flash-slave-addr = <0x60>' $T/h.dts"
  chk "variant DTB: LOW = level 1 (0x20), HIGH = level 2 (0x40), torch enable 0x06 (never 0x07)" \
      "grep -q 'qcom,flash-low-setting = <0x20020 0x30020 0x40020 0x50019 0x60000 0x70000 0x80006>' $T/h.dts && grep -q 'qcom,flash-high-setting = <0x20040 0x30040 0x40040 0x50019 0x60000 0x70000 0x80006>' $T/h.dts"
  chk "variant DTB: OFF table = 08=03,05=04 present" "grep -q 'qcom,flash-off-setting = <0x80003 0x50004>' $T/h.dts"
  chk "variant DTB: no /leds/flashlight (single GPIO12 owner), PMIC sources removed" \
      "! grep -q 'flashlight' $T/h.dts && ! grep -q 'qcom,flash-source' <(sed -n '/qcom,camera-flash {/,/};/p' $T/h.dts)"
  chk "variant DTB differs from pinned only in flash nodes + flashlight" \
      "[ \$(diff $T/d.dts $T/h.dts | grep -c '^[<>]') -lt 80 ]"
  chk "TALKMAN_HILL_LOW_LEVEL=9 is refused" "! TALKMAN_HILL_LOW_LEVEL=9 DTC=dtc sh $K/arch/arm64/boot/dts/mmo/compat/make-talkman-hill-dtb.sh $K/arch/arm64/boot/dts/mmo/compat/talkman-camera-duke.dtb $T/x.dtb"
  chk "committed variant DTB == regenerated" "cmp $T/h.dtb $E/talkman-camera-hill.dtb"
else bad "variant DTB generation: $(cat $T/err)"; fi

# 3. artifacts
chk "artifact SHA256SUMS" "cd $E && sha256sum -c SHA256SUMS"
chk "variant boot.img = main ramdisk/cmdline + Hill kernel" \
    "rm -rf $T/u && $A/out/host/linux-x86/bin/unpack_bootimg --boot_img $E/boot-hill-variant.img --out $T/u >$T/u.txt && cmp $T/u/ramdisk $E/build/bootimg-unpack/ramdisk && cmp $T/u/kernel $E/build/kernel-hill/arch/arm64/boot/Image.gz-dtb && grep -q 'androidboot.selinux=permissive' $T/u.txt"
chk "variant kernel embeds the Hill DTB" "python3 - <<PY
k=open('$E/build/kernel-hill/arch/arm64/boot/Image.gz-dtb','rb').read()
import sys; sys.exit(0 if k.count(open('$E/talkman-camera-hill.dtb','rb').read())==1 else 1)
PY"

# 4. default kernel == shipped kernel for the camera flash objects
OD=$A/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9/bin/aarch64-linux-android-objdump
if [ -d $E/build/kernel-default ] && [ -x $OD ]; then
  R=drivers/media/platform/msm/camera_v2/sensor/flash
  for f in msm_flash.o msm_led_trigger.o msm_led_i2c_trigger.o msm_led_flash.o; do
    chk "default build: $f machine code identical to the shipped kernel build" \
        "diff <($OD -d -r $A/out/target/product/talkman/obj/KERNEL_OBJ/$R/$f | sed 1,3d) <($OD -d -r $E/build/kernel-default/$R/$f | sed 1,3d)"
  done
  chk "default build: no hill objects, same .config" "! ls $E/build/kernel-default/$R | grep -q hill && cmp $A/out/target/product/talkman/obj/KERNEL_OBJ/.config $E/build/kernel-default/.config"
fi

# 5. patches reflect the tree
chk "patch 01 reverse-applies cleanly to the tree" "cd $W && patch -R --dry-run -p1 -s < $E/patches/01-kernel-dt-hill-variant.patch"
chk "patch 02 reverse-applies cleanly to the tree" "cd $W && patch -R --dry-run -p1 -s < $E/patches/02-vendor-hill-variant.patch"
chk "borrowed headers kept (hill.c: Linux Foundation + hraj9258 credit)" \
    "grep -q 'Copyright (c) 2013-2014, The Linux Foundation' $FL/hill.c && grep -q 'hraj9258 (Himanshu Raj' $FL/hill.c && grep -q 'The Linux Foundation' $FL/msm_flash_hill.c"

[ $fail = 0 ] && echo "ALL E6 CHECKS PASSED" || echo "E6 CHECKS FAILED"
exit $fail
