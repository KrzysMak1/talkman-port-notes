#!/usr/bin/env python3
"""E7: wektory testowe budzetu baterii z ORYGINALNEGO sterownika Windows (emulacja Unicorn z E6b).
Wyjscie: tests/budget-vectors.txt  (wartosci, bez kodu Microsoftu).  Wiersz:
  nhist h0 h1 ... h(nhist-1) | S | a b c | -> a' b' c' | blocked
nhist = liczba probek w historii PRZED wywolaniem (0..20), S = probka dopisywana w wywolaniu (mA).
Wymaga lokalnie E6b-flash-calib/inputs/qccamflash8992.sys (LOCAL-ONLY)."""
import sys, random
from pathlib import Path
E6B = Path(__file__).resolve().parents[2] / 'E6b-flash-calib'
sys.path.insert(0, str(E6B / 'scripts'))
from hill_emu import *
import run_grid

def one(hist, S, cnt):
    e = run_grid.fresh(tuple(c * 50 for c in cnt), history=hist if hist else None)
    if not hist:
        e.w8(D['hist_idx'], 0xff)
    e.fuel_samples = [S]
    r = run_grid.setflash(e, 2, 2, 100, 10000)
    regs = run_grid.regs_of(r)
    if '0x02' not in regs:
        return None
    return tuple(int(regs['0x%02x' % k], 16) for k in (2, 3, 4))

random.seed(7)
vec = []
cases = []
for nh in (0, 1, 2, 5, 19, 20):
    for S in (0, 300, 1500, 2500, 3000, 3500, 4000, 4300, 4500, 4900, 5000, 5200):
        for cnt in ((16, 16, 16), (24, 24, 0), (8, 8, 8), (24, 5, 1), (2, 2, 2), (1, 1, 1), (24, 0, 24), (10, 0, 20), (3, 4, 5), (12, 12, 12)):
            cases.append((nh, S, cnt))
random.shuffle(cases)
cases = cases[:int(sys.argv[1]) if len(sys.argv) > 1 else 200]
out = []
for nh, S, cnt in cases:
    hist = [random.choice((0, 400, 900, 1800, 2500, 3200, 4100)) for _ in range(nh)]
    try:
        res = one(hist, S, cnt)
    except RuntimeError:
        continue   # historia samych zer: Windows wpada w UDF (dzielenie przez 0) - w jadrze: fallback 250 mA
    out.append('%d %s | %d | %d %d %d | %s' % (nh, ' '.join(map(str, hist)), S, *cnt, ('-> %d %d %d | 0' % res) if res else '-> 0 0 0 | 1'))
Path(__file__).resolve().parents[1].joinpath('tests/budget-vectors.txt').write_text('\n'.join(out) + '\n')
print(len(out), 'wektorow')
