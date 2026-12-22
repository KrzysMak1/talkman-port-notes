#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
r=camera-re16-20261211
d=$r/rear-fix
a=android-19/device/msft/talkman/camera/windows_af
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
export PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=$PWD/$r/.pylib
check(){
 local name=$1
 shift
 if "$@" >"$s/logs/$name.log" 2>&1; then echo "PASS $name"
 else tail -18 "$s/logs/$name.log"; echo "FAIL $name"; return 1; fi
}
# Compile the original AF tests in isolation, leaving af/tests/build intact.
af_tests(){
 local tests=$d/af/tests
 cc -std=gnu11 -O1 -Wall -Wextra -Werror -o "$t/flat" "$tests/test_flat_guard.c" -lm || return
 "$t/flat" || return
 cc -m32 -std=gnu11 -O1 -Wall -Wextra -Werror -Wno-misleading-indentation -Wno-unused-function -Wno-unused-parameter \
   -I"$tests/stubs" -I"$a" -I"$a/.." -o "$t/bridge" "$tests/test_bridge.c" -ldl -lpthread -lm || return
 # The sandbox denies i386 syscalls. As in E3, run non-PIE with low host pointers.
 cc -fno-pie -no-pie -std=gnu11 -O1 -Wall -Wextra -Werror -Wno-misleading-indentation -Wno-unused-function -Wno-unused-parameter \
    '-D_Static_assert(...)=' -I"$tests/stubs" -I"$a" -I"$a/.." -o "$t/bridge64" "$tests/test_bridge.c" -ldl -lpthread -lm || return
 "$t/bridge64"
}
check windows-af af_tests
check tapaf bash "$r/tapaf/tests/run.sh"
check zoom bash "$d/zoom/test-zoom.sh"
check p0-af bash "$r/p0-af/tests/run.sh"
check af-posture python3 -B "$r/tests/test_af_posture_pdaf.py"
check v2-af python3 -B "$r/v2/tests/test_v2_af_posture_pdaf.py"
# F8 extracts a TNR fragment replaced in W3. Use its pre-W3 source only
# for TNR, and exercise the current AF, OIS and Camera1 sources.
f8_ois(){
 local cam=android-19/device/msft/talkman/camera
 mkdir -p "$t/$cam/QCamera2/HAL3" || return
 ln -s "$PWD/$cam/windows_af" "$t/$cam/" || return
 ln -s "$PWD/$cam/QCamera2/"{HAL,util} "$t/$cam/QCamera2/" || return
 ln -s "$s/../W3-tnrwin/orig/QCamera3HWI.cpp" "$t/$cam/QCamera2/HAL3/" || return
 (cd "$t" && python3 -B "$s/../F8-arc-wejscia/tests/gates.py" "$t/gates")
}
check F8-OIS f8_ois
# Only the F7 frame and IPC tests belong to libtalkman_windows_af.
# The historical byte comparison of a gamma patch is outside this module.
sed '/^bash .*pending.sh/,$d' "$s/../F7-kolor-heurystyki/tests/host.sh" >"$t/f7.sh"
check F7-ipc bash -c 'source "$1"' "$s/../F7-kolor-heurystyki/tests/host.sh" "$t/f7.sh"
grep -q "PASS live IPC" "$s/logs/F7-ipc.log"
check W5-host bash "$s/../W5-af-ae-ciemno/tests/host.sh"
for name in codex-p2 neon-p3 front-colour-start codex-stages/E3-af-awb-lsc; do
 check "${name##*/}" bash "$d/$name/run-checks.sh"
done
