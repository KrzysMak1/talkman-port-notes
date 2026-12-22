#!/usr/bin/env python3
"""Codex (W7). Read saved captures from one boot. No device connection."""
import re
import sys
from pathlib import Path


def lines(path):
    return Path(path).read_text(errors='replace').splitlines()


def check_domain(ps):
    rows = [row.split() for row in lines(ps)]
    app = [r for r in rows if len(r) >= 3 and r[2] == 'org.lineageos.lumiacamera']
    if not app:
        sys.exit('Brak procesu głównego w ps (LABEL PID ARGS).')
    for row in app:
        print(*row[:3])
        if not re.fullmatch(r'u:r:lumia_camera_app:s0(?::[\dc,]+)?', row[0]):
            sys.exit('Błędna domena aparatu.')
    print('PASS lumia_camera_app')


def check_shift(samples, log):
    stamps = {}
    for row in lines(samples):
        if not re.fullmatch(r'\d+(?:\s+\d+){7}', row.strip()):
            continue
        cam, valid, seq, ns, ag, dg, coarse, shift = map(int, row.split())
        if cam == 0 and valid == 1 and seq and ns >= 1000 and 1 <= shift <= 7:
            stamps[ns // 1000, ag, dg, coarse, shift] = seq
    hits = set()
    for row in lines(log):
        if 'TalkmanSensorACK' not in row or 'KERNEL_WRITE_SUCCESS' not in row:
            continue
        fields = dict(re.findall(r'\b(\w+)=(\d+)\b', row))
        if fields.get('profile') != '0' or fields.get('regs') != '17':
            continue
        key = tuple(int(fields.get(k, -1)) for k in
                    ('timeUs', 'analogCode', 'digitalCode', 'coarse', 'shift'))
        if key in stamps and key not in hits:
            print(f'CCI seq={stamps[key]} ACK sequence={fields.get("sequence")} '
                  f'timeUs={key[0]} AG={key[1]} DG={key[2]} coarse={key[3]} shift={key[4]}')
            hits.add(key)
    if not hits:
        sys.exit('Brak zgodnej próbki tyłu z shift > 0. Sprawdź log i okno odczytu sysfs.')
    print(f'PASS timeUs == mono_ns // 1000 dla {len(hits)} zapisów z shift > 0')


if len(sys.argv) == 2:
    check_domain(sys.argv[1])
elif len(sys.argv) == 3:
    check_shift(*sys.argv[1:])
else:
    sys.exit('python3 check-phone.py ps.txt | python3 check-phone.py cci.txt logcat.txt')
