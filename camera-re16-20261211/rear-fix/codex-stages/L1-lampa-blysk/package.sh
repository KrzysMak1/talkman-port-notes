#!/bin/bash
set -euo pipefail
D=$(cd "$(dirname "$0")" && pwd)
cd "$D/../../../.."
exec flock "$PWD/.android-build.lock" bash "$D/scripts/pack.sh"
