#!/usr/bin/env python3
"""hill_btable.py - E7: tablica prądow 3 LED lampy Hill (algorytm B) do wgrania na telefon.  Wlasny kod (GPL-2.0), tylko stdlib.

Wejscie: MODEL spektralny (model.json z build_model.py - pochodna Microsoft, LOCAL-ONLY) i NVM 64 B z telefonu.
Wyjscie: tekst `HILLB1 ...` (patrz hill_win_core.h), ladowany do /sys/module/msm_flash/parameters/hill_win_table.
Algorytm (port petli 0x42c034 + solvera 0x42dcfc, zweryfikowany z emulacja oryginalu w tests/):
  LUT = wszystkie (c0,c1,c2) w 0..24, suma <= 48, strumien > 200, RG*256 >= 100;
  zadanie (RG,BG) -> 10 najblizszych wierszy, z nich maks. strumien; tablica = unikalne wyniki dla siatki zadan.
Kolejnosc: kol.0 -> rej.04, kol.1 -> rej.02, kol.2 -> rej.03 (wpis tablicy: c02 c03 c04).
Uzycie:
  hill_btable.py gen --model model.json --out table.txt [--report r.json] [--max-entries 220]
  hill_btable.py check table.txt                       (te same reguly co jadro)
"""
import argparse, heapq, json, math, sys, zlib
from pathlib import Path

NS = 401


def load_model(p):
    m = json.loads(Path(p).read_text())
    assert m['format'] == 'hill-model-1' and m['n_samples'] == NS
    return m


def prepare(m):
    """6-wektory (X,Y,Z,R,G,B) dla kazdego (LED, poziom) po skali strumienia - calka jest liniowa w widmie."""
    cie, sens = m['cie'], m['sens']
    basis = [cie[NS:2 * NS], cie[2 * NS:3 * NS], cie[3 * NS:4 * NS], sens[NS:2 * NS], sens[2 * NS:3 * NS], sens[3 * NS:4 * NS]]
    ycie = basis[1]
    vec = {}
    for k in range(3):
        for lv in range(1, 26):
            spec = m['L'][k][lv]
            mA = lv * 50
            x = mA / 1200.0
            fk = m['fscale'][k] * (0.2789 * x ** 3 - 0.7749 * x ** 2 + 1.4923 * x + 0.0073) / 3.141592
            w = sum(spec[i] * ycie[i] for i in range(NS))
            s = fk / w
            vec[(k, lv)] = [s * sum(spec[i] * b[i] for i in range(NS)) for b in basis]
    return vec


def mix(vec, lv):
    acc = [0.0] * 6
    for k in range(3):
        if lv[k]:
            v = vec[(k, lv[k])]
            for j in range(6):
                acc[j] += v[j]
    X, Y, Z, R, G, B = acc
    return dict(rg=R / G * 256, bg=B / G * 256, flux=Y * 3.141592, x=X / (X + Y + Z), y=Y / (X + Y + Z))


def build_lut(m):
    vec = prepare(m)
    rows = []
    for a in range(25):
        for b in range(25):
            for c in range(25):
                if a + b + c > 48 or a + b + c == 0:
                    continue
                r = mix(vec, (a, b, c))
                if r['flux'] > 200 and r['rg'] >= 100:
                    rows.append((a, b, c, r['rg'], r['bg'], r['flux']))
    return rows


def solve(rows, rg, bg):
    """0x42dcfc: najblizszy (RG,BG), z 10 najblizszych wybierz najwiekszy strumien."""
    near = heapq.nsmallest(10, range(len(rows)), key=lambda i: (rows[i][3] - rg) ** 2 + (rows[i][4] - bg) ** 2)
    best = near[0]
    for i in near[1:]:
        if rows[i][5] > rows[best][5]:
            best = i
    return rows[best]


