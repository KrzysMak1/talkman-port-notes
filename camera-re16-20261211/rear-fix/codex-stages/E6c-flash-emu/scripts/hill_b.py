#!/usr/bin/env python3
"""hill_b.py - E6c: algorytm B (qccamflash8992.sys, dobor pradow 3 LED lampy Hill) uruchamiany w emulacji.

Przyczyna bledu E6b (ustalona w E6c): wywolania emu_start(count=400M) konczyly sie CICHO po 400M instrukcji, w srodku 0x42c034
(budowa tablicy LUT, ~2,3 mld instrukcji). Dlatego B+0x5c zostawalo puste (B+0x60 = 0x242d = wartosc z konstruktora).
Poprawka: limit >= 4 mld instrukcji + wykrywanie niezakonczonej funkcji (hill_emu.call) + hooki tylko na atrapach (6x szybciej).

Uzycie:
  python3 scripts/hill_b.py build [--nvm PLIK]   # buduje LUT (~2,5 min), zapisuje cache/b-<sha>.snap
  python3 scripts/hill_b.py solve RG BG [--nvm PLIK]
  (PLIK: 64 bajty NVM Hill jako plik binarny albo tekst hex; None = domyslny NVM sterownika 0x408dec)
"""
import array, hashlib, math, os, pickle, struct, sys, time, zlib
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from hill_emu import *

CACHE = HERE.parent / 'cache'
NSAMP, NLED_STEPS = 0x191, 0x19          # 401 probek 380..780 nm, 26 poziomow
COLS = 25                                  # kolumn w LUT (B+0x64 = 0x19)
COLNAME = {0: 'mA_LED0(reg04)', 1: 'mA_LED1(reg02)', 2: 'mA_LED2(reg03)', 15: 'RG*256', 16: 'BG*256', 18: 'x', 19: 'y',
           20: 'CCT_K', 23: 'dist_Planck', 24: 'luminous_flux'}


def parse_nvm(arg):
    """plik binarny 64 B albo tekst hex (spacje/dwukropki/0x dozwolone) -> bytes(64)."""
    if arg is None: return None
    raw = Path(arg).read_bytes()
    if len(raw) != 64:
        txt = raw.decode('ascii', 'ignore').lower().replace('0x', '')
        txt = ''.join(c for c in txt if c in '0123456789abcdef')
        raw = bytes.fromhex(txt)
    if len(raw) != 64: raise SystemExit(f'NVM musi miec 64 B, jest {len(raw)}')
    return raw


def nvm_key(nvm): return 'default' if nvm is None else hashlib.sha256(nvm).hexdigest()[:16]


def build_b(nvm=None, max_insn=6_000_000_000, verbose=True):
    """Buduje obiekt B jak sterownik: NVM -> struktura rozwinieta (0x4089f4) -> 0x409370 (konstruktor 0x42ba28 + LUT 0x42c034)."""
    e = HillEmu(log=False); e.init_state(); e.w32(D['b_ptr'], 0)
    buf = e.alloc(0x700)
    if nvm is None:
        e.call(F['nvm_default'])                      # domyslny NVM sterownika (0x408dec) -> DAT_00444aa0
        ok = e.call(F['nvm_expand'], (buf,))
        e.w32(D['nvm_exp_ptr'], buf)
    else:
        e.nvm_bytes = nvm                             # model ukladu Hill zwraca 4 strony po 16 B (jak 0x408878)
        ok = e.call(0x409f44, (buf, 0x648, e.alloc(8)))   # sciezka sterownika: 0x408878 + 0x4089f4 + DAT_00444798
        if not ok: raise SystemExit('NVM odrzucony przez 0x4089f4 (wymagane (bajt[1] & 0xF) == 4)')
    req = e.alloc(0x40); e.w32(req, 6)
    t = time.time()
    e.call(0x409dc0, (req,), max_insn=max_insn)       # IOCTL 6: B init (0x42ba28 + 0x42c034); wyjatek gdy limit wyczerpany
    bp = e.r32(D['b_ptr'])
    assert e.r32(bp + 0x5c) and e.r32(bp + 0x60) != 0x242d, 'LUT B pusty'
    if verbose: print(f'B zbudowany w {time.time()-t:.0f} s, LUT: {e.r32(bp+0x60)} wierszy x {e.r32(bp+0x64)} kolumn', file=sys.stderr)
    return e


def snap_save(e, path):
    img = bytes(e.uc.mem_read(BASE, e.uc.mem_regions().__next__()[1] - BASE + 1)) if False else None
    d = {'heap': zlib.compress(bytes(e.uc.mem_read(HEAP, e.heap_ptr - HEAP)), 3), 'hp': e.heap_ptr,
         'img': zlib.compress(bytes(e.uc.mem_read(BASE, 0x4b000)), 3), 'logs': e.logs[-8:]}
    pickle.dump(d, open(path, 'wb'))


