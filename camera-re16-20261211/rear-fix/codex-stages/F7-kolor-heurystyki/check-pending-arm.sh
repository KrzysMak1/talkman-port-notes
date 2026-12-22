#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
tmp=$(mktemp -d "$s/overlay.XXXXXXXX")
trap 'find "$tmp" -depth -delete' EXIT
bash "$s/tests/pending.sh" "$tmp"
# Retarget the C compiler invocation from the graph. Use only its flags, no link/install.
flock $WORK/.android-build.lock build-host/run-ubuntu -C android-19 /bin/bash -c '
    set -euo pipefail
    tmp=$1
    export TMPDIR=$tmp
    prebuilts/build-tools/linux-x86/bin/ninja -f out/combined-lineage_talkman.ninja -t commands out/target/product/talkman/vendor/lib/libtalkman_windows_gamma.so |
        grep "isp_ioctl_observer.c" > "$tmp/command"
    python3 - "$tmp" <<"PY"
import sys,shlex,pathlib,subprocess
tmp=pathlib.Path(sys.argv[1])
cmd=shlex.split((tmp/"command").read_text())
assert len(cmd)==3 and cmd[:2]==["/bin/bash","-c"]
args=shlex.split(cmd[2])
assert args.pop(0)=="PWD=/proc/self/cwd" and args[0].endswith("/clang")
assert args[-1].endswith("/windows_gamma/isp_ioctl_observer.c")
args[-1]=str(tmp/"isp_ioctl_observer.c")
for flag,end in (("-o","o"),("-MF","d")):
    assert args.count(flag)==1
    args[args.index(flag)+1]=str(tmp/("overlay."+end))
subprocess.run(args,check=True)
PY
' _ "../${tmp#$PWD/}"
readelf -h "$tmp/overlay.o" | grep 'Machine:.*ARM'
echo 'PASS pending observer object, Android ARM flags, no gamma install'
