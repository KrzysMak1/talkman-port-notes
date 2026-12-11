#!/bin/bash
set -euo pipefail

D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
sensor=android-19/device/msft/talkman/camera/sensors/imx230_long_exposure
gain="$D/patches/01-wingainsplit.patch"
pdaf="$PWD/camera-re5-20261130/patches/04-pdaf-bottom.patch"

patch -p1 --dry-run --fuzz=0 < "$gain"
for order in coapply pdaf-first; do
    scratch="$D/build/$order"
    mkdir -p "$scratch/$sensor"
    cp "$sensor"/{Android.mk,imx230_longexp_wrapper.c} "$scratch/$sensor/"
    (
        cd "$scratch"
        if [[ $order == coapply ]]; then
            patch -p1 --fuzz=0 < "$gain"
            for name in Android.mk imx230_longexp_wrapper.c; do
                cmp "$sensor/$name" "$D/src/$sensor/$name"
            done
            patch -p1 --fuzz=0 < "$pdaf"
        else
            patch -p1 --fuzz=0 < "$pdaf"
            patch -p1 --fuzz=0 < "$gain"
        fi
    )
done
for name in Android.mk imx230_longexp_wrapper.c; do
    cmp "$D/build/coapply/$sensor/$name" "$D/build/pdaf-first/$sensor/$name"
done
printf 'PASS patch copies and byte-identical gain/PDAF composition in both orders\n'
