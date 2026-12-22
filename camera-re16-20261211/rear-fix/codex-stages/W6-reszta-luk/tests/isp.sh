#!/bin/bash
set -euo pipefail
w=$(cd "$(dirname "$0")/.." && pwd)
cd "$w/../../../.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
export PYTHONDONTWRITEBYTECODE=1 LSAN_OPTIONS=detect_leaks=0
f4=$(echo "$w"/../F4-*/run-checks.sh)
# Exercise the F4 shader and captured frame tests. W1 later shipped different sepolicy.
sed '/^python3 .*tests\/verify.py/,$d' "$f4" >"$t/f4"
bash -c 'source "$1"' "$f4" "$t/f4"
f7=$(echo "$w"/../F7-*/tests/host.sh)
# Compile directly against current W1 sources instead of reconstructing the old N1 patch.
sed '/^bash .*pending.sh/c cp "$c/windows_gamma/"{isp_ioctl_observer.c,isp_re16_ioctl.h} "$tmp/"'  "$f7" >"$t/f7"
bash -c 'source "$1"' "$f7" "$t/f7"
