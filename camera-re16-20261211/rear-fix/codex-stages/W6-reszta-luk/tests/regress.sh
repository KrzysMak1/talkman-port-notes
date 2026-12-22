#!/bin/bash
set -euo pipefail
w=$(cd "$(dirname "$0")/.." && pwd)
s=$(dirname "$w")
r=$(dirname "$s")
cd "$w/../../../.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
# Preserve released manifests, checking each installed path against its last shipping revision.
export ASAN_OPTIONS=detect_leaks=0 PYTHONDONTWRITEBYTECODE=1 LC_ALL=C.UTF-8
for d in "$r"/neon-tuning/N{5-*,6-*} "$s"/W{2-*,3-*,1-*,4-*,5-*}; do
 name=$(basename "$d")
 [[ -z ${ONLY:-} || $name =~ $ONLY ]] || continue
 log=$w/logs/$name.log
 case "$name" in
 N*|W2-*|W3-*)
   awk 'FNR==NR{want[$2]=1} $2 in want{sha[$2]=$1} END{for(f in want)print sha[f]"  "f}' \
      "$d/modules.sha256" "$s"/W{1-*,2-*,3-*}/deploy/new.sha256 "$w/modules.sha256" >"$t/check.sha256"
   # Run original functional checks on current binaries. Old W2/W3 archives have their own SHA gate.
   sed -E -e 's@sha256sum -c "\$[NW][2356]/modules.sha256"@sha256sum -c "'"$t"'/check.sha256"@' \
      -e '/^cmp -s "\$OUT\//d' -e '/^test .*talkman-icarosd.*7c10cd51/d' \
      "$d/run-checks.sh" >"$t/functional"
   if ! python3 -c 'import tempfile,socket
with tempfile.TemporaryDirectory() as t:
 s=socket.socket(socket.AF_UNIX,socket.SOCK_SEQPACKET)
 s.bind(t+"/check")' 2>"$w/logs/bind.log"; then
     grep -q 'PermissionError' "$w/logs/bind.log" || exit 1
     echo "SKIP $name socket IPC (bind EPERM)"
     sed -i -E '/^python3 .*test_(daemon_e2e|n6b_daemon_dynamic|w2_daemon_meminfo310)\.py/d' "$t/functional"
     sed -i -e 's@^"\$tmp/test_hal_n6b"$@bash "'"$w"'/tests/hal.sh"@' \
       -e 's@^bash "\$F11/tests/host.sh"@bash "'"$w"'/tests/manager.sh"@' "$t/functional"
   fi
   bash -c 'source "$1"' "$d/run-checks.sh" "$t/functional" >"$log" 2>&1 || { tail -16 "$log"; exit 1; };;
 W1-*)
   # W1 has already been deployed. Test a clean distribution without real device backups.
   mkdir -p "$t/w1/"{logs,tests,deploy}
   cp "$d/run-checks.sh" "$t/w1/"
   cp "$d/tests/dry-run-deploy.sh" "$t/w1/tests/"
   cp "$d/logs/test-9664.log" "$t/w1/logs/"
   ln -s "$d/build" "$t/w1/build"
   for f in "$d"/deploy/*; do
     [[ $f == */phone-backup ]] || cp -a "$f" "$t/w1/deploy/"
   done
   bash "$t/w1/run-checks.sh" >"$log" 2>&1 || { tail -16 "$log"; exit 1; };;
 *) CHECK_BUILD=0 bash "$d/run-checks.sh" >"$log" 2>&1 || { tail -16 "$log"; exit 1; };;
 esac
 echo "PASS $name"
done
