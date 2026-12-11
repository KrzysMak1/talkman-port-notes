import collections
L=[l.split() for l in open('grid_motor.txt')]+[l.split() for l in open('grid_dist.txt')]
cells=[]
for d,hx in L:
    b=bytes.fromhex(hx)
    for i in range(192):
        p=b[4+4*i:8+4*i]
        if p[0]==0 and p[1]==0x80: continue
        cells.append((p[0],p[1],p[2]>>6))
print(len(cells))
# 2D table (p1&0xf, q)
t=collections.Counter((c[1]&0xf,c[2]) for c in cells)
print('p1&15 \\ q: 0 1 2 3')
for a in range(16): print('%2d'%a,[t[(a,q)] for q in range(4)])
# holes in full p1 x q
t2=collections.Counter((c[1],c[2]) for c in cells)
holes=[(p1,q) for p1 in range(256) for q in range(4) if t2[(p1,q)]==0]
print('zero (p1,q) cells:',len(holes))
print([ (p1,q,'W=%d'%((p1<<2|q) if p1<128 else (p1<<2|q)-1024)) for p1,q in holes][:80])
# p0 low-bit patterns for forbidden
t3=collections.Counter(c[0] for c in cells); print('p0 missing:',[v for v in range(256) if t3[v]==0])
