#!/usr/bin/env bash
set -eu
T=$(cd "$(dirname "$0")" && pwd)
INC=$WORK/android-19/device/msft/talkman/camera/windows_arc
cc -Wall -Wextra -Werror -I"$INC" -o /tmp/w2_meminfo310_test "$T/meminfo310_test.c"
/tmp/w2_meminfo310_test "$T/meminfo-3.10.108-lumia950.txt"