def snap_load(path):
    d = pickle.load(open(path, 'rb'))
    e = HillEmu(); e.init_state()
    e.uc.mem_write(HEAP, zlib.decompress(d['heap'])); e.heap_ptr = d['hp']
    e.uc.mem_write(BASE, zlib.decompress(d['img']))
    # atrapy (bx lr) w obrazie zostaly zapisane w migawce - sa identyczne z biezacymi
    return e


def get_b(nvm=None, rebuild=False):
    CACHE.mkdir(exist_ok=True)
    p = CACHE / f'b-{nvm_key(nvm)}.snap'
    if p.exists() and not rebuild:
        return snap_load(p)
    e = build_b(nvm); snap_save(e, p); return e


def f32(x): return struct.unpack('<f', struct.pack('<f', x))[0]


def read_lut(e):
    """LUT B: B+0x5c = wskaznik, B+0x60 = liczba wierszy N, B+0x64 = 25 kolumn; uklad kolumnowy: kolumna c, wiersz i -> [c*N + i]."""
    bp = e.r32(D['b_ptr']); N = e.r32(bp + 0x60); C = e.r32(bp + 0x64); p = e.r32(bp + 0x5c)
    a = array.array('f'); a.frombytes(bytes(e.uc.mem_read(p, 4 * N * C)))
    return N, C, [a[c * N:(c + 1) * N] for c in range(C)]


def read_sensor(e):
    """krzywe czulosci sensora R,G,B (B+8, wiersze 1..3 po 401 probek) potrzebne do (RG,BG) mieszanki."""
    bp = e.r32(D['b_ptr']); p = e.r32(bp + 8); a = array.array('f'); a.frombytes(bytes(e.uc.mem_read(p, 4 * 4 * NSAMP)))
    return [a[k * NSAMP:(k + 1) * NSAMP] for k in range(4)]


def qsort_asc(keys, idx, n):
    """Port 0x42e8a4: nierekurencyjny quicksort (rosnaco po keys, idx permutowane razem). Zwraca 0 = ok."""
    Ls = [0] * 1000; Rs = [0] * 1000; i = 0; Ls[0] = 0; Rs[0] = n
    while True:
        while True:
            if i < 0: return 0
            l = Ls[i]; r = Rs[i] - 1
            if l < r: break
            i -= 1
        piv = keys[l]; pidx = idx[l]
        if i == 999: return 1
        while l < r:
            while piv <= keys[r] and l < r: r -= 1
            if l < r: idx[l] = idx[r]; keys[l] = keys[r]; l += 1
            while keys[l] <= piv and l < r: l += 1
            if l < r: idx[r] = idx[l]; keys[r] = keys[l]; r -= 1
        keys[l] = piv; idx[l] = pidx
        Ls[i + 1] = l + 1; Rs[i + 1] = Rs[i]; Rs[i] = l; i += 1


def solve_py(lut, rg, bg):
    """Port 0x42dcfc: najblizsze (RG,BG) w LUT (odleglosc euklidesowa float32), z 10 najblizszych wybierz maks. strumien (kol. 24)."""
    N, C, col = lut
    rgc, bgc, flux = col[15], col[16], col[24]
    keys = [f32(math.sqrt(f32(f32(f32(rg - rgc[i]) ** 2) + f32(f32(bg - bgc[i]) ** 2)))) for i in range(N)]
    # (float32: kazde dzialanie zaokraglane do f32 - jak VFP; nieistotne poza remisami)
    idx = list(range(N))
    err = qsort_asc(keys, idx, N)
    best = idx[0]
    if err == 0:
        best = idx[0]; fl = flux[best]
        for k in range(1, 10):
            if fl < flux[idx[k]]: best = idx[k]; fl = flux[best]
    cur = [int(col[c][best]) if col[c][best] > 0 else 0 for c in range(3)]
    return dict(row=best, mA=cur, rg=col[15][best], bg=col[16][best], x=col[18][best], y=col[19][best], cct=col[20][best],
                dist_planck=col[23][best], flux=col[24][best], dist_req=keys[0] if err == 0 else None)


def solve_emu(e, rg, bg, max_insn=200_000_000):
    """Oryginalne 0x42dcfc w emulacji (s0=RG, s1=BG, r0=B). Zwraca mA (col0,col1,col2) i (B+0xa4,B+0xa8)."""
    uc = e.uc; bp = e.r32(D['b_ptr'])
    uc.reg_write(UC_ARM_REG_S0, struct.unpack('<I', struct.pack('<f', rg))[0])
    uc.reg_write(UC_ARM_REG_S1, struct.unpack('<I', struct.pack('<f', bg))[0])
    e.call(0x42dcfc, (bp,), max_insn)
    fl = lambda o: struct.unpack('<f', struct.pack('<I', e.r32(bp + o)))[0]
    return dict(mA=[e.r32(bp + 0x98), e.r32(bp + 0x9c), e.r32(bp + 0xa0)], rg=fl(0xa4), bg=fl(0xa8))


