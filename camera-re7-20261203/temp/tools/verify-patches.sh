#!/usr/bin/env bash
set -euo pipefail
out="$(cd "$(dirname "$0")/.." && pwd)"
cd "$out/../.."
mkdir -p "$out/patches" "$out/build/patched-v19"
base=android-19/device/msft/talkman/camera
for spec in 01-sensor-temperature:sensor_ack 02-arc-temperature:windows_arc; do
    name=${spec%:*}
    area=${spec#*:}
    patchfile="$out/patches/$name.patch"
    : > "$patchfile"
    for copy in "$out/src/$base/$area/"*; do
        [[ -f "$copy" ]] || continue
        path=${copy#"$out/src/"}
        old=$path
        if [[ ! -f "$old" ]]; then old=/dev/null; fi
        label="a/$path"
        if [[ $old == /dev/null ]]; then label=$old; fi
        diff -u --label "$label" --label "b/$path" "$old" "$copy" >> "$patchfile" || [[ $? == 1 ]]
        mirror="$out/build/patched-v19/$path"
        mkdir -p "$(dirname "$mirror")"
        if [[ $old == /dev/null ]]; then rm -f "$mirror"; else cp "$old" "$mirror"; fi
    done
    patch -p1 --dry-run --fuzz=0 < "$patchfile"
    patch -d "$out/build/patched-v19" -p1 --fuzz=0 < "$patchfile"
    for copy in "$out/src/$base/$area/"*; do
        [[ -f "$copy" ]] || continue
        cmp "$copy" "$out/build/patched-v19/${copy#"$out/src/"}"
    done
    printf 'PASS %s applies to v19 and matches src byte for byte\n' "$name"
done
