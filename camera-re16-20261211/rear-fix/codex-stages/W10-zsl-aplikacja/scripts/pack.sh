#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
d=$s/deploy
p=$s/../W9-czas-analyzer/deploy
b=$s/../W7-latki-pending/deploy
out=$s/../../../../android-19/out/target/product/talkman
(cd "$p/new" && sha256sum -c ../new.sha256)
cd "$d"
printf '%s\n' vendor/lib/hw/camera.msm8992.so vendor/bin/talkman-icarosd >files.txt
while read -r f; do
    mkdir -p "new/$(dirname "$f")"
    cp "$out/$f" "new/$f"
    awk -v file="$f" '$2==file' "$p/new.sha256"
done <files.txt >base.sha256
grep ' Aparat-Lumia-9665-w7.apk$' "$b/new.sha256" >>base.sha256
(cd "$b/new" && tail -1 "$d/base.sha256" | sha256sum -c -)
cat "$p/prereq.sha256" >prereq.sha256
grep -vFf files.txt "$p/new.sha256" >>prereq.sha256
(cd new; sha256sum $(cat ../files.txt) Aparat-Lumia-9666-w10.apk) >new.sha256
(cd new; sha256sum -c ../new.sha256)
