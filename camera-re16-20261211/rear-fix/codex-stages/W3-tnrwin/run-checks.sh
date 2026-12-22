#!/usr/bin/env bash
# W3 offline verification (no Android build, no real device/adb).
set -euo pipefail
W3=$(cd "$(dirname "$0")" && pwd)
WORK=$(cd "$W3/../../../.." && pwd)
OUT="$WORK/android-19/out/target/product/talkman"
HAL3="$WORK/android-19/device/msft/talkman/camera/QCamera2/HAL3"
ARC="$WORK/android-19/device/msft/talkman/camera/windows_arc"
W2="$WORK/camera-re16-20261211/rear-fix/codex-stages/W2-meminfo-310"
N5="$WORK/camera-re16-20261211/rear-fix/neon-tuning/N5-worker-zsl"
N6="$WORK/camera-re16-20261211/rear-fix/neon-tuning/N6-wejscia-arc"
F11="$WORK/camera-re16-20261211/rear-fix/codex-stages/F11-n5-poprawki"

export PYTHONPATH="$WORK/camera-re16-20261211/.pylib"
export PYTHONDONTWRITEBYTECODE=1

echo "=== W3 run-checks.sh ==="

echo "[1/7] Verify W3 modules.sha256, deploy/new.sha256, ARM32 ELF headers, preserved binaries"
(cd "$OUT" && sha256sum -c "$W3/modules.sha256")
(cd "$W3/deploy/new" && sha256sum -c "$W3/deploy/new.sha256")
cmp -s "$OUT/vendor/lib/hw/camera.msm8992.so" "$W3/deploy/new/vendor/lib/hw/camera.msm8992.so"
cmp -s "$OUT/vendor/lib/libchromatix_mot_imx230_cpp_snapshot.so" "$W3/deploy/new/vendor/lib/libchromatix_mot_imx230_cpp_snapshot.so"
for elf in \
  "$OUT/vendor/lib/hw/camera.msm8992.so" \
  "$OUT/vendor/lib/libchromatix_mot_imx230_cpp_snapshot.so"
do
  readelf -h "$elf" | awk '/Class:.*ELF32/ { b=1 } /Machine:.*ARM/ { a=1 } END { exit !(b && a) }'
done
test "$(sha256sum "$OUT/vendor/bin/talkman-icarosd" | cut -c1-16)" = "7c10cd51a50d9229"
test "$(sha256sum "$OUT/vendor/bin/talkman-icaros-worker" | cut -c1-16)" = "ee0a14b75deff70d"
test "$(sha256sum "$OUT/vendor/bin/talkman-icaros-direct-analyzer" | cut -c1-16)" = "100803b4a73a0792"

echo "[2/7] Verify W3 + W2 binary markers and static CDS=OFF integration in QCamera3HWI.cpp"
HAL="$OUT/vendor/lib/hw/camera.msm8992.so"
SNAP="$OUT/vendor/lib/libchromatix_mot_imx230_cpp_snapshot.so"
for m in \
  "RE16_TNRWIN_HAL3 cam=%u stream=%u type=%d mask=0x%x cds=off" \
  "persist.vendor.camera.talkman.re16.tnrwin" \
  "persist.vendor.camera.talkman.re16.tnrdiag" \
  "RE16_TNR_DIAG stage=cfg" \
  "RE16_TNR_DIAG stage=first_req" \
  "RE16_TNR_DIAG stage=parm" \
  "RE16_TNR_DIAG stage=meta" \
  "RE16_MEMAVAIL source=estimated-3.10 who=hal" \
  "RE16_ZSL_SESSION"
do
  grep -aFq "$m" "$HAL" || { echo "missing '$m' in camera.msm8992.so"; exit 1; }
done
for m in "RE16_TNRWIN sensor=%s role=%s" "persist.vendor.camera.talkman.re16.tnrwin"; do
  grep -aFq "$m" "$SNAP" || { echo "missing '$m' in libchromatix_mot_imx230_cpp_snapshot.so"; exit 1; }
done
echo "  ok   all W3 and W2 markers present in built ARM32 binaries"

tmp=$(mktemp -d /tmp/w3-checks.XXXXXX)
trap 'rm -rf "$tmp"' EXIT

echo "[3/7] Host ASan/UBSan test_w3_tnr_policy.c on real talkman_tnr_policy.h"
cc -O2 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror \
   -I"$HAL3" "$W3/tests/test_w3_tnr_policy.c" -o "$tmp/test_w3_tnr_policy"
"$tmp/test_w3_tnr_policy"

echo "[4/7] Verify Clark CPP 1.8 CDS+TNR skip instructions & X6h-tnrwin phone evidence"
python3 -Bu "$W3/tests/test_w3_clark_cpp_disasm.py"

echo "[5/7] Unicorn ARM32 ELF execution of all 16 CPP chromatix libraries (incl. W3 rear snapshot TNR)"
python3 -Bu "$W3/tests/test_w3_cpp_snapshot_arm32.py"

echo "[6/7] Mini-package W3/deploy/ dry-run with fake adb (LUMIA=<PHONE-IP>:5555)"
bash "$W3/tests/dry-run-deploy.sh"

echo "[7/7] Functional regression checks: W2 / N5b / F11 / N6 static & host suites"
cc -O2 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror \
   -I"$ARC" "$W2/tests/meminfo310_test.c" -o "$tmp/meminfo310_test"
"$tmp/meminfo310_test" "$W2/tests/meminfo-3.10.108-lumia950.txt"
g++ -std=c++14 -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror \
    -pthread -no-pie -I"$HAL3" -I"$N6/tests/stubs" \
    "$W2/tests/test_w2_hal_meminfo310.cpp" -Wl,--wrap=open -o "$tmp/test_w2_hal_meminfo310"
"$tmp/test_w2_hal_meminfo310" "$W2/tests/meminfo-3.10.108-lumia950.txt"
python3 -Bu "$W2/tests/test_w2_daemon_meminfo310.py"
python3 -Bu "$N5/tests/test_zero_impact_static.py"
python3 -Bu "$N6/tests/test_zero_impact_n6.py"
cc -O2 -g -fsanitize=address,undefined -Wall -Wextra -Werror -I"$HAL3" \
   "$N5/tests/test_zsl_core.c" -o "$tmp/test_zsl_core"
"$tmp/test_zsl_core"
g++ -std=c++14 -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror \
    -pthread -no-pie -I"$HAL3" -I"$N6/tests/stubs" "$N6/tests/test_hal_n6b.cpp" \
    -Wl,--wrap=open -Wl,--wrap=sendto -Wl,--wrap=connect -o "$tmp/test_hal_n6b"
"$tmp/test_hal_n6b"
bash "$F11/tests/host.sh"

echo "ALL W3 CHECKS PASSED"
