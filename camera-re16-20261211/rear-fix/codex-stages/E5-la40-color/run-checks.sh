#!/usr/bin/env bash
# E5 offline checks (LA40 MICOPT producer, sRGB offsets, vibrance direction, DNG metadata in the ARC DNG path).
# Usage: bash run-checks.sh                (everything)
#        E5_SKIP_EMU=1 bash run-checks.sh  (without the Unicorn/Windows tests, ~1 min shorter)
# Regressions (rear-fix/{codex-p2,neon-p3,front-colour-start}, E3, E4) are run separately, see RAPORT.md.
set -uo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
work=$(cd "$stage/../../../.." && pwd)
cam=$work/android-19/device/msft/talkman/camera
stubs=$work/camera-re16-20261211/rear-fix/af/tests/stubs
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fail=0
ok() { echo "PASS $1"; }
bad() { echo "FAIL $1"; fail=1; }
cc_host() { gcc -std=gnu11 -O1 -Wall -Wextra -Wno-unused-function -Wno-unused-parameter -Wno-misleading-indentation -Wno-unused-value "$@"; }

# 1. defaults: no re16.* property may be enabled by the ROM property files (E4 gate, still valid).
if grep -n 're16\.' "$work/android-19/device/msft/talkman/vendor.prop" "$work/android-19/device/msft/talkman/system.prop"; then
    bad "an re16.* property is set by default"
else ok "no persist.vendor.camera.talkman.re16.* default in vendor.prop/system.prop"; fi

# 2. new code is property gated: LA40/MICOPT producer reads re16.la40 before doing anything, DNG meta re16.dngwin.
grep -q 'if(original_re16_la40_enabled())original_micopt_frame' "$cam/windows_aec/original_aec_engine.h" \
    && ok "MICOPT step gated by re16.la40" || bad "MICOPT step gate"
grep -q 'persist.vendor.camera.talkman.re16.dngwin' "$cam/windows_arc/talkman_icaros_dng.c" \
    && ok "DNG worker gated by re16.dngwin" || bad "DNG worker gate"

# 3. host tests (real headers/sources)
cc_host -I"$stubs" -I"$cam/windows_gamma" "$stage/tests/srgb-offsets-test.c" -o "$tmp/sot" && "$tmp/sot" \
    && ok "sRGB keeps native CC40 offsets (host, real re16_prepare_list_patches)" || bad "srgb-offsets-test"
cc_host -I"$stubs" -I"$cam/windows_gamma" "$stage/tests/la40-consumer-test.c" -o "$tmp/lct" && "$tmp/lct" \
    && ok "LA40 consumer: MICOPT LUT -> DMI bank + module bit, stale/no source refused" || bad "la40-consumer-test"
gcc -std=gnu11 -O1 -Wall -Wextra -Werror -I"$cam/windows_aec" "$stage/tests/micopt-share-test.c" -o "$tmp/mst" && "$tmp/mst" "$tmp" \
    && ok "MICOPT seqlock file (worker -> daemon)" || bad "micopt-share-test"
TMPDIR="$tmp" bash "$stage/tests/dng-run.sh" > "$tmp/dng.out" 2>&1 && ok "ARC DNG metadata (dngwin): $(tail -2 "$tmp/dng.out" | tr '\n' ' ')" \
    || { cat "$tmp/dng.out"; bad "dng-run"; }

# 4. scene data (read-only logs/PNGs)
python3 -B "$stage/tests/preview-chroma.py" > "$tmp/chroma.out" && ok "scene R05: vibrance raises chroma, srgb zero-offset lifted blacks ($(grep 'black lift' "$tmp/chroma.out" | sed 's/^ *//'))" \
    || { cat "$tmp/chroma.out"; bad "preview-chroma"; }
python3 -B "$stage/tests/aec-route-check.py" > "$tmp/route.out" && ok "scene R00-R12: original AEC never applied (route native reason 6)" \
    || { cat "$tmp/route.out"; bad "aec-route-check"; }

# 5. Windows code in Unicorn (emulator path A of w10m-emulator-20261214)
if [ -z "${E5_SKIP_EMU:-}" ]; then
    emu=$work/w10m-emulator-20261214
    export PYTHONPATH="$emu/../windows-rear-camera-20261030/pythonlib:$emu/../local-resources/pythonlib" PYTHONDONTWRITEBYTECODE=1
    python3 -B "$stage/tests/micopt-oracle.py" > "$tmp/mic.out" 2>&1 && ok "MICOPT 0x49aca0 oracle: $(grep -c '^camera' "$tmp/mic.out") cameras, AE untouched" \
        || { cat "$tmp/mic.out"; bad "micopt-oracle"; }
    python3 -B "$stage/tests/srgb-full-data.py" > "$tmp/full.out" 2>&1 && ok "sRGB full mode data check (cap 256 vs 4096)" \
        || { cat "$tmp/full.out"; bad "srgb-full-data"; }
fi
exit $fail
