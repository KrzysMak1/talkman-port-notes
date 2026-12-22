#!/usr/bin/env bash
# Codex (W7) • Kontrole lokalne. Wszystkie kompilacje testowe pod blokadą.
set -euo pipefail
w=$(cd "$(dirname "$0")" && pwd)
cd "$w/../../../.."
exec 9>"$PWD/.android-build.lock"
flock 9
export LC_ALL=C.UTF-8 PYTHONDONTWRITEBYTECODE=1
unset PYTHONOPTIMIZE
export JAVA_HOME=$PROJECT/narzedzia/jdk17
export PATH="$JAVA_HOME/bin:$PWD/lumia-camera-app/sdk/build-tools/36.0.0:$PATH"
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
w1=$w/../W1-paczka-wdrozenia
w6=$w/../W6-reszta-luk
d=$w/deploy
a=$PWD/android-19
for f in "$w"/{run-checks.sh,deploy/*.sh,scripts/*.sh,tests/*.sh}; do bash -n "$f"; done
(cd "$d/new"; sha256sum -c ../new.sha256
 diff -u <(awk '{print $2}' ../new.sha256 | sort) <(find . -type f -printf '%P\n' | sort))
cmp "$d/prereq.sha256" <(cat "$w6/deploy/new.sha256" "$w/../W4-af-zoom/deploy/new.sha256")
for stage in "$w6" "$w/../W4-af-zoom"; do
    (cd "$stage/deploy/new"; sha256sum -c ../new.sha256)
done
while read -r f; do
    [ -n "$f" ] || continue
    cmp "$w/build/policy/${f##*/}" "$d/new/$f"
done <"$d/files.txt"
patch -R -F0 -s --dry-run -p1 -d "$a/kernel/mmo/msm8994" <"$w6/pending/cci-imx230-shift.patch"
patch -R -F0 -s --dry-run -p1 -d "$a" <"$w6/pending/selinux-lumia.patch"
patch -R -F0 -s --dry-run -p1 -d "$w/build/opencamera" <"$w6/pending/opencamera-v6.patch"
python3 "$w6/tests/cci_shift.py"
python3 "$w/tests/cci_shift.py"
cc -std=c11 -I"$a/device/msft/talkman/camera/sensor_ack" -Wall -Wextra -Werror "$w6/tests/cci.c" -o "$t/cci"
"$t/cci"
for f in .config Module.symvers include/generated/utsrelease.h arch/arm64/boot/talkman-camera-hill.dtb; do
    [ -n "$f" ] || continue
    cmp "$w1/build/kernel-hill/$f" "$w/build/kernel-hill/$f"
done
nm "$w/build/kernel-hill/vmlinux" >"$t/symbols"
grep ' b talkman_cci_ack_stamp$' "$t/symbols"
for i in "$w1" "$w"; do
    id=$(basename "$i")
    "$a/out/host/linux-x86/bin/unpack_bootimg" --boot_img "$i/deploy/new/boot.img" --out "$t/$id" >"$t/$id.txt"
    cmp "$i/build/kernel-hill/arch/arm64/boot/Image.gz-dtb" "$t/$id/kernel"
    test "$(stat -c%s "$i/deploy/new/boot.img")" = 10375168
done
cmp "$t/W1-paczka-wdrozenia/ramdisk" "$t/W7-latki-pending/ramdisk"
diff -u <(sed '/^kernel_size:/d' "$t/W1-paczka-wdrozenia.txt") <(sed '/^kernel_size:/d' "$t/W7-latki-pending.txt")
echo 'PASS W1/W7 ramdisk, header, DTB, ABI, CCI default off'
bash "$w/tests/policy.sh"
apk=$d/new/Aparat-Lumia-9665-w7.apk
apksigner verify --verbose --print-certs "$apk" >"$t/cert"
grep -E '^Verified using v[23] scheme .*: true$' "$t/cert" | tee "$t/verified"
test "$(wc -l <"$t/verified")" = 2
grep -Fx 'Signer #1 certificate SHA-256 digest: 25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4' "$t/cert"
aapt2 dump badging "$apk" >"$t/badging"
grep -F "package: name='org.lineageos.lumiacamera' versionCode='9665'" "$t/badging"
dexdump -l xml "$w1"/deploy/apk/*.apk >"$t/w1.xml"
dexdump -l xml "$apk" >"$t/w7.xml"
python3 - "$t" <<'PY'
from pathlib import Path
import re,sys
p=Path(sys.argv[1])
s=(p/'w7.xml').read_bytes()
new,n=re.subn(rb'<field name="ARC_V6_WIDTH_MASK"\s+type="int"\s+transient="false"\s+volatile="false"\s+static="true"\s+final="true"\s+visibility="private"\s+value="127"\s+>\s*</field>\n',b'',s)
assert n==1 and new==(p/'w1.xml').read_bytes()
print('PASS DEX ABI, private ARC_V6_WIDTH_MASK = 127')
PY
app=$PWD/lumia-camera-app
(cd "$w/build/opencamera/app"; python3 "$w/tests/unit.py" "$app") >"$w/logs/unit-final.log" 2>&1
grep '^OK (167 tests)' "$w/logs/unit-final.log"
grep '^PASS: blur' "$w/logs/unit-final.log"
python3 "$w/tests/phone.py"
python3 -u "$w/tests/transport.py"
for suite in codex-p2 neon-p3 front-colour-start; do
    file="$w/logs/$suite-final.log"
    bash "$w/../../$suite/run-checks.sh" >"$file" 2>&1 || { tail -20 "$file"; exit 1; }
    echo "PASS $suite"
done
echo 'PASS W7 offline'
