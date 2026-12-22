#!/bin/bash
# F11 offline verification (no Android build, no device/adb).
set -euo pipefail
F11=$(cd "$(dirname "$0")" && pwd)
WORK=$(cd "$F11/../../../.." && pwd)
OUT="$WORK/android-19/out/target/product/talkman"
ARC="$WORK/android-19/device/msft/talkman/camera/windows_arc"
HAL3="$WORK/android-19/device/msft/talkman/camera/QCamera2/HAL3"
N5="$WORK/camera-re16-20261211/rear-fix/neon-tuning/N5-worker-zsl"
D="$WORK/android-19/device/msft/talkman"

echo "=== F11 run-checks.sh ==="

echo "[1/7] Verify F11 modules.sha256 (2 rebuilt) + ARM32 ELF headers + preserved N5/F8 binaries"
(cd "$OUT" && sha256sum -c "$F11/modules.sha256")
for elf in \
  "$OUT/vendor/lib/hw/camera.msm8992.so" \
  "$OUT/vendor/bin/talkman-icarosd" \
  "$OUT/vendor/bin/talkman-icaros-worker"
do
  readelf -h "$elf" | awk '/Class:.*ELF32/ { b=1 } /Machine:.*ARM/ { a=1 } END { exit !(b && a) }'
done
# Verify the 6 unchanged N5b modules and F3/F8 direct analyzer are intact
grep -Ev 'vendor/(bin/talkman-icarosd|lib/hw/camera\.msm8992\.so)$' "$N5/modules.sha256" | (cd "$OUT" && sha256sum -c -)
test "$(sha256sum "$OUT/vendor/bin/talkman-icaros-direct-analyzer" | cut -c1-16)" = "100803b4a73a0792"

echo "[2/7] Verify F11 binary markers and default props = 0"
HAL="$OUT/vendor/lib/hw/camera.msm8992.so"
DAEMON="$OUT/vendor/bin/talkman-icarosd"
for m in RE16_ARC_WORKER_HEARTBEAT meminfo-unreadable no-request "request=%lld" RE16_ZSL_SELECTED RE16_ZSL_SKIP; do
  grep -aFq "$m" "$HAL" || { echo "missing $m in camera.msm8992.so"; exit 1; }
done
for bad in ts-direct ts-comp; do
  if grep -aFq "$bad" "$HAL"; then echo "unexpected fallback marker $bad in camera.msm8992.so"; exit 1; fi
done
for m in RE16_ARC_WORKER_ABORT thermal-unreadable thermal-limit meminfo-unreadable RE16_ARC_WORKER_LEASE_EXPIRED; do
  grep -aFq "$m" "$DAEMON" || { echo "missing $m in talkman-icarosd"; exit 1; }
done
if grep -Eq '^persist\.vendor\.camera\.talkman\.re16\.(arcworker|zsl)=[^0]' "$D"/{vendor,system}.prop; then
  echo "arcworker or zsl default prop is non-zero"; exit 1
fi

echo "[3/7] F11 host ASan/UBSan supervisor (signals off/on, heartbeat, thermal, deadline, seqpacket) + full HAL 20 MP 24-frame ZSL replay"
bash "$F11/tests/host.sh"

echo "[4/7] N5b+F11 static zero-impact check and host_init_verifier"
python3 "$N5/tests/test_zero_impact_static.py"
VERIFIER="$WORK/android-19/out/host/linux-x86/bin/host_init_verifier"
"$VERIFIER" --property-contexts "$OUT/vendor/etc/selinux/vendor_property_contexts" \
  "$OUT/vendor/etc/init/hw/init.talkman.camera.rc"
"$VERIFIER" --property-contexts "$OUT/vendor/etc/selinux/vendor_property_contexts" \
  "$OUT/vendor/etc/init/talkman-icarosd.rc"

echo "[5/7] N5 ASan/UBSan policy + ZSL core + daemon E2E"
tmp=$(mktemp -d /tmp/f11-checks.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
cc -O2 -g -fsanitize=address,undefined -Wall -Wextra -Werror -I"$ARC" \
   "$N5/tests/test_worker_policy.c" -o "$tmp/test_worker_policy"
"$tmp/test_worker_policy"
cc -O2 -g -fsanitize=address,undefined -Wall -Wextra -Werror -I"$HAL3" \
   "$N5/tests/test_zsl_core.c" -o "$tmp/test_zsl_core"
"$tmp/test_zsl_core"
python3 "$N5/tests/test_daemon_e2e.py"

export PYTHONPATH="$WORK/camera-re16-20261211/.pylib:$WORK/rear-camera-20261030/pythonlib:$WORK/windows-rear-camera-20261030/pythonlib"
export EGL_PLATFORM=surfaceless LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe MESA_SHADER_CACHE_DISABLE=true
export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json NO_DUMP=1

echo "[6/7] Unicorn Path A qccamisp:0x0040cb70 (126/126 vectors incl. duplicates) + 20 MP ZSL vs non-ZSL bit-exact NV12/JPEG"
python3 -Bu "$N5/tests/test_zsl_unicorn_and_pixels.py"

echo "[7/7] F10 Windows ARM instruction/literal verification"
(cd "$WORK" && python3 -Bu "$F11/tests/verify_windows.py")

echo "ALL F11 CHECKS PASSED"
