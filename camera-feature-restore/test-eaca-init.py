#!/usr/bin/env python3
"""Bounded volatile initialization from exact 0AEACA05 DCC; no AF move/NVM writes."""
import datetime, json, pathlib, re, subprocess, time

OUT = pathlib.Path(__file__).resolve().parent / 'eaca-minimal-init'
OUT.mkdir(exist_ok=True)
ADB = ['adb', '-s', '<SERIAL>']
BASE = '/sys/kernel/debug/talkman-cci-scan/'
events = []

def shell(cmd):
    r = subprocess.run(ADB + ['shell', cmd], capture_output=True, timeout=25)
    value = r.stdout.decode(errors='replace')
    events.append({'time': datetime.datetime.now(datetime.timezone.utc).isoformat(),
                   'command': cmd, 'rc': r.returncode, 'stdout': value,
                   'stderr': r.stderr.decode(errors='replace')})
    (OUT / 'events.json').write_text(json.dumps(events, indent=2))
    if r.returncode:
        raise RuntimeError(events[-1])
    return value

def reg(reg, val=None, sid=0x3e, width=1):
    if val is None:
        cmd = f'r 1 {sid:#x} {reg:#x} 2 {width}'
    else:
        cmd = f'w 1 {sid:#x} {reg:#x} {val:#x} 2 {width}'
    out = shell(f"echo '{cmd}' > {BASE}i2c && cat {BASE}i2c")
    lines = [s for s in out.splitlines() if s.startswith('r m') or s.startswith('w m')]
    if not lines or not lines[-1].endswith(' rc=0'):
        raise RuntimeError(out)
    if val is None:
        return int(re.search(r'-> (0x[0-9a-f]+)', lines[-1]).group(1), 16)

report = {'source_dcc_sha256': '6fcbdf9d37893224bf864bb16979f631a919cfad97a809788e0da8a161a4d988',
          'focus_movement_requested': False, 'firmware_uploaded': False}
try:
    shell('am force-stop org.lineageos.snap; am force-stop org.lineageos.talkmancameraprobe; stop cameraserver; stop qcamerasvr')
    shell(f'echo rear > {BASE}power')
    model = reg(0, sid=0x10, width=2)
    revision = reg(2, sid=0x10, width=2)
    companion = reg(0, width=2)
    report['identity'] = {'model': model, 'revision_manufacturer': revision, 'companion': companion}
    assert (model, revision, companion) == (0xeaca, 0x050a, 0x6500), report
    report['before'] = {hex(r): reg(r) for r in [0x520, 0x521, 0x524, 0x525, 0x5f0, 0x5f1, 0x5f2, 0x5f3]}
    reg(0x520, 1)
    start = time.monotonic()
    ready = 0
    polls = []
    # Host transport latency is included. This is a 1-second wall-clock bound,
    # not a claim that USB can reproduce the driver's 1-ms polling interval.
    while len(polls) < 100 and time.monotonic() - start < 1:
        ready = reg(0x524)
        polls.append({'elapsed_ms': round((time.monotonic() - start) * 1000, 3), 'value': ready})
        if ready:
            break
        time.sleep(.001)
    report['polls'] = polls
    report['ready'] = bool(ready)
    if ready:
        reg(0x5f2, 2)
    report['after'] = {hex(r): reg(r) for r in [0x520, 0x521, 0x524, 0x525, 0x5f0, 0x5f1, 0x5f2, 0x5f3]}
    report['dmesg_tail'] = shell('dmesg | tail -n 160')
finally:
    try:
        shell(f'echo off > {BASE}power')
    finally:
        shell('start qcamerasvr; sleep 2; start cameraserver')
    (OUT / 'result.json').write_text(json.dumps(report, indent=2))
print(json.dumps({k: v for k, v in report.items() if k != 'dmesg_tail'}, indent=2))
