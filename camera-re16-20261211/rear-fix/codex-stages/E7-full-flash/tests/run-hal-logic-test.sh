#!/bin/bash
set -e
T=$(cd "$(dirname "$0")" && pwd)
U=$WORK/android-19/device/msft/talkman/camera/QCamera2/util
mkdir -p "$T/../build"
g++ -std=c++14 -Wall -Wextra -Werror -O1 -I"$U" -o "$T/../build/flash_logic_test" "$T/flash_logic_test.cpp" -lm
"$T/../build/flash_logic_test"
