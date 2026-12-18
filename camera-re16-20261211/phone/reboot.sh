#!/usr/bin/env bash
# Reboot the Lumia, wait for boot, re-root, show camera services.
A=(adb -s <SERIAL>)
"${A[@]}" reboot; sleep 10
timeout 300 "${A[@]}" wait-for-device || { echo "no device after 300 s"; exit 1; }
for i in $(seq 1 100); do [ "$("${A[@]}" shell -n getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ] && break; sleep 3; done
"${A[@]}" root >/dev/null; sleep 4; "${A[@]}" wait-for-device
"${A[@]}" shell -n 'uptime; getenforce; getprop sys.boot_completed; ps -A -o NAME | grep -E "talkman|cameraserver|qcamerasvr"'
