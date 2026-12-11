#!/usr/bin/env bash
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../.."
V=android-19/vendor/msft/talkman/proprietary/vendor
O=android-19/out/target/product/talkman/vendor
W=local-resources/extracted/windows-camera-dsp/dcc
for match in rear:0AEACA05 front:0A214000; do
    mount=${match%:*}
    id=${match#*:}
    dcc="$W/$id.dcc"
    [[ $(dd if="$dcc" bs=1 skip=8 count=8 status=none) == "$id" ]]
    cmp "$dcc" "$V/etc/camera/windows-$mount.dcc"
    cmp "$dcc" "$O/etc/camera/windows-$mount.dcc"
    sha256sum "$dcc"
done
for lib in libmmcamera2_isp_modules libmmcamera2_iface_modules; do
    readelf --dyn-syms -W "$O/lib/$lib.so" | awk '/UND talkman_isp_ioctl$/ {found=1; print} END {exit !found}'
    readelf -d "$O/lib/$lib.so" | awk '/NEEDED.*libtalkman_windows_gamma.so/ {found=1; print} END {exit !found}'
done
readelf --dyn-syms -W "$O/lib/libmmcamera_isp_color_correct40.so" |
    awk '/UND talkman_windows_color_awb$/ {found=1; print} END {exit !found}'
echo "PASS v21: profile DCC from local Windows byte-for-byte; CC40 and VFE imports"
