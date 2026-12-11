import re,sys,statistics as st,random
def series(fn,thr=64,minc=6):
    parts={};order=[]
    for line in open(fn,errors='ignore'):
        m=re.search(r'PDAF_GRID frame=(\d+) dac=(\d+) busy=(\d+) layout=\d+ part=(\d) hex=([0-9a-f]+)',line)
        if not m: continue
        key=(int(m[1]),int(m[2]),int(m[3]))
        if key not in parts: parts[key]={}; order.append(key)
        parts[key][m[4]]=m[5]
    rows=[]
    for key in order:
        p=parts[key]
        if set(p)=={'0','1'} and len(p['0'])==len(p['1'])==772:
            b=bytes.fromhex(p['0']+p['1']); ws=[]
            for i in range(192):
                q=b[4+4*i:8+4*i]
                if q[0]>=thr:
                    w=(q[1]<<2)|(q[2]>>6); w=w-1024 if w>=512 else w; ws.append(w)
            if len(ws)>=minc: rows.append((key[0],key[1],key[2],st.median(ws)))
    return rows
def slope(x,y):
    mx=st.mean(x);my=st.mean(y); sxx=sum((a-mx)**2 for a in x)
    return sum((a-mx)*(b-my) for a,b in zip(x,y))/sxx if sxx else None
for fn in sys.argv[1:]:
    rows=series(fn)
    print(fn.split('/')[-1],'usable frames',len(rows),'DAC',min(r[1] for r in rows),max(r[1] for r in rows))
    for win in (20,40,80):
        sl=[];wt=[]
        for s in range(0,len(rows)-win,win//2):
            seg=rows[s:s+win]
            dac=[r[1] for r in seg]
            if st.pstdev(dac)>=6:
                sl.append(slope(dac,[r[3] for r in seg])); wt.append(st.pstdev(dac))
        print('  window',win,'segments',len(sl),'median slope W/DAC %.3f'%st.median(sl),'mean %.3f'%st.mean(sl),'frac positive %.2f'%(sum(1 for s in sl if s>0)/len(sl)))
    # global
    print('  global slope W/DAC %.3f'%slope([r[1] for r in rows],[r[3] for r in rows]))
print('==== lag scan (DAC shifted by k frames relative to phase), detrended by window-of-40 slope')
for fn in sys.argv[1:]:
    rows=series(fn,thr=64,minc=4)
    out=[]
    for k in range(-10,11):
        sl=[]
        for s in range(0,len(rows)-60,20):
            seg=rows[s:s+40]
            dac=[rows[min(max(i+k,0),len(rows)-1)][1] for i in range(s,s+40)]
            if st.pstdev(dac)>=6: sl.append(slope(dac,[r[3] for r in seg]))
        out.append((k,round(st.mean(sl),3),len(sl)))
    print(fn.split('/')[-1],out)
