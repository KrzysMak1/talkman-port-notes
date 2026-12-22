#!/bin/bash
set -euo pipefail
w=$(cd "$(dirname "$0")" && pwd)
cd "$w/../../../.."/android-19/out/target/product/talkman
d=$w/deploy
while read -r f; do cp --parents "$f" "$d/new"; done < "$d/files.txt"
xargs sha256sum < "$d/files.txt" > "$w/modules.sha256"
cp "$w/modules.sha256" "$d/new.sha256"
(cd "$d/new"; sha256sum -c ../new.sha256)
