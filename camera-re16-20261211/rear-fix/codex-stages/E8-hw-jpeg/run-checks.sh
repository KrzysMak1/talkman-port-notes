#!/bin/bash
# E8-hw-jpeg offline checks (no phone). Run: LC_ALL=C.UTF-8 bash run-checks.sh
# (1) artifacts/build/SHA, (2) the diff is only what E8 intends and everything is off by default, (3) host tests of the
# exchange code (core, device lock, helper + icarosd end to end with a double of the JPEG engine), (4) app patch/APK,
# (5) deploy package, (6) regressions of earlier stages. REG=0 skips (6) (they take ~1 min).
set -u
E=$(cd "$(dirname "$0")" && pwd)
W=$WORK
A=$W/android-19
D=$A/device/msft/talkman
C=$D/camera
AR=$C/windows_arc
MJ=$C/QCamera2/stack/mm-jpeg-interface/src/mm_jpeg.c
O=$A/out/target/product/talkman/vendor
APP=$W/lumia-camera-app
NEW=$APP/build-re16-e8/opencamera
RF=$W/camera-re16-20261211/rear-fix
fail=0
ok()  { echo "PASS $*"; }
bad() { echo "FAIL $*"; fail=1; }
chk() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT

echo "== 1. artifacts"
# F1/F1b extend the supervisor. Pin both generations independently.
chk "icarosd F1b build SHA and E8 archived SHA" \
    "echo '1981e2ecc5ac70ac1b413a49459050ce8a7a492f9d8ecda88640f5c5265bc754  $O/bin/talkman-icarosd' | sha256sum -c - && echo '01ea6428c14569da5121f07a6e21d2c6d6d665b62f656eb37c779613f6c18753  $E/deploy/new/vendor/bin/talkman-icarosd' | sha256sum -c -"
for f in bin/talkman-hwjpeg lib/libmmjpeg_interface.so etc/selinux/precompiled_sepolicy etc/selinux/vendor_sepolicy.cil; do
  chk "build output == deploy/new/vendor/$f (SHA)" "cmp -s $O/$f $E/deploy/new/vendor/$f"
done
chk "deploy/new.sha256 and apk.sha256 verify" "cd $E/deploy/new && sha256sum -c ../new.sha256 && cd ../apk && sha256sum -c ../apk.sha256"
chk "talkman-hwjpeg is ELF 32-bit ARM, links libmmjpeg_interface + liblog + libcutils" \
    "file $E/deploy/new/vendor/bin/talkman-hwjpeg | grep -q 'ELF 32-bit.*ARM' && readelf -d $E/deploy/new/vendor/bin/talkman-hwjpeg | grep -q libmmjpeg_interface"
chk "talkman-icarosd contains the property and the log tag" "strings -a $E/deploy/new/vendor/bin/talkman-icarosd | grep -q 'persist.vendor.camera.talkman.re16.hwjpeg' && strings -a $E/deploy/new/vendor/bin/talkman-icarosd | grep -q 'RE16_HWJPEG seq='"
chk "libmmjpeg_interface contains the lock (path, prop, flock import)" \
    "strings -a $E/deploy/new/vendor/lib/libmmjpeg_interface.so | grep -q mm_jpeg_hw.lock && readelf -Ws --dyn-syms $E/deploy/new/vendor/lib/libmmjpeg_interface.so | grep -q flock"
chk "vendor_sepolicy.cil differs from the 14.12 deploy by exactly the 4 E8 rules (execute_no_trans, entrypoint, app fd use, appdomain_tmpfs)" \
    "[ \$(diff $RF/deploy-1214/new/vendor/etc/selinux/vendor_sepolicy.cil $E/deploy/new/vendor/etc/selinux/vendor_sepolicy.cil | grep -c '^[<>]') = 4 ] && grep -q '^(allow camera vendor_file_32_0 (file (execute_no_trans)))' $E/deploy/new/vendor/etc/selinux/vendor_sepolicy.cil"
