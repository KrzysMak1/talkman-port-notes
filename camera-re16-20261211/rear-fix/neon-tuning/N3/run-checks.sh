#!/bin/bash
# N3 (Neon) — JPEG q95 APK offline checks (no phone, no adb, no android-19 edits).
# Run: LC_ALL=C.UTF-8 bash run-checks.sh
set -u
N3=$(cd "$(dirname "$0")" && pwd)
W=$WORK
APP=$W/lumia-camera-app
N3D=$APP/build-re16-n3
E8D=$APP/build-re16-e8
RF=$W/camera-re16-20261211/rear-fix
AP=$APP/Aparat-Lumia-9663-n3.apk
AP_E8=$APP/Aparat-Lumia-9662-e8.apk
JAVA=$PROJECT/narzedzia/jdk17/bin/java
APKSIGNER=$APP/sdk/build-tools/36.0.0/lib/apksigner.jar
AAPT2=$APP/sdk/build-tools/36.0.0/aapt2
CERT_SHA=25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4
fail=0
ok()  { echo "PASS $*"; }
bad() { echo "FAIL $*"; fail=1; }
chk() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT

echo "== 1. APK artifacts, SHA-256 and existing APKs untouched"
chk "Aparat-Lumia-9663-n3.apk + .idsig SHA-256 match N3/apk.sha256" \
    "(cd '$APP' && sha256sum -c '$N3/apk.sha256')"
chk "existing Aparat-Lumia-9662-e8.apk untouched (SHA-256 7dcd1cb6...)" \
    "echo '7dcd1cb681117e2f12aeeed1f83209e9b0cf5cb2d07680ea6f9c1b8462bfe2b8  $AP_E8' | sha256sum -c -"
chk "gradle assembleRelease log reports BUILD SUCCESSFUL" \
    "grep -q 'BUILD SUCCESSFUL' '$N3D/gradle-9663-assemble.log'"

echo "== 2. Signature and manifest metadata"
"$JAVA" -jar "$APKSIGNER" verify --verbose --print-certs "$AP" > "$T/sig.txt" 2>&1; r=$?
chk "apksigner verify PASS (v2+v3 true, same owner certificate SHA-256 as 9662-e8)" \
    "[ $r = 0 ] && grep -q 'Verified using v2 scheme.*true' '$T/sig.txt' && grep -q 'Verified using v3 scheme.*true' '$T/sig.txt' && grep -q '$CERT_SHA' '$T/sig.txt'"
chk "sign-apk-re16.py reads password solely via file:signing/password" \
    "grep -q \"'file:' + str(base / 'signing/password')\" '$APP/sign-apk-re16.py'"
chk "aapt2 dump badging: org.lineageos.lumiacamera, versionCode=9663, versionName=1.56.2-lumia.47-re16-n3" \
    "'$AAPT2' dump badging '$AP' | grep -q \"name='org.lineageos.lumiacamera'\" && '$AAPT2' dump badging '$AP' | grep -q \"versionCode='9663'\" && '$AAPT2' dump badging '$AP' | grep -q \"versionName='1.56.2-lumia.47-re16-n3'\""

echo "== 3. Resources, DEX diff vs 9662-e8 and Windows q95 reference"
python3 "$N3/tests/verify_apk_diff.py" "$AP_E8" "$AP" > "$T/diff.txt" 2>&1; r=$?
[ $r = 0 ] && ok "APK resource + DEX diff vs 9662-e8: ONLY version 9662->9663 and JPEG default quality 90->95 (37829 methods checked)" || { bad "verify_apk_diff.py"; tail -n 20 "$T/diff.txt"; }
chk "assets/lumia_features.json inside APK declares jpeg_quality default 95" \
    "python3 -c \"import zipfile,json; d=json.loads(zipfile.ZipFile('$AP').read('assets/lumia_features.json')); f=[x for x in d if x.get('id')=='jpeg_quality']; assert len(f)==1 and f[0]['default']=='95'\""
chk "Windows reference WP_*.jpg DQT == IJG q95 (dist=0)" \
    "python3 -I '$RF/codex-stages/E8-hw-jpeg/tools/jpeginfo.py' '$W/android-return-20261030/windows-tree/00010001/Pictures/Camera Roll/WP_20261030_17_03_38_Pro.jpg' | grep -q 'dqt0 .*est_q=95 dist=0'"

echo "== 4. Patch reproducibility and source scope"
chk "E8->N3 patch reproduces build-re16-n3/opencamera/app/src from build-re16-e8 byte-for-byte" \
    "mkdir -p '$T/e8/app' && cp -a '$E8D/opencamera/app/src' '$T/e8/app/src' && cd '$T/e8' && patch -s --no-backup-if-mismatch -p1 < '$N3/talkman_camera_app-re16-e8-to-n3.patch' && diff -rq '$T/e8/app/src' '$N3D/opencamera/app/src'"
chk "cumulative 9659->N3 patch reproduces build-re16-n3/opencamera/app/src from base opencamera byte-for-byte" \
    "mkdir -p '$T/base/app' && cp -a '$APP/opencamera/app/src' '$T/base/app/src' && cd '$T/base' && patch -s --no-backup-if-mismatch -p1 < '$N3/talkman_camera_app-re16-e1-e5-e8-n3.patch' && diff -rq '$T/base/app/src' '$N3D/opencamera/app/src'"

echo "== 5. App unit tests"
( cd "$N3D/opencamera/app" && JAVA_TOOL_OPTIONS="-Duser.language=en -Duser.country=US" python3 "$N3D/run_unit_tests-n3.py" "$APP" > "$T/junit.out" 2>&1 ); r=$?
[ $r = 0 ] && grep -q '^OK (167 tests)' "$T/junit.out" && grep -q '^PASS: blur' "$T/junit.out" \
  && ok "unit tests PASS: JUnit 167/167 + LumiaFocusMetricTest" \
  || { bad "unit tests"; tail -n 20 "$T/junit.out"; }

echo
[ $fail = 0 ] && echo "ALL N3 CHECKS PASSED" || echo "N3 CHECKS FAILED"
exit $fail
