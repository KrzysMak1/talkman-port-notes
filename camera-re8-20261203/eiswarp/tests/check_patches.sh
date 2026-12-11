#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
base=android-19/device/msft/talkman
make_patch() {
    local output=$1
    shift
    local path old status
    for path in "$@"; do
        old=$path
        [[ -f "$old" ]] || old=/dev/null
        status=0
        diff -u --label "a/$path" --label "b/$path" "$old" "$D/src/$path" || status=$?
        [[ $status == 1 ]] || return 1
    done > "$D/patches/$output"
    patch -p1 --dry-run --fuzz=0 < "$D/patches/$output"
}
make_patch 01-wineiswarp-clark.patch "$base/camera/eis/Android.mk" \
    "$base/camera/eis/talkman_wineis_warp.h" "$base/camera/eis/talkman_wineis_warp.c" \
    "$base/camera/eis/talkman_wineis_clark.c" "$base/camera/QCamera2/HAL3/QCamera3HWI.cpp"
make_patch 90-rom-v21-integracja-demona.patch "$base/device.mk" \
    "$base/rootdir/etc/init.talkman.camera.rc"
