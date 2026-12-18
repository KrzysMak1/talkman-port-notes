#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/android" "$work/sys"
printf '%s\n' 'int __android_log_print(int, const char *, const char *, ...);' > "$work/android/log.h"
printf '%s\n' '#define PROP_VALUE_MAX 92' 'int __system_property_get(const char *, char *);' \
    > "$work/sys/system_properties.h"
"${CC:-cc}" -std=c11 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -fno-pie -no-pie \
    -I"$work" -I"$root/android-19/device/msft/talkman/camera/windows_gamma" \
    "$here/test_ltm_hook.c" -pthread -ldl -o "$work/test_ltm"
(ulimit -c 0; "$work/test_ltm")
