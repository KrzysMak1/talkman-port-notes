#!/bin/bash
set -euo pipefail
N5=$(cd "$(dirname "$0")" && pwd)
WORK=$(cd "$N5/../../../.." && pwd)
OUT="$WORK/android-19/out/target/product/talkman"
ARC="$WORK/android-19/device/msft/talkman/camera/windows_arc"
HAL3="$WORK/android-19/device/msft/talkman/camera/QCamera2/HAL3"

echo "=== N5 run-checks.sh ==="

echo "[1/11] Verify modules.sha256 (8/8) and ARM32 ELF headers"
(cd "$OUT" && sha256sum -c "$N5/modules.sha256")
for elf in \
  "$OUT/vendor/bin/talkman-icaros-worker" \
  "$OUT/vendor/bin/talkman-icarosd" \
  "$OUT/vendor/lib/hw/camera.msm8992.so"
do
  readelf -h "$elf" | awk '/Class:.*ELF32/ { b=1 } /Machine:.*ARM/ { a=1 } END { exit !(b && a) }'
done

echo "[2/11] Verify expected props, vendor tag, and log markers in built binaries"
grep -a -q "RE16_ARC_WORKER_READY" "$OUT/vendor/bin/talkman-icaros-worker"
grep -a -q "Analyzer_Gpu" "$OUT/vendor/bin/talkman-icaros-worker"
grep -a -q "persist.vendor.camera.talkman.re16.arcworker" "$OUT/vendor/bin/talkman-icarosd"
grep -a -q "vendor.camera.talkman.arcboost" "$OUT/vendor/bin/talkman-icarosd"
grep -a -q "RE16_ARC_WORKER_JOB" "$OUT/vendor/bin/talkman-icarosd"
grep -a -q "persist.vendor.camera.talkman.re16.zsl" "$OUT/vendor/lib/hw/camera.msm8992.so"
grep -a -q "zslTriggerTime" "$OUT/vendor/lib/hw/camera.msm8992.so"
grep -a -q "RE16_ZSL_SELECTED" "$OUT/vendor/lib/hw/camera.msm8992.so"
grep -a -q "RE16_ARC_WORKER_LIFECYCLE" "$OUT/vendor/lib/hw/camera.msm8992.so"
grep -q "vendor.camera.talkman.arcboost" "$OUT/vendor/etc/selinux/vendor_property_contexts"
grep -q "vendor.camera.talkman.arcboost=1" "$OUT/vendor/etc/init/hw/init.talkman.camera.rc"
grep -a -q "RE16_ARC_WORKER_LEASE_EXPIRED" "$OUT/vendor/bin/talkman-icarosd"
grep -a -q "RE16_ZSL_MEM_DROP" "$OUT/vendor/lib/hw/camera.msm8992.so"
grep -a -q "meminfo-unreadable" "$OUT/vendor/bin/talkman-icarosd"
grep -a -q "meminfo-unreadable" "$OUT/vendor/lib/hw/camera.msm8992.so"
! grep -q "arcboost" "$OUT/vendor/etc/init/talkman-icarosd.rc"
grep -q "arcworker=1 && property:vendor.camera.talkman.arcboost=1" "$OUT/vendor/etc/init/hw/init.talkman.camera.rc"
! grep -Eq "^on property:persist.vendor.camera.talkman.re16.arcworker=\\*" "$OUT/vendor/etc/init/hw/init.talkman.camera.rc"
echo "[2b/11] SELinux: /proc/meminfo read allowed for camera + hal_camera + cameraserver, no sysfs_hwmon, narrow vendor_init types"
CIL="$OUT/vendor/etc/selinux/vendor_sepolicy.cil"
grep -E "^\(allow camera(_32_0)? proc_meminfo(_32_0)? " "$CIL" | grep -q read
grep -E "^\(allow hal_camera(_32_0)? proc_meminfo(_32_0)? " "$CIL" | grep -q read
grep -E "^\(allow cameraserver(_32_0)? proc_meminfo(_32_0)? " "$CIL" | grep -q read
! grep -E "^\(allow camera(_32_0)? sysfs_hwmon" "$CIL"
grep -q "sysfs_cpu_scaling_min_freq" "$CIL"
grep -q "sysfs_kgsl_min_pwrlevel" "$CIL"

echo "[3/11] Verify existing F3/F8 talkman-icaros-direct-analyzer SHA preserved"
sha_direct=$(sha256sum "$OUT/vendor/bin/talkman-icaros-direct-analyzer" | cut -c1-16)
test "$sha_direct" = "100803b4a73a0792"

tmp=$(mktemp -d /tmp/n5-checks.XXXXXX)
trap 'rm -rf "$tmp"' EXIT

echo "[4/11] Host ASan/UBSan test_worker_policy"
cc -O2 -g -fsanitize=address,undefined -Wall -Wextra -Werror -I"$ARC" \
   "$N5/tests/test_worker_policy.c" -o "$tmp/test_worker_policy"
"$tmp/test_worker_policy"

echo "[5/11] Host ASan/UBSan test_zsl_core"
cc -O2 -g -fsanitize=address,undefined -Wall -Wextra -Werror -I"$HAL3" \
   "$N5/tests/test_zsl_core.c" -o "$tmp/test_zsl_core"
"$tmp/test_zsl_core"

echo "[6/11] Host E2E daemon <-> persistent worker IPC, boost, thermal & fallback"
python3 "$N5/tests/test_daemon_e2e.py"

echo "[7/11] host_init_verifier on init.talkman.camera.rc and talkman-icarosd.rc"
VERIFIER="$WORK/android-19/out/host/linux-x86/bin/host_init_verifier"
"$VERIFIER" --property-contexts "$OUT/vendor/etc/selinux/vendor_property_contexts" \
  "$OUT/vendor/etc/init/hw/init.talkman.camera.rc"
"$VERIFIER" --property-contexts "$OUT/vendor/etc/selinux/vendor_property_contexts" \
  "$OUT/vendor/etc/init/talkman-icarosd.rc"

echo "[7b/11] N5b static zero-impact test (arcworker=0 / zsl=0: no sysfs or property writes)"
python3 "$N5/tests/test_zero_impact_static.py"

export PYTHONPATH="$WORK/camera-re16-20261211/.pylib:$WORK/rear-camera-20261030/pythonlib:$WORK/windows-rear-camera-20261030/pythonlib"
export EGL_PLATFORM=surfaceless LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe MESA_SHADER_CACHE_DISABLE=true
export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json NO_DUMP=1

echo "[8/11] Unicorn+Mesa persistent ARC worker multi-shot test (FA 3 shots)"
python3 -Bu "$N5/tests/test_persistent_worker_emu.py" fa

echo "[9/11] Unicorn Path A qccamisp:0x0040cb70 (120 vectors, lag 0/50/100/200 ms) + 20 MP ZSL vs non-ZSL pixel parity"
python3 -Bu "$N5/tests/test_zsl_unicorn_and_pixels.py"

echo "ALL N5 CHECKS PASSED"
