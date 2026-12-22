#!/bin/bash
# Called by package.sh inside the build lock. Reproduce the full W7 partition before substituting the kernel.
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../../../.."
W7=$D/../W7-latki-pending
B=$HOME/Lumia950/kopie/W7-phone-backup-20261220
O=$D/build
H=$PWD/android-19/out/host/linux-x86/bin
A=$D/deploy/boot
V=$D/deploy/vendor
W12=$D/../W12-czas-zdjecia/deploy
src=android-19/out/target/product/talkman/vendor
mkdir -p "$V/new/vendor/bin" "$A/new" "$O"/{w7,l1}
sha(){ sha256sum "$1"|cut -d' ' -f1; }
[[ $(sha "$B/boot.img") == <SHA> ]]
base=$W7/deploy/new/boot.img
[[ $(sha "$base") == a220160750919b5009c07f6a56d34953e201fabe5c6b94702387908973747eea ]]
(cd "$W7/deploy/new"; grep '  boot.img$' ../new.sha256 | sha256sum -c -)
full(){ cat "$1"; tail -c +$(($(stat -c%s "$1")+1)) "$2"; }
full "$base" "$B/boot.img" >"$O/w7-partition.img"
[[ $(sha "$O/w7-partition.img") == "$(cat "$B/w7-boot.sha256")" && $(stat -c%s "$O/w7-partition.img") == 35651584 ]]
[[ $(sha "$O/w7-partition.img") == 9481162fec88b1938f1183c35f136b1965558b67221803d9b59335fe9ddf7982 ]]
"$H/unpack_bootimg" --boot_img "$base" --out "$O/w7" >"$O/w7.txt"
cmp "$O/w7/kernel" "$W7/build/kernel-hill/arch/arm64/boot/Image.gz-dtb"
for f in .config Module.symvers include/config/kernel.release arch/arm64/boot/talkman-camera-hill.dtb; do
 cmp "$W7/build/kernel-hill/$f" "$O/kernel-hill/$f"
done
pack(){
 "$H/mkbootimg" --kernel "$1" --ramdisk "$O/w7/ramdisk" --cmdline "$(sed -n 's/^command line args: //p' "$O/w7.txt")"  --base 0x0 --pagesize 4096 --kernel_offset 0x8000 --ramdisk_offset 0x2000000 --tags_offset 0x1e00000  --os_version 12.0.0 --os_patch_level 2025-03 --header_version 0 -o "$2"
}
pack "$O/w7/kernel" "$O/control.img"
cmp "$base" "$O/control.img"
pack "$O/kernel-hill/arch/arm64/boot/Image.gz-dtb" "$A/new/boot.img"
"$H/unpack_bootimg" --boot_img "$A/new/boot.img" --out "$O/l1" >"$O/l1.txt"
cmp "$O/l1/kernel" "$O/kernel-hill/arch/arm64/boot/Image.gz-dtb"
cmp "$O/l1/ramdisk" "$O/w7/ramdisk"
diff -u <(sed '/^kernel_size:/d' "$O/w7.txt") <(sed '/^kernel_size:/d' "$O/l1.txt")
[[ $(stat -c%s "$A/new/boot.img") == "$(stat -c%s "$base")" ]]
full "$A/new/boot.img" "$O/w7-partition.img" >"$O/l1-partition.img"
for name in w7 l1; do sha "$O/$name-partition.img" >"$A/$name-partition.sha256"; done
(cd "$A/new"; sha256sum boot.img >../new.sha256)
cp "$src/ueventd.rc" "$V/new/vendor/"
cp "$src/bin/talkman-hill-setup.sh" "$V/new/vendor/bin/"
cmp "$V/new/vendor/ueventd.rc" android-19/device/msft/talkman/rootdir/etc/ueventd.talkman.rc
cmp "$V/new/vendor/bin/talkman-hill-setup.sh" android-19/device/msft/talkman/camera/sensors/hill_flash/talkman-hill-setup.sh
echo "$(sha "$D/orig/ueventd.rc")  vendor/ueventd.rc" >"$V/base.sha256"
grep '  vendor/bin/talkman-hill-setup.sh$' "$D/../W1-paczka-wdrozenia/deploy/new.sha256" >>"$V/base.sha256"
awk '{print $2}' "$V/base.sha256" >"$V/files.txt"
(cd "$V/new"; sha256sum vendor/ueventd.rc vendor/bin/talkman-hill-setup.sh >../new.sha256)
(cd "$W12/new"; sha256sum -c ../new.sha256)
grep '  vendor/' "$W12/new.sha256" >"$D/deploy/prereq.sha256"
grep '  vendor/etc/init/talkman-hill-flash.rc$' "$D/../W1-paczka-wdrozenia/deploy/new.sha256" >>"$D/deploy/prereq.sha256"
cat "$A/new.sha256" "$V/new.sha256" "$A/"*-partition.sha256
(cd "$D"; find deploy -type d -name phone-backup -prune -o -type f ! -name .transfer.lock -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