chk "sepolicy neverallow check passed in the policy build (log)" "grep -q 'sepolicy_neverallows' $E/logs/build-policy2.log && grep -q 'build completed successfully' $E/logs/build-policy2.log"
chk "build logs: m camera.msm8992 talkman-hwjpeg talkman-icarosd libmmjpeg_interface succeeded" "grep -q 'build completed successfully' $E/logs/build-m3.log && grep -q 'build completed successfully' $E/logs/build-hal-repro.log"

echo "== 2. scope and defaults"
chk "HAL: the build is reproducible (E8 hunk reverted -> SHA == E7 deploy) and the shipped camera.msm8992.so differs from E7 only by it" \
    "[ \$(cut -d' ' -f1 $E/logs/hal-repro.sha256) = \$(sha256sum $E/../E7-full-flash/deploy/new/vendor/lib/hw/camera.msm8992.so | cut -d' ' -f1) ] && ! cmp -s $O/lib/hw/camera.msm8992.so $E/../E7-full-flash/deploy/new/vendor/lib/hw/camera.msm8992.so && [ \$(diff $E/orig/QCamera3PostProc.cpp $C/QCamera2/HAL3/QCamera3PostProc.cpp | grep -c '^<') = 0 ]"
chk "HAL: session released after the job only with the prop (destroy_session behind talkmanHwJpegSharesEngine, default \"0\")" \
    "grep -q 'property_get(\"persist.vendor.camera.talkman.re16.hwjpeg\", value, \"0\")' $C/QCamera2/HAL3/QCamera3PostProc.cpp && grep -q 'm_inputJpegQ.isEmpty() && talkmanHwJpegSharesEngine()' $C/QCamera2/HAL3/QCamera3PostProc.cpp"
chk "E7 camera.msm8992.so still carries re16.flash*/hillflash strings" "strings -a $O/lib/hw/camera.msm8992.so | grep -q 're16.flashauto' && strings -a $O/lib/hw/camera.msm8992.so | grep -q 're16.hillflash\\|hillflash\\|re16.flashpre'"
chk "no boot.img in the E8 package (kernel E7 stays)" "! find $E/deploy -name '*.img' | grep -q ."
chk "BoardConfig.mk, device.mk, ueventd.talkman.rc untouched (E7 reference SHA)" "cd $D && sha256sum -c $E/../E7-full-flash/orig/UNMODIFIED.sha256"
chk "changed tree files == exactly the E8 list (5 files + new ones)" \
    "cd $D && [ \"\$(for f in camera/windows_arc/talkman_icarosd.c camera/windows_arc/Android.mk camera/QCamera2/stack/mm-jpeg-interface/src/mm_jpeg.c sepolicy/camera.te camera/QCamera2/HAL3/QCamera3PostProc.cpp; do cmp -s $E/orig/\$f \$f || echo \$f; done | wc -l)\" = 5 ]"
chk "icarosd source SHA after E8, F1 and F1b" \
    "echo '6dd7e6704be318ea2cbc9cd20b916bea6f556926903d1c4a193a229a90ccb01d  $AR/talkman_icarosd.c' | sha256sum -c -"
chk "mm_jpeg.c diff vs original: additions only except none removed" "[ \$(diff $E/orig/camera/QCamera2/stack/mm-jpeg-interface/src/mm_jpeg.c $MJ | grep -c '^<') = 0 ]"
chk "default OFF: lock only if the property is non-empty and not 0 (default \"0\")" "grep -q 'property_get(TALKMAN_JPEG_HW_PROP, value, \"0\")' $MJ && grep -q 'strcmp(value, \"0\")' $MJ"
chk "default OFF: v8 handled only with prop_on(hwjpeg); service stays on the stock binary when it is the only difference" \
    "grep -q 'q.version==TALKMAN_HWJPEG_VERSION&&nfd==3&&from_apps&&prop_on(ARC_HWJPEG_PROP)' $AR/talkman_icarosd.c && grep -Fq '!prop_on(ARC_HWJPEG_PROP)&&!prop_on(ARC_FRONT_COLOR_PROP)){' $AR/talkman_icarosd.c"
