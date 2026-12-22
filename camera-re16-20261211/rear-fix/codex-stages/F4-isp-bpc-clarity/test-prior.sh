#!/bin/bash
# Keep the original F2/F3 checks unchanged. Exercise the F2 policy
# comparison excluding exactly the new F4 line, and run F3 a second time
# with the two current F4 hashes alongside the four unchanged F3 ones.
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
unset PYTHONPATH
export PYTHONDONTWRITEBYTECODE=1
python3 "$s/tests/verify.py"
python3 - "$s/../F2-poziom1/test-artifacts.py" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1])
code=p.read_text()
needle='assert normalize(old)==normalize(new)'
assert code.count(needle)==1
code=code.replace(needle,"new.remove('(allow cameraserver_32_0 gpu_device_32_0 (chr_file (ioctl read write getattr lock append map open watch watch_reads)))'\n           )\n"+needle)
exec(compile(code,str(p),'exec'),{'__file__':str(p)})
PY
old="$s/../F3-dng-pomiar"
rc=0
bash "$old/run-checks.sh" >"$s/logs/F3-direct.log" 2>&1 || rc=$?
echo "F3 direct rc=$rc"
if ((rc)); then
    grep 'FAILED' "$s/logs/F3-direct.log"
    test "$(grep -c 'FAILED' "$s/logs/F3-direct.log")" = 2
    grep -q '^vendor/lib/libtalkman_windows_gamma.so: FAILED' "$s/logs/F3-direct.log"
    grep -q '^vendor/lib/hw/camera.msm8992.so: FAILED' "$s/logs/F3-direct.log"
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
awk 'NR==FNR{pin[$2]=$1;next} $2 in pin{$1=pin[$2]} {print $1"  "$2}' "$s/modules.sha256" "$old/modules.sha256" >"$tmp/current.sha256"
test "$(wc -l <"$tmp/current.sha256")" = 6
bash -c "$(sed "s@\$s/modules.sha256@$tmp/current.sha256@" "$old/run-checks.sh")" "$old/run-checks.sh"
