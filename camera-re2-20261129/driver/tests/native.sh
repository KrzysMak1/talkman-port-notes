#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
W="$(cd "$D/../.." && pwd)"
cd "$W"
export TMPDIR="$D/build"
mkdir -p "$D/build"
A=android-19/device/msft/talkman/camera
V=android-19/vendor/msft/talkman
SYS="$W/android-19/out/soong/ndk/sysroot"
CLANG="$W/android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang"
common=(--target=armv7a-linux-androideabi29 --sysroot="$SYS" -fPIC -ffp-contract=off -Werror)
for f in windows_af/af_live_bridge windows_gamma/windows_gamma_bridge; do
    dir=${f%/*}
    "$CLANG" "${common[@]}" -I"$A/$dir" -c "$D/src/$A/$f.c" -o "$D/build/${f##*/}.o"
done
for f in af_lens_frame hpf gamma_base; do
    cc -std=c11 -Wall -Wextra -Werror -ffp-contract=off -I"$D/src/$A/windows_af" -I"$D/src/$A/windows_gamma" \
        "$D/tests/test_$f.c" -o "$D/build/test_$f"
done
"$D/build/test_af_lens_frame"
for n in snapshot default_video; do
    input="-DTALKMAN_CHROMATIX_FILE=\"$W/$V/proprietary/vendor/lib/libchromatix_mot_imx230_$n.so\""
    "$CLANG" "${common[@]}" -c "$D/src/$V/talkman_ltm_chromatix.c" -o "$D/build/talkman_ltm_chromatix.o"
    "$CLANG" "${common[@]}" "$input" -c "$D/src/$V/talkman_ltm_chromatix_data.S" -o "$D/build/ltm_$n.o"
    cc -std=c11 -Wall -Wextra -Werror -pthread "$input" -I"$D/tests/include" \
        "$D/tests/test_ltm.c" "$D/src/$V/talkman_ltm_chromatix.c" "$D/src/$V/talkman_ltm_chromatix_data.S" \
        -o "$D/build/test_ltm_$n"
done
python3 -B "$D/tools/replay_hpf.py" "$D/build/test_hpf" > "$D/evidence/replay-hpf.json"
python3 -B "$D/tests/test_native_data.py"