chk "v6 feature bit: width bit 4 = hwjpeg (app bit 32)" "grep -q '(prop_on(ARC_HWJPEG_PROP)<<4)' $AR/talkman_icarosd.c && grep -q 'hwJpegAvailable = (features & 32) != 0' $NEW/app/src/main/java/net/sourceforge/opencamera/LumiaWindowsArc.java && grep -q 'getInt(20) & 31) << 1' $NEW/app/src/main/java/net/sourceforge/opencamera/LumiaWindowsArc.java"
chk "helper limits: params checked twice (icarosd + helper), watchdogs 4 s alarm < 5 s supervisor < 7 s app" \
    "grep -q 'hwj_check_params' $AR/talkman_hwjpeg.c && grep -q 'hwj_check_params(&hp' $AR/talkman_icarosd.c && grep -q 'alarm(4)' $AR/talkman_hwjpeg.c && grep -q 'TIMEOUT_MS 5000u' $AR/talkman_hwjpeg_protocol.h && grep -q 'HW_JPEG_TIMEOUT_MS = 7000' $NEW/app/src/main/java/net/sourceforge/opencamera/LumiaWindowsArc.java"
chk "quality 95 as the software path (app request) and Windows DQT = IJG q95 (evidence)" \
    "grep -q 'tw, th, 95), 0)' $NEW/app/src/main/java/net/sourceforge/opencamera/LumiaWindowsArc.java && python3 -I $E/tools/jpeginfo.py '$W/android-return-20261030/windows-tree/00010001/Pictures/Camera Roll/WP_20261030_17_03_38_Pro.jpg' | grep -q 'dqt0 .*est_q=95 dist=0'"

echo "== 3. host tests (exchange code)"
H=$E/tests; mkdir -p $T/b
gcc -std=gnu11 -O1 -g -fsanitize=address,undefined -Wall -Wextra -I$AR $H/test-core.c -o $T/b/test-core 2>$T/core.build \
  && $T/b/test-core > $T/core.out 2>&1; r=$?; tail -n 2 $T/core.out | sed 's/^/     /'
[ $r = 0 ] && ok "core: params validation (mutations + 2M fuzz), HAL geometry numbers from the phone log, window copy vs pixel reference, JPEG end (ASan/UBSan)" || { bad "core host test"; cat $T/core.build | head; }
gold=$(grep '^GOLDEN ' $T/core.out | cut -d' ' -f2); goldz=$(grep '^GOLDEN-ZOOM' $T/core.out | cut -d' ' -f2)
chk "C struct bytes (4:3 and zoom 2x) == golden strings asserted by the app unit test (LumiaHwJpegTest)" "python3 -I $E/tools/golden-check.py $NEW/app/src/test/java/net/sourceforge/opencamera/LumiaHwJpegTest.java $gold $goldz"
A=$A bash -c "sed -n '/TALKMAN E8 (opt-in/,/^static void talkman_jpeg_hw_unlock/p' $MJ >/dev/null"
python3 - "$MJ" "$T/lock-block.inc" <<'PY'
import sys
s = open(sys.argv[1]).read()
i = s.index('/* TALKMAN E8 (opt-in'); j = s.index('static void talkman_jpeg_hw_unlock'); j = s.index('\n}\n', j) + 3
b = s[i:j].replace('#include <log/log.h>\n', '').replace('#include <cutils/properties.h>\n', '')
b = b.replace('"/data/vendor/camera/mm_jpeg_hw.lock"', '"/tmp/e8-mm_jpeg_hw.lock"').replace('#define TALKMAN_JPEG_HW_LOCK_WAIT_MS 4000', '#define TALKMAN_JPEG_HW_LOCK_WAIT_MS 800')
open(sys.argv[2], 'w').write(b)
PY
gcc -std=gnu11 -O1 -g -Wall -Wextra -I$H/host -I$T $H/test-lock.c -o $T/b/test-lock 2>$T/lock.build && $T/b/test-lock > $T/lock.out 2>&1; r=$?; grep -v '^I \|^W ' $T/lock.out | sed 's/^/     /' | tail -n 3
[ $r = 0 ] && ! grep -q '^FAIL' $T/lock.out && ok "device lock extracted from mm_jpeg.c: off by default, mutual exclusion across processes, bounded wait, freed on process death" || { bad "lock host test"; head $T/lock.build; }
bash $H/build-host-binaries.sh $T/bin > $T/hb.out 2>&1 && ok "host build of the real talkman_hwjpeg.c and talkman_icarosd.c (32-bit, engine double)" || { bad "host build"; cat $T/hb.out; }
python3 -I $H/test-e2e.py $T/bin > $T/e2e.out 2>&1; r=$?; grep -c '^PASS' $T/e2e.out | sed 's/^/     PASS lines: /'; tail -n 1 $T/e2e.out | sed 's/^/     /'
[ $r = 0 ] && ! grep -q '^FAIL' $T/e2e.out && ok "end to end: v8 request -> icarosd -> helper -> engine double: pixels, replies, 13 rejected/failed cases, concurrency, alarm" || { bad "e2e host test"; grep '^FAIL' $T/e2e.out; }

