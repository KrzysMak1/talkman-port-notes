#!/usr/bin/env bash
# W1 phone test series (tripod scene, no flash, no handheld). Opus 19.12.
# Each test: set vendor props -> restart camera services + icarosd -> shoot.sh -> grep key logs -> restore exact previous values.
set -u
cd "$(dirname "$0")"
A=(adb -s ${LUMIA:-<SERIAL>})
V=persist.vendor.camera.talkman.re16
OUT=w1-results.txt
: > "$OUT"
log(){ echo "$*" | tee -a "$OUT"; }

restart_all(){ "${A[@]}" shell -n "stop talkman-icarosd; sleep 1; start talkman-icarosd; sleep 2"; }

# test NAME "k=v k=v" "grep-regex" [TAP]
test1(){
  local N=$1 KV=$2 RX=$3 TAP=${4:-}
  local SAVE=""
  for kv in $KV; do k=$V.${kv%%=*}; old=$("${A[@]}" shell -n getprop $k | tr -d '\r'); SAVE+="setprop $k '$old'; "; "${A[@]}" shell -n "setprop $k ${kv#*=}"; done
  restart_all
  log "=== $N [$KV] $(date +%T)"
  bash ./shoot.sh "$N" "" "$TAP" 2>&1 | tail -1 | tee -a "$OUT"
  grep -ohE "$RX" "$N.logcat.txt" | sort | uniq -c | sort -rn | head -8 | tee -a "$OUT"
  grep -E "avc:.*denied" "$N.logcat.txt" "$N.dmesg.txt" 2>/dev/null | grep -vE "uim|qmux|rild|netmgrd|wifi|thermal|timekeep|livedisplay|system_server" | head -3 | tee -a "$OUT"
  grep -m3 -E "Fatal signal|SIGSEGV|tripped=1|SOF freeze|IOMMU|csid.*err" "$N.logcat.txt" "$N.dmesg.txt" 2>/dev/null | tee -a "$OUT"
  [ -n "$SAVE" ] && "${A[@]}" shell -n "$SAVE"
  restart_all
}

"${A[@]}" wait-for-device
"${A[@]}" root >/dev/null; sleep 2; "${A[@]}" wait-for-device
"${A[@]}" shell -n "getprop" | grep -E 'camera\.talkman' > w1-props-start.txt
"${A[@]}" shell -n "svc power stayon true; settings put system screen_off_timeout 1800000"

# 0/1 baseline (+ q95 check)
test1 X1-base "" "ARC_REQUEST[^ ]* [^ ]* camera=[0-9] pipe=[A-Za-z]+ frames=[0-9]+ status=[0-9-]+"
python3 ../rear-fix/codex-stages/E8-hw-jpeg/tools/jpeginfo.py X1-base.jpg 2>&1 | grep -iE "dqt|est_q" | head -3 | tee -a "$OUT"
# F7
test1 X3a-yboost "yboost=1" "RE16_YBOOST[^,]{0,60}"
test1 X3b-la40frame "la40frame=1" "RE16_LA40_(BIND|ACTIVE)[^ ]* ?[a-z]*=?[a-z-]*|NOSOURCE"
test1 X3c-wbcap "wbcap=1" "RE16_WB_CAP[^ ]* ?[a-zA-Z0-9]*=?[0-9]*"
# F8
test1 X4-arcin "arcrawlsc=1 arcframe3a=1" "RE16_ARC_RAW_GRID rc=[0-9-]+|RE16_ARC_HAL_FRAME[^=]*sent=[0-9]|RE16_ARC_FRAME source=[a-z-]+|ARC_REQUEST[^ ]* [^ ]* camera=[0-9] pipe=[A-Za-z]+ frames=[0-9]+ status=[0-9-]+"
# N1 (one at a time)
test1 X6a-abfoff "abfoff=1" "RE16_ABFOFF[A-Z_]*|RE16_BPC44_IOCTL"
test1 X6b-colorconv "colorconv=1" "RE16_COLORCONV[^ ]* ?changed=[0-9]+|RE16_COLORCONV"
test1 X6c-demosaic "demosaic=1" "RE16_DEMOSAIC[^ ]* ?fnv=[0-9a-f]+|RE16_DEMOSAIC"
test1 X6d-chromaoff "chromaoff=1" "RE16_CHROMAOFF[^,]{0,40}"
test1 X6e-ltmwin "ltmwin=1" "RE16_LTMWIN[^,]{0,30}|WINDOWS_LTM_DMI"
test1 X6f-bpc44dyn "bpc44=2" "RE16_BPC44_DYN[A-Z_]* ?mask440=[0-9]+|RE16_BPC44_DYN[A-Z_]*"
test1 X6g-cppdyn "cppdyn=1" "RE16_CPPDYN[^ ]* ?sensor=[0-9A-F]+|RE16_CPPDYN"
test1 X6h-tnrwin "tnrwin=1" "RE16_TNRWIN[A-Z0-9_]*"
# N2
for m in 1 2 3; do test1 X7-native$m "nativemodes=$m" "RE16_NATIVEMODES_[A-Z]+|NATIVEMODES_HAL[^,]{0,40}re16_level=[0-9]"; done
# N5 worker: 5 consecutive shots with worker kept alive
for k in "arcworker=1" "arcdiag=1"; do "${A[@]}" shell -n "setprop $V.${k%%=*} ${k#*=}"; done; restart_all
log "=== X8a worker series $(date +%T)"
for i in 1 2 3 4 5; do bash ./shoot.sh X8a-worker$i "" 2>&1 | tail -1 | tee -a "$OUT"
  grep -ohE "RE16_ARC_WORKER_(READY|JOB|DONE)[^a-z]{0,3}[^\n]{0,90}|RE16_ARC_BOOST state=[0-9][^\n]{0,40}|RE16_ARC_TIME[^\n]{0,80}" X8a-worker$i.logcat.txt | head -4 | tee -a "$OUT"; done
