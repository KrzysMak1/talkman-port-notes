#!/bin/bash
# Local files only. Deliberately no installer or transport.
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
out="$s/../../../../android-19/out/target/product/talkman"
base="$s/../E7-full-flash/deploy"
dest="$s/kit"
umask 077
(cd "$base/new" && sha256sum -c ../new.sha256)
(cd "$out" && sha256sum -c "$s/modules.sha256" && sha256sum -c "$s/../F4-isp-bpc-clarity/modules.sha256")
mkdir -p "$dest"
while read -r sha name; do
    case "$name" in
      ./vendor/lib/hw/camera.msm8992.so) src="$out" ;;
      *) src="$base/new" ;;
    esac
    mkdir -p "$dest/$(dirname "$name")"
    cp -p "$src/$name" "$dest/$name"
done <"$base/new.sha256"
while read -r sha name; do cp -p "$out/$name" "$dest/$name"; done <"$s/modules.sha256"
(cd "$dest" && find . -type f -print0 | sort -z | xargs -0 sha256sum) > "$s/kit.sha256"
test "$(wc -l <"$s/kit.sha256")" = 9
