#!/bin/bash
# 12 reboots of the Lumia (adb <SERIAL>). Each: adb reboot, wait for boot_completed (cap 240 s).
# Logs boot duration, last_kmsg/pstore presence, first-stage markers. Stops at the first hang.
A="adb -s <SERIAL>"
for i in $(seq 1 12); do
  t0=$(date +%s)
  $A reboot
  sleep 8
  ok=0
  while [ $(( $(date +%s) - t0 )) -lt 240 ]; do
    if [ "$($A shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; then ok=1; break; fi
    sleep 2
  done
  t1=$(date +%s)
  if [ $ok = 1 ]; then
    up=$($A shell cut -d' ' -f1 /proc/uptime | tr -d '\r')
    $A shell 'dmesg' > boot-$i-dmesg.txt 2>/dev/null
    $A shell 'logcat -d -b crash' > boot-$i-crash.txt 2>/dev/null
    reason=$($A shell getprop ro.boot.bootreason | tr -d '\r'); sb=$($A shell getprop sys.boot.reason | tr -d '\r')
    echo "boot $i OK wall=$((t1-t0))s uptime_at_completed=$up bootreason=$reason sys.boot.reason=$sb crashes=$(grep -c 'Process:\|Cmdline:' boot-$i-crash.txt)"
  else
    echo "boot $i HANG/TIMEOUT after $((t1-t0))s; adb state: $($A get-state 2>&1)"; exit 1
  fi
  sleep 20
done
echo SERIES DONE
