#!/usr/bin/env python3
"""build_model.py - E7: spektralny MODEL lampy Hill dla jednego NVM, z ORYGINALNEGO algorytmu B (emulacja Unicorn, E6c).

POCHODNA MICROSOFT: tablice wyjsciowe (krzywe CIE/sensora, widma LED na poziom pradu, skala strumienia) pochodza z kodu
qccamflash8992.sys uruchomionego w emulacji. Plik modelu jest LOCAL-ONLY (nie publikowac). Potrzebne: sterownik
qccamflash8992.sys (z wlasnego obrazu Windows) w E6c-flash-emu/inputs/ oraz pythonlib z unicorn.
Uzycie: build_model.py --nvm PLIK64|default --out model.json     (ok. 2,5 min, potem cache E6c)
"""
import argparse, json, sys
from pathlib import Path
E6C = Path(__file__).resolve().parents[2] / 'E6c-flash-emu'
sys.path.insert(0, str(E6C / 'scripts'))
from hill_b import get_b, parse_nvm, read_tables, nvm_key, NSAMP, NLED_STEPS   # noqa: E402

ap = argparse.ArgumentParser(); ap.add_argument('--nvm', required=True); ap.add_argument('--out', required=True)
ns = ap.parse_args()
nvm = None if ns.nvm == 'default' else parse_nvm(ns.nvm)
e = get_b(nvm)
t = read_tables(e); N = NSAMP
nv = bytes(e.uc.mem_read(__import__('hill_emu').D['nvm'], 64)) if nvm is None else nvm
model = dict(format='hill-model-1', n_samples=N, n_levels=NLED_STEPS + 1, nvm_hex=nv.hex(), nvm_default=nvm is None,
             fscale=t['fscale'], cie=[float(v) for v in t['cie']], sens=[float(v) for v in t['sens']],
             L=[[[float(v) for v in Lk[i * N:(i + 1) * N]] for i in range(NLED_STEPS + 1)] for Lk in t['L']],
             note='MICROSOFT-DERIVED, LOCAL-ONLY. cie rows: [0]=unused,[1]=x,[2]=y,[3]=z; sens rows: [0]=unused,[1]=R,[2]=G,[3]=B; lambda=380+i nm')
Path(ns.out).write_text(json.dumps(model, separators=(',', ':')))
print('model zapisany', ns.out, nvm_key(nvm))