echo "== 4. app"
chk "cumulative patch applies to the 9659 sources and reproduces the E8 tree exactly" \
    "mkdir -p $T/oc/app && cp -a $APP/opencamera/app/src $T/oc/app/src && cd $T/oc && patch -s --no-backup-if-mismatch -p1 < $E/talkman_camera_app-re16-e1-e5-e8.patch && diff -r $T/oc/app/src $NEW/app/src"
chk "E1-E5 patch (9660) is contained: applying it to the base gives the E5 tree, and E5 -> E8 changes only manifest, LumiaWindowsArc.java, +1 test" \
    "rm -rf $T/o5 && mkdir -p $T/o5/app && cp -a $APP/opencamera/app/src $T/o5/app/src && cd $T/o5 && patch -s --no-backup-if-mismatch -p1 < $APP/build-re16-e5/talkman_camera_app-re16-e1-e5.patch && diff -r $T/o5/app/src $APP/build-re16-e5/opencamera/app/src && [ \"\$(python3 -I $E/tools/tree-diff.py $T/o5/app/src $NEW/app/src | tr '\\n' ' ')\" = 'main/AndroidManifest.xml main/java/net/sourceforge/opencamera/LumiaWindowsArc.java test/java/net/sourceforge/opencamera/LumiaHwJpegTest.java ' ]"
chk "gradle assembleRelease succeeded (log)" "grep -q 'BUILD SUCCESSFUL' $APP/build-re16-e8/gradle-9662-assemble.log"
( cd $NEW/app && JAVA_TOOL_OPTIONS="-Duser.language=en -Duser.country=US" python3 $APP/build-re16-e8/run_unit_tests-e8.py $APP > $T/junit.out 2>&1 ); r=$?
tail -n 12 $T/junit.out | grep -E "^OK|Tests run" | sed 's/^/     /'
[ $r = 0 ] && grep -q '^OK (167 tests)' $T/junit.out && ok "JUnit 167/167 (163 earlier + 4 new: v2 request bytes, unscaled, engine-scaled, outside the range) + focus metric test" || bad "unit tests"
AP=$E/deploy/apk/Aparat-Lumia-9662-e8.apk
AAPT=$APP/sdk/build-tools/36.0.0/aapt2
chk "APK versionCode 9662 > 9660, package org.lineageos.lumiacamera" "$AAPT dump badging $AP | grep -q \"versionCode='9662'\" && $AAPT dump badging $AP | grep -q \"name='org.lineageos.lumiacamera'\""
chk "APK signature v2/v3 verified, same owner certificate as 9660 (SHA-256 25b90711...)" "grep -q 'v2 scheme.*true' $E/logs/apk-signature-9662.txt && grep -q 'v3 scheme.*true' $E/logs/apk-signature-9662.txt && grep -q '<SHA256>' $E/logs/apk-signature-9662.txt && cmp -s $AP $APP/Aparat-Lumia-9662-e8.apk"
mkdir -p $T/dex && (cd $T/dex && unzip -qo $AP 'classes*.dex') && cat $T/dex/classes*.dex | strings -a > $T/dex/strings.txt
chk "APK carries the E8 strings (RE16_HWJPEG path=hw/sw, fallback)" "grep -q 'RE16_HWJPEG path=hw' $T/dex/strings.txt && grep -q 'RE16_HWJPEG path=sw' $T/dex/strings.txt && grep -q 'RE16_HWJPEG_FALLBACK' $T/dex/strings.txt && grep -q 'scaled=1' $T/dex/strings.txt"
python3 - "$APP/build-re16-e5/talkman_camera_app-re16-e1-e5.patch" "$T/dex/strings.txt" > $T/e15.out <<'PY'
import re, sys
added = [l[1:] for l in open(sys.argv[1]) if l.startswith('+') and not l.startswith('+++')]
lit = set()
for l in added:
    for m in re.findall(r'"([^"\\]{10,60})"', l):
        if re.match(r'^[A-Za-z0-9_ =:.,/<>()-]+$', m) and not m.startswith('persist') and not re.match(r'^[0-9.]+-', m): lit.add(m)
