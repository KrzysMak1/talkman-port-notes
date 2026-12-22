#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
d=$s/deploy
cd "$s/../../../.."/android-19/out/target/product/talkman
p=$s/../W7-latki-pending/deploy
awk '$2 ~ /^vendor\/etc\/selinux\// || $2 ~ /^vendor\/bin\// || $2 ~ /sensor_ack.so$/' "$p/new.sha256" "$p/prereq.sha256" > "$d/prereq.sha256"
: > "$d/base.sha256"
while read -r f; do
 case "$f" in
  *color.so) prior=$s/../W1-paczka-wdrozenia/deploy/new.sha256 ;;
  *) prior=$p/prereq.sha256 ;;
 esac
 awk -v file="$f" '$2==file{print; n++} END{exit(n!=1)}' "$prior" >> "$d/base.sha256"
 cp --parents "$f" "$d/new/"
done < "$d/files.txt"
(cd "$d/new"; xargs sha256sum < ../files.txt > ../new.sha256; sha256sum -c ../new.sha256)
cp "$d/new.sha256" "$s/modules.sha256"
