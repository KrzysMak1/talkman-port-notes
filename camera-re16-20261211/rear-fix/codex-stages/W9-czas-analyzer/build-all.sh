#!/bin/bash
# Codex (W9). All Android builds locked, public output refreshed only after verification.
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
lock=$PWD/.android-build.lock
exec 8>"$lock"
flock 8
bash "$s/../../neon-tuning/N5-worker-zsl/build-persistent-worker.sh" >"$s/logs/rebuild-arm.log" 2>&1
flock -u 8
bash "$s/build.sh" >"$s/logs/rebuild-ninja.log" 2>&1
bash "$s/scripts/policy.sh" >"$s/logs/rebuild-policy.log" 2>&1
flock 8
bash "$s/tests/policy.sh" >"$s/logs/rebuild-mls.log" 2>&1
bash "$s/package.sh"
bash "$s/tests/payload.sh"
