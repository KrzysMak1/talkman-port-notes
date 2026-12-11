#!/bin/bash
set -euo pipefail
D="$(cd "$(dirname "$0")/.." && pwd)"
cd "$D/../.."
export TMPDIR="$D/build"
for patchfile in "$D"/patches/*.patch; do
    printf '%s\n' "${patchfile##*/}"
    patch -p1 --dry-run --fuzz=0 --batch --forward < "$patchfile"
done