"${A[@]}" shell -n "cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_min_freq /sys/devices/system/cpu/cpu4/cpufreq/scaling_min_freq /sys/class/kgsl/kgsl-3d0/min_pwrlevel; getprop vendor.camera.talkman.arcboost" | tr '\n' ' ' | sed 's/^/after-boost: /' | tee -a "$OUT"; echo | tee -a "$OUT"
# heartbeat: preview open 200 s
export ACT_DELAY=1 ACTIONS='true'
bash ./run-test.sh X8a-heartbeat 200 "" | tail -1 | tee -a "$OUT"; unset ACTIONS ACT_DELAY
grep -ohE "RE16_ARC_WORKER_(HEARTBEAT|LEASE_EXPIRED)[^\n]{0,50}" X8a-heartbeat.logcat.txt | sort | uniq -c | tee -a "$OUT"
# N5 ZSL rear, static
test1 X8b-zsl1 "arcworker=0 zsl=1 zsllagms=100" "RE16_ZSL_(SELECTED|SKIP)[^\n]{0,120}|ARC_APPLIED[^\n]{0,40}zsl=[0-9]"
# N6 arcwin1to1 with worker; stable scene
test1 X9a-win1to1 "arcwin1to1=1 arcworker=1" "RE16_ARC_WIN1TO1_[A-Z_]+[^\n]{0,20}source=[a-z0-9-]+|RE16_ARC_WIN1TO1_WORKER[^\n]{0,90}"
test1 X9b-win1to1-zsl "arcwin1to1=1 arcworker=0 zsl=1" "RE16_ARC_WIN1TO1_[A-Z_]+[^\n]{0,20}source=[a-z0-9-]+|RE16_ZSL_(SELECTED|SKIP)[^\n]{0,80}"
# restore worker/diag
"${A[@]}" shell -n "setprop $V.arcworker 0; setprop $V.arcdiag 0"
# kernel CCI ACK stamp
"${A[@]}" shell -n "echo 1 > /sys/module/msm_sensor/parameters/talkman_cci_ack_stamp"
export ACT_DELAY=1 ACTIONS='true'; bash ./run-test.sh X9c-cciack 8 "" | tail -1 | tee -a "$OUT"; unset ACTIONS ACT_DELAY
"${A[@]}" shell -n "cat /sys/module/msm_sensor/parameters/talkman_cci_ack_last" | sed 's/^/cci_ack_last: /' | tee -a "$OUT"
"${A[@]}" shell -n "echo 0 > /sys/module/msm_sensor/parameters/talkman_cci_ack_stamp; cat /sys/module/msm_sensor/parameters/talkman_cci_ack_last" | sed 's/^/cci_ack_off: /' | tee -a "$OUT"
# final prop diff vs start
"${A[@]}" shell -n "getprop" | grep -E 'camera\.talkman' | diff w1-props-start.txt - | sed 's/^/propdiff: /' | tee -a "$OUT"
log "=== DONE $(date +%T)"
