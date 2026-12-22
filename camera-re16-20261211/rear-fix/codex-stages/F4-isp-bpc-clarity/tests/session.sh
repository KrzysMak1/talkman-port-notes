#!/bin/bash
set -eu
v=android-19/vendor/msft/talkman
gcc -O1 -ffunction-sections -fdata-sections -Wl,--gc-sections -std=gnu11 -I"$r/af/tests/stubs" \
    "$s/tests/session.c" "$cam/windows_gamma/windows_gamma_bridge.c" "$v/talkman_ltm_chromatix.c" \
    -o "$tmp/session" -lpthread -ldl
for role in snapshot default_video; do
    for prop in 0 1; do
        "$tmp/session" "$v/proprietary/vendor/lib/libchromatix_mot_imx230_$role.so" "$prop"
    done
done
