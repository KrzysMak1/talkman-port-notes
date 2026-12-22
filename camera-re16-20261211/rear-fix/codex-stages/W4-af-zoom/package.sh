#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../../android-19/out/target/product/talkman"
files=(vendor/lib/libtalkman_windows_af.so vendor/bin/talkman-stock-afd)
printf '%s\n' "${files[@]}" > "$s/deploy/files.txt"
mkdir -p "$s/deploy/new"
cp --parents "${files[@]}" "$s/deploy/new"
sha256sum "${files[@]}" > "$s/modules.sha256"
cp "$s/modules.sha256" "$s/deploy/new.sha256"
(cd "$s/deploy/new" && sha256sum -c ../new.sha256)