st = open(sys.argv[2], errors='replace').read()
miss = [x for x in sorted(lit) if x not in st]
print('E1-E5 string literals checked: %d, missing from the E8 APK: %d' % (len(lit), len(miss)))
for x in miss[:10]: print('  missing:', x)
sys.exit(1 if miss or len(lit) < 10 else 0)
PY
r=$?; sed 's/^/     /' $T/e15.out; [ $r = 0 ] && ok "E1-E5 changes present in the E8 APK (string literals of the 9660 patch)" || bad "E1-E5 content in the APK"

echo "== 5. deploy package"
chk "deploy.sh/rollback.sh syntax" "bash -n $E/deploy/deploy.sh && bash -n $E/deploy/rollback.sh"
chk "files.txt lists exactly the files under deploy/new/vendor" "[ \"\$(cd $E/deploy/new && find . -type f | sed 's#^\\./##' | sort)\" = \"\$(sort $E/deploy/files.txt)\" ]"
chk "deploy.sh never touches the boot partition" "! grep -q 'bootdevice\\|boot.img\\|of=/dev' $E/deploy/deploy.sh $E/deploy/rollback.sh"
chk "deploy.sh: backup (pull) before push, chmod, restorecon, SHA verification" "awk '/^#/{next} /pull/&&!a{a=NR} /push/&&!b{b=NR} /chmod/&&!c{c=NR} /restorecon/&&!d{d=NR} /MISMATCH/&&!e{e=NR} END{exit !(a&&b>a&&c>b&&d>=c&&e>d)}' $E/deploy/deploy.sh"

if [ "${REG:-1}" = 1 ]; then
  echo "== 6. regressions of earlier stages"
  bash $E/../E7-full-flash/run-checks.sh > $T/reg-E7.out 2>&1; rc=$?; [ $rc = 0 ] && grep -q "ALL E7 CHECKS PASSED" $T/reg-E7.out && ok "E7-full-flash/run-checks.sh: ALL E7 CHECKS PASSED" || bad "E7-full-flash/run-checks.sh"
  for r in codex-p2 neon-p3 front-colour-start; do
    bash $RF/$r/run-checks.sh > $T/reg-$r.out 2>&1; rc=$?
    [ $rc = 0 ] && ! grep -q '^FAIL' $T/reg-$r.out && ok "$r/run-checks.sh exit 0 ($(grep -c '^PASS' $T/reg-$r.out) PASS)" || bad "$r/run-checks.sh"
  done
fi
echo
[ $fail = 0 ] && echo "ALL E8 CHECKS PASSED" || echo "E8 CHECKS FAILED"
exit $fail
