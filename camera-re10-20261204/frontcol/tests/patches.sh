#!/usr/bin/env bash
set -euo pipefail

D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../.."
mkdir -p "$D/build"
front="$D/patches/01-winfrontcolour-diag-v21.patch"
colour="$PWD/camera-re8-20261203/colour3/patches/01-wincolourdiag-v21.patch"
patch -p1 --dry-run --fuzz=0 < "$front"
staging=$(mktemp -d "$D/build/patch.XXXXXXXX")
trap 'rm -r "$staging"' EXIT
for p in "$front" "$colour"; do
    while IFS= read -r path; do
        if [[ -f $path ]]; then
            cp --parents "$path" "$staging"
        fi
    done < <(awk '/^--- a\// {sub(/^a\//,"",$2); print $2}' "$p")
done
patch -d "$staging" -p1 --fuzz=0 < "$colour"
patch -d "$staging" -p1 --dry-run --fuzz=0 < "$front"
patch -d "$staging" -p1 --fuzz=0 < "$front"
while IFS= read -r expected; do
    cmp "$expected" "$staging/${expected#"$D/src/"}"
done < <(find "$D/src" -type f | LC_ALL=C sort)
printf '%s\n' 'PASS re8 colour3 + frontcol: applied files equal src/'

pending=(camera-re8-20261203/{detail2,eiswarp,toneidx,colour3,gainstats}/patches/*.patch
         camera-re9-20261204/{pdaf2,temp2,flash2,toneidx2}/patches/*.patch)
comm -12 <(awk '/^\+\+\+ b\// {print $2}' "$front" | LC_ALL=C sort -u) \
    <(awk '/^\+\+\+ b\// {print $2}' "${pending[@]}" | LC_ALL=C sort -u) > "$staging/overlap"
test ! -s "$staging/overlap"
printf '%s\n' "PASS no file overlap with ${#pending[@]} pending patches"
