#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
d=$s/deploy
p=$s/../W8-zgodnosc-windows/deploy
cd "$s/../../../.."/android-19/out/target/product/talkman
awk '$2 ~ /windows_(af|color).so$|vendor_seapp_contexts$|vendor_mac_permissions.xml$|sensor_ack.so$|stock-afd$/' "$p/new.sha256" "$p/prereq.sha256" >"$d/prereq.sha256"
test "$(wc -l <"$d/prereq.sha256")" = 6
: >"$d/base.sha256"
while read -r f; do
 case "$f" in
  *vendor_file_contexts|*talkman-icarosd.rc|*icaros-worker)
    echo "$(sha256sum "$s/orig/${f##*/}"|cut -d' ' -f1)  $f" >>"$d/base.sha256" ;;
  *) awk -v file="$f" '$2==file{print; n++} END{exit(n!=1)}' "$p/new.sha256" "$p/prereq.sha256" >>"$d/base.sha256" ;;
 esac
 case "$f" in
  *vendor_sepolicy.cil|*precompiled_sepolicy) from=$s/build/policy/${f##*/} ;;
  *) from=$f ;;
 esac
 mkdir -p "$d/new/$(dirname "$f")"
 cp "$from" "$d/new/$f"
done <"$d/files.txt"
(cd "$d/new"; xargs sha256sum < ../files.txt > ../new.sha256; sha256sum -c ../new.sha256)
awk '$2 ~ /^vendor\/etc\// ' "$d/new.sha256" >"$d/policy.sha256"
cp "$d/new.sha256" "$s/modules.sha256"
