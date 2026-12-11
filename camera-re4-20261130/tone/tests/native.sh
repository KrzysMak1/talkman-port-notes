#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
mkdir -p "$D/build" "$D/evidence"
export TMPDIR="$D/build"
A=android-19/device/msft/talkman/camera
G="$D/src/$A/windows_gamma"
C="$D/src/$A/windows_color"
CLANG=android-19/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
SYS="$PWD/android-19/out/soong/ndk/sysroot"
arm=(--target=armv7a-linux-androideabi29 --sysroot="$SYS" -fPIC -Os -Wall -Wextra -Werror)
host=(-std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off)
for unit in "$G/windows_gamma_bridge" "$G/windows_ltm_hook" "$C/windows_color_bridge"; do
    "$CLANG" "${arm[@]}" -I"$A/windows_gamma" -I"$A/windows_color" -I"$A/windows_lsc" \
        -c "$unit.c" -o "$D/build/${unit##*/}.o"
    printf 'PASS %s.o ARM32\n' "${unit##*/}"
done
cc "${host[@]}" -I"$G" -I"$C" "$D/tests/test_tone.c" -o "$D/build/test_tone"
"$D/build/test_tone"
cc "${host[@]}" -I"$A/windows_gamma" camera-re2-20261129/driver/tests/test_gamma_base.c -o "$D/build/test_gamma_base"
cc "${host[@]}" -shared -fPIC -I"$G" "$D/tests/ltm_oracle_adapter.c" -o "$D/build/ltm_oracle_adapter.so"
python3 -B "$D/tools/build_isp_hooks.py" >"$D/evidence/isp-hooks.json"
python3 -B "$D/tools/check_isp_hooks.py"
python3 -B "$D/tools/replay.py" >"$D/evidence/replay.json"
printf 'PASS Windows replay and Android Gamma44 downsampler\n'
python3 -B "$D/tools/color_evidence.py" >"$D/evidence/color-metadata.json"
printf 'PASS Windows MakerNote UV and CCM statistics\n'
