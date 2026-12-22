#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
a=$PWD/android-19
out=$a/out/target/product/talkman
cd "$s/deploy"
cmp ../modules.sha256 new.sha256
for f in base new; do cmp files.txt <(awk '{print $2}' "$f.sha256"); done
(cd new; sha256sum -c ../new.sha256; sha256sum -c ../policy.sha256
 diff -u <(sort ../files.txt) <(find . -type f -printf '%P\n'|sort))
for f in $(cat files.txt); do
 case "$f" in
  *vendor_sepolicy.cil|*precompiled_sepolicy) cmp "new/$f" "../build/policy/${f##*/}" ;;
  *) cmp "new/$f" "$out/$f" ;;
 esac
 case "$f" in
  vendor/bin/*|*.so)
   readelf -h "new/$f" | awk '/Class:.*ELF32/{b=1}/Machine:.*ARM/{a=1} END{exit !(a&&b)}' ;;
 esac
done
cmp new/vendor/bin/talkman-icaros-worker "$a/device/msft/talkman/camera/windows_arc/rom/talkman-icaros-worker"
"$a/out/host/linux-x86/bin/host_init_verifier" new/vendor/etc/init/talkman-icarosd.rc
for p in arcprewarm arcfeedopt; do grep -aFq "persist.vendor.camera.talkman.re16.$p" new/vendor/bin/talkman-icarosd; done
grep -aFq 'RE16_ARC_PREWARM camera=' new/vendor/bin/talkman-icaros-worker
grep -aFq 'persist.vendor.camera.talkman.re16.arcprewarm' new/vendor/lib/hw/camera.msm8992.so
for f in vendor_mac_permissions.xml vendor_seapp_contexts; do cmp "../build/policy/$f" "../../W7-latki-pending/build/policy/$f"; done
echo 'PASS ELF32 ARM, init rc, props, W7 unchanged MAC/seapp, policy and Ninja artifacts'
