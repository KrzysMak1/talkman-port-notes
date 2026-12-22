#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
r=camera-re16-20261211/rear-fix
export PYTHONDONTWRITEBYTECODE=1
unset PYTHONOPTIMIZE
python3 -B "$r/codex-p1/tests/render_cpp_tables.py" --check
python3 -Bu "$s/tests/roles.py"
python3 -Bu "$s/tests/arm.py"
python3 -B "$r/neon-p4/tests/test_re16_cppext.py"
(cd android-19/out/target/product/talkman && sha256sum -c "$s/modules.sha256")
echo 'ALL F5 CHECKS PASSED'
