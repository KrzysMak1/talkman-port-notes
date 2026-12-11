#!/bin/bash
# Inventory of every modified/untracked file in the 18.1 tree (read-only).
set -u
P=../android-19-port
mkdir -p $P/patches-18.1
: > $P/dirty-projects.txt
{ cat .repo/project.list; printf '%s\n' device/msft/talkman kernel/mmo/msm8994 firmware/microsoft/talkman hardware/sony/timekeep; } | sort -u | while read -r proj; do
  [ -e "$proj/.git" ] || continue
  st=$(git -C "$proj" status --porcelain --untracked-files=all 2>/dev/null)
  [ -z "$st" ] && continue
  n=$(printf '%s\n' "$st" | wc -l)
  echo "$proj $n" >> $P/dirty-projects.txt
  safe=$(echo "$proj" | tr / _)
  git -C "$proj" diff > "$P/patches-18.1/$safe.diff" 2>/dev/null
  printf '%s\n' "$st" > "$P/patches-18.1/$safe.status"
done
