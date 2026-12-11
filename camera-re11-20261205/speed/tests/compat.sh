#!/usr/bin/env bash
set -euo pipefail
out="$(cd "$(dirname "$0")/.." && pwd)"
cd "$out/../.."
arc="$out/patches/01-arcfast-wait-timing.patch"
temp="$PWD/camera-re9-20261204/temp2/patches/01-temp-periodic-arc.patch"
base=android-19/device/msft/talkman/camera
patch -p1 --dry-run --fuzz=0 <"$arc"
for order in combined reverse; do
    tree="$(mktemp -d "$out/build/compat.XXXXXX")"
    mkdir -p "$tree/$base"
    cp -R "$base/sensor_ack" "$tree/$base/"
    mkdir -p "$tree/$base/windows_arc"
    cp "$base/windows_arc/"{talkman_icarosd.c,sensor_temperature_worker.inc} "$tree/$base/windows_arc/"
    if [[ $order == combined ]]; then
        patch -d "$tree" -p1 --fuzz=0 <"$temp"
        patch -d "$tree" -p1 --fuzz=0 <"$arc"
        "$out/tests/build_worker.sh" "$tree/$base/windows_arc"
        cp "$tree/$base/windows_arc/sensor_temperature_worker.inc" "$out/build/worker/"
    else
        patch -d "$tree" -p1 --fuzz=0 <"$arc"
        patch -d "$tree" -p1 --fuzz=0 <"$temp"
    fi
    "$out/tests/native.sh" "$tree/$base"
done
