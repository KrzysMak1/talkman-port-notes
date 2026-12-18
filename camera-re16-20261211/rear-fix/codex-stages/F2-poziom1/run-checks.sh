#!/bin/bash
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
c=camera-re16-20261211
d=android-19/device/msft/talkman
export PYTHONPATH=$PWD/$c/.pylib:$PWD/$c/v2/tests
python3 -uB "$stage/test-c1.py"
bash "$stage/test-i2.sh"
python3 -B "$stage/../E2-front-start/replay-preview.py"
bash "$stage/test-a6.sh"
android-19/out/host/linux-x86/bin/host_init_verifier --property-contexts="$d/sepolicy/property_contexts" "$d/rootdir/etc/init.talkman.camera.rc"
echo 'PASS host_init_verifier'
for doc in "$c"/{ROZNICE-APARAT-vs-WINDOWS,RAPORT-STANU-APARATU-20261214}.md; do
    for term in '57 shaderów DXBC' frontcolor off=000 awbmode5; do grep -q "$term" "$doc"; done
    if grep -Eq 'analiza bez GPU|bez Direct3D' "$doc"; then exit 1; fi
done
echo 'PASS A3, I1, D1, D3'
python3 -B "$stage/test-artifacts.py"
