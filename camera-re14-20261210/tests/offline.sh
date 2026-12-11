#!/usr/bin/env bash
set -euo pipefail

D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/.."
build=$(mktemp -d /tmp/talkman-re14-offline.XXXXXX)
trap 'rm -rf "$build"' EXIT
camera=android-19/device/msft/talkman/camera
af=$camera/windows_af
cc -std=c11 -O2 -Wall -Wextra -Werror -pthread -I"$camera/sensors/imx230_long_exposure" -I"$af" \
    "$D/tests/test_policy.c" -o "$build/test-policy"
"$build/test-policy"
echo 'PASS selector, four phase geometry models and far DAC direction'

export PYTHONPATH="$PWD/windows-rear-camera-20261030/pythonlib:$PWD/camera-parity-20261113/full-plan/hdr-research-20261115/venv/lib/python3.14/site-packages${PYTHONPATH:+:$PYTHONPATH}"
python3.14 -B "$D/tests/replay_picker.py"

rdi=camera-re12-20261207/pdaf-fix/tests
logs=camera-12l-20261129
mkdir "$build/rdi"
python3 -B "$rdi/rdi_logs.py" --extract-prefixes "$build/rdi" \
    "$logs/measure-v22/A-pdafall0/logcat.txt" \
    "$logs/measure-v22/C-pdafall1-cfg22/logcat.txt" \
    "$logs/smoke-v22-trace/logcat.txt" \
    "$logs/af-diag-20261207/pdafinit.txt" "$logs/af-diag-20261207/aflog2.txt" \
    > "$build/rdi-summary.txt"
cc -std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$af" \
    "$rdi/test_rdi.c" -o "$build/test-rdi"
"$build/test-rdi" camera-resume-20261104/nvm/original-parsed-nvm.bin \
    "$build/rdi"/{A-pdafall0-logcat-line80569-frame3,af-diag-20261207-pdafinit-line58-frame1136,smoke-v22-trace-logcat-line2862-frame3,C-pdafall1-cfg22-logcat-line1760-frame3,af-diag-20261207-aflog2-line48-frame13}.bin

cc -std=c11 -O2 -Wall -Wextra -Werror -ffp-contract=off -I"$af" \
    camera-re3-20261130/tests/test_pdaf.c -o "$build/test-legacy-pdaf"
"$build/test-legacy-pdaf"
python3 -B "$D/tests/syntax.py"

# Patch chain: the tree equals 01 + 02 + 03. Undo 03 and 02, check that 01
# reverses cleanly (fuzz 0), then re-apply 02 and 03 and compare bytewise
# with the tree.
chain="$build/chain"
mkdir "$chain"
files=$(grep -h '^+++ b/' "$D"/patches/0[123]-*.patch | sed 's|^+++ b/||' | sort -u)
for f in $files; do mkdir -p "$chain/$(dirname "$f")"; cp "$f" "$chain/$f"; done
(cd "$chain" &&
    patch -R -s -p1 --fuzz=0 < "$D/patches/03-camif-fix.patch" &&
    patch -R -s -p1 --fuzz=0 < "$D/patches/02-review-fixes.patch" &&
    patch -R -s -p1 --fuzz=0 --dry-run < "$D/patches/01-native-imx230-v26.patch" &&
    patch -s -p1 --fuzz=0 < "$D/patches/02-review-fixes.patch" &&
    patch -s -p1 --fuzz=0 < "$D/patches/03-camif-fix.patch")
for f in $files; do cmp "$chain/$f" "$f"; done
echo 'PASS patch chain 01+02+03: reverse 03 and 02, reverse 01 dry-run, re-apply 02 and 03, bytewise equal'
