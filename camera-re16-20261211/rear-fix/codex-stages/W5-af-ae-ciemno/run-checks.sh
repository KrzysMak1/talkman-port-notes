#!/bin/bash
# Wyłącznie host i lokalne obrazy ARM. Żadnego połączenia z telefonem.
set -euo pipefail
ulimit -c 0
export PYTHONDONTWRITEBYTECODE=1
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
d=camera-re16-20261211/rear-fix
mkdir -p "$s/logs"
for f in "$s"/*.sh "$s"/{tests,deploy}/*.sh; do bash -n "$f"; done
bash "$s/tests/host.sh"
for name in windows motion; do
 python3 -B "$s/tests/$name.py" >"$s/logs/$name.log"
 echo "PASS ARM $name"
done
out=android-19/out/target/product/talkman
lib=vendor/lib/libtalkman_windows_af.so
worker=vendor/bin/talkman-stock-afd
cmp "$s/modules.sha256" "$s/deploy/new.sha256"
(cd "$s/deploy/new"
 diff -u <(printf '%s\n' "$lib" "$worker" | sort) <(find vendor -type f | sort)
 diff -u <(printf '%s\n' "$lib" "$worker") ../files.txt
 sha256sum -c ../new.sha256
 for f in "$lib" "$worker"; do
  file "$f" | grep 'ELF 32-bit.*ARM'
 done
 for tag in RE16_AF_BF RE16_AF_AE_SOF RE16_AF_AE_INPUT RE16_AF_AE_HOLD persist.vendor.camera.talkman.re16.afaedark; do
  grep -aFq "$tag" "$lib"
 done
 grep -aFq RE16_AF_NIPS "$worker")
if [[ ${CHECK_BUILD:-0} == 1 ]]; then
 (cd "$out" && sha256sum -c "$s/modules.sha256")
 nm "$out/symbols/$lib" | grep -E ' [tT] talkman_af_(applied_distance|preview_status)$' | tee "$s/logs/link.log"
 [[ $(wc -l <"$s/logs/link.log") == 2 ]]
fi
bash "$s/tests/dry-run-deploy.sh"
for name in codex-p2 neon-p3 front-colour-start codex-stages/E3-af-awb-lsc; do
 log="$s/logs/${name##*/}.log"
 bash "$d/$name/run-checks.sh" >"$log" 2>&1 || { tail -40 "$log"; exit 1; }
 echo "PASS $name"
done
echo "PASS W5 offline"
