#!/bin/bash
set -u
stages=$(cd "$(dirname "$0")/../.." && pwd)
export READV_SHIM="$stages/F1-scena1217/tests/host-readv.c"
gcc() {
    case "$*" in
      *srgb-offsets-test.c*|*la40-consumer-test.c*) command gcc "$@" "$READV_SHIM" ;;
      *) command gcc "$@" ;;
    esac
}
export -f gcc
unset PYTHONPATH PYTHONFAULTHANDLER
exec bash "$stages/E5-la40-color/run-checks.sh"
