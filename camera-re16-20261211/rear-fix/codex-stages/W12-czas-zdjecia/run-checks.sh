#!/bin/bash
# Codex (W12). Transport is replaced by tests/transport.sh before running a copy.
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
export JAVA_HOME=$PROJECT/narzedzia/jdk17
export PATH="$JAVA_HOME/bin:$PWD/lumia-camera-app/sdk/build-tools/36.0.0:$PATH"
export PYTHONDONTWRITEBYTECODE=1 ASAN_OPTIONS=detect_leaks=0
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib
for f in "$s"/{*.sh,tests/*.sh,scripts/*.sh,deploy/*.sh}; do bash -n "$f"; done
exec 9>.android-build.lock
flock 9
check(){
 local name=$1
 shift
 if "$@" >"$s/logs/$name.log" 2>&1; then echo "PASS $name"
 else tail -25 "$s/logs/$name.log"; exit 1; fi
}
g++ -std=c++14 -Wall -Wextra -Werror "$s/tests/clock.cpp" -o "$s/build/clock"
check clock "$s/build/clock"
check history bash "$s/tests/history.sh"
for test in contract native review arm controller apk app fd crop winapp ready times; do
 check "$test-test" python3 "$s/tests/$test.py"
done
A=$PWD/lumia-camera-app
(cd "$s/build/opencamera/app"; python3 "$s/tests/unit.py" "$A") >"$s/logs/unit-final.log" 2>&1
grep '^OK (167 tests)' "$s/logs/unit-final.log"
grep '^PASS: blur' "$s/logs/unit-final.log"
apk=$s/deploy/new/Aparat-Lumia-9668-w12.apk
apksigner verify --verbose --print-certs "$apk" >"$s/logs/verify.txt"
grep -Fx 'Signer #1 certificate SHA-256 digest: 25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4' "$s/logs/verify.txt"
test "$(grep -cE '^Verified using v[23] scheme .*: true$' "$s/logs/verify.txt")" = 2
aapt2 dump badging "$apk" >"$s/logs/badging.txt"
grep -F "package: name='org.lineageos.lumiacamera' versionCode='9668'" "$s/logs/badging.txt"
(cd "$s/deploy/new"; sha256sum -c ../new.sha256
 diff -u <(awk '{print $2}' ../new.sha256 | sort) <(find . -type f -printf '%P\n' | sort))
check route bash "$s/tests/route.sh"
check once bash "$s/tests/once.sh"
check policy bash "$s/tests/policy.sh"
check chain bash "$s/tests/chain.sh"
check transfer9 bash "$s/../W9-czas-analyzer/tests/transport.sh"
check transfer10 bash "$s/../W10-zsl-aplikacja/tests/transport.sh"
check transfer11 bash "$s/../W11-luki-dalej/tests/transport.sh"
check transport bash "$s/tests/transport.sh"
flock -u 9
bash "$s/tests/regress.sh"
check windows bash "$s/tests/windows.sh"
if [[ ${1:-} != --quick ]];then check matrix-final bash "$s/tests/matrix.sh";fi
