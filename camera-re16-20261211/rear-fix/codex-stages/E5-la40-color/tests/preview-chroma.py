#!/usr/bin/env python3
"""E5: measure preview PNGs of scene 13.12 (R00 base vs R05 vibrance+srgb).
Reports luma percentiles (black lift) and mean Cb/Cr radius per luma bin (vibrance direction).
Usage: python3 preview-chroma.py [scene-dir]   (read-only, Pillow only)"""
import sys, warnings
from pathlib import Path
from PIL import Image
warnings.filterwarnings('ignore')
D = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[3] / '../phone/scene-1213'
D = D.resolve()

def load(name):
    im = Image.open(D / f'{name}.png').convert('YCbCr'); w, h = im.size
    c = im.crop((int(w*.05), int(h*.1), int(w*.95), int(h*.9))).resize((240, 360))
    return list(c.getdata())

def stats(name):
    px = load(name); ys = sorted(p[0] for p in px)
    row = {'Ymean': sum(ys)/len(ys), 'p5': ys[len(ys)//20], 'p95': ys[-len(ys)//20]}
    for lo, hi in [(0, 60), (60, 110), (110, 160), (160, 256)]:
        sel = [((cb-128)**2 + (cr-128)**2)**.5 for y, cb, cr in px if lo <= y < hi]
        row[f'chroma[{lo},{hi})'] = (sum(sel)/len(sel)) if sel else float('nan')
    return row

names = ['R00-base', 'R01-base', 'R04-bpc44', 'R05-vibr-srgb', 'R12-base']
res = {n: stats(n) for n in names}
for n, r in res.items():
    print(f'{n:14s} ' + ' '.join(f'{k}={v:7.2f}' for k, v in r.items()))
b = res['R00-base']; v = res['R05-vibr-srgb']
print('\nR05 vs R00:')
print(f"  black lift  p5 {b['p5']:.1f} -> {v['p5']:.1f} ({v['p5']-b['p5']:+.1f}), Ymean {v['Ymean']-b['Ymean']:+.1f}, p95 {v['p95']-b['p95']:+.1f}")
for k in ('chroma[110,160)', 'chroma[160,256)'):
    print(f"  {k}: {b[k]:.2f} -> {v[k]:.2f} ({(v[k]/b[k]-1)*100:+.1f}%)  (expected SCE40 outScale 1.147 on non-skin hues)")
ok = v['p5'] - b['p5'] > 8 and v['chroma[110,160)'] > b['chroma[110,160)'] * 1.05 and v['chroma[160,256)'] > b['chroma[160,256)'] * 1.05
print('RESULT', 'consistent with: vibrance raises chroma, srgb zero-offset lifts blacks' if ok else 'NOT consistent')
sys.exit(0 if ok else 1)
