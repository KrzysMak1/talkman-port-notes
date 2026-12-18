#!/bin/bash
# Cumulative app patch (base = lumia-camera-app/opencamera 9659, same base as build-re16-e5/talkman_camera_app-re16-e1-e5.patch)
# -> $2 (default talkman_camera_app-re16-e1-e5-e8.patch); apply with: cd <opencamera> && patch -p1 < patch
set -eu
W=$WORK/lumia-camera-app
BASE=${1:-$W/opencamera}; NEW=${NEW:-$W/build-re16-e8/opencamera}; OUT=${2:-talkman_camera_app-re16-e1-e5-e8.patch}
: > "$OUT"
cd "$NEW"
find app/src -type f | LC_ALL=C sort | while read -r f; do
  if [ ! -e "$BASE/$f" ]; then
    printf 'diff --git a/%s b/%s\nnew file mode 100644\n' "$f" "$f" >> "$OUT"
    diff -u --label /dev/null --label "b/$f" /dev/null "$f" >> "$OUT" || true
  elif ! cmp -s "$BASE/$f" "$f"; then
    printf 'diff --git a/%s b/%s\n' "$f" "$f" >> "$OUT"
    diff -u --label "a/$f" --label "b/$f" "$BASE/$f" "$f" >> "$OUT" || true
  fi
done
