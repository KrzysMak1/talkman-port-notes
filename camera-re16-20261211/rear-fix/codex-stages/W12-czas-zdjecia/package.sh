#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
s=$PWD
t=$s/../W11-luki-dalej/deploy
v=$s/../W9-czas-analyzer/deploy
o=$s/../../../../android-19/out/target/product/talkman
(cd "$t/new"; sha256sum -c ../new.sha256)
(cd "$v/new"; sha256sum -c ../new.sha256)
cd deploy
(head -2 "$t/new.sha256"; grep 'icaros-worker$' "$t/prereq.sha256"; grep -E "/(vendor_file_contexts|vendor_sepolicy.cil|precompiled_sepolicy)$" "$t/prereq.sha256"; tail -1 "$t/new.sha256") >base.sha256
(grep -Ev '(icaros-worker|vendor_file_contexts|vendor_sepolicy.cil|precompiled_sepolicy)$' "$t/prereq.sha256"; grep 'windows_color.so$' "$t/new.sha256") >prereq.sha256
awk '/  vendor\//{print $2}' base.sha256 >files.txt
test "$(wc -l <prereq.sha256)" = 7
diff -u <(cat "$t/"{prereq,new}.sha256 | sort) <(cat base.sha256 prereq.sha256 | sort)
while read -r f; do
 mkdir -p "new/$(dirname "$f")"
 if [[ $f == vendor/etc/selinux/* ]];then cp "$s/build/policy/${f##*/}" "new/$f"; else cp "$o/$f" "new/$f"; fi
done <files.txt
(cd new; xargs sha256sum <../files.txt; sha256sum Aparat-Lumia-9668-w12.apk) >new.sha256
(cd new; sha256sum -c ../new.sha256)
