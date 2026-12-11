#!/usr/bin/env python3
"""RE15: which bit field of the 4-byte PD cell tracks the lens DAC?
Input: "DAC HEX" lines (grids_from_log.py). For every (start,len,signed)
field of the big-endian 32-bit group, median per-cell Pearson r vs DAC,
over cells whose current decode is not the invalid code."""
import sys, statistics as st
L = [l.split() for l in open(sys.argv[1])]
dac = [int(d) for d, _ in L]
G = [[int.from_bytes(bytes.fromhex(h)[4*i:4*i+4], 'big') for i in range(1, 193)] for _, h in L]
def corr(x, y):
    n = len(x); mx = sum(x)/n; my = sum(y)/n
    sxy = sum((a-mx)*(b-my) for a, b in zip(x, y)); sxx = sum((a-mx)**2 for a in x); syy = sum((b-my)**2 for b in y)
    return sxy/(sxx*syy)**.5 if sxx and syy else None
cells = []
for c in range(192):
    rows = [k for k in range(len(G)) if ((G[k][c] >> 22) & 0x3ff) != 512]
    if len(rows) >= 150 and st.pstdev([dac[k] for k in rows]) >= 5: cells.append((c, rows))
print('frames', len(G), 'cells used', len(cells))
res = []
for start in range(32):
    for n in range(5, 13):
        if start + n > 32: continue
        for signed in (0, 1):
            cs = []
            for c, rows in cells:
                xs = []
                for k in rows:
                    v = (G[k][c] >> (32-start-n)) & ((1 << n)-1)
                    if signed and v >= 1 << (n-1): v -= 1 << n
                    xs.append(v)
                r = corr(xs, [dac[k] for k in rows])
                if r is not None: cs.append(r)
            if len(cs) >= 5: res.append((abs(st.median(cs)), st.median(cs), len(cs), start, n, signed))
res.sort(reverse=True)
for r in res[:12]: print('medcorr=%.2f (%+.2f) cells=%d bits[%d:+%d] signed=%d' % r)
print('current decode bits[8:+10] signed:', [r for r in res if r[3:] == (8, 10, 1)])
