#!/usr/bin/env bash
# Owner only: replay existing RAW packets on the phone. No capture is requested.
set -euo pipefail
out=$(cd "$(dirname "$0")/.." && pwd)
cd "$out/../.."
a=(adb -s "${SERIAL:-<SERIAL>}")
id=$(date +%Y%m%d-%H%M%S)
logs="$out/phone/$id"
mkdir -p "$logs"
r="/data/local/tmp/lumia-arc-speed2-$id"
photo="/sdcard/DCIM/LumiaCameraTest/arcfast2-$id"
prop=persist.camera.talkman.arcfast
old=$("${a[@]}" shell getprop "$prop" | tr -d '\r')
finish() {
    "${a[@]}" shell setprop "$prop" "${old:-0}" || true
    "${a[@]}" shell dmesg >"$logs/after.dmesg" || true
    "${a[@]}" logcat -d -b all -v threadtime -s TalkmanWindowsARC ARC_AB >"$logs/logcat.txt" || true
}
trap finish EXIT
"${a[@]}" shell 'test "$(id -u)" -eq 0'
"${a[@]}" shell am force-stop org.lineageos.lumiacamera
"${a[@]}" shell dmesg >"$logs/before.dmesg"
"${a[@]}" shell "umask 077; test ! -L /sdcard/DCIM/LumiaCameraTest && mkdir -p '$photo' && mkdir '$r'"
worker="$r/arcbench-hdr"
"${a[@]}" push "$out/build/worker/talkman-icaros-bench" "$worker"
"${a[@]}" push "$out/build/worker/arc_replay" "$r/arc_replay"
"${a[@]}" shell "chmod 755 '$worker' '$r/arc_replay'"
src=camera-parity-20261113/full-plan/raw-captures
for us in 12000 6000 24000; do
    "${a[@]}" push "$src/real-HDR-rear-20261115-$us/input.arc-raw16" "$photo/$us.packet"
done

# Cold standalone worker measurements with identical temperature on all arms.
# The vector is a separate repeatability fixture, deliberately distinct from T20.
v=/vendor/etc/camera
fixed="$v/windows-icaros-mapped.bin $v/windows-crt-mapped.bin $v/windows-rear.dcc /data/vendor/camera/windows-owner-parsed-nvm.bin"
frames="$v/windows-factory-rear.bin $photo/12000.packet $photo/6000.packet $photo/24000.packet"
for t in Natural Artistic Both Warm; do
    "${a[@]}" shell "mkdir '$photo/$t'"
    cfg=$t
    prewarm=0
    if [[ $t == Warm ]]; then cfg=Natural; prewarm=1; fi
    if ! "${a[@]}" shell "unset TALKMAN_SENSOR_TEMP; export TALKMAN_ARC_INPUTS=1 TALKMAN_ISP_DG_Q8=256,256,256       TALKMAN_SENSOR_TEMP_FRAMES=41,-128,42 TALKMAN_ARC_BENCH_PREWARM=$prewarm TALKMAN_HDR_CONFIG=$cfg;       time '$worker' $fixed '$photo/$t' $frames" >"$logs/$t.log" 2>&1; then
        printf 'Próba %s zwróciła błąd. Szczegóły w %s.\n' "$t" "$logs/$t.log" >&2
        if [[ $t == Natural || $t == Artistic ]]; then exit 1; fi
    fi
done
# This test measures experimental independent workers, with the current
# available RAM and GPU. Use PARALLEL=1 only after the standalone baselines.
if [[ ${PARALLEL:-0} == 1 ]]; then
    "${a[@]}" shell "cat /proc/meminfo
      test \$(awk '/^MemAvailable:/{print \$2}' /proc/meminfo) -ge 900000 || exit 159
      test -d /sys/devices/system/cpu/cpu4 && test -d /sys/devices/system/cpu/cpu5 || exit 159
      grep -qx 1 /sys/devices/system/cpu/cpu4/online && grep -qx 1 /sys/devices/system/cpu/cpu5/online || exit 159
      mkdir '$photo/ParallelNatural' '$photo/ParallelArtistic' || exit 159
      unset TALKMAN_SENSOR_TEMP TALKMAN_ARC_BENCH_PREWARM
      export TALKMAN_ARC_INPUTS=1 TALKMAN_ISP_DG_Q8=256,256,256 TALKMAN_SENSOR_TEMP_FRAMES=41,-128,42
      start=\$(cut -d' ' -f1 /proc/uptime)
      TALKMAN_HDR_CONFIG=Natural taskset 10 '$worker' $fixed '$photo/ParallelNatural' $frames >'$r/natural.log' 2>&1 &
      n=\$!
      TALKMAN_HDR_CONFIG=Artistic taskset 20 '$worker' $fixed '$photo/ParallelArtistic' $frames >'$r/artistic.log' 2>&1 &
      a=\$!
      while kill -0 \$n 2>/dev/null || kill -0 \$a 2>/dev/null; do
        if ! cat /proc/\$n/status /proc/\$a/status 2>/dev/null | grep -q '^VmRSS:'; then break; fi
        grep -E '^VmRSS:|^VmHWM:' /proc/\$n/status /proc/\$a/status 2>/dev/null
        grep '^MemAvailable:' /proc/meminfo
        sleep 1
      done
      wait \$n; ns=\$?; wait \$a; as=\$?
      stop=\$(cut -d' ' -f1 /proc/uptime)
      echo ARC_BENCH_PARALLEL start=\$start end=\$stop natural=\$ns artistic=\$as
      cat '$r/natural.log' '$r/artistic.log'
      test \$ns -eq 0 && test \$as -eq 0" >"$logs/Parallel.log" 2>&1 || true
fi
"${a[@]}" shell "find '$photo' -name 'frame*-output*.bin' -exec sha256sum {} +" | tee "$logs/workers.sha256"
# Service A/B uses the archive timestamps. All modes should settle on T20.
if ! "${a[@]}" shell "awk '{exit !(\$1 < 1900 || \$1 > 2340)}' /proc/uptime"; then
    printf 'Replay gniazda wstrzymany. Powtórz poza zakresem uptime 1900–2340 s.\n' >&2
    exit 1
fi
for t in trace 1 2; do
    "${a[@]}" shell setprop "$prop" "$t"
    for m in arc fnf hdr artistic; do
        case "$m" in
            arc) args="$photo/12000.packet";;
            fnf) args="$photo/6000.packet $photo/12000.packet";;
            *) args="$photo/12000.packet $photo/6000.packet $photo/24000.packet";;
        esac
        "${a[@]}" shell log -t ARC_AB "REPLAY-$id-$t-$m"
        "${a[@]}" shell "'$r/arc_replay' $m '$photo/$m-$t.nv12' $args"
    done
done | tee "$logs/service.log"
"${a[@]}" shell "sha256sum '$photo'/*.nv12" | tee "$logs/service.sha256"
