#!/usr/bin/env python3
"""Symulacja łańcucha paczek na sumach z telefonu (tylko odczyt przez adb)."""
import pathlib, subprocess, sys
C = pathlib.Path(__file__).resolve().parent.parent
W = C / 'W13-diagnostyka-domkniecie'
chain = [('W9', C/'W9-czas-analyzer/deploy'), ('W10p', W/'deploy-poprawione/W10'), ('W11', C/'W11-luki-dalej/deploy'),
         ('W12p', W/'deploy-poprawione/W12'), ('L1', C/'L1-lampa-blysk/deploy/vendor'), ('L2', C/'L2-lampa-sensor/deploy/vendor'), ('W13', W/'deploy')]
def rd(p): return [(l.split()[0], l.split()[1].lstrip('*')) for l in p.read_text().splitlines() if l.strip()] if p.exists() else []
files = sorted({f for _, d in chain for n in ('base', 'prereq', 'new') for _, f in rd(d/(n+'.sha256')) if f.startswith('vendor/')}
               | {f for _, f in rd(C/'L2-lampa-sensor/deploy/prereq.sha256')} | {f for _, f in rd(C/'L1-lampa-blysk/deploy/prereq.sha256')})
out = subprocess.run(['adb', '-s', '<SERIAL>', 'shell', '-n', 'sha256sum ' + ' '.join('/'+f for f in files)], capture_output=True, text=True).stdout
st = {l.split()[1].lstrip('/'): l.split()[0] for l in out.splitlines() if len(l.split()) == 2}
print('plików na telefonie', len(st), 'z', len(files)); bad = 0; apk = None
for name, d in chain:
    pre = rd(d/'prereq.sha256') + (rd(d.parent/'prereq.sha256') if name[0] == 'L' else [])
    for kind, rows in (('prereq', pre), ('base', rd(d/'base.sha256'))):
        for h, f in rows:
            if f.endswith('.apk'):
                if apk and apk[1] != h: print(name, 'APK baza niezgodna', f, h[:8], apk); bad += 1
            elif f in st and st[f] != h: print(name, kind, 'NIEZGODNY', f, st[f][:8], '!=', h[:8]); bad += 1
            elif f not in st: print(name, kind, 'brak na telefonie', f)
    for h, f in rd(d/'new.sha256'):
        if f.endswith('.apk'): apk = (f, h)
        else: st[f] = h
    print('  ', name, 'nowych', len(rd(d/'new.sha256')))
print('NIEZGODNOŚCI', bad); sys.exit(bool(bad))
