#!/bin/bash
set -euo pipefail
D=$(cd "$(dirname "$0")" && pwd)
cd "$D/../../../.."
exec flock "$PWD/.android-build.lock" build-host/run-ubuntu -C android-19 /bin/bash "$D/scripts/kernel.sh"
