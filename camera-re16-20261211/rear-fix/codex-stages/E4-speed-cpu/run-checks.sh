#!/usr/bin/env bash
# E4 offline checks: static gates, defaults, log tooling and (optionally) the app patch.
# Usage: bash run-checks.sh            (everything; app check needs JDK, ~2 min)
#        E4_SKIP_APP=1 bash run-checks.sh   (without the app patch compile/tests)
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
camera=android-19/device/msft/talkman/camera
fail=0
ok() { echo "PASS $1"; }
bad() { echo "FAIL $1"; fail=1; }

# 1. quietpreview gates: every diagnostic path of the preview hot loop must honour it.
gate() { # file pattern description
    if grep -Eq "$2" "$camera/$1"; then ok "$3"; else bad "$3 ($1)"; fi
}
gate windows_gamma/isp_ioctl_observer.c 'diagnostic_request *&& *talkman_preview_quiet\(\)\) *return ioctl' "ISP observer bypass under quietpreview"
gate windows_gamma/isp_ioctl_observer.c 'talkman_preview_quiet\(\)\|\|!bounded_ticket\(&scans,2400\)' "WIN_SRGB_IOCTL gate under quietpreview"
gate windows_af/original_af_worker.c 'phase *&& *!talkman_preview_quiet\(\)' "PDAF inspection skipped under quietpreview"
gate windows_af/af_measure_event.h 'quiet *= *report_census *&& *talkman_preview_quiet\(\)' "PDAF census/hexdump gate under quietpreview"
gate windows_aec/tone_diag_gate.h '!talkman_preview_quiet\(\)' "WIN_TONE_SOF gate under quietpreview"
gate QCamera2/HAL3/QCamera3HWI.cpp '!talkman_preview_quiet\(\)' "TALKMAN_FLASH_URGENT gate under quietpreview"
gate windows_color/windows_color_bridge.c 'talkman_preview_quiet\(\)\|\|' "colour report gate under quietpreview"

# 2. direct ARC output must still verify size and fall back to the file transport.
gate windows_arc/talkman_icarosd.c 'transport *= *"file"' "ARC direct: file transport fallback"
gate windows_arc/talkman_icarosd.c 'RE16_ARC_DIRECT worker=.*transport=%s' "ARC direct: transport logged"

# 3. new options stay opt-in: no re16 prop may be enabled by the ROM property files.
if grep -n 're16\.' android-19/device/msft/talkman/vendor.prop android-19/device/msft/talkman/system.prop; then
    bad "an re16.* property is set by default"
else ok "no persist.vendor.camera.talkman.re16.* default in vendor.prop/system.prop"; fi

# 4. production proposal must keep every diagnostic off and quietpreview on.
prop="$stage/production-camera.prop.proposal"
for name in wincolourdiag pdafdiag flashtrace wintoneidxdiag lscdiag gammadiag aecdiag afdiag ackdiag ispackdiag framediag windiag wingainstatsdiag; do
    if grep -q "^persist.camera.talkman.$name=0$" "$prop"; then ok "proposal: $name=0"; else bad "proposal: $name"; fi
done
grep -q '^persist.vendor.camera.talkman.re16.quietpreview=1$' "$prop" && ok "proposal: quietpreview=1" || bad "proposal: quietpreview"

# 5. log tooling reproducibility (reads preserved scene-1213 logs only).
rows=$(python3 -B "$stage/timeline.py" | grep -c '^| R[0-9][0-9] ')
[ "$rows" -ge 13 ] && ok "timeline.py: $rows rows" || bad "timeline.py rows=$rows"
python3 -B "$stage/preview-profile.py" R00-base.logcat.txt | grep -q 'WIN_SRGB_IOCTL' && ok "preview-profile.py" || bad "preview-profile.py"
python3 -B "$stage/video-start.py" V01.logcat.txt | grep -q 'file->first-sample' && ok "video-start.py" || bad "video-start.py"

# 6. app patch (compile + 163 unit tests); locale pinned, the test suite expects a dot.
if [ -z "${E4_SKIP_APP:-}" ]; then
    export JAVA_HOME=${JAVA_HOME:-/usr/lib/jvm/java-25-openjdk}
    export JAVA_TOOL_OPTIONS="-Duser.language=en -Duser.country=US"
    export LC_ALL=C.UTF-8
    if python3 -B "$stage/check-app.py" > "$stage/logs/app-tests-latest.log" 2>&1; then
        grep -E '^(PASS|OK)' "$stage/logs/app-tests-latest.log" | sed 's/^/PASS app: /'
    else bad "app patch (see logs/app-tests-latest.log)"; fi
fi
exit $fail
