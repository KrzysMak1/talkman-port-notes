import collections, itertools, random
L=[l.split() for l in open('grid_motor.txt')]+[l.split() for l in open('grid_dist.txt')]
random.seed(1); random.shuffle(L); L=L[:700]
frames=[]
for d,hx in L:
    b=bytes.fromhex(hx); cs=[]
    for i in range(192):
        p=b[4+4*i:8+4*i]
        v18=(p[0]<<10)|(p[1]<<2)|(p[2]>>6)   # the 18 variable bits, MSB first
        cs.append((p[0],v18))
    frames.append(cs)
def pearson(xs,ys):
    n=len(xs)
    mx=sum(xs)/n;my=sum(ys)/n
    sxy=sum((a-mx)*(b-my) for a,b in zip(xs,ys));sxx=sum((a-mx)**2 for a in xs);syy=sum((b-my)**2 for b in ys)
    return sxy/(sxx*syy)**.5 if sxx>0 and syy>0 else 0
res=[]
for start in range(18):            # start = bits from MSB of the 18-bit stream
    for n in range(4,13):
        if start+n>18: continue
        for signed in (0,1):
            xs=[];ys=[]
            for cs in frames:
                for r in range(12):
                    for c in range(15):
                        a=cs[r*16+c];b=cs[r*16+c+1]
                        if a[0]>=32 and b[0]>=32:
                            def f(v):
                                x=(v>>(18-start-n))&((1<<n)-1)
                                if signed and x>=1<<(n-1): x-=1<<n
                                return x
                            xs.append(f(a[1]));ys.append(f(b[1]))
            if len(xs)>2000: res.append((pearson(xs,ys),start,n,signed,len(xs)))
res.sort(reverse=True)
print('18-bit variable stream = p0[7:0] p1[7:0] p2[7:6]; field = bits [start:start+n) from MSB')
for r in res[:12]: print('neighbour r=%.3f start=%d len=%d signed=%d pairs=%d'%r)
print('current decode (start=8,len=10,signed):',[x for x in res if x[1:4]==(8,10,1)])
print('conf field p0 (start0,len8,unsigned):',[x for x in res if x[1:4]==(0,8,0)])
print('p1-only (start8,len8):',[x for x in res if x[1:4]==(8,8,0)],[x for x in res if x[1:4]==(8,8,1)])
print('--- best field per start bit (n>=8), signed or not')
for s in range(0,17):
    c=[x for x in res if x[1]==s and x[2]>=min(8,18-s)]
    if c: print('start=%2d best r=%.3f len=%d signed=%d'%(c[0][0],c[0][2],c[0][3],c[0][3]) if False else 'start=%2d best r=%.3f len=%d signed=%d'%(s,c[0][0],c[0][2],c[0][3]))
