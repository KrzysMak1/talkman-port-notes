#!/usr/bin/env bash
set -euo pipefail

output=$(cd -- "$(dirname -- "$0")/.." && pwd)
export TMPDIR="$output/tests"
root=$(cd -- "$output/../.." && pwd)
tree=$root/android-19
intermediates=$tree/out/soong/.intermediates
vendor=$tree/vendor/msft/talkman/proprietary/vendor/lib64
bionic=$tree/bionic/libc
core=$tree/device/msft/talkman/telephony
clang=$tree/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
target=android_arm64_armv8-a_cortex-a53

"${CC:-cc}" -std=c11 -O2 -Wall -Wextra -Werror -I "$output/src" \
    "$output/tests/test_protocol.c" "$output/src/protocol.c" -lcrypto \
    -o "$output/tests/test_protocol"
"$output/tests/test_protocol"

"${CC:-cc}" -std=c11 -O2 -Wall -Wextra -Werror -I "$core/include" \
    "$output/tests/fake_qcci.c" "$output/src/talkman-modem-read.c" \
    "$output/src/protocol.c" -lcrypto -pthread -o "$output/tests/fake_modem_read"
"$output/tests/fake_modem_read" > "$output/tests/replay-ss.txt"
"$output/tests/fake_modem_read" --dsds --instance 128 > "$output/tests/replay-dsds.txt"
"$clang" --target=aarch64-linux-android30 -nostdlib -fPIE -pie -std=c11 \
    -fuse-ld=lld -Wall -Wextra -Werror -Wl,--allow-shlib-undefined \
    -isystem "$bionic/include" -isystem "$bionic/kernel/uapi" \
    -isystem "$bionic/kernel/android/uapi" -isystem "$bionic/kernel/uapi/asm-arm64" \
    -I "$core/include" -I "$tree/external/boringssl/src/include" \
    "$intermediates/bionic/libc/crtbegin_dynamic/$target/crtbegin_dynamic.o" \
    "$output/src/talkman-modem-read.c" "$output/src/protocol.c" \
    "$vendor/libqmi_cci.so" "$vendor/libqmiservices.so" \
    "$intermediates/external/boringssl/libcrypto/${target}_shared/libcrypto.so" \
    "$intermediates/bionic/libc/libc/${target}_shared/libc.so" \
    "$intermediates/bionic/libc/crtend_android/$target/obj/bionic/libc/arch-common/bionic/crtend.o" \
    -o "$output/tests/talkman-modem-read"

readelf -h "$output/tests/talkman-modem-read" | awk '/Machine:/ {print}'
readelf -d "$output/tests/talkman-modem-read" | awk '/NEEDED/ {print}'
readelf -Ws "$output/tests/talkman-modem-read" | awk '$7=="UND" && $8 ~ /qmi_client.*send/ {print $8}' | sort -u

"${CC:-cc}" -std=c11 -O2 -Wall -Wextra -Werror -I "$output/src" \
    "$output/tests/test_efs_protocol.c" "$output/src/efs_protocol.c" \
    -o "$output/tests/test_efs_protocol"
"$output/tests/test_efs_protocol"
"$clang" --target=aarch64-linux-android30 -nostdlib -fPIE -pie -std=c11 \
    -fuse-ld=lld -Wall -Wextra -Werror -Wl,--allow-shlib-undefined \
    -isystem "$bionic/include" -isystem "$bionic/kernel/uapi" \
    -isystem "$bionic/kernel/android/uapi" -isystem "$bionic/kernel/uapi/asm-arm64" \
    -I "$tree/external/boringssl/src/include" \
    "$intermediates/bionic/libc/crtbegin_dynamic/$target/crtbegin_dynamic.o" \
    "$output/src/talkman-efs-read.c" "$output/src/efs_protocol.c" \
    "$vendor/libdiag.so" \
    "$intermediates/external/boringssl/libcrypto/${target}_shared/libcrypto.so" \
    "$intermediates/bionic/libc/libc/${target}_shared/libc.so" \
    "$intermediates/bionic/libc/crtend_android/$target/obj/bionic/libc/arch-common/bionic/crtend.o" \
    -o "$output/tests/talkman-efs-read"
readelf -h "$output/tests/talkman-efs-read" | awk '/Machine:/ {print}'
readelf -d "$output/tests/talkman-efs-read" | awk '/NEEDED/ {print}'
readelf -Ws "$output/tests/talkman-efs-read" | awk '$7=="UND" && $8 ~ /diag.*send/ {print $8}' | sort -u

"${CC:-cc}" -std=c11 -O2 -Wall -Wextra -Werror \
    "$output/tests/fake_diag.c" "$output/src/talkman-efs-read.c" \
    "$output/src/efs_protocol.c" -lcrypto -pthread -o "$output/tests/fake_efs_read"
"$output/tests/fake_efs_read" --probe 19 > "$output/tests/replay-efs-present.txt"
"$output/tests/fake_efs_read" --probe 62 > "$output/tests/replay-efs-absent.txt"
