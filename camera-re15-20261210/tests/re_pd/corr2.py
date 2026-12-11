import collections, statistics as st, sys
def load(fn):
    L=[l.split() for l in open(fn)]
    out=[]
    for d,hx in L:
        b=bytes.fromhex(hx); cells=[]
        for i in range(192):
            p=b[4+4*i:8+4*i]
            w=(p[1]<<2)|(p[2]>>6); w=w-1024 if w>=512 else w
            cells.append((p[0],w,p))
        out.append((int(d),cells))
    return out
def corr(x,y):
    n=len(x)
    if n<3: return None
    mx=sum(x)/n; my=sum(y)/n
    sxy=sum((a-mx)*(b-my) for a,b in zip(x,y)); sxx=sum((a-mx)**2 for a in x); syy=sum((b-my)**2 for b in y)
    return sxy/(sxx*syy)**.5 if sxx>0 and syy>0 else None
for fn in ('grid_motor.txt','grid_dist.txt'):
    G=load(fn); dacs=collections.Counter(d for d,_ in G)
    print(fn,'frames',len(G),'DAC min/max',min(dacs),max(dacs),'distinct',len(dacs))
    for thr in (1,32,64,128):
        # frame-level mean W of cells with conf>=thr (need >=5 cells)
        xs=[];ys=[]
        for d,c in G:
            ws=[w for cf,w,_ in c if cf>=thr and w!=-512]
            if len(ws)>=5: xs.append(d); ys.append(st.mean(ws))
        r=corr(xs,ys)
        # median per-cell corr
        cs=[]
        for ci in range(192):
            rows=[(d,c[ci][1]) for d,c in G if c[ci][0]>=thr and c[ci][1]!=-512]
            if len(rows)>=60 and st.pstdev([a for a,_ in rows])>=5:
                rr=corr([a for a,_ in rows],[b for _,b in rows]); 
                if rr is not None: cs.append(rr)
        print('  conf>=%d frames=%d frame-mean-W vs DAC r=%s ; per-cell median r=%s (cells=%d)'%(thr,len(xs),'%.3f'%r if r is not None else None,'%.3f'%st.median(cs) if cs else None,len(cs)))
    # alt: conf as 9 bit etc not meaningful. Print mean W by DAC bucket for conf>=64
    b=collections.defaultdict(list)
    for d,c in G:
        for cf,w,_ in c:
            if cf>=64 and w!=-512: b[d//20*20].append(w)
    print('  mean W (conf>=64) by DAC/20 bucket:',[(k,len(v),round(st.mean(v),1)) for k,v in sorted(b.items())])
