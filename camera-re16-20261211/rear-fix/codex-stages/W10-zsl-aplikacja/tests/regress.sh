#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
exec 9>.android-build.lock
flock 9
export PYTHONDONTWRITEBYTECODE=1
for suite in codex-p2 neon-p3 front-colour-start; do
  bash "$s/../../$suite/run-checks.sh" >"$s/logs/$suite.log" 2>&1 || { tail -18 "$s/logs/$suite.log"; exit 1; }
  echo "PASS $suite"
done
for suite in manager hal; do
  QUICK=1 bash "$s/../W9-czas-analyzer/tests/$suite.sh" >"$s/logs/w9-$suite.log" 2>&1 || { tail -18 "$s/logs/w9-$suite.log"; exit 1; }
  echo "PASS W9 $suite"
done