def make_entries(rows, max_entries=220):
    rgs = [r[3] for r in rows]; bgs = [r[4] for r in rows]
    lo_r, hi_r, lo_b, hi_b = min(rgs), max(rgs), min(bgs), max(bgs)
    for step in (3, 4, 5, 6, 8, 10):
        seen = {}
        rg = lo_r - step
        while rg <= hi_r + step:
            bg = lo_b - step
            while bg <= hi_b + step:
                r = solve(rows, rg, bg)
                seen.setdefault((r[0], r[1], r[2]), r)
                bg += step
            rg += step
        if len(seen) <= max_entries:
            break
    ents = list(seen.values())
    if len(ents) > max_entries:           # farthest-point thinning (coverage in the (RG,BG) plane)
        pick = [ents[0]]
        d = [(e[3] - ents[0][3]) ** 2 + (e[4] - ents[0][4]) ** 2 for e in ents]
        while len(pick) < max_entries:
            i = max(range(len(ents)), key=lambda j: d[j]); pick.append(ents[i])
            d = [min(d[j], (ents[j][3] - ents[i][3]) ** 2 + (ents[j][4] - ents[i][4]) ** 2) for j in range(len(ents))]
        ents = pick
    return ents, step


def emit(ents, nvm_id):
    lines = []
    s = 0
    for a, b, c, rg, bg, fl in sorted(ents, key=lambda r: (r[3], r[4])):
        v = (max(1, min(255, round(rg))), max(1, min(255, round(bg))), b, c, a)   # rg bg c02(=col1) c03(=col2) c04(=col0)
        lines.append(' '.join('%02x' % x for x in v)); s += sum(v)
    return 'HILLB1 nvm=%s n=%d sum=%08x\n' % (nvm_id, len(lines), s & 0xffffffff) + '\n'.join(lines) + '\n'


def check(text):
    """te same reguly co hw_table_parse() w jadrze; zwraca (n, nvm) albo wyjatek"""
    L = text.split()
    assert L[0] == 'HILLB1' and L[1].startswith('nvm=') and L[2].startswith('n=') and L[3].startswith('sum=')
    nvm = L[1][4:]
    assert nvm == 'DEFAULT' or (len(nvm) == 8 and int(nvm, 16) >= 0)
    n = int(L[2][2:]); want = int(L[3][4:], 16); assert len(L[3]) == 12
    v = L[4:]; assert len(v) == 5 * n and 1 <= n <= 256 and all(len(x) == 2 for x in v)
    b = [int(x, 16) for x in v]
    for i in range(n):
        rg, bg, a, c, d = b[5 * i:5 * i + 5]
        assert rg and bg and max(a, c, d) <= 0x18 and 1 <= a + c + d <= 0x30, 'limit Windows (0x18/LED, 0x30 lacznie) naruszony we wpisie %d' % i
    assert sum(b) & 0xffffffff == want, 'suma kontrolna'
    assert len(text) < 4000, 'tablica za dluga dla sysfs (PAGE_SIZE)'
    return n, nvm


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('cmd', choices=['gen', 'check']); ap.add_argument('arg', nargs='?')
    ap.add_argument('--model'); ap.add_argument('--out'); ap.add_argument('--report'); ap.add_argument('--max-entries', type=int, default=220)
    ns = ap.parse_args()
    if ns.cmd == 'check':
        n, nvm = check(Path(ns.arg).read_text()); print('OK n=%d nvm=%s' % (n, nvm)); return
    m = load_model(ns.model)
    nv = bytes.fromhex(m['nvm_hex'])
    nvm_id = 'DEFAULT' if m['nvm_default'] else '%08x' % (zlib.crc32(nv) & 0xffffffff)
    rows = build_lut(m)
    ents, step = make_entries(rows, ns.max_entries)
    text = emit(ents, nvm_id)
    check(text)
    Path(ns.out).write_text(text)
    print('LUT %d wierszy, tablica %d wpisow (krok siatki %g), nvm=%s, %d znakow' % (len(rows), len(ents), step, nvm_id, len(text)))
    if ns.report:
        Path(ns.report).write_text(json.dumps(dict(lut_rows=len(rows), entries=len(ents), grid_step=step, nvm=nvm_id,
                                                    gamut=dict(rg=[min(r[3] for r in rows), max(r[3] for r in rows)], bg=[min(r[4] for r in rows), max(r[4] for r in rows)])), indent=1))


if __name__ == '__main__':
    main()
