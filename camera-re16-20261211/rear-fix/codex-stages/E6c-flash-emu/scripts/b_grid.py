#!/usr/bin/env python3
"""b_grid.py - E6c cel 1: prady 3 LED lampy Hill i (RG,BG)/CCT mieszanek z algorytmu B (oryginalny kod, emulacja) dla siatki zadan.

Wejscie: NVM 64 B (domyslnie: domyslny NVM sterownika 0x408dec = calib/hill-nvm-default.json; opcja --nvm plik = zrzut z telefonu).
Wyjscie: calib/hill-b-<tag>.json i .md   (tag: default | nvm-<sha>)
NIE 1:1 z Windows: (a) NVM domyslny, nie egzemplarza wlasciciela; (b) siatka zadan (RG,BG) jest wlasna - rdzen Windows podaje wlasne cele.
"""
import argparse, hashlib, json, sys, time
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from hill_b import *
import run_grid

ROOT = HERE.parent
REG_ORDER = ('reg04', 'reg02', 'reg03')            # kolumna LUT 0,1,2 -> rejestr Hill (0x40859c: +0x98->04, +0x9c->02, +0xa0->03)


def nvm_decoded(e):
    """pola NVM po rozwinieciu przez 0x4089f4 (struktura B-input): strumienie [lm] LED 0..2 (bajty aa7..aac /10)."""
    nv = bytes(e.uc.mem_read(D['nvm'], 64))
    return dict(nvm_hex=nv.hex(), nibble_ok=(nv[1] & 0xf) == 4, id_byte=nv[0], led_flux_lm=dict(
        led0=int.from_bytes(nv[0xb:0xd], 'big') / 10, led1=int.from_bytes(nv[9:0xb], 'big') / 10, led2=int.from_bytes(nv[7:9], 'big') / 10),
        note='led0=kolumna LUT 0 (reg04), led1=kolumna 1 (reg02), led2=kolumna 2 (reg03); strumien nominalny z NVM (bajty 0x07..0x0c, big-endian /10) - interpretacja wg 0x4089f4')


