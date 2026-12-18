#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/android" "$work/sys"
printf '%s\n' '#define ANDROID_LOG_INFO 4' 'int __android_log_print(int, const char *, const char *, ...);' > "$work/android/log.h"
printf '%s\n' '#define PROP_VALUE_MAX 92' 'int __system_property_get(const char *, char *);' > "$work/sys/system_properties.h"
vendor="$root/android-19/vendor/msft/talkman"
sensor="$root/local-resources/extracted/windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys"
for profile in video fullres_vf snapshot liveshot video_4k liveshot_video_4k \
    hfr_120 snapshot_night video_ihdr video_ihdr_4k liveshot_video_ihdr liveshot_video_ihdr_4k; do
    donor=$profile
    video=1
    if [[ $profile == fullres_vf ]]; then donor=snapshot; fi
    case "$profile" in snapshot*|liveshot*) video=0 ;; esac
    "${CC:-cc}" -std=c11 -Wall -Wextra -Werror -I"$work" -I"$vendor" \
        "-DTALKMAN_CPP_NAME=\"$profile\"" "-DTALKMAN_CPP_VIDEO=$video" \
        "$here/test_cpp_wrapper.c" -pthread -o "$work/test_cpp"
    blob="$vendor/proprietary/vendor/lib/libchromatix_mot_imx230_cpp_$donor.so"
    "$work/test_cpp" "" "$blob" "$sensor" 0 0 0
    "$work/test_cpp" 2 "$blob" "$sensor" 0 0 0
    case "$profile" in
        hfr_120|snapshot_night|*ihdr*)
            "$work/test_cpp" 1 "$blob" "$sensor" 0 0 0 ;;
        *)
            "$work/test_cpp" 1 "$blob" "$sensor" 1 1 0
            "$work/test_cpp" 1 "$blob" "$sensor" 0 1 1 ;;
    esac
done
