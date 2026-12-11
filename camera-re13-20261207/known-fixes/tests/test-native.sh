#!/usr/bin/env bash
set -euo pipefail
tests=$(cd "$(dirname "$0")" && pwd)
cd "$tests/../../.."
source "$tests/arm-env.sh"
snapshot=$1
integrated=$2
output=$3
camera=device/msft/talkman/camera
arc="$integrated/$camera/windows_arc"
sensor="$integrated/$camera/sensors/imx230_long_exposure"
mkdir -p "$output"
"$clang" "${arm[@]}" -c "$arc/talkman_icaros_dng.c" -o "$output/dng.o"
arm_link "$output/dng.o" -o "$output/talkman-icaros-dng"
bash "$tests/build-hdr-worker.sh" "$integrated" "$output/talkman-icaros-hdr-pair"
for kind in snapshot integrated; do
    if [[ $kind = snapshot ]]; then tree=$snapshot; else tree=$integrated; fi
    "$clang" "${arm[@]}" -I"$android/$camera/sensor_ack" -I"$android/$camera/sensors/ducati" \
        -c "$tree/$camera/windows_arc/talkman_icarosd.c" -o "$output/$kind-daemon.o"
    arm_link "$output/$kind-daemon.o" -o "$output/$kind-icarosd"
done
"$clang" "${arm[@]}" -c "$sensor/winmodes.c" -o "$output/winmodes.o"
for artifact in talkman-icaros-dng snapshot-icarosd integrated-icarosd winmodes.o; do
    readelf -h "$output/$artifact" | awk '/Class:.*ELF32/ { bits=1 } /Machine:.*ARM/ { arm=1 } END { exit !(bits && arm) }'
    printf 'PASS ELF32 ARM %s\n' "$artifact"
done
mkdir -p "$output/host/android"
cat > "$output/host/android/log.h" <<'STUB'
enum { ANDROID_LOG_INFO = 4, ANDROID_LOG_WARN = 5 };
static inline int __android_log_print(int priority, const char *tag, const char *format, ...)
{
    (void)priority;
    (void)tag;
    (void)format;
    return 0;
}
STUB
cc -std=c11 -O2 -Wall -Wextra -Werror -Wno-misleading-indentation -I"$output/host" \
    "$arc/talkman_icaros_dng.c" -o "$output/host/talkman-icaros-dng"
python -B "$tests/test-dng.py" "$output/host/talkman-icaros-dng"
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$sensor" "$tests/test-modes.c" -o "$output/host/test-modes"
"$output/host/test-modes" local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc
cc -std=c11 -O2 -Wall -Wextra -Werror -I"$output/host" -I"$arc" \
    "$tests/test-hdr-contract.c" -o "$output/host/test-hdr-contract"
"$output/host/test-hdr-contract"
# Client used by the identical-bracket validation on-device.
replay=camera-re11-20261205/speed/tests/arc_replay.c
"$clang" "${arm[@]}" -I"$arc" -c "$replay" -o "$output/arc_replay.o"
arm_link "$output/arc_replay.o" -o "$output/arc_replay"
