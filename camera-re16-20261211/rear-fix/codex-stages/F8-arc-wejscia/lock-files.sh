#!/bin/bash
set -eu
f=$(cd "$(dirname "$0")" && pwd)
cd "$f/../../../.."
locks="$f/../../LOCKS.md"
exec 8<>"$locks"
flock 8
for file; do
    if grep -Fq "| $file |" "$locks"; then echo "already held $file"; exit 1; fi
    printf '| %s | Codex | F8 | %s |\n' "$file" "$(date +%H:%M)" >> "$locks"
    if test -f "$file"; then cp -pn --parents "$file" "$f/orig/"; fi
done
