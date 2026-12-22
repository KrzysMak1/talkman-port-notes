#!/bin/bash
# N6 offline verification (no Android build, no device/adb).
set -euo pipefail
N6=$(cd "$(dirname "$0")" && pwd)
WORK=$(cd "$N6/../../../.." && pwd)
OUT="$WORK/android-19/out/target/product/talkman"
ARC="$WORK/android-19/device/msft/talkman/camera/windows_arc"
HAL3="$WORK/android-19/device/msft/talkman/camera/QCamera2/HAL3"
N5="$WORK/camera-re16-20261211/rear-fix/neon-tuning/N5-worker-zsl"
F11="$WORK/camera-re16-20261211/rear-fix/codex-stages/F11-n5-poprawki"

echo "=== N6 run-checks.sh ==="

echo "[1/7] Verify N6 modules.sha256 (6/6) and ARM32 ELF headers + preserved direct-analyzer"
(cd "$OUT" && sha256sum -c "$N6/modules.sha256")
for elf in \
  "$OUT/vendor/lib/hw/camera.msm8992.so" \
  "$OUT/vendor/bin/talkman-icarosd" \
  "$OUT/vendor/bin/talkman-icaros-worker" \
  "$OUT/vendor/lib/libtalkman_windows_lsc.so" \
  "$OUT/vendor/lib/libtalkman_sensor_ack.so" \
  "$OUT/vendor/lib/libtalkman_windows_gamma.so"
do
  readelf -h "$elf" | awk '/Class:.*ELF32/ { b=1 } /Machine:.*ARM/ { a=1 } END { exit !(b && a) }'
done
test "$(sha256sum "$OUT/vendor/bin/talkman-icaros-direct-analyzer" | cut -c1-16)" = "100803b4a73a0792"

echo "[2/7] Verify N6 binary markers in all 6 built ARM32 modules"
grep -aFq "persist.vendor.camera.talkman.re16.arcwin1to1" "$OUT/vendor/lib/hw/camera.msm8992.so"
grep -aFq "RE16_ARC_WIN1TO1_HAL_FRAME" "$OUT/vendor/lib/hw/camera.msm8992.so"
grep -aFq "persist.vendor.camera.talkman.re16.arcwin1to1" "$OUT/vendor/bin/talkman-icarosd"
grep -aFq "RE16_ARC_WIN1TO1_FRAME" "$OUT/vendor/bin/talkman-icarosd"
grep -aFq "RE16_ARC_WIN1TO1_LSC" "$OUT/vendor/bin/talkman-icarosd"
grep -aFq "RE16_ARC_WIN1TO1_GAIN" "$OUT/vendor/bin/talkman-icarosd"
grep -aFq "RE16_ARC_WIN1TO1_ISO_CLAMP" "$OUT/vendor/bin/talkman-icarosd"
grep -aFq "RE16_ARC_WIN1TO1_WORKER" "$OUT/vendor/bin/talkman-icaros-worker"
grep -aFq "Exif.FlashMode" "$OUT/vendor/bin/talkman-icaros-worker"
grep -aFq "Exif.ExposureBias" "$OUT/vendor/bin/talkman-icaros-worker"
grep -aFq "SensorOrientation.Flip" "$OUT/vendor/bin/talkman-icaros-worker"
grep -aFq "persist.vendor.camera.talkman.re16.arcwin1to1" "$OUT/vendor/lib/libtalkman_windows_lsc.so"
grep -aFq "windows-lsc-live-rear.bin" "$OUT/vendor/lib/libtalkman_windows_lsc.so"
grep -aFq "persist.vendor.camera.talkman.re16.arcwin1to1" "$OUT/vendor/lib/libtalkman_sensor_ack.so"
grep -aFq "arc-sof-ack-rear.bin" "$OUT/vendor/lib/libtalkman_sensor_ack.so"
grep -aFq "persist.vendor.camera.talkman.re16.arcwin1to1" "$OUT/vendor/lib/libtalkman_windows_gamma.so"

echo "[3/7] N6 static zero-impact check + pending patches dry-run (-F0) + N5b/F11 static zero-impact"
python3 -Bu "$N6/tests/test_zero_impact_n6.py"
python3 -Bu "$N5/tests/test_zero_impact_static.py"

echo "[4/7] Host ASan/UBSan test_win1to1_core + test_hal_n6b + test_n6b_daemon_dynamic + N5 worker_policy + N5 zsl_core + N5 daemon E2E + F11 host suite"
tmp=$(mktemp -d /tmp/n6-checks.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
cc -O2 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror \
   -I"$ARC" "$N6/tests/test_win1to1_core.c" -lm -o "$tmp/test_win1to1_core"
"$tmp/test_win1to1_core"
g++ -std=c++14 -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror \
   -pthread -no-pie -I"$HAL3" -I"$N6/tests/stubs" "$N6/tests/test_hal_n6b.cpp" \
   -Wl,--wrap=open -Wl,--wrap=sendto -Wl,--wrap=connect -o "$tmp/test_hal_n6b"
"$tmp/test_hal_n6b"
python3 -Bu "$N6/tests/test_n6b_daemon_dynamic.py"
cc -O2 -g -fsanitize=address,undefined -Wall -Wextra -Werror \
   -I"$ARC" "$N5/tests/test_worker_policy.c" -o "$tmp/test_worker_policy"
"$tmp/test_worker_policy"
cc -O2 -g -fsanitize=address,undefined -Wall -Wextra -Werror \
   -I"$HAL3" "$N5/tests/test_zsl_core.c" -o "$tmp/test_zsl_core"
"$tmp/test_zsl_core"
python3 -Bu "$N5/tests/test_daemon_e2e.py"
bash "$F11/tests/host.sh"

export PYTHONPATH="$WORK/camera-re16-20261211/.pylib:$WORK/rear-camera-20261030/pythonlib:$WORK/windows-rear-camera-20261030/pythonlib"
export EGL_PLATFORM=surfaceless LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe MESA_SHADER_CACHE_DISABLE=true
export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json NO_DUMP=1

echo "[5/7] Unicorn Path A: qccamcore:0x0048ee84 (56/56) + qccamcore:0x0048aaf6 ISOValue (76/76 incl. 4/4 Lumia 950 MakerNotes)"
python3 -Bu "$N6/tests/test_win1to1_unicorn_and_replay.py"

echo "[6/7] ARM32 worker + Mesa llvmpipe replay on real scenes FA (5 MP) and A (20 MP): prop=0 bit-exact vs prop=1"
python3 -Bu "$N6/tests/test_worker_replay_ab.py" FA A

echo "[7/7] N5 Unicorn qccamisp:0x0040cb70 (126/126) + 20 MP ZSL vs non-ZSL bit-exact parity"
python3 -Bu "$N5/tests/test_zsl_unicorn_and_pixels.py"

echo "ALL N6 CHECKS PASSED"
