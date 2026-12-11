import collections, math
L=[l.split() for l in open('grid_motor.txt')]+[l.split() for l in open('grid_dist.txt')]
cells=[]
for d,hx in L:
    b=bytes.fromhex(hx)
    for i in range(192):
        p=b[4+4*i:8+4*i]; cells.append(p)
# invalid <=> conf==0
a=collections.Counter(((p[0]==0),(p[1]==0x80 and p[2]>>6==0)) for p in cells); print('(conf==0, phasecode==-512):',dict(a))
# conf==0 but phase valid? / phase -512 with conf>0?
val=[p for p in cells if not(p[0]==0 and p[1]==0x80)]
def W(p):
    w=(p[1]<<2)|(p[2]>>6); return w-1024 if w>=512 else w
# p0 LSB vs sign of W (conf>=32)
t=collections.Counter(((p[0]&1),(W(p)<0)) for p in val if p[0]>=32); print('p0 lsb x (W<0):',dict(t))
# mutual information between p0&1 and sign
def mi(pairs):
    n=len(pairs); pc=collections.Counter(pairs); pa=collections.Counter(a for a,_ in pairs); pb=collections.Counter(b for _,b in pairs)
    return sum(c/n*math.log2((c/n)/((pa[a]/n)*(pb[b]/n))) for (a,b),c in pc.items())
print('MI(p0 lsb; sign) bits=%.5f'%mi([((p[0]&1),(W(p)<0)) for p in val if p[0]>=32]))
print('MI(p1 msb ; p0 lsb)=%.5f'%mi([((p[0]&1),(p[1]>>7)) for p in val if p[0]>=32]))
# alt conf 9-bit: histogram of (p0<<1|p1>>7) parity structure - check if conf9 even/odd uniform
c9=collections.Counter(((p[0]<<1)|(p[1]>>7))&1 for p in val); print('conf9 lsb (=p1 msb) counts',dict(c9))
# W saturation counts
ws=collections.Counter(W(p) for p in val); print('W extremes:',min(ws),max(ws),'n@-480',ws[-480],'n@480',ws[480],'n@>=481',sum(n for w,n in ws.items() if abs(w)>480))
print('p0 max',max(p[0] for p in val),'count p0==255',sum(1 for p in val if p[0]==255))
# conf vs spread of W (std) per conf bucket
import statistics as st
for lo,hi in [(1,4),(4,16),(16,64),(64,128),(128,200),(200,256)]:
    x=[W(p) for p in val if lo<=p[0]<hi]; print('conf',lo,hi,len(x),'sd(W)=%.0f'%st.pstdev(x))
