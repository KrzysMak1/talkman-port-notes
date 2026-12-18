#!/bin/bash
# Keep the original rc. Three comparisons must fail before archive access.
set -eu
stage=$(cd "$(dirname "$0")" && pwd)
export BASH_ENV="$stage/../F1b-front-turkus/tests/exclude-archives.sh"
export F1B_DENIED="$stage/logs/archives-excluded.log"
export LSAN_OPTIONS=detect_leaks=0 LC_ALL=C.UTF-8
exec bash "$stage/../E8-hw-jpeg/run-checks.sh"
