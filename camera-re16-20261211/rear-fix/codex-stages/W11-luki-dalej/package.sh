#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
s=$PWD
t=$s/../W10-zsl-aplikacja/deploy
v=$s/../W9-czas-analyzer/deploy
o=$s/../../../../android-19/out/target/product/talkman
(cd "$t/new"; sha256sum -c ../new.sha256)
(cd "$v/new"; sha256sum -c ../new.sha256)
cd deploy
cat "$t/files.txt" >files.txt
echo vendor/lib/libtalkman_windows_color.so >>files.txt
(head -2 "$t/new.sha256"; grep 'windows_color.so$' "$t/prereq.sha256"; tail -1 "$t/new.sha256") >base.sha256
grep -v 'windows_color.so$' "$t/prereq.sha256" >prereq.sha256
test "$(wc -l <prereq.sha256)" = 10
while read -r f; do
 mkdir -p "new/$(dirname "$f")"
 cp "$o/$f" "new/$f"
done <files.txt
(cd new; xargs sha256sum <../files.txt; sha256sum Aparat-Lumia-9667-w11.apk) >new.sha256
(cd new; sha256sum -c ../new.sha256)
