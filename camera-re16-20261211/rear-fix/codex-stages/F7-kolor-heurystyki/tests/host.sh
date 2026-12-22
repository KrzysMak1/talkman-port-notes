#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
c=android-19/device/msft/talkman/camera
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
flags=(-std=gnu11 -O1 -Wall -Wextra -Werror -I"$s/../../af/tests/stubs" -I"$c/windows_aec" -I"$c/windows_awb")
cc "${flags[@]}" "$s/tests/frame.c" -o "$tmp/frame"
"$tmp/frame"
# Clark's sensor struct is ARM32 only. Extract the IPC/provider code, excluding hardware access.
sed -n '/^#include .*clark_sensor_abi.h/d; 1,/^EXPORT int talkman_windows_aec_mode_v1/p; /^static void tone_cache_clear/,/^static void invalidate/p; /^struct connection {/p; /^static int frame_lut_enabled/,/^static int calculate_live_gamma/{ /^static int calculate_live_gamma/!p; }; /^EXPORT int talkman_windows_aec_contrast_lut_v2/,$p' "$c/windows_aec/aec_live.c" > "$tmp/host-live.h"
cc "${flags[@]}" -I"$tmp" -Wno-unused-variable -Wno-unused-function -Wno-unused-parameter -Wno-misleading-indentation -ffunction-sections -Wl,--gc-sections "$s/tests/ipc.c" -o "$tmp/ipc" -pthread -ldl
"$tmp/ipc"
bash "$s/tests/pending.sh" "$tmp"
for test in "$s/tests/consumer.c" "$s/../E5-la40-color/tests/la40-consumer-test.c"; do
    cc "${flags[@]}" -Wno-unused-parameter -Wno-unused-value -Wno-misleading-indentation -Wno-unused-function -I"$tmp" -I"$c/windows_gamma" "$test" "$s/../F1-scena1217/tests/host-readv.c" -o "$tmp/consumer" -pthread
    "$tmp/consumer"
done
cc "${flags[@]}" -I"$c/windows_color" "$s/tests/wb.c" -lm -o "$tmp/wb"
"$tmp/wb"
hal=$c/QCamera2/HAL3
sed -n '/^void QCamera3RegularChannel::applyYBoost(/,/^}/p' "$hal/QCamera3Channel.cpp" > "$tmp/apply.inc"
sed -n '/^    if (resultFrameNumber >= 0 && resultBuffer &&$/,/applyYBoost(stream, frameIndex, super_frame->bufs/p' "$hal/QCamera3Channel.cpp" > "$tmp/route.inc"
g++ -std=c++17 -Wall -Wextra -Werror -O2 -I"$hal" -I"$tmp" "$s/tests/hal.cpp" -o "$tmp/hal"
"$tmp/hal"
cc "${flags[@]}" -no-pie -Wno-unused-function -Wno-misleading-indentation -I"$tmp" -I"$c/windows_gamma" \
    "$s/../../neon-tuning/N1/tests/test_n1_ioctl.c" "$s/../F1-scena1217/tests/host-readv.c" -pthread -o "$tmp/n1"
"$tmp/n1"
# The real ARM binary enforces 32-bit pointers. Host uses static low addresses
# and reads the returned stack record through its enclosing C struct.
cp "$c/windows_gamma/vfe_frame_event_core.h" "$tmp/"
sed '/^_Static_assert(sizeof(void\*)==4,/d' "$c/windows_gamma/isp_ioctl_observer_core.h" > "$tmp/isp_ioctl_observer_core.h"
cc "${flags[@]}" -no-pie -Wno-unused-function -Wno-misleading-indentation -I"$tmp" -I"$c/windows_gamma" \
    "$s/tests/observer.c" "$s/../F1-scena1217/tests/host-readv.c" -pthread -o "$tmp/observer"
"$tmp/observer"
