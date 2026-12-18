#!/usr/bin/env bash
set -euo pipefail
task_dir=$(cd "$(dirname "$0")/.." && pwd)
workspace=$(cd "$task_dir/../../.." && pwd)
headless=$HOME/.local/opt/ghidra_12.2_PUBLIC/support/analyzeHeadless
export XDG_CONFIG_HOME="$task_dir/ghidra/config"
export XDG_CACHE_HOME="$task_dir/ghidra/cache"
export XDG_DATA_HOME="$task_dir/ghidra/data"
export XDG_STATE_HOME="$task_dir/ghidra/state"
case "$1" in
    icaros)
        input="$workspace/publish-prep/extract/mainos/files/Windows/System32/Icaros.dll"
        addresses=(1019d1a8 100e2384 100e259c 100e294c 100e1c84 1019da88 1019d4b0 1019e1c8 101ad564 101bf5bc 101ade60 101bf122 101ac4de 101ad4a0 101ef32a)
        ;;
    core)
        input="$workspace/local-resources/extracted/windows-camera-audio/qccamcore8992.sys"
        addresses=(00449cdc 0044a4fc 0044a460 0044b2fc 00459b0c 0047d3c0 00449c64 004a13f8 004dba18 004a1d00 004db57e 004a03de 004a1334)
        ;;
    *) exit 2 ;;
esac
project="$1"
shift
if (( $# > 0 )); then addresses=("$@"); fi
if [[ -f "$task_dir/ghidra/$project.gpr" ]]; then
    source_args=(-process "$(basename "$input")" -noanalysis)
else
    source_args=(-import "$input" -analysisTimeoutPerFile 180 -max-cpu 4)
fi
exec "$headless" "$task_dir/ghidra" "$project" "${source_args[@]}" \
    -scriptPath "$task_dir/scripts" -postScript ExportDng.java "$task_dir/decomp" "${addresses[@]}"
