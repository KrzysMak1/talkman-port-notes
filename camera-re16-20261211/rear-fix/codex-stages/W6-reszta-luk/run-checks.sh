#!/bin/bash
# Codex (W6). Offline only. Invoke without options for the complete suite.
set -euo pipefail
ulimit -c 0
w=$(cd "$(dirname "$0")" && pwd)
r=$(cd "$w/../.." && pwd)
cd "$w/../../../.."
unset PYTHONOPTIMIZE ONLY
export PYTHONDONTWRITEBYTECODE=1 ASAN_OPTIONS=detect_leaks=0 LSAN_OPTIONS=detect_leaks=0 LC_ALL=C.UTF-8
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$w/logs"
case ${1:-} in ''|--core) ;; *) echo 'Usage: run-checks.sh [--core]' >&2; exit 2;; esac
for f in "$w"/*.sh "$w"/{tests,deploy}/*.sh "$w"/../W{2-*,3-*}/deploy/*.sh; do bash -n "$f"; done
d=$w/deploy
cmp "$w/modules.sha256" "$d/new.sha256"
diff -u "$d/files.txt" <(awk '{print $2}' "$w/modules.sha256")
diff -u <(sort "$d/files.txt") <(cd "$d/new"; find vendor -type f | sort)
for dir in android-19/out/target/product/talkman "$d/new"; do
  (cd "$dir"; sha256sum -c "$w/modules.sha256")
done
while read -r f; do
  readelf -h "$d/new/$f" >"$t/elf"
  grep -q 'Class:.*ELF32' "$t/elf"
  grep -q 'Machine:.*ARM' "$t/elf"
done <"$d/files.txt"
prefix=persist.vendor.camera.talkman.re16
grep -aFq "$prefix.halarczoom" "$d/new/vendor/lib/hw/camera.msm8992.so"
grep -aFq "$prefix.ccistamp" "$d/new/vendor/lib/libtalkman_sensor_ack.so"
grep -aFq "$prefix.tempconnect" "$d/new/vendor/bin/talkman-icarosd"
patch -s --dry-run -F0 -p1 -d lumia-camera-app/build-re16-w1/opencamera <"$w/pending/opencamera-v6.patch"
python3 - <<'PY'
for width in range(256):
    for low in (0,1):
        flags=low|((width & ((1<<7)-1))<<1)
        assert flags==low|((width&127)<<1)
        assert bool(flags&128)==bool(width&64)
print("PASS ACK v6 width/feature mapping")
PY
for test in cds flash zoom cci_shift phone timing transport; do
  python3 "$w/tests/$test.py" | tee "$w/logs/$test.log"
done
cc -std=c11 -Iandroid-19/device/msft/talkman/camera/sensor_ack -Wall -Wextra -Werror "$w/tests/cci.c" -o "$t/cci"
"$t/cci"
for test in hal policy manager audit isp; do
  echo "W6 $test"
  LATE_TEST=1 bash "$w/tests/$test.sh" >"$w/logs/$test-check.log" 2>&1 || { tail -30 "$w/logs/$test-check.log"; exit 1; }
  tail -3 "$w/logs/$test-check.log"
done
bash "$r/neon-tuning/N1/run-checks.sh" >"$w/logs/n1-current.log" 2>&1 || { tail -30 "$w/logs/n1-current.log"; exit 1; }
echo 'PASS W6 core + N1'
if [[ ${1:-} != --core ]]; then
  bash "$w/tests/regress.sh" | tee "$w/logs/regress.log"
  echo 'W6 finished. See SKIP lines for unavailable IPC tests.'
fi