if __name__ == '__main__':
    import argparse
    ap = argparse.ArgumentParser(); ap.add_argument('cmd', choices=['build', 'solve']); ap.add_argument('a', nargs='*')
    ap.add_argument('--nvm'); ap.add_argument('--rebuild', action='store_true')
    ns = ap.parse_args(); nvm = parse_nvm(ns.nvm)
    e = get_b(nvm, ns.rebuild)
    if ns.cmd == 'solve':
        rg, bg = float(ns.a[0]), float(ns.a[1]); lut = read_lut(e)
        print('py :', solve_py(lut, rg, bg)); print('emu:', solve_emu(e, rg, bg))


# ---------------------------------------------------------------- mieszanka dla DOWOLNYCH pradow (port petli z 0x42c034)
def read_tables(e):
    """cie (B+8: wiersze x,y,z; wiersz 0 pusty), sens (B+0xc: wiersze R,G,B), L0..L2 (B+0x68,6c,70: widmo LED na poziom 0..25), flux0 (B+0x34..0x3c: B+0x34/38/3c = mnoznik)"""
    bp = e.r32(D['b_ptr'])
    def arr(p, n):
        a = array.array('f'); a.frombytes(bytes(e.uc.mem_read(p, 4 * n))); return a
    cie = arr(e.r32(bp + 8), 4 * NSAMP); sens = arr(e.r32(bp + 0xc), 4 * NSAMP)
    L = [arr(e.r32(bp + o), NSAMP * (NLED_STEPS + 1)) for o in (0x68, 0x6c, 0x70)]
    fl = [struct.unpack('<f', struct.pack('<I', e.r32(bp + o)))[0] for o in (0x34, 0x38, 0x3c)]
    return dict(cie=cie, sens=sens, L=L, fscale=[f / 0.7404038 for f in fl])


def led_flux(tbl, k, mA):
    x = mA / 1200.0
    return tbl['fscale'][k] * (0.2789 * x ** 3 - 0.7749 * x ** 2 + 1.4923 * x + 0.0073) / 3.141592


def mix(tbl, mA, cct_fn=None):
    """Chromatycznosc mieszanki pradow mA=(c0,c1,c2) [mA, wielokrotnosci 50]: x,y,CCT, RG*256, BG*256, strumien. Port petli 0x42c034 (kolumny LUT 15..24)."""
    N = NSAMP; cie = tbl['cie']; sens = tbl['sens']; spec = [0.0] * N
    for k in range(3):
        if mA[k] <= 0: continue
        lv = int(mA[k] / 50 + 0.5); Lk = tbl['L'][k][lv * N:(lv + 1) * N]
        fk = led_flux(tbl, k, mA[k]); w = sum(Lk[i] * cie[2 * N + i] for i in range(N))
        s = fk / w
        for i in range(N): spec[i] += s * Lk[i]
    X = sum(spec[i] * cie[N + i] for i in range(N)); Y = sum(spec[i] * cie[2 * N + i] for i in range(N)); Z = sum(spec[i] * cie[3 * N + i] for i in range(N))
    R = sum(spec[i] * sens[N + i] for i in range(N)); G = sum(spec[i] * sens[2 * N + i] for i in range(N)); B = sum(spec[i] * sens[3 * N + i] for i in range(N))
    x = X / (X + Y + Z); y = Y / (X + Y + Z)
    out = dict(x=x, y=y, rg=R / G * 256, bg=B / G * 256, flux=Y * 3.141592)
    if cct_fn: out['cct'] = cct_fn(x, y)
    return out


def cct_emu(e):
    """CCT z (x,y) funkcja 0x42e5f8 (oryginalny kod) - zwraca wywolywalny obiekt."""
    def f(x, y):
        uc = e.uc
        uc.reg_write(UC_ARM_REG_S0, struct.unpack('<I', struct.pack('<f', x))[0])
        uc.reg_write(UC_ARM_REG_S1, struct.unpack('<I', struct.pack('<f', y))[0])
        e.call(0x42e5f8, (), 5_000_000)
        return struct.unpack('<f', struct.pack('<I', uc.reg_read(UC_ARM_REG_S0)))[0]
    return f


def blackbody_rgbg(tbl, T):
    """(RG*256, BG*256) sensora dla ciala doskonale czarnego T [K] - ta sama calka co wyzej (lambda = 380+i nm)."""
    N = NSAMP; sens = tbl['sens']; R = G = B = 0.0
    for i in range(N):
        lam = (380 + i) * 1e-9
        p = 1.0 / (lam ** 5 * (math.exp(0.014387769 / (lam * T)) - 1.0))
        R += p * sens[N + i]; G += p * sens[2 * N + i]; B += p * sens[3 * N + i]
    return R / G * 256, B / G * 256
