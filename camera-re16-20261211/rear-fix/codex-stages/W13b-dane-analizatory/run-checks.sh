#!/bin/bash
# W13b (Sonnet): host checks. New collectors, session scripts, deploy transport, W13/W12
# tests repointed at this stage, older suites. The app and APK are unchanged (unit tests
# of the app: see W13).
# run-checks.sh [--quick]   (--quick skips the long ARC matrix)
set -uo pipefail
s=$(cd "$(dirname "$0")" && pwd)
cd "$s/../../../.."
export JAVA_HOME=$PROJECT/narzedzia/jdk17
export PATH="$JAVA_HOME/bin:$PWD/lumia-camera-app/sdk/build-tools/36.0.0:$PATH"
export PYTHONDONTWRITEBYTECODE=1 ASAN_OPTIONS=detect_leaks=0
export PYTHONPATH=$PWD/camera-re16-20261211/.pylib:$PWD/rear-camera-20261030/pythonlib:$PWD/windows-rear-camera-20261030/pythonlib
mkdir -p "$s/logs/w12" "$s/build"
exec 9>.android-build.lock
flock 9
failed=0
check(){
 local name=$1 rc; shift
 "$@" >"$s/logs/$name.log" 2>&1; rc=$?
 if [ $rc = 0 ]; then echo "PASS $name"; else echo "FAIL($rc) $name -> $s/logs/$name.log"; failed=1; fi
}
for f in "$s"/*.sh "$s"/scripts/*.sh "$s"/tests/w12/*.sh "$s"/deploy/*.sh "$s"/deploy-poprawione/*/*.sh "$s"/tests/*.sh camera-re16-20261211/phone/w13-sesja.sh camera-re16-20261211/phone/w13b-sesja.sh; do
 [ -f "$f" ] && { bash -n "$f" || failed=1; }
done
for t in shutter_caf worker_packet cache_tmp arc_retry diagpack analiza_test sesja sesja_w13; do
 [ -f "$s/tests/$t.py" ] && check "$t" python3 "$s/tests/$t.py"
done
check transport bash "$s/tests/transport.sh"
(cd "$s/deploy/new" && sha256sum -c --quiet ../new.sha256) || { echo "FAIL deploy sha"; failed=1; }
g++ -std=c++14 -Wall -Wextra -Werror "$s/tests/w12/clock.cpp" -o "$s/build/clock" && check w12/clock "$s/build/clock" || failed=1
check w12/history bash "$s/tests/w12/history.sh"
for t in contract native review arm controller app fd crop winapp ready times; do
 check "w12/$t" python3 "$s/tests/w12/$t.py"
done
check w12/route bash "$s/tests/w12/route.sh"
check w12/once bash "$s/tests/w12/once.sh"
flock -u 9
for suite in codex-p2 neon-p3 front-colour-start; do
 check "$suite" flock .android-build.lock bash "$s/../../$suite/run-checks.sh"
done
for suite in manager hal; do
 check "w9-$suite" flock .android-build.lock env QUICK=1 bash "$s/../W9-czas-analyzer/tests/$suite.sh"
done
if [ "${1:-}" != --quick ]; then check w12/matrix flock .android-build.lock bash "$s/tests/w12/matrix.sh"; fi
[ $failed = 0 ] && echo "ALL PASS" || echo "SOME CHECKS FAILED"
exit $failed
