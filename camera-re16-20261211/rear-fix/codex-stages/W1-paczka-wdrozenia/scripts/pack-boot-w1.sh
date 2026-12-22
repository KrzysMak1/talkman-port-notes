#!/bin/bash
# Repacks W1 boot.img using the exact ramdisk, cmdline, and offsets of E7 boot-hill-full.img / main boot.img,
# substituting the W1 kernel (E7 hill + F9 OIS standby + N6b CCI SOF ACK + E6 DTB).
set -euo pipefail
P=$WORK
A=$P/android-19
E7=$P/camera-re16-20261211/rear-fix/codex-stages/E7-full-flash
W1=$P/camera-re16-20261211/rear-fix/codex-stages/W1-paczka-wdrozenia
H=$A/out/host/linux-x86/bin
U=$W1/build/bootimg-unpack
UE7=$W1/build/bootimg-unpack-e7

rm -rf "$U" "$UE7"
$H/unpack_bootimg --boot_img "$A/out/target/product/talkman/boot.img" --out "$U" > "$W1/build/bootimg-unpack-main.txt"
$H/unpack_bootimg --boot_img "$E7/boot-hill-full.img" --out "$UE7" > "$W1/build/bootimg-unpack-e7.txt"

# Verify E7 boot-hill-full.img ramdisk and cmdline match main boot.img byte for byte
cmp "$U/ramdisk" "$UE7/ramdisk" && echo "ramdisk(E7) == ramdisk(main)"
CMD=$(sed -n 's/^command line args: //p' "$W1/build/bootimg-unpack-e7.txt")
CMD_MAIN=$(sed -n 's/^command line args: //p' "$W1/build/bootimg-unpack-main.txt")
[ "$CMD" = "$CMD_MAIN" ] && echo "cmdline(E7) == cmdline(main)"

pack() {
  $H/mkbootimg --kernel "$1" --ramdisk "$UE7/ramdisk" --cmdline "$CMD" \
    --base 0x0 --pagesize 4096 --kernel_offset 0x8000 \
    --ramdisk_offset 0x2000000 --tags_offset 0x1e00000 \
    --os_version 12.0.0 --os_patch_level 2025-03 --header_version 0 -o "$2"
}

# Control check: repacking E7 kernel must reproduce E7 boot-hill-full.img byte for byte
pack "$UE7/kernel" "$W1/build/boot-e7-control.img"
cmp "$W1/build/boot-e7-control.img" "$E7/boot-hill-full.img" && echo "control repack == E7 boot-hill-full.img"

# Pack W1 boot.img
pack "$W1/build/kernel-hill/arch/arm64/boot/Image.gz-dtb" "$W1/deploy/new/boot.img"
sha256sum "$W1/deploy/new/boot.img" | tee "$W1/build/boot-w1.sha256"
stat -c '%s %n' "$W1/deploy/new/boot.img" "$E7/boot-hill-full.img"
