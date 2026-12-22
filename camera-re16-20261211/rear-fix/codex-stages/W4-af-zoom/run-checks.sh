#!/bin/bash
# Testy lokalne. Tylko atrapa komunikacji z telefonem, bez budowania Androida.
set -euo pipefail
ulimit -c 0
unset PYTHONOPTIMIZE PYTHONPATH
export PYTHONDONTWRITEBYTECODE=1
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
mkdir -p "$s/logs"
for f in "$s"/*.sh "$s"/{tests,deploy}/*.sh; do bash -n "$f"; done
lock=$WORK/.android-build.lock
flock "$lock" bash "$s/tests/host.sh" >"$s/logs/host.log" 2>&1 || { tail -20 "$s/logs/host.log"; exit 1; }
tail -1 "$s/logs/host.log"
for test in windows reset; do
 python3 -B "$s/tests/$test.py" >"$s/logs/$test.log" 2>&1 || { tail -15 "$s/logs/$test.log"; exit 1; }
 echo "PASS ARM $test"
done
lib=vendor/lib/libtalkman_windows_af.so
worker=vendor/bin/talkman-stock-afd
cmp "$s/modules.sha256" "$s/deploy/new.sha256"
(cd "$s/deploy/new"
 diff -u <(printf '%s\n' "$lib" "$worker" | sort) <(find . -type f -printf '%P\n' | sort)
 diff -u <(printf '%s\n' "$lib" "$worker") ../files.txt
 sha256sum -c ../new.sha256
 for f in "$lib" "$worker"; do
  file "$f" | grep 'ELF 32-bit.*ARM'
  grep -aFq persist.vendor.camera.talkman.re16.afzoom "$f"
 done
 for tag in 'RE16_AF_ZOOM view=' RE16_AF_AE_INPUT RE16_AF_BF RE16_OIS_REQUEST RE16_LA40_BIND; do
  grep -aFq "$tag" "$lib"
 done
 for tag in RE16_AF_ZOOM_RESET RE16_AF_NIPS; do grep -aFq "$tag" "$worker"; done)
if [[ ${CHECK_BUILD:-0} == 1 ]]; then
 (cd android-19/out/target/product/talkman && sha256sum -c "$s/modules.sha256")
fi
for base in W1 W5; do
 bash "$s/tests/dry-run-deploy.sh" "$base" >"$s/logs/mock-$base.log" 2>&1 || { tail -20 "$s/logs/mock-$base.log"; exit 1; }
 tail -1 "$s/logs/mock-$base.log"
done
flock "$lock" bash "$s/tests/regress.sh" 2>&1 | tee "$s/logs/regress.log"
echo "PASS W4 offline"
