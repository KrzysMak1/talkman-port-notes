#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
root=${1:-$s}
mkdir -p "$root/logs" "$root/replay"
for variant in "${@:2}"; do
    jobs=()
    for scene in A FA; do
        cam=0
        if [[ $scene = FA ]]; then cam=1; fi
        bash "$s/replay.sh" "$root/replay/$scene-$variant" "$cam" "$variant" >"$root/logs/$scene-$variant.log" 2>&1 &
        jobs+=("$!")
    done
    for job in "${jobs[@]}"; do
        wait "$job" || { tail -12 "$root"/logs/{A,FA}-"$variant".log; exit 1; }
    done
    grep -hE 'RE16_ARC_FRAME|Icaros hooks|^NV12|PASS 884' "$root"/logs/{A,FA}-"$variant".log
done
