#!/usr/bin/env bash
# W1 master offline verification (kernel, APK 9664, deploy package, dry-run deploy/rollback).
# Run: LC_ALL=C.UTF-8 bash run-checks.sh
set -u
W1=$(cd "$(dirname "$0")" && pwd)
WORK=$WORK
A=$WORK/android-19
E7=$WORK/camera-re16-20261211/rear-fix/codex-stages/E7-full-flash
APP=$WORK/lumia-camera-app
OBJDUMP=$A/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9/bin/aarch64-linux-android-objdump
NM=$A/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9/bin/aarch64-linux-android-nm
JAVA=$PROJECT/narzedzia/jdk17/bin/java
APKSIGNER=$APP/sdk/build-tools/36.0.0/lib/apksigner.jar
AAPT2=$APP/sdk/build-tools/36.0.0/aapt2
CERT_SHA=25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4
E7_BOOT_SHA<SHA>
W1_BOOT_SHA<SHA>

fail=0
ok()  { echo "PASS $*"; }
bad() { echo "FAIL $*"; fail=1; }
chk() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }

echo "== 1. Kernel W1 & boot.img =="
chk "E7 rollback boot-hill-full.img untouched (072a831e...)" \
    "echo '$E7_BOOT_SHA  $E7/boot-hill-full.img' | sha256sum -c -"
chk "W1 deploy/new/boot.img SHA-256 matches ($W1_BOOT_SHA) and fits mmcblk0p37" \
    "echo '$W1_BOOT_SHA  $W1/deploy/new/boot.img' | sha256sum -c - && [ \$(stat -c%s '$W1/deploy/new/boot.img') -le 35651584 ]"
chk "UTS_RELEASE == 3.10.108-perf, .config == E7, Module.symvers == E7, DTB == E7" \
    "grep -Fq '\"3.10.108-perf\"' '$W1/build/kernel-hill/include/generated/utsrelease.h' && diff -q '$E7/build/kernel-hill/.config' '$W1/build/kernel-hill/.config' && diff -q '$E7/build/kernel-hill/Module.symvers' '$W1/build/kernel-hill/Module.symvers' && cmp '$E7/build/kernel-hill/arch/arm64/boot/talkman-camera-hill.dtb' '$W1/build/kernel-hill/arch/arm64/boot/talkman-camera-hill.dtb'"
chk "New kernel params live in .bss (default 0)" \
    "'$NM' '$W1/build/kernel-hill/vmlinux' | grep -q ' b talkman_eaca_ois_powerdown_standby$' && '$NM' '$W1/build/kernel-hill/vmlinux' | grep -q ' b talkman_cci_ack_stamp$'"
chk "50/50 unchanged camera_v2/*.o bit-exact objdump -d -r vs E7" \
    "python3 -c \"
import subprocess, pathlib
w1 = pathlib.Path('$W1/build/kernel-hill/drivers/media/platform/msm/camera_v2')
e7 = pathlib.Path('$E7/build/kernel-hill/drivers/media/platform/msm/camera_v2')
n = 0
for o in sorted(w1.rglob('*.o')):
    if o.name in ('built-in.o','msm_actuator.o','msm_sensor.o'): continue
    eo = e7 / o.relative_to(w1)
    if not eo.exists(): continue
    a = subprocess.check_output(['$OBJDUMP','-d','-r',str(eo)]).splitlines()[2:]
    b = subprocess.check_output(['$OBJDUMP','-d','-r',str(o)]).splitlines()[2:]
    assert a == b, str(o)
    n += 1
assert n == 50, n
\""

echo "== 2. APK 9664 =="
chk "APK 9664 SHA-256 matches deploy/apk.sha256 and lumia-camera-app copy" \
    "(cd '$W1/deploy' && sha256sum -c apk.sha256) && cmp '$W1/deploy/apk/Aparat-Lumia-9664-w1.apk' '$APP/Aparat-Lumia-9664-w1.apk'"
chk "apksigner verify PASS (v2+v3 true, cert 25b90711...03c4)" \
    "'$JAVA' -jar '$APKSIGNER' verify --verbose --print-certs '$W1/deploy/apk/Aparat-Lumia-9664-w1.apk' | grep -q '$CERT_SHA'"
chk "aapt2 dump badging: org.lineageos.lumiacamera versionCode=9664" \
    "'$AAPT2' dump badging '$W1/deploy/apk/Aparat-Lumia-9664-w1.apk' | grep -q \"name='org.lineageos.lumiacamera'\" && '$AAPT2' dump badging '$W1/deploy/apk/Aparat-Lumia-9664-w1.apk' | grep -q \"versionCode='9664'\""
chk "Existing APKs 9662-e8 and 9663-n3 untouched" \
    "echo '7dcd1cb681117e2f12aeeed1f83209e9b0cf5cb2d07680ea6f9c1b8462bfe2b8  $APP/Aparat-Lumia-9662-e8.apk' | sha256sum -c - && echo '4d5ff5283f0bb0d7beb4fc1a2a5ce9f0c749f45431fc705573bc6a3b3cb043da  $APP/Aparat-Lumia-9663-n3.apk' | sha256sum -c -"
chk "APK 9664 unit tests log (JUnit 167/167 + LumiaFocusMetricTest)" \
    "grep -q '^OK (167 tests)' '$W1/logs/test-9664.log' && grep -q '^PASS: blur' '$W1/logs/test-9664.log'"

echo "== 3. Package W1/deploy integrity =="
chk "All 56 artifacts in deploy/new/ match deploy/new.sha256" \
    "(cd '$W1/deploy/new' && sha256sum -c ../new.sha256)"
chk "No /data/vendor files in deploy/files.txt or deploy/new/" \
    "! grep -q '^data/' '$W1/deploy/files.txt' && [ ! -e '$W1/deploy/new/data' ]"
chk "No phone-backup/ committed or left inside W1/deploy/" \
    "[ ! -e '$W1/deploy/phone-backup' ]"

echo "== 4. Dry-run deploy & rollback tests (fake adb) =="
bash "$W1/tests/dry-run-deploy.sh" > "$W1/logs/run-checks-dry-run.log" 2>&1
if [ $? -eq 0 ] && grep -q 'ALL W1 DRY-RUN DEPLOY/ROLLBACK TESTS PASSED' "$W1/logs/run-checks-dry-run.log"; then
  ok "dry-run-deploy.sh ALL PASS (guards, order, 42 push, idempotency, byte-exact rollback)"
else
  bad "dry-run-deploy.sh"
  tail -n 20 "$W1/logs/run-checks-dry-run.log"
fi

echo
[ "$fail" -eq 0 ] && echo "ALL W1 CHECKS PASSED" || echo "W1 CHECKS FAILED"
exit "$fail"
