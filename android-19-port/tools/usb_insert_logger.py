#!/usr/bin/env python3
"""Logger for the "phone restarts when the USB cable to the PC is plugged in" problem (Lumia 950, talkman).

Background: work/rom-current-20261124/usb-reboot.md (PMIC: power-off UVLO, power-on SMPL + USB insertion,
empty pstore -> a supply collapse, not a kernel crash). This tool records what the charger and the battery
do around the moment of insertion so the cause can be found.

  python3 usb_insert_logger.py start   # needs adb over Wi-Fi or a running session; see the note below
  python3 usb_insert_logger.py fetch   # after the test (also after a restart): copy log + pstore + dmesg
  python3 usb_insert_logger.py stop    # stop the logger and restore the charger debug mask

The test itself needs the cable unplugged, so start the logger over `adb connect <phone-ip>` (Wi-Fi adb) or
start it while plugged, unplug, wait 10 s, then plug the cable in again.

On the phone (root, userdebug) the logger samples every 50 ms into /data/local/tmp/usb-insert/log.csv and
calls `sync` after every sample, so the data written before a supply collapse survives:
  uptime, battery voltage_now/current_now/capacity/status, usb present/online/current_max/type,
  input_current_max, dc online, smbcharger debug state.
It also enables the qpnp_smbcharger debug mask (0xff) only for the duration of the logger; `stop` and the
next reboot restore the original value. Nothing else on the phone changes. Only `adb -s <SERIAL>`.
"""
import os
import subprocess
import sys
import time

SERIAL = '<SERIAL>'
DEV_DIR = '/data/local/tmp/usb-insert'

DEVICE_SCRIPT = r'''#!/system/bin/sh
# talkman USB insertion logger (usb_insert_logger.py). Stops when $D/stop exists.
D=/data/local/tmp/usb-insert
P=/sys/class/power_supply
M=/sys/module/qpnp_smbcharger/parameters/debug_mask
r() { [ -r "$1" ] && cat "$1" 2>/dev/null || echo NA; }
[ -w "$M" ] && { r "$M" > $D/debug_mask.orig; echo 0xff > "$M"; }
echo "uptime,batt_mv,batt_ma,capacity,status,usb_present,usb_online,usb_cur_max,usb_type,input_cur_max,dc_online" > $D/log.csv
sync
while [ ! -e $D/stop ]; do
  up=$(cut -d' ' -f1 /proc/uptime)
  echo "$up,$(r $P/battery/voltage_now),$(r $P/battery/current_now),$(r $P/battery/capacity),$(r $P/battery/status),$(r $P/usb/present),$(r $P/usb/online),$(r $P/usb/current_max),$(r $P/usb/type),$(r $P/battery/input_current_max),$(r $P/dc/online)" >> $D/log.csv
  sync
  usleep 50000 2>/dev/null || sleep 0.05
done
[ -f $D/debug_mask.orig ] && [ -w "$M" ] && cat $D/debug_mask.orig > "$M"
rm -f $D/stop $D/running
'''


def adb(*args, check=False):
    r = subprocess.run(['adb', '-s', SERIAL, *args], capture_output=True, text=True)
    if check and r.returncode:
        sys.exit(f'adb {" ".join(args)} failed: {r.stderr.strip()}')
    return r.stdout


def start():
    adb('root')
    time.sleep(1)
    adb('shell', f'mkdir -p {DEV_DIR} && rm -f {DEV_DIR}/stop', check=True)
    tmp = os.path.join(os.path.dirname(os.path.abspath(__file__)), '.usb-logger.sh')
    with open(tmp, 'w') as f:
        f.write(DEVICE_SCRIPT)
    adb('push', tmp, f'{DEV_DIR}/logger.sh', check=True)
    os.remove(tmp)
    if 'yes' in adb('shell', f'[ -e {DEV_DIR}/running ] && echo yes'):
        sys.exit('logger already running (use stop first)')
    adb('shell', f'chmod 755 {DEV_DIR}/logger.sh && touch {DEV_DIR}/running && '
                 f'(nohup {DEV_DIR}/logger.sh >/dev/null 2>&1 &)', check=True)
    print('logger running on the phone; now unplug, wait 10 s, plug the PC cable in; then run "fetch"')


def stop():
    adb('shell', f'touch {DEV_DIR}/stop')
    print('stop requested (the debug mask is restored by the logger)')


def fetch():
    out = time.strftime('usb-insert-%Y%m%d-%H%M%S')
    os.makedirs(out, exist_ok=True)
    adb('root')
    time.sleep(1)
    adb('pull', f'{DEV_DIR}/log.csv', os.path.join(out, 'log.csv'))
    for name, cmd in [('pon.txt', 'dmesg | grep -i "Power-on reason\\|Power-off reason\\|charger power-on"'),
                      ('dmesg.txt', 'dmesg'),
                      ('pstore-list.txt', 'ls -la /sys/fs/pstore/'),
                      ('pstore-console.txt', 'cat /sys/fs/pstore/console-ramoops* 2>/dev/null'),
                      ('battery.txt', 'dumpsys battery')]:
        with open(os.path.join(out, name), 'w') as f:
            f.write(adb('shell', cmd))
    print('saved to', out)


if __name__ == '__main__':
    {'start': start, 'stop': stop, 'fetch': fetch}.get(sys.argv[1] if len(sys.argv) > 1 else '',
                                                       lambda: sys.exit(__doc__))()
