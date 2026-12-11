#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
mkdir -p "$D/build"
export TMPDIR="$D/build"
V=android-19/vendor/msft/talkman
BIN=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin
SYS="$PWD/android-19/out/soong/ndk/sysroot"
LIB="$PWD/android-19/out/target/product/talkman/obj_arm/SHARED_LIBRARIES"
common=(--target=armv7a-linux-androideabi29 --sysroot="$SYS" -mcpu=cortex-a53 -mthumb -fPIC -Os -Wall -Wextra -Werror)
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
    "$BIN/clang" "${common[@]}" -fvisibility=hidden -DTALKMAN_CPP_VIDEO="$role" \
        "-DTALKMAN_CPP_NAME=\"$profile\"" \
        -c "$D/src/$V/talkman_cpp_chromatix.c" -o "$D/build/$profile.o"
    "$BIN/clang" "${common[@]}" "-DTALKMAN_CPP_FILE=\"$donor_path\"" \
        -c "$D/src/$V/talkman_cpp_chromatix_data.S" -o "$D/build/$profile-data.o"
    "$BIN/clang" "${common[@]}" -fuse-ld=lld -shared -nostdlib -Wl,--no-undefined,-soname,"$module" \
        -L"$LIB/libc_intermediates" -L"$LIB/liblog_intermediates" \
        "$D/build/$profile.o" "$D/build/$profile-data.o" -lc -llog -o "$D/build/$module"
    printf 'PASS %s ARM32\n' "$module"
done
python3 -B "$D/tools/compile_hal.py"
python3 -B "$D/tools/replay_windows.py" > "$D/evidence/windows-replay.json"
python3 -B "$D/tools/replay_clark.py" > "$D/evidence/clark-replay.json"
