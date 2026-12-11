#!/usr/bin/env bash
set -euo pipefail
out=$(cd "$(dirname "$0")/.." && pwd)
target=$1
mkdir -p "$target"
for kind in snapshot integrated; do
    mkdir "$target/$kind"
    bash "$out/tests/stage-v22.sh" "$target/$kind" "$kind"
    for p in "$out"/*.patch; do
        printf '%s dry-run %s\n' "$kind" "$(basename "$p")"
        patch -d "$target/$kind" -p1 --dry-run --fuzz=0 --batch --forward <"$p"
    done
    for p in "$out"/*.patch; do
        patch -d "$target/$kind" -p1 --fuzz=0 --batch --forward --no-backup-if-mismatch <"$p"
    done
done
