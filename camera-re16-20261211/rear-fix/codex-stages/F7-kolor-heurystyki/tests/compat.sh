#!/bin/bash
# Cross-check the historical manifests without changing any of them.
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
f6="$s/../F6-lampa-awb"
out=android-19/out/target/product/talkman
cam=android-19/device/msft/talkman/camera
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/windows-rear-camera-20261030/pythonlib:$PWD/local-resources/pythonlib
export PYTHONDONTWRITEBYTECODE=1
unset PYTHONOPTIMIZE
python3 - "$s" <<'PY'
import sys,hashlib
from pathlib import Path
s=Path(sys.argv[1])
out=Path('android-19/out/target/product/talkman')
def manifest(root):
    return {path:h for h,path in (line.split() for line in (root/'modules.sha256').read_text().splitlines())}
n1=manifest(s.parents[1]/'neon-tuning/N1')
merged=manifest(s)
def sha(f): return hashlib.sha256(f.read_bytes()).hexdigest()
for stage,count in [('F3-dng-pomiar',2),('F4-isp-bpc-clarity',2),('F5-cpp-role',16),('F6-lampa-awb',2),('N1',1)]:
    old=n1 if stage=='N1' else manifest(s.parent/stage)
    delta={k for k,h in old.items() if sha(out/k)!=h}
    assert len(delta)==count,(stage,delta)
    for k in delta:
        assert sha(out/k)==(n1[k] if stage.startswith('F5') else merged[k]),k
    print('PASS',stage,len(delta),'historical differences, each matches its successor')
assert len(n1)==26
for k,h in n1.items():
    path=(s/'orig/N1-final'/out/k if k.endswith('windows_gamma.so') else out/k)
    assert sha(path)==h
print('PASS 25 unchanged N1 modules and original N1 gamma backup')
PY
# Original F6 test with only the final 0x4977b8 argument changed to the F7 cap.
clang -target armv7-none-eabi -fuse-ld=lld -mthumb -Os -ffreestanding -I"$cam/windows_awb" -nostdlib -Wl,-Ttext=0x2000000,-e,capture "$f6/tests/pack.c" -o "$tmp/pack"
python3 - "$tmp/pack" "$f6/tests/replay.py" <<'PY'
import sys
from pathlib import Path
p=Path(sys.argv[2])
src=p.read_text()
assert src.count('0x2f4,4096,budget=')==1
src=src.replace('0x2f4,4096,budget=','0x2f4,8189,budget=')
exec(compile(src,str(p),'exec'),{'__file__':str(p)})
print('PASS F6 flash 8/8 with WB cap 8189')
PY
