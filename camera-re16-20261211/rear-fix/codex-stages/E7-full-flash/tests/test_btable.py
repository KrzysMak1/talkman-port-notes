#!/usr/bin/env python3
"""E7: test generatora tablicy B (tools/hill_btable.py) wzgledem ORYGINALNEGO algorytmu B w emulacji (E6c).
Wymaga lokalnych danych (LOCAL-ONLY): calib/model-*.json, E6c cache/b-*.snap + sterownik. Brak => SKIP (kod wyjscia 0, komunikat)."""
import json, math, random, sys
from pathlib import Path
H = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(H / 'tools'))
import hill_btable as hb
E6C = H.parent / 'E6c-flash-emu'
if not (H / 'calib/model-owner.json').exists() or not (E6C / 'cache').exists():
    print('SKIP: brak lokalnych danych (model/emulacja)'); sys.exit(0)
sys.path.insert(0, str(E6C / 'scripts'))
from hill_b import get_b, read_lut, solve_py, parse_nvm
fails = 0
def chk(c, msg):
    global fails
    print(('PASS ' if c else 'FAIL ') + msg)
    if not c: fails += 1
for tag, model, nvm in (('owner', 'model-owner.json', H.parent / 'E6d-hill-nvm/nvm-dumps/hill-nvm-1.bin'), ('default', 'model-default.json', None)):
    m = hb.load_model(H / 'calib' / model)
    rows = hb.build_lut(m)
    e = get_b(parse_nvm(nvm) if nvm else None)
    N, C, col = read_lut(e)
    emu = {(int(col[0][i]), int(col[1][i]), int(col[2][i])): i for i in range(N)}
    mine = {(r[0] * 50, r[1] * 50, r[2] * 50): r for r in rows}
    chk(set(emu) == set(mine), f'{tag}: wiersze LUT == oryginal ({len(mine)} / {N})')
    worst = max(max(abs(mine[k][3] - col[15][i]), abs(mine[k][4] - col[16][i])) for k, i in emu.items())
    chk(worst < 2e-3, f'{tag}: (RG,BG) wierszy == oryginal, max roznica {worst:.5f}')
    random.seed(11)
    eq = 0; far = 0.0; T = 60
    for _ in range(T):
        rg, bg = random.uniform(95, 235), random.uniform(75, 210)
        a = solve_py((N, C, col), rg, bg); b = hb.solve(rows, rg, bg)
        same = (a['mA'][0], a['mA'][1], a['mA'][2]) == (b[0] * 50, b[1] * 50, b[2] * 50)
        eq += same
        if not same:   # remis w float32: wynik musi lezec rownie blisko
            far = max(far, abs(math.hypot(a['rg'] - rg, a['bg'] - bg) - math.hypot(b[3] - rg, b[4] - bg)))
    chk(eq >= T - 3 and far < 0.5, f'{tag}: solver == oryginal na {T} celach ({eq} identycznych, max roznica odleglosci {far:.3f})')
    ents, step = hb.make_entries(rows)
    text = hb.emit(ents, 'DEFAULT' if tag == 'default' else 'a9a59852')
    n, _ = hb.check(text); chk(n == len(ents) and len(text) < 4000, f'{tag}: tablica {n} wpisow, {len(text)} znakow (< PAGE_SIZE)')
    # jakosc wyszukiwania w tablicy (jadro: najblizszy wpis) wzgledem dokladnego solvera
    tab = [(int(x[0], 16), int(x[1], 16)) for x in (l.split() for l in text.splitlines()[1:])]
    errs = []
    for _ in range(400):
        rg, bg = random.uniform(100, 230), random.uniform(80, 200)
        ex = hb.solve(rows, rg, bg)
        near = min(tab, key=lambda t: (t[0] - rg) ** 2 + (t[1] - bg) ** 2)
        errs.append(math.hypot(near[0] - ex[3], near[1] - ex[4]))
    print(f'     {tag}: odleglosc (RG,BG) wpisu tablicy od dokladnego rozwiazania: srednia {sum(errs)/len(errs):.2f}, p95 {sorted(errs)[380]:.2f}, max {max(errs):.2f}')
    chk(sum(errs) / len(errs) < 6.0, f'{tag}: sredni blad wyszukiwania w tablicy < 6 jednostek RG*256')
print('RESULT:', 'ALL PASS' if not fails else f'{fails} FAIL'); sys.exit(1 if fails else 0)
