#!/usr/bin/env bash
set -euo pipefail

D=$(cd "$(dirname "$0")/../../../camera-re15-20261210" && pwd)
cd "$D/.."
build=$(mktemp -d /tmp/talkman-re15-offline.XXXXXX)
trap 'rm -rf "$build"' EXIT
camera=android-19/device/msft/talkman/camera
af=$camera/windows_af
cc -std=c11 -O2 -Wall -Wextra -Werror -pthread -I"$camera/sensors/imx230_long_exposure" -I"$af" \
    "$D/tests/test_policy.c" -o "$build/test-policy"
C27_FRAME3_HEX="$D/tests/c27-dcc12-frame3.hex" "$build/test-policy"
echo 'PASS selector, aligned phase geometry, RAW8/RAW10 DT36 compaction, far DAC direction'

export PYTHONPATH="$PWD/windows-rear-camera-20261030/pythonlib:$PWD/camera-parity-20261113/full-plan/hdr-research-20261115/venv/lib/python3.14/site-packages${PYTHONPATH:+:$PYTHONPATH}"
python3.14 -B "$D/tests/replay_picker.py"

rdi=camera-re12-20261207/pdaf-fix/tests; p0=camera-re16-20261211/p0-af/tests
logs=camera-12l-20261129
mkdir "$build/rdi"
python3 -B "$rdi/rdi_logs.py" --extract-prefixes "$build/rdi" \
    "$logs/measure-v22/A-pdafall0/logcat.txt" \
    "$logs/measure-v22/C-pdafall1-cfg22/logcat.txt" \
    "$logs/smoke-v22-trace/logcat.txt" \
    "$logs/af-diag-20261207/pdafinit.txt" "$logs/af-diag-20261207/aflog2.txt" \
    > "$build/rdi-summary.txt"
cc -std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$af" \
    "$p0/test_rdi.c" -o "$build/test-rdi"
"$build/test-rdi" camera-resume-20261104/nvm/original-parsed-nvm.bin \
    "$build/rdi"/{A-pdafall0-logcat-line80569-frame3,af-diag-20261207-pdafinit-line58-frame1136,smoke-v22-trace-logcat-line2862-frame3,C-pdafall1-cfg22-logcat-line1760-frame3,af-diag-20261207-aflog2-line48-frame13}.bin

cc -std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$af" \
    camera-re3-20261130/tests/test_pdaf.c -o "$build/test-legacy-pdaf"
"$build/test-legacy-pdaf"
python3 -B camera-re14-20261210/tests/syntax.py

# Patch chain: tree = RE14 01+02+03 + RE15 04. Reverse 04 (fuzz 0), then
# check the RE14 chain on that state, re-apply 04 and compare bytewise.
chain="$build/chain"
mkdir "$chain"
P14=camera-re14-20261210/patches
files=$(grep -h '^+++ b/' "$P14"/0[123]-*.patch "$D"/patches/0[45]-*.patch | sed 's|^+++ b/||' | sort -u)
for f in $files; do mkdir -p "$chain/$(dirname "$f")"; cp "$f" "$chain/$f"; done
(cd "$chain" &&
    patch -R -s -p1 --fuzz=0 < "$D/patches/05-pdaf-grid-diag.patch" &&
    patch -R -s -p1 --fuzz=0 < "$D/patches/04-pdaf-raw8-roi-align.patch" &&
    patch -R -s -p1 --fuzz=0 < "$OLDPWD/$P14/03-camif-fix.patch" &&
    patch -R -s -p1 --fuzz=0 < "$OLDPWD/$P14/02-review-fixes.patch" &&
    patch -R -s -p1 --fuzz=0 --dry-run < "$OLDPWD/$P14/01-native-imx230-v26.patch" &&
    patch -s -p1 --fuzz=0 < "$OLDPWD/$P14/02-review-fixes.patch" &&
    patch -s -p1 --fuzz=0 < "$OLDPWD/$P14/03-camif-fix.patch" &&
    patch -s -p1 --fuzz=0 < "$D/patches/04-pdaf-raw8-roi-align.patch" &&
    patch -s -p1 --fuzz=0 < "$D/patches/05-pdaf-grid-diag.patch")
for f in $files; do cmp "$chain/$f" "$f"; done
echo 'PASS patch chain 01+02+03+04+05: reverse to 01 dry-run, re-apply, bytewise equal'
