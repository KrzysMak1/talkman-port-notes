#!/usr/bin/env bash
set -euo pipefail
out="$(cd "$(dirname "$0")/.." && pwd)"
cd "$out/../.."
declare -a pending=()
for area in detail2 eiswarp toneidx colour3 gainstats; do
    pending+=(camera-re8-20261203/"$area"/patches/*.patch)
done
paths() { sed -n -e 's|^--- a/||p' -e 's|^+++ b/||p' "$@" | sort -u; }
p1=("$out"/patches/*.patch)
for input in "${p1[@]}"; do
    printf '\nCURRENT %s\n' "$(basename "$input")"
    patch -p1 --dry-run --fuzz=0 --batch --forward < "$input"
done
mkdir -p "$out/build"
staging="$(mktemp -d "$out/build/patch-check.XXXXXX")"
trap 'rm -rf -- "$staging"' EXIT
while IFS= read -r path; do
    if [[ -f "$path" ]]; then
        cp --parents "$path" "$staging"
    fi
done < <(paths "${pending[@]}" "${p1[@]}")
for input in "${pending[@]}" "${p1[@]}"; do
    printf '\nCOMBINED %s\n' "$(basename "$input")"
    patch -d "$staging" -p1 --fuzz=0 --batch --forward < "$input"
done
while IFS= read -r path; do
    if [[ "$path" != */init.talkman.camera.rc ]]; then
        cmp "$staging/$path" "$out/src/$path"
    else
        diff -U1 "$out/src/$path" "$staging/$path" > "$out/build/eis-init-only.diff" || [[ $? == 1 ]]
        ! rg -q '^-[^-]' "$out/build/eis-init-only.diff"
        [[ $(rg -c '^[+][^+]' "$out/build/eis-init-only.diff") == 1 ]]
        rg '^\+    setenv LD_PRELOAD libtalkman_wineis_warp\.so$' "$out/build/eis-init-only.diff"
    fi
done < <(paths "${p1[@]}")
