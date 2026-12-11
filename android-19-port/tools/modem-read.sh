#!/bin/bash
# Odczyty modemu tylko do odczytu (tel2/modem, krok 1.2-1.3). Claude 6.12.2026.
set -u; umask 077; cd $WORK
L=<SERIAL>; M=tel2-20261206/modem; D="$M/phone-private-$(date -u +%Y%m%dT%H%M%SZ)"; mkdir -m 700 "$D"; echo "$D"
adb -s $L push "$M/tests/talkman-modem-read" /data/local/tmp/talkman-modem-read >/dev/null
adb -s $L push tel1-20261206/volte/tests/talkman-qmi-ims-list /data/local/tmp/talkman-qmi-ims-list >/dev/null
adb -s $L push "$M/tests/talkman-efs-read" /data/local/tmp/talkman-efs-read >/dev/null
adb -s $L shell chmod 0700 /data/local/tmp/talkman-modem-read /data/local/tmp/talkman-qmi-ims-list /data/local/tmp/talkman-efs-read
for n in 1 2; do
  timeout 40 adb -s $L shell 'env LD_LIBRARY_PATH=/vendor/lib64 timeout 20 /data/local/tmp/talkman-qmi-ims-list' > "$D/services-$n.txt" 2>&1
  timeout 90 adb -s $L shell 'env LD_LIBRARY_PATH=/vendor/lib64 timeout 70 /data/local/tmp/talkman-modem-read' > "$D/pdc-dms-$n.txt" 2>&1
  [ "$n" = 1 ] && sleep 15
done
adb -s $L shell 'getprop persist.dbg.ims_volte_enable' > "$D/ims-prop.txt"
python3 -B "$M/src/offline.py" pdc-labels "$D/pdc-dms-2.txt" > "$D/pdc-catalogue.txt" 2>&1
timeout 40 adb -s $L shell 'env LD_LIBRARY_PATH=/vendor/lib64 timeout 20 /data/local/tmp/talkman-efs-read --probe 19' > "$D/efs-probe19.txt" 2>&1
echo DONE
