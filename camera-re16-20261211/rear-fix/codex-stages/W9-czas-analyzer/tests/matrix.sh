#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
for m in 10stop 11 00 10 01 00rpc 11rpc; do
    jobs=2
    if [[ $m == *rpc ]]; then jobs=1; fi
    bash tests/arc.sh "$m" "$jobs" >"logs/arc-$m.log" 2>&1 || { tail -14 "logs/arc-$m.log"; exit 1; }
    grep "^PASS " "logs/arc-$m.log"
done
