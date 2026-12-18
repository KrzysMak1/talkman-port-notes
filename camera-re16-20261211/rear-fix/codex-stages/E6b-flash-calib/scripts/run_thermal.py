#!/usr/bin/env python3
"""run_thermal.py - E6b: budzet cieplny Windows (qccamflash8992.sys 0x406b1c) na oryginalnym kodzie (Unicorn).
Wywolanie jak w SetFlash: thermal(&L, 420, 14000). Serie zdjec co T s (preflash=faza 2 + main flash=faza 4) -> ile zdjec do blokady."""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from hill_emu import *
OUT = Path(__file__).resolve().parent.parent / 'calib' / 'hill-thermal.json'
res = []
for interval_s in (0.25, 0.5, 1.0, 1.5, 2.0, 3.0, 5.0):
    e = HillEmu(); e.init_state()
    L = e.alloc(0x30)
    n_ok = None
    log = []
    for photo in range(1, 80):
        ok = True
        for phase in (2, 4):   # 2 = preflash nr 1, 4 = main flash (stan 3)
            e.w32(L + 8, phase)
            r = e.call(F['thermal'], (L, 420, 14000))
            if r == 0: ok = False
        blocked = e.r8(0x444760)
        log.append((photo, int(ok), blocked))
        if not ok and n_ok is None:
            n_ok = photo - 1
            break
        e.now100ns += int(interval_s * 1e7)
    res.append(dict(interval_s=interval_s, photos_before_block=n_ok, flag=log[-1]))
# kontrola: wywolanie z argumentami (0,0,0) (info/status) - prog 800 ms
json.dump(res, open(OUT, 'w'), indent=1)
for r in res: print(r)
