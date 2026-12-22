"""E7 owner model. Compare a grid of targets, not a distribution of photos."""
import ctypes as ct
from math import ceil, hypot
from pathlib import Path
from statistics import mean
import sys
import zlib

e7 = Path(__file__).resolve().parents[2] / 'E7-full-flash'
sys.path.insert(0, str(e7 / 'tools'))
import hill_btable as hb

lib = ct.CDLL(sys.argv[1])
model = hb.load_model(e7/'calib/model-owner.json')
vec = hb.prepare(model)
full = hb.build_lut(model)
table = (e7/'calib/btable-owner.txt').read_bytes()
assert hb.check(table.decode()) == (200, '%08x' % zlib.crc32(bytes.fromhex(model['nvm_hex'])))
assert len(full) == 10592 and lib.load(table, len(table)) == 200
assert len(hb.build_lut(hb.load_model(e7/'calib/model-default.json'))) == 10542
print(f'PASS LUT owner={len(full)} default=10542 E7={len(table)} B, full HILLB1={len(hb.emit(full,"<UNIT-DATA>"))} B')
unique = set()
diff = 0
errors = {'E7 vs full': [], '150mA vs nominal': [], '600mA vs nominal': []}
entry = (ct.c_ubyte*5)()
lib.limit.restype = None
for rg in range(100, 231, 4):
    for bg in range(78, 204, 4):
        a,b,c,r,g,_ = hb.solve(full, rg, bg)
        unique.add((a,b,c))
        assert 0 <= lib.select_row(rg, bg, entry) < 200
        er,eb,x,y,z = entry
        diff += (a,b,c) != (z,x,y)
        errors['E7 vs full'].append(hypot(er-r, eb-g))
        for cap in (150,600):
            counts = (ct.c_ubyte*3)(x,y,z)
            lib.limit(counts, cap)
            assert 0 < sum(counts)*50 <= cap
            actual = hb.mix(vec, (counts[2],counts[0],counts[1]))
            errors[f'{cap}mA vs nominal'].append(hypot(er-actual['rg'], eb-actual['bg']))
n = len(errors['E7 vs full'])
assert n == 1056 and len(unique) > 256 and diff > 0
print(f'PASS grid={n} unique full triples={len(unique)} E7 different triples={diff}')
for name, series in errors.items():
    print(f'{name} Q8 distance mean={mean(series):.3f} p95={sorted(series)[ceil(.95*n)-1]:.3f} max={max(series):.3f}')
