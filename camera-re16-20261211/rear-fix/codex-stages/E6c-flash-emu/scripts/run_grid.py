#!/usr/bin/env python3
"""run_grid.py - E6b: siatka wejsc -> zapisy rejestrow Hill, wykonana na ORYGINALNYM qccamflash8992.sys (Unicorn).

Wywoluje (a) 0x409a00 (latarka / "assist light"), (b) 0x409b10 (SetFlash: LOW/preflash/main flash) dla roznych:
  tryb (2 = normalny, 3 = HighPower), faza (2 = preflash nr 1, 3 = kolejne preflashe, 4 = MAIN FLASH / stan 3), moc 0..100, czas us,
  prady B (mA, wynik algorytmu B z NVM), flaga bledu 0x1b, historia obciazenia baterii (budzet 0x40967c).
Zapisuje JSON (calib/hill-grid.json). Nie kopiuje kodu Microsoft - tylko wartosci wynikowe.
"""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from hill_emu import *

OUT = Path(__file__).resolve().parent.parent / 'calib' / 'hill-grid.json'


def fresh(b_mA=(1000, 1000, 1000), history=None, fault=0, module_reg_default=True):
    e = HillEmu()
    e.init_state(b_currents_mA=b_mA)
    # atrapa solvera B (0x42dcfc, krok preflash) - zostawia prady B bez zmian
    A = STOP + 0x400
    e.uc.mem_write(A, b'\x70\x47'); e.stubs[A] = lambda uc: 0
    e.uc.mem_write(F['measure'], b'\x70\x47')                      # 0x409480: pomiar VPH w preflash (zapisy I2C 08/0a/0b/0d) - pomijamy w siatce
    e.stubs[F['measure']] = lambda uc: 1
    e.uc.mem_write(0x42dcfc, b'\x70\x47'); e.stubs[0x42dcfc] = lambda uc: 0
    e.storage_put(0x0c, 4)                                       # modul NVM: nibble 4 (jak w domyslnym/typowym NVM Hill)
    if fault: e.storage_put(0x1b, 1)
    if history is not None:                                      # 20 probek obciazenia baterii [mA]
        for i, v in enumerate(history):
            e.w32(D['hist'] + 4 * i, v & 0xffffffff)
        e.w8(D['hist_idx'], len(history) - 1 if len(history) < 20 else 0x13)
        if len(history) >= 20: e.w8(D['hist_full'], 1)
    e.regs[9] = 0
    return e


def setflash(e, mode, phase, power, time_us, p_b=0, p_c=0, p_a=0):
    e.writes.clear(); e.logs.clear()
    ret = e.call(F["hill_setflash"], (1, mode, phase, power, time_us & 0xffffffff, p_b, p_c, p_a, 0, 0, 0), max_insn=400_000_000)
    return dict(writes=[(f'0x{r:02x}', f'0x{v:02x}') for r, v in e.writes],
                logs=[l for l in e.logs if 'part_spectrum' not in l and not l.startswith('IMPORT')][-4:])


def regs_of(w):
    d = {}
    for r, v in w['writes']:
        d[r] = v
    return d


def main():
    res = {'torch': [], 'setflash': [], 'budget': [], 'fault': []}
    # (a) latarka / assist
    for p in (0, 1, 10, 50, 100):
        e = fresh(); e.writes.clear(); e.call(F['hill_torch'], (p,))
        res['torch'].append(dict(power=p, writes=[(f'0x{r:02x}', f'0x{v:02x}') for r, v in e.writes]))
    # (b) SetFlash, dane B: reprezentatywne, bez historii (jak tuz po starcie)
    Bsets = {'B=(800,800,800)': (800, 800, 800), 'B=(400,400,400)': (400, 400, 400), 'B=(100,100,100)': (100, 100, 100),
             'B=(1200,1200,0)': (1200, 1200, 0), 'B=(50,100,150)': (50, 100, 150),
             'B=(1000,1000,1000) [suma 3000>2400]': (1000, 1000, 1000), 'B=(1250,0,0) [>1200/LED]': (1250, 0, 0)}
    for bname, b in Bsets.items():
        for mode in (2, 3):
            for phase in (2, 3, 4):
                for power in (0, 1, 50, 100):
                    for t in (-1, 0, 999, 10000, 40000, 80000, 130000):
                        e = fresh(b)
                        e.w8(D['cached'], 1)                      # stan "prady juz wyliczone/zbuforowane" -> pomija budzet baterii
                        e.w8(D['cur_a'], b[0] // 50 & 0xff); e.w8(D['cur_b'], b[1] // 50 & 0xff); e.w8(D['cur_c'], b[2] // 50 & 0xff)
                        r = setflash(e, mode, phase, power, t)
                        res['setflash'].append(dict(B=bname, mode=mode, phase=phase, power=power, time_us=t, **r))
    # (c) budzet baterii (0x40967c): tuz po starcie (brak historii) i z historia 20 probek
    for hist_name, hist in (('brak historii', None), ('20 x 500 mA', [500] * 20), ('20 x 1500 mA', [1500] * 20),
                            ('20 x 3000 mA', [3000] * 20), ('20 x 5000 mA (>= limit 4999)', [5000] * 20)):
        for b in ((800, 800, 800), (400, 400, 400)):
            e = fresh(b, history=hist)
            r = setflash(e, 2, 4, 100, 40000)
            res['budget'].append(dict(history=hist_name, B=b, **r, storage_0x26=e.storage_get(0x26)))
    # (d) flaga bledu 0x1b (latch po bledzie ukladu)
    for fault in (0, 1):
        e = fresh((800, 800, 800), fault=fault); e.w8(D['cached'], 1)
        e.w8(D['cur_a'], 16); e.w8(D['cur_b'], 16); e.w8(D['cur_c'], 16)
        r = setflash(e, 2, 4, 100, 40000)
        res['fault'].append(dict(fault=fault, **r))
    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(json.dumps(res, indent=1, ensure_ascii=False))
    print('zapisano', OUT, {k: len(v) for k, v in res.items()})


if __name__ == '__main__':
    main()
