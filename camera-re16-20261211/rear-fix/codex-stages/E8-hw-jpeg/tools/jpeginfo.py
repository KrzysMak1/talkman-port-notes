#!/usr/bin/env python3
"""Minimal JPEG marker/quant-table/subsampling dump (no PIL). Usage: jpeginfo.py file.jpg [...]
Reports: size, SOF dims/components/sampling, DQT tables (zigzag order as stored), estimated IJG quality,
markers before SOS, whether APP0 JFIF / APP1 EXIF present, DRI, progressive."""
import struct, sys, hashlib
# IJG standard tables (natural order)
LUM = [16,11,10,16,24,40,51,61,12,12,14,19,26,58,60,55,14,13,16,24,40,57,69,56,14,17,22,29,51,87,80,62,
       18,22,37,56,68,109,103,77,24,35,55,64,81,104,113,92,49,64,78,87,103,121,120,101,72,92,95,98,112,100,103,99]
CHR = [17,18,24,47,99,99,99,99,18,21,26,66,99,99,99,99,24,26,56,99,99,99,99,99,47,66,99,99,99,99,99,99]+[99]*32
ZZ = [0,1,8,16,9,2,3,10,17,24,32,25,18,11,4,5,12,19,26,33,40,48,41,34,27,20,13,6,7,14,21,28,
      35,42,49,56,57,50,43,36,29,22,15,23,30,37,44,51,58,59,52,45,38,31,39,46,53,60,61,54,47,55,62,63]
def ijg_table(base, q):
    s = 5000 // q if q < 50 else 200 - 2 * q
    return [min(max((b * s + 50) // 100, 1), 255) for b in base]
def best_quality(tab_nat, base):
    best = None
    for q in range(1, 101):
        d = sum(abs(a - b) for a, b in zip(ijg_table(base, q), tab_nat))
        if best is None or d < best[0]: best = (d, q)
    return best
def info(path):
    d = open(path, 'rb').read()
    out = {'file': path, 'bytes': len(d), 'sha256': hashlib.sha256(d).hexdigest()[:16]}
    if d[:2] != b'\xff\xd8': out['error'] = 'no SOI'; return out
    i = 2; markers = []; dqt = {}; out['dri'] = 0
    while i < len(d) - 3:
        if d[i] != 0xff: i += 1; continue
        m = d[i + 1]
        if m == 0xff: i += 1; continue
        if m in (0xd8, 0x01) or 0xd0 <= m <= 0xd7: i += 2; continue
        L = struct.unpack('>H', d[i + 2:i + 4])[0]
        seg = d[i + 4:i + 2 + L]
        markers.append('%02X' % m)
        if m == 0xdb:
            j = 0
            while j < len(seg):
                pq, tq = seg[j] >> 4, seg[j] & 15; j += 1
                n = 64 * (2 if pq else 1)
                vals = list(seg[j:j + 64]) if not pq else list(struct.unpack('>64H', seg[j:j + 128]))
                j += n
                nat = [0] * 64
                for k, z in enumerate(ZZ): nat[z] = vals[k]
                dqt[tq] = nat
        elif m in (0xc0, 0xc1, 0xc2):
            P, H, W, nc = struct.unpack('>BHHB', seg[:6])
            comps = [(seg[6 + 3 * k], seg[7 + 3 * k] >> 4, seg[7 + 3 * k] & 15, seg[8 + 3 * k]) for k in range(nc)]
            out['sof'] = 'SOF%d %dx%d P%d comps=%s' % (m - 0xc0, W, H, P, ['id%d %dx%d tq%d' % c for c in comps])
            out['progressive'] = (m == 0xc2)
        elif m == 0xdd: out['dri'] = struct.unpack('>H', seg[:2])[0]
        elif m == 0xe0: out['jfif'] = seg[:5] == b'JFIF\0'
        elif m == 0xe1: out.setdefault('app1', []).append(seg[:6])
        if m == 0xda: break
        i += 2 + L
    out['markers'] = ' '.join(markers)
    for t, nat in sorted(dqt.items()):
        base = LUM if t == 0 else (CHR + [99] * (64 - len(CHR)))
        dist, q = best_quality(nat, base)
        out['dqt%d' % t] = 'est_q=%d dist=%d first8_zz=%s' % (q, dist, [nat[z] for z in ZZ[:8]])
    # data tail
    out['eoi'] = d[-2:] == b'\xff\xd9'
    return out
if __name__ == '__main__':
    for p in sys.argv[1:]:
        for k, v in info(p).items(): print('%-12s %s' % (k, v))
        print()
