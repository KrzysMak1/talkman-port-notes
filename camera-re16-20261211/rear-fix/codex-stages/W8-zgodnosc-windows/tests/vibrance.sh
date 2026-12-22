#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
c=android-19/device/msft/talkman/camera/windows_color
cat > "$t/test.c" <<'C'
#include "windows_saturation.h"
unsigned color(unsigned sensor,unsigned a,unsigned d,int active,float *out){
    unsigned total;
    windows_vibrance_dcc_select(active,sensor,a,d,&total,out,out+1,out+2);
    return total;
}
C
cc -std=c11 -O2 -Wall -Werror -fPIC -shared -I"$c" "$t/test.c" -o "$t/check.so"
python3 -B "$s/tests/vibrance.py" "$t/check.so"
