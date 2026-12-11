#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
mkdir -p "$D/build"
export TMPDIR="$D/build"
V=android-19/vendor/msft/talkman
S="$D/src/$V"
B="$D/build"
if [[ ${1:-} == --baseline ]]; then
    S="$V"
    B="$D/build/v20"
    mkdir -p "$B"
fi
BIN=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin
BIONIC=android-19/bionic/libc
LIB=android-19/prebuilts/vndk/v31/arm/arch-arm-armv7-a-neon/shared/llndk-stub
common=(--target=armv7a-linux-androideabi29 -mcpu=cortex-a53 -mthumb -fPIC -Os -Wall -Wextra -Werror)
headers=(-isystem "$BIONIC/include" -isystem "$BIONIC/kernel/uapi" -isystem "$BIONIC/kernel/uapi/asm-arm"
         -isystem "$BIONIC/kernel/android/uapi" -isystem android-19/system/logging/liblog/include)
profiles=(fullres_vf hfr_120 liveshot liveshot_video_4k liveshot_video_ihdr
          liveshot_video_ihdr_4k snapshot snapshot_night video video_4k video_ihdr video_ihdr_4k)
for profile in "${profiles[@]}"; do
    donor="$profile"
    role=0
    case "$profile" in
        fullres_vf) donor=snapshot; role=1 ;;
        video*|hfr_120) role=1 ;;
    esac
    module=libchromatix_mot_imx230_cpp_"$profile".so
    donor_path="$PWD/$V/proprietary/vendor/lib/libchromatix_mot_imx230_cpp_$donor.so"
    "$BIN/clang" "${common[@]}" "${headers[@]}" -fvisibility=hidden -DTALKMAN_CPP_VIDEO="$role" \
        "-DTALKMAN_CPP_NAME=\"$profile\"" \
        -c "$S/talkman_cpp_chromatix.c" -o "$B/$profile.o"
    "$BIN/clang" "${common[@]}" "-DTALKMAN_CPP_FILE=\"$donor_path\"" \
        -c "$S/talkman_cpp_chromatix_data.S" -o "$B/$profile-data.o"
    "$BIN/clang" "${common[@]}" -fuse-ld=lld -shared -nostdlib -Wl,--no-undefined,-soname,"$module" \
        -L"$LIB" "$B/$profile.o" "$B/$profile-data.o" -lc -llog -o "$B/$module"
    printf 'PASS %s ARM32\n' "$module"
done
