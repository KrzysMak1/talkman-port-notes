#!/usr/bin/env bash
# Seria testów po zbiorczym wgraniu 20.12 (Opus). Baza, potem arcworker=1 (3 zdjęcia bez restartu demona).
set -u; cd "$(dirname "$0")"
A=(adb -s ${LUMIA:-<SERIAL>}); V=persist.vendor.camera.talkman.re16; OUT=w20-results.txt; : > "$OUT"
log(){ echo "$*" | tee -a "$OUT"; }
restart_all(){ "${A[@]}" shell -n "stop talkman-icarosd; sleep 1; start talkman-icarosd; sleep 2"; }
keys(){ grep -ohE "$2" "$1.logcat.txt" | sort | uniq -c | sort -rn | head -8 | tee -a "$OUT"; grep -m3 -E "Fatal signal|SIGSEGV|lowmemorykiller|lmkd.*kill" "$1.logcat.txt" | tee -a "$OUT"; }
RX="RE16_ARC_WORKER[A-Z_]*[^,]{0,80}|RE16_ARC_TIME[^,]{0,120}|ARC_APPLIED[^ ]*|RE16_ZSL_SESSION[^,]{0,60}|ARC_FALLBACK[^,]{0,40}"
"${A[@]}" shell -n "svc power stayon true; settings put system screen_off_timeout 1800000"
restart_all
log "=== Y1-base $(date +%T)"; bash ./shoot.sh Y1-base "" 2>&1 | tail -1 | tee -a "$OUT"; keys Y1-base "$RX"
"${A[@]}" shell -n "setprop $V.arcworker 1"; restart_all
for i in 1 2 3; do log "=== Y2-worker$i $(date +%T)"; bash ./shoot.sh Y2-worker$i "" 2>&1 | tail -1 | tee -a "$OUT"; keys Y2-worker$i "$RX"; done
"${A[@]}" shell -n "cat /proc/meminfo | head -4; dumpsys meminfo | grep -iE 'icaros|arc' | head -5" | tee -a "$OUT"
log "arcworker zostaje 1 (do decyzji po wyniku)"
