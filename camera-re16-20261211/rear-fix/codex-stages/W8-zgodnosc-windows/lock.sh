#!/bin/bash
set -eu
d=$(dirname "$0")
r=camera-re16-20261211/rear-fix
exec 8<"$r/LOCKS.md"
flock 8
for file; do
  [[ ! -e "$d/orig/$file" ]] || continue
  if grep -F "| $file |" "$r/LOCKS.md"; then exit 1; fi
  echo "| $file | Codex (W8) | W8 | $(date +%H:%M) |" >>"$r/LOCKS.md"
  cp --parents "$file" "$d/orig/"
done
