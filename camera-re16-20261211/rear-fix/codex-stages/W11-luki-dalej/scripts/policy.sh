#!/bin/bash
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../../../.."
exec flock "$PWD/.android-build.lock" build-host/run-ubuntu -C android-19 /bin/bash -c 'export OUT_DIR=out TMPDIR=$PWD/out/soong/.temp; exec 9>out/.lock; flock 9; /usr/bin/python3 "$1"' bash "$D/scripts/policy.py"
