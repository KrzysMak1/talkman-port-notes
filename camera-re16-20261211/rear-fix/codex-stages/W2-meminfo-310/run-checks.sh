#!/usr/bin/env bash
# W2 offline verification (no Android build, no real device/adb).
set -euo pipefail
W2=$(cd "$(dirname "$0")" && pwd)
WORK=$(cd "$W2/../../../.." && pwd)
OUT="$WORK/android-19/out/target/product/talkman"
ARC="$WORK/android-19/device/msft/talkman/camera/windows_arc"
HAL3="$WORK/android-19/device/msft/talkman/camera/QCamera2/HAL3"
N5="$WORK/camera-re16-20261211/rear-fix/neon-tuning/N5-worker-zsl"
N6="$WORK/camera-re16-20261211/rear-fix/neon-tuning/N6-wejscia-arc"
F11="$WORK/camera-re16-20261211/rear-fix/codex-stages/F11-n5-poprawki"

echo "=== W2 run-checks.sh ==="

echo "[1/7] Verify W2 modules.sha256, deploy/new.sha256, ARM32 ELF headers, preserved binaries"
(cd "$OUT" && sha256sum -c "$W2/modules.sha256")
(cd "$W2/deploy/new" && sha256sum -c "$W2/deploy/new.sha256")
cmp -s "$OUT/vendor/lib/hw/camera.msm8992.so" "$W2/deploy/new/vendor/lib/hw/camera.msm8992.so"
cmp -s "$OUT/vendor/bin/talkman-icarosd" "$W2/deploy/new/vendor/bin/talkman-icarosd"
for elf in \
  "$OUT/vendor/lib/hw/camera.msm8992.so" \
  "$OUT/vendor/bin/talkman-icarosd" \
  "$OUT/vendor/bin/talkman-icaros-worker"
do
  readelf -h "$elf" | awk '/Class:.*ELF32/ { b=1 } /Machine:.*ARM/ { a=1 } END { exit !(b && a) }'
done
test "$(sha256sum "$OUT/vendor/bin/talkman-icaros-worker" | cut -c1-16)" = "ee0a14b75deff70d"
test "$(sha256sum "$OUT/vendor/bin/talkman-icaros-direct-analyzer" | cut -c1-16)" = "100803b4a73a0792"

echo "[2/7] Verify W2 binary markers, static precedence (arcwin1to1 > arcframe3a), zero-impact, SELinux"
HAL="$OUT/vendor/lib/hw/camera.msm8992.so"
DAEMON="$OUT/vendor/bin/talkman-icarosd"
for m in "RE16_MEMAVAIL source=estimated-3.10 who=hal" "Active(file):" "Inactive(file):" "SReclaimable:" \
         "RE16_ZSL_SESSION" "app-raw-stream" "native-still"; do
  grep -aFq "$m" "$HAL" || { echo "missing '$m' in camera.msm8992.so"; exit 1; }
done
for m in "RE16_MEMAVAIL source=estimated-3.10 who=icarosd" "Active(file):" "Inactive(file):" "SReclaimable:"; do
  grep -aFq "$m" "$DAEMON" || { echo "missing '$m' in talkman-icarosd"; exit 1; }
done
# Verify QCamera3HWI.cpp precedence: talkmanArcWin1to1Enabled() in if, ARC_FRAME_PROP in else if
python3 - <<PY
from pathlib import Path
src = Path("$HAL3/QCamera3HWI.cpp").read_text()
assert "if (talkmanArcWin1to1Enabled()) {" in src
i1 = src.index("if (talkmanArcWin1to1Enabled()) {")
i2 = src.index("else if (property_get_int32(ARC_FRAME_PROP, 0) == 1 && !flash)", i1)
assert i2 - i1 < 1800, f"unexpected gap {i2 - i1}"
print("  ok   QCamera3HWI.cpp: arcwin1to1 takes precedence over arcframe3a (if / else if)")
PY
# Verify SELinux allows proc_meminfo (and no zoneinfo needed)
CIL="$OUT/vendor/etc/selinux/vendor_sepolicy.cil"
grep -E "^\(allow camera(_32_0)? proc_meminfo(_32_0)? " "$CIL" | grep -q read
grep -E "^\(allow hal_camera(_32_0)? proc_meminfo(_32_0)? " "$CIL" | grep -q read
grep -E "^\(allow cameraserver(_32_0)? proc_meminfo(_32_0)? " "$CIL" | grep -q read
echo "  ok   SELinux proc_meminfo read confirmed for camera, hal_camera, cameraserver"

tmp=$(mktemp -d /tmp/w2-checks.XXXXXX)
trap 'rm -rf "$tmp"' EXIT

echo "[3/7] Host ASan/UBSan meminfo310_test.c with real 3.10.108 fixture"
cc -O2 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror \
   -I"$ARC" "$W2/tests/meminfo310_test.c" -o "$tmp/meminfo310_test"
"$tmp/meminfo310_test" "$W2/tests/meminfo-3.10.108-lumia950.txt"

echo "[4/7] Host ASan/UBSan test_w2_hal_meminfo310.cpp on real talkman_arc_hal.cpp"
g++ -std=c++14 -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror \
    -pthread -no-pie -I"$HAL3" -I"$N6/tests/stubs" \
    "$W2/tests/test_w2_hal_meminfo310.cpp" -Wl,--wrap=open -o "$tmp/test_w2_hal_meminfo310"
"$tmp/test_w2_hal_meminfo310" "$W2/tests/meminfo-3.10.108-lumia950.txt"

echo "[5/7] Host dynamic IPC test_w2_daemon_meminfo310.py (3.10 meminfo + v7 arclsc/arcwin1to1 precedence)"
python3 -Bu "$W2/tests/test_w2_daemon_meminfo310.py"

echo "[6/7] Mini-package W2/deploy/ dry-run with fake adb (IP:port serial <PHONE-IP>:5555)"
bash "$W2/tests/dry-run-deploy.sh"

echo "[7/7] Functional regression checks: N5b/F11/N6 static & host suites"
python3 -Bu "$N5/tests/test_zero_impact_static.py"
python3 -Bu "$N6/tests/test_zero_impact_n6.py"
cc -O2 -g -fsanitize=address,undefined -Wall -Wextra -Werror -I"$ARC" \
   "$N5/tests/test_worker_policy.c" -o "$tmp/test_worker_policy"
"$tmp/test_worker_policy"
cc -O2 -g -fsanitize=address,undefined -Wall -Wextra -Werror -I"$HAL3" \
   "$N5/tests/test_zsl_core.c" -o "$tmp/test_zsl_core"
"$tmp/test_zsl_core"
cc -O2 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror -I"$ARC" \
   "$N6/tests/test_win1to1_core.c" -lm -o "$tmp/test_win1to1_core"
"$tmp/test_win1to1_core"
g++ -std=c++14 -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror \
    -pthread -no-pie -I"$HAL3" -I"$N6/tests/stubs" "$N6/tests/test_hal_n6b.cpp" \
    -Wl,--wrap=open -Wl,--wrap=sendto -Wl,--wrap=connect -o "$tmp/test_hal_n6b"
"$tmp/test_hal_n6b"
python3 -Bu "$N5/tests/test_daemon_e2e.py"
python3 -Bu "$N6/tests/test_n6b_daemon_dynamic.py"
bash "$F11/tests/host.sh"

echo "ALL W2 CHECKS PASSED"
