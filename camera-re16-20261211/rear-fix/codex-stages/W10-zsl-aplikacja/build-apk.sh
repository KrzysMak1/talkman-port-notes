#!/bin/bash
set -euo pipefail
export JAVA_HOME=$PROJECT/narzedzia/jdk17
export PATH="$JAVA_HOME/bin:$PATH"
cd "$(dirname "$0")"
exec 9>$WORK/.android-build.lock
flock 9
bash scripts/apk.sh >logs/apk.log 2>&1 || { tail -40 logs/apk.log; exit 1; }
A=$(cd ../../../../lumia-camera-app && pwd)
D=$PWD
(cd build/opencamera/app; python3 "$D/tests/unit.py" "$A") >logs/unit.log 2>&1 || { tail -40 logs/unit.log; exit 1; }
grep -E 'OK \(|PASS: blur' logs/unit.log
bash scripts/sign.sh >logs/sign.log 2>&1
"$A/sdk/build-tools/36.0.0/apksigner" verify --verbose --print-certs deploy/new/*.apk >logs/verify.txt
grep -E '^Verified using v[23] scheme|certificate SHA-256 digest' logs/verify.txt
