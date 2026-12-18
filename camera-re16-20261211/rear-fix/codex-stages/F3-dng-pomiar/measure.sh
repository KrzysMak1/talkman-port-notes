#!/bin/bash
set -eu
s=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Keep the measurements quoted in RAPORT.md immutable on subsequent runs.
logs=${2:-"$s/logs/repeat"}
mkdir -p "$logs"
for scene in FA A; do
  args=(--win --grid)
  if [[ $scene == A ]]; then args=(--rear); fi
  for i in $(seq 1 "${1:-1}"); do
    rc=0
    bash "$s/replay.sh" "$tmp" "${args[@]}" > "$logs/$scene$i.log" 2>&1 || rc=$?
    echo "$scene$i rc=$rc"
    if (( rc )); then tail -20 "$logs/$scene$i.log"; exit "$rc"; fi
    grep -E '^RE16_ARC_TIME |^HOST |^NV12 ' "$logs/$scene$i.log"
  done
done