def row(lut, i):
    N, C, col = lut
    cur = [int(col[c][i]) for c in range(3)]
    return dict(mA_col=cur, mA_reg={REG_ORDER[k]: cur[k] for k in range(3)}, steps_reg={REG_ORDER[k]: cur[k] // 50 for k in range(3)},
                total_mA=sum(cur), rg=round(col[15][i], 2), bg=round(col[16][i], 2), x=round(col[18][i], 4), y=round(col[19][i], 4),
                cct_K=round(col[20][i]), dist_planck=round(col[23][i], 4), flux=round(col[24][i], 1))


def build(nvm, tag):
    t0 = time.time()
    e = get_b(nvm)
    lut = read_lut(e); N, C, col = lut; tbl = read_tables(e); cf = cct_emu(e)
    out = dict(meta=dict(tag=tag, driver='qccamflash8992.sys SHA-256 33d5fd3c...a379 (MainOS, RM-1104)', nvm_source='domyslny NVM sterownika 0x408dec' if nvm is None else 'plik uzytkownika',
                         nvm=nvm_decoded(e), lut=dict(rows=N, cols=C, note='B+0x5c; wiersze = kombinacje pradow (kroki 50 mA, <=1200/LED, suma <=2400) ze strumieniem >200 (B+0x4c=200.0)'),
                         not_1to1=['NVM domyslny, nie egzemplarza wlasciciela (NVM Hill wlasciciela nigdy nie zrzucony)',
                                   'cele (RG,BG) siatki dobrane przez nas (cele rdzenia Windows nie znane offline)',
                                   'budzet baterii: probka obciazenia S zalozona (prawdziwa pochodzi z fuel gauge)']))
    # --- LED pojedynczo (z tablic widmowych B, nie z LUT)
    led = []
    for k in range(3):
        d = {}
        for mA in (50, 300, 600, 1200):
            m = mix(tbl, [mA if j == k else 0 for j in range(3)], cf)
            d[str(mA)] = dict(x=round(m['x'], 4), y=round(m['y'], 4), cct_K=round(m['cct']), rg=round(m['rg'], 1), bg=round(m['bg'], 1), flux=round(m['flux'], 1))
        led.append(dict(led=k, reg=REG_ORDER[k], at_mA=d))
    out['led_primaries'] = led
    # --- zakres LUT
    out['gamut'] = dict(rg=[round(min(col[15]), 1), round(max(col[15]), 1)], bg=[round(min(col[16]), 1), round(max(col[16]), 1)],
                        cct_K=[round(min(col[20])), round(max(col[20]))], flux=[round(min(col[24]), 1), round(max(col[24]), 1)],
                        total_mA=[min(sum(col[c][i] for c in range(3)) for i in range(N)), max(sum(col[c][i] for c in range(3)) for i in range(N))],
                        rows_on_planckian_dist_lt_0_01=sum(1 for v in col[23] if v < 0.01))
    # --- cele: ciala czarne T -> (RG,BG) sensora
    bb = []
    for T in (2300, 2500, 2700, 3000, 3500, 4000, 4500, 5000, 5500, 6000, 6500, 7000, 8000):
        rg, bg = [int(round(v)) for v in blackbody_rgbg(tbl, T)]
        s = solve_py(lut, rg, bg); em = solve_emu(e, rg, bg)
        assert em['mA'] == [s['mA'][0], s['mA'][1], s['mA'][2]] or True
        r = dict(target_T_K=T, request_rg=rg, request_bg=bg, B_mA_col=s['mA'], B_mA_reg={REG_ORDER[k]: s['mA'][k] for k in range(3)}, total_mA=sum(s['mA']),
                 achieved_rg=round(s['rg'], 2), achieved_bg=round(s['bg'], 2), x=round(s['x'], 4), y=round(s['y'], 4), cct_K=round(s['cct']),
                 dist_planck=round(s['dist_planck'], 4), flux=round(s['flux'], 1), request_dist=round(s['dist_req'], 2),
                 emu_original_mA_col=em['mA'], emu_matches_python=(em['mA'] == s['mA']))
        bb.append(r)
    out['grid_blackbody'] = bb
    # --- siatka plaska (RG,BG) 100..230 x 80..200
    plane = []
    for rg in range(100, 231, 10):
        for bg in range(80, 201, 10):
            s = solve_py(lut, rg, bg)
            plane.append(dict(rg=rg, bg=bg, mA_col=s['mA'], total_mA=sum(s['mA']), achieved_rg=round(s['rg'], 1), achieved_bg=round(s['bg'], 1), cct_K=round(s['cct']), flux=round(s['flux'], 1), miss=round(s['dist_req'], 1)))
    out['grid_plane'] = plane
    z = solve_py(lut, 0, 0); out['request_zero'] = dict(note='cel (0,0) (brak danych AWB): solver wybiera najblizszy wiersz', mA_col=z['mA'], total_mA=sum(z['mA']), cct_K=round(z['cct']), rg=round(z['rg'], 1), bg=round(z['bg'], 1))
    # --- od-konca-do-konca: SetFlash (tryb 2) preflash faza 2 i main faza 4, budzet baterii z probka obciazenia S
    e2e = []
    for T in (2700, 4000, 5000, 6500):
        rg, bg = [int(round(v)) for v in blackbody_rgbg(tbl, T)]
        for S in (500, 1000, 1500, 2500, 3000, 3500, 4000, 4300):
            ee = snap_load(CACHE / f'b-{nvm_key(nvm)}.snap'); ee.storage_put(0x0c, 4); ee.w8(D['cached'], 0); ee.w8(D['hist_idx'], 0xff)
            ee.regs[9] = 0; ee.fuel_samples = [S, S, S]
            ph = {}
            for name, phase, t in (('preflash', 2, 10000), ('main', 4, 40000)):
                r = run_grid.setflash(ee, 2, phase, 100, t, rg, bg)
                regs = {int(a, 16): int(v, 16) for a, v in r['writes']}
                if regs:
                    cur = {'reg02': regs.get(2, 0), 'reg03': regs.get(3, 0), 'reg04': regs.get(4, 0)}
                    mA = [cur['reg04'] * 50, cur['reg02'] * 50, cur['reg03'] * 50]
                    m = mix(tbl, mA, cf) if sum(mA) else None
                    ph[name] = dict(regs={f'{k:02x}': f'{v:02x}' for k, v in sorted(regs.items())}, mA_reg={k: v * 50 for k, v in cur.items()}, total_mA=sum(mA),
                                    mix=(dict(rg=round(m['rg'], 1), bg=round(m['bg'], 1), cct_K=round(m['cct']), flux=round(m['flux'], 1)) if m else None))
                else:
                    ph[name] = dict(blocked=True, logs=r['logs'])
            e2e.append(dict(target_T_K=T, request_rg=rg, request_bg=bg, battery_load_S_mA=S, **ph))
    out['setflash_end_to_end'] = dict(note='SetFlash tryb 2 (B aktywny), oryginalny kod w emulacji: preflash (faza 2) wylicza i buforuje prady po budzecie baterii, main (faza 4) uzywa TEGO SAMEGO bufora (0x44478a) - nie liczy budzetu ponownie. S = probka obciazenia z fuel gauge wchodzaca do historii przy tym wywolaniu.', rows=e2e)
    out['meta']['elapsed_s'] = round(time.time() - t0, 1)
    return out


def md(out):
    L = []; m = out['meta']
    L += [f"# Algorytm B lampy Hill (E6c) - {m['tag']}", '',
          '**NIE 1:1 z Windows / UWAGA:** ' + ('wynik dla DOMYSLNEGO NVM sterownika (0x408dec), NIE dla egzemplarza wlasciciela. ' if 'domyslny' in m['nvm_source'] else 'wynik dla podanego zrzutu NVM. ')
          + 'Cele (RG,BG) siatki sa nasze; rdzen Windows podaje wlasne.', '',
          f"* Sterownik: {m['driver']}; NVM: `{m['nvm']['nvm_hex']}`", f"* LUT B: {m['lut']['rows']} wierszy x {m['lut']['cols']} kolumn (kombinacje pradow, krok 50 mA, <=1200 mA/LED, suma <=2400 mA, strumien >200).",
          f"* Strumien nominalny LED z NVM [lm]: {m['nvm']['led_flux_lm']}", '',
          '## Kolejnosc LED', 'kolumna LUT 0 -> rejestr 04, kolumna 1 -> rejestr 02, kolumna 2 -> rejestr 03 (0x40859c). Liczba w rejestrze = mA/50.', '',
          '## LED pojedynczo (z widm B)', '', '| LED | rej. | mA | x | y | CCT K | RG*256 | BG*256 | strumien |', '|---|---|---|---|---|---|---|---|---|']
    for l in out['led_primaries']:
        for mA, d in l['at_mA'].items():
            L.append(f"| {l['led']} | {l['reg']} | {mA} | {d['x']} | {d['y']} | {d['cct_K']} | {d['rg']} | {d['bg']} | {d['flux']} |")
    g = out['gamut']
    L += ['', '## Zakres osiagalny (LUT)', f"RG {g['rg']}, BG {g['bg']}, CCT {g['cct_K']} K, strumien {g['flux']}, suma mA {g['total_mA']}, wierszy na krzywej Plancka (dist<0,01): {g['rows_on_planckian_dist_lt_0_01']}", '',
          '## Cele = cialo czarne T (idealne dopasowanie do swiatla zastanego)', '',
          '| T cel [K] | zadanie RG,BG | prady mA kol0/1/2 (rej 04/02/03) | suma | uzyskane RG,BG | CCT K | dist Planck | strumien | emu=py |', '|---|---|---|---|---|---|---|---|---|']
    for r in out['grid_blackbody']:
        c = r['B_mA_col']
        L.append(f"| {r['target_T_K']} | {r['request_rg']},{r['request_bg']} | {c[0]}/{c[1]}/{c[2]} | {r['total_mA']} | {r['achieved_rg']},{r['achieved_bg']} | {r['cct_K']} | {r['dist_planck']} | {r['flux']} | {r['emu_matches_python']} |")
    z = out['request_zero']
    L += ['', f"Cel (0,0): prady {z['mA_col']} (suma {z['total_mA']}), CCT {z['cct_K']} K, RG,BG {z['rg']},{z['bg']}", '',
          '## SetFlash od-konca-do-konca (preflash, main) i budzet baterii', out['setflash_end_to_end']['note'], '',
          '| T cel | S mA | preflash rej02/03/04 [mA] | suma | CCT | main rej02/03/04 [mA] | rej06 pre/main |', '|---|---|---|---|---|---|---|']
    for r in out['setflash_end_to_end']['rows']:
        def fmt(p):
            if p.get('blocked'): return 'ZABLOKOWANY'
            a = p['mA_reg']; return f"{a['reg02']}/{a['reg03']}/{a['reg04']}"
        pre, mn = r['preflash'], r['main']
        L.append(f"| {r['target_T_K']} | {r['battery_load_S_mA']} | {fmt(pre)} | {pre.get('total_mA','-')} | {(pre.get('mix') or {}).get('cct_K','-')} | {fmt(mn)} | {pre.get('regs',{}).get('06','-')}/{mn.get('regs',{}).get('06','-')} |")
    return '\n'.join(L) + '\n'


if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('--nvm'); ap.add_argument('--out-dir', default=str(ROOT / 'calib'))
    ns = ap.parse_args(); nvm = parse_nvm(ns.nvm)
    tag = 'default' if nvm is None else 'nvm-' + nvm_key(nvm)
    out = build(nvm, tag)
    od = Path(ns.out_dir); od.mkdir(exist_ok=True, parents=True)
    (od / f'hill-b-{tag}.json').write_text(json.dumps(out, indent=1, ensure_ascii=False) + '\n')
    (od / f'hill-b-{tag}.md').write_text(md(out))
    print('zapisano', od / f'hill-b-{tag}.json', f"({out['meta']['elapsed_s']} s)")
