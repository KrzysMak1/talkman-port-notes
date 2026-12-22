#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
slot="matrix-$$"
trap 'rm -rf "build/gl-test-$slot"' EXIT
sample(){
 local log=$1; shift
 bash tests/arc.sh "$@" >"logs/$log" 2>&1 || { tail -18 "logs/$log"; exit 1; }
 grep -E '^PASS|NV12 [12] |LINKS|^restored' "logs/$log"
}
sample base 00 1
sample cold 11w12 1 "$slot" 0
sample restart 11w12 2 "$slot" 22
files=(build/gl-test-"$slot"/*.bin)
[[ ${#files[@]} == 22 ]]
printf 'broken' >"${files[0]}"
sample repair 11w12 1 "$slot" 21
sample driver 11w12driver 1 "$slot" 0
sample elf 11w12driverelf 1 "$slot" 0
