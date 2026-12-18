#!/bin/bash
# Repacks the MAIN boot.img (ramdisk, cmdline, offsets unchanged) around the Hill NVM-dump variant kernel.
# Control: the same procedure with the unchanged kernel reproduces out/.../boot.img byte for byte (E6 RAPORT).
set -euo pipefail
P=$WORK; A=$P/android-19
E=$P/camera-re16-20261211/rear-fix/codex-stages/E7-full-flash
H=$A/out/host/linux-x86/bin; U=$E/build/bootimg-unpack
rm -rf "$U"; $H/unpack_bootimg --boot_img $A/out/target/product/talkman/boot.img --out "$U" > "$E/build/bootimg-unpack.txt"
CMD=$(sed -n 's/^command line args: //p' "$E/build/bootimg-unpack.txt")
pack() { $H/mkbootimg --kernel "$1" --ramdisk $U/ramdisk --cmdline "$CMD" --base 0x0 --pagesize 4096 \
  --kernel_offset 0x8000 --ramdisk_offset 0x2000000 --tags_offset 0x1e00000 --os_version 12.0.0 \
  --os_patch_level 2025-03 --header_version 0 -o "$2"; }
pack $U/kernel $E/build/boot-control.img
cmp $E/build/boot-control.img $A/out/target/product/talkman/boot.img && echo "control repack == main boot.img"
pack $E/build/kernel-hill/arch/arm64/boot/Image.gz-dtb $E/boot-hill-full.img
sha256sum $E/boot-hill-full.img
