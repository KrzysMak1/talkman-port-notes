#!/usr/bin/env python3
"""Compare two JPEGs of the same scene/size (e.g. the software and the hardware encoding of the same ARC render, or
either of them against a Windows photo's tables): size, DQT/IJG quality, subsampling, restart interval, Huffman
layout, and Y/Cb/Cr PSNR + max difference after decoding. Usage: compare-jpeg.py a.jpg b.jpg"""
import math, os, struct, subprocess, sys
from PIL import Image, ImageChops
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import jpeginfo
def summary(p):
    i = jpeginfo.info(p)
    return '%s: %d bytes, %s, markers[%s], DRI=%s, DQT0 %s, DQT1 %s' % (os.path.basename(p), i['bytes'], i.get('sof', '?'), i.get('markers', ''), i.get('dri'), i.get('dqt0', '?')[:26], i.get('dqt1', '?')[:26])
a, b = sys.argv[1:3]
print(summary(a)); print(summary(b))
print('size ratio b/a = %.3f' % (os.path.getsize(b) / os.path.getsize(a)))
ia, ib = Image.open(a), Image.open(b)
if ia.size != ib.size: print('different sizes', ia.size, ib.size); sys.exit(1)
ia.draft('YCbCr', ia.size); ib.draft('YCbCr', ib.size)
ya, yb = ia.convert('YCbCr').split(), ib.convert('YCbCr').split()
for n, x, y in zip('Y Cb Cr'.split(), ya, yb):
    h = ImageChops.difference(x, y).histogram()
    tot = sum(h); mse = sum(v * i * i for i, v in enumerate(h)) / tot
    mx = max(i for i, v in enumerate(h) if v)
    print('%-2s PSNR %.2f dB  max |diff| %d  pixels differing %.2f%%' % (n, 99.0 if mse == 0 else 10 * math.log10(255 * 255 / mse), mx, 100.0 * (tot - h[0]) / tot))
