#!/usr/bin/env bash
set -euo pipefail
ulimit -c 0

output=$(cd -- "$(dirname -- "$0")/.." && pwd)
export TMPDIR="$output/tests"
root=$(cd -- "$output/../.." && pwd)
tree=$root/android-19
intermediates=$tree/out/soong/.intermediates
vendor=$tree/vendor/msft/talkman/proprietary/vendor/lib64
bionic=$tree/bionic/libc
clang=$tree/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
target=android_arm64_armv8-a_cortex-a53

"${CC:-cc}" -std=c11 -O2 -Wall -Wextra -Werror -I "$output/src" \
    "$output/tests/test_protocol.c" "$output/src/efs_protocol.c" \
    -o "$output/tests/test_protocol"
"$output/tests/test_protocol"
"${CC:-cc}" -std=c11 -O2 -Wall -Wextra -Werror -I "$output/src" \
    -DTALKMAN_DIAG_STATUS="\"$output/tests/.diag-status\"" \
    -DTALKMAN_LOCK_PATH="\"$output/tests/.session.lock\"" \
    "$output/tests/fake_diag.c" "$output/src/talkman-efs-ims-set.c" "$output/src/efs_diag.c" \
    "$output/src/efs_protocol.c" -lcrypto -pthread -o "$output/tests/fake_efs_ims_set"
python3 -B "$output/tests/test_cli.py"

"$clang" --target=aarch64-linux-android30 -nostdlib -fPIE -pie -std=c11 \
    -fuse-ld=lld -Wall -Wextra -Werror -Wl,--allow-shlib-undefined \
    -isystem "$bionic/include" -isystem "$bionic/kernel/uapi" \
    -isystem "$bionic/kernel/android/uapi" -isystem "$bionic/kernel/uapi/asm-arm64" \
    -I "$tree/external/boringssl/src/include" \
    "$intermediates/bionic/libc/crtbegin_dynamic/$target/crtbegin_dynamic.o" \
    "$output/src/talkman-efs-ims-set.c" "$output/src/efs_protocol.c" "$output/src/efs_diag.c" \
    "$vendor/libdiag.so" \
    "$intermediates/external/boringssl/libcrypto/${target}_shared/libcrypto.so" \
    "$intermediates/bionic/libc/libc/${target}_shared/libc.so" \
    "$intermediates/bionic/libc/crtend_android/$target/obj/bionic/libc/arch-common/bionic/crtend.o" \
    -o "$output/tests/talkman-efs-ims-set-v2"
readelf -h "$output/tests/talkman-efs-ims-set-v2" | awk '/Machine:|Type:/ {print}'
readelf -l "$output/tests/talkman-efs-ims-set-v2" | awk '/Requesting program interpreter/ {print}'
readelf -d "$output/tests/talkman-efs-ims-set-v2" | awk '/NEEDED/ {print}'
readelf -Ws "$output/tests/talkman-efs-ims-set-v2" | awk '$7=="UND" && $8 ~ /[Dd]iag/ {print $8}' | sort -u
