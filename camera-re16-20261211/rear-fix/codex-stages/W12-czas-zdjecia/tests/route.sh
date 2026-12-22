#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
c=android-19/device/msft/talkman/camera
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
hal=$c/QCamera2/HAL3
sed -n '/^void QCamera3RegularChannel::applyYBoost(/,/^}/p' "$hal/QCamera3Channel.cpp" > "$tmp/apply.inc"
sed -n '/^    if (resultFrameNumber >= 0 && resultBuffer &&$/,/applyYBoost(stream, frameIndex, super_frame->bufs/p' "$hal/QCamera3Channel.cpp" > "$tmp/route.inc"
sed '/^static const char \*propValue/i static const char *cpuValue="0";
 /assert(!strcmp(k,/i\    if(!strcmp(k,"persist.vendor.camera.talkman.re16.vibcpu")){strcpy(v,cpuValue);return strlen(v);}
 /puts(/i\    c.camera.gain=(uint64_t(114)<<32)|4096;original[8192]=0;original[8193]=128;\n    for(auto val: {"0","1","0"}){cpuValue=val;m.bytes=original;c.deliver(\&s);assert(m.bytes[8192]==(val[0]==49?0:20) \&\& m.bytes[8193]==128);}
' "$s/../F7-kolor-heurystyki/tests/hal.cpp" >"$tmp/hal.cpp"
g++ -std=c++17 -Wall -Wextra -Werror -O2 -I"$hal" -I"$tmp" "$tmp/hal.cpp" -o "$tmp/hal"
"$tmp/hal"
