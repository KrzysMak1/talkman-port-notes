#!/bin/bash
# Called by package.sh inside the build lock. Reproduce the full L1 partition before substituting the kernel.
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../../../.."
L1=$D/../L1-lampa-blysk
O=$D/build
H=$PWD/android-19/out/host/linux-x86/bin
A=$D/deploy/boot
V=$D/deploy/vendor
W12=$D/../W12-czas-zdjecia/deploy
src=android-19/out/target/product/talkman/vendor
mkdir -p "$V/new/vendor/bin" "$A/new" "$O"/{l1,l2}
sha(){ sha256sum "$1"|cut -d' ' -f1; }
base=$L1/deploy/boot/new/boot.img
[[ $(sha "$base") == c6fef159b60d1259cd0bf3e3eee20a79957c2be22ac3559b59ee0c7211346d17 ]]
(cd "$L1"; sha256sum -c SHA256SUMS)
full(){ cat "$1"; tail -c +$(($(stat -c%s "$1")+1)) "$2"; }
cp "$L1/build/l1-partition.img" "$O/"
[[ $(sha "$O/l1-partition.img") == 760ca02782312984767830b5874ea46564bd85ae0199775fe53ba9c80228a907 ]]
cmp -n "$(stat -c%s "$base")" "$base" "$O/l1-partition.img"
"$H/unpack_bootimg" --boot_img "$base" --out "$O/l1" >"$O/l1.txt"
cmp "$O/l1/kernel" "$L1/build/kernel-hill/arch/arm64/boot/Image.gz-dtb"
for f in .config Module.symvers include/config/kernel.release arch/arm64/boot/talkman-camera-hill.dtb; do
 cmp "$L1/build/kernel-hill/$f" "$O/kernel-hill/$f"
done
pack(){
 "$H/mkbootimg" --kernel "$1" --ramdisk "$O/l1/ramdisk" --cmdline "$(sed -n 's/^command line args: //p' "$O/l1.txt")"  --base 0x0 --pagesize 4096 --kernel_offset 0x8000 --ramdisk_offset 0x2000000 --tags_offset 0x1e00000  --os_version 12.0.0 --os_patch_level 2025-03 --header_version 0 -o "$2"
}
pack "$O/l1/kernel" "$O/control.img"
cmp "$base" "$O/control.img"
pack "$O/kernel-hill/arch/arm64/boot/Image.gz-dtb" "$A/new/boot.img"
"$H/unpack_bootimg" --boot_img "$A/new/boot.img" --out "$O/l2" >"$O/l2.txt"
cmp "$O/l2/kernel" "$O/kernel-hill/arch/arm64/boot/Image.gz-dtb"
cmp "$O/l2/ramdisk" "$O/l1/ramdisk"
diff -u <(sed '/^kernel_size:/d' "$O/l1.txt") <(sed '/^kernel_size:/d' "$O/l2.txt")
size=$(stat -c%s "$A/new/boot.img")
(( size > 0 && size % 4096 == 0 && size < 35651584 ))
echo "boot.img $size bytes"
full "$A/new/boot.img" "$O/l1-partition.img" >"$O/l2-partition.img"
for name in l1 l2; do sha "$O/$name-partition.img" >"$A/$name-partition.sha256"; done
(cd "$A/new"; sha256sum boot.img >../new.sha256)
hal=vendor/lib/hw/camera.msm8992.so
setup=vendor/bin/talkman-hill-setup.sh
mkdir -p "$V/new/vendor/lib/hw"
(cd "$W12/new"; sha256sum -c ../new.sha256)
grep -F "  $hal" "$W12/new.sha256" >"$V/base.sha256"
grep -F "  $setup" "$L1/deploy/vendor/new.sha256" >>"$V/base.sha256"
(cd "$D/orig/android-19/out/target/product/talkman"; sha256sum -c "$V/base.sha256")
awk '{print $2}' "$V/base.sha256" >"$V/files.txt"
for path in "$hal" "$setup"; do cp "${src%/vendor}/$path" "$V/new/$path"; done
cmp "$V/new/$setup" android-19/device/msft/talkman/camera/sensors/hill_flash/talkman-hill-setup.sh
grep -aq 'flash-torch/hill_sensor_arm' "$V/new/$hal"
(cd "$V/new"; sha256sum "$hal" "$setup" >../new.sha256)
grep -vF "  $hal" "$L1/deploy/prereq.sha256" >"$D/deploy/prereq.sha256"
grep -F '  vendor/ueventd.rc' "$L1/deploy/vendor/new.sha256" >>"$D/deploy/prereq.sha256"
cat "$A/new.sha256" "$V/new.sha256" "$A/"*-partition.sha256
(cd "$D"; find deploy -type d -name phone-backup -prune -o -type f ! -name .transfer.lock -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
