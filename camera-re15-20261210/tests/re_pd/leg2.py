import sys, collections, importlib.util, glob
spec=importlib.util.spec_from_file_location('rl','$WORK/camera-re12-20261207/pdaf-fix/tests/rdi_logs.py')
rl=importlib.util.module_from_spec(spec); spec.loader.exec_module(rl)
from pathlib import Path
base=Path('$WORK')
files=[Path(p) for p in glob.glob(str(base/'camera-12l-20261129/**/*.txt'),recursive=True)+glob.glob(str(base/'camera-re*/**/*.txt'),recursive=True)]
tot=collections.Counter(); frames=[]
seen=set()
for f in files:
    try:
        if 'PDAF2_RDI' not in open(f,errors='ignore').read(): continue
    except Exception: continue
    for start,key,chunks in rl.records(f):
        head=chunks[0]
        sig=head[:965]
        if sig in seen: continue
        seen.add(sig)
        frames.append((str(f.relative_to(base)),key,head))
print(len(frames),'distinct frames from',len({x[0] for x in frames}),'files')
c=collections.Counter(); valid=[]
for fn,key,head in frames:
    hdr=head[:5]; tot['hdr '+hdr.hex()]+=1
    for i in range(5,min(len(head),965)-4,5):
        g=head[i:i+5]; tot['n']+=1
        tot['p4=%02x'%g[4]]+=1; tot['p3=%02x'%g[3]]+=1; tot['p2lo=%02x'%(g[2]&0x3f)]+=1
        if g[0]==0 and g[1]==0x80 and g[2]>>6==0: tot['invalid']+=1
        else:
            w=(g[1]<<2)|(g[2]>>6); w=w-1024 if w>=512 else w
            valid.append((g[0],w)); 
            if g[0]==0: tot['conf0 valid-phase']+=1
        if g[1]==0x80 and g[0]!=0: tot['p1=0x80 but conf!=0']+=1
for k,v in sorted(tot.items()): print(k,v)
print('valid',len(valid)); 
ws=collections.Counter(w for _,w in valid); print('min/max W',min(ws),max(ws),'at480',ws[480],ws[-480], 'at511', ws.get(511), ws.get(-511), 'W=-512', ws.get(-512))
import statistics
for lo,hi in [(1,8),(8,32),(32,128),(128,256)]:
    x=[w for c,w in valid if lo<=c<hi]
    if x: print('conf',lo,hi,len(x),'meanW %.1f sd %.1f'%(statistics.mean(x),statistics.pstdev(x)))
print('mean W overall (conf>=64):', statistics.mean([w for c,w in valid if c>=64]) if any(c>=64 for c,_ in valid) else None)
print('=====strict')
import statistics
byf=collections.defaultdict(list)
for fn,key,head in frames:
    if head[:5]!=bytes.fromhex('0015555555'): continue
    for i in range(5,min(len(head),965)-4,5):
        g=head[i:i+5]
        if g[3]==0x55 and g[4]==0x55 and (g[2]&0x3f)==0x15:
            if g[0]==0 and g[1]==0x80 and g[2]>>6==0: continue
            w=(g[1]<<2)|(g[2]>>6); w=w-1024 if w>=512 else w
            byf[fn].append((g[0],w))
for fn,v in byf.items():
    hi=[w for c,w in v if c>=64]
    print(fn, len(v), 'conf>=64:',len(hi), 'meanW %.1f'%statistics.mean(hi) if hi else '', 'W>0 frac %.2f'%(sum(1 for w in hi if w>0)/len(hi)) if hi else '')
allv=[x for v in byf.values() for x in v]
ws=collections.Counter(w for _,w in allv)
print('strict valid',len(allv),'W=480',ws[480],'W=-480',ws[-480],'max',max(ws),'min',min(ws))
print('=====hist legacy conf>=64')
hi=[w for c,w in allv if c>=64]
h=collections.Counter((w+512)//64 for w in hi)
for k in sorted(h): print('%5d..%5d %5d'%(k*64-512,k*64-512+63,h[k]), '#'*(h[k]//20))
print('=====hist dcc12 conf>=64')
L=[l.split() for l in open('grid_motor.txt')]+[l.split() for l in open('grid_dist.txt')]
dw=[]
for d,hx in L:
    b=bytes.fromhex(hx)
    for i in range(192):
        p=b[4+4*i:8+4*i]
        if p[0]>=64:
            w=(p[1]<<2)|(p[2]>>6); w=w-1024 if w>=512 else w; dw.append(w)
h=collections.Counter((w+512)//64 for w in dw)
for k in sorted(h): print('%5d..%5d %5d'%(k*64-512,k*64-512+63,h[k]), '#'*(h[k]//200))
print('=====fine conf>=128')
def fine(ws,div):
    h=collections.Counter(w//8 for w in ws if -64<=w<256)
    for k in sorted(h): print('%5d %5d'%(k*8,h[k]), '#'*(h[k]//div))
hi=[w for c,w in allv if c>=128]; print('legacy',len(hi)); fine(hi,15)
dw=[]
for d,hx in L:
    b=bytes.fromhex(hx)
    for i in range(192):
        p=b[4+4*i:8+4*i]
        if p[0]>=128:
            w=(p[1]<<2)|(p[2]>>6); w=w-1024 if w>=512 else w; dw.append(w)
print('dcc12',len(dw)); fine(dw,40)
print('=====residues legacy')
for lo in (1,64):
    ws=[w for c,w in allv if c>=lo]
    m=collections.Counter(w%32 for w in ws); print(lo,len(ws),[m[k] for k in range(32)])
    m=collections.Counter(w%8 for w in ws); print(' mod8',[m[k] for k in range(8)])
print('=====conf>=200 / >=230')
for thr in (200,230):
    hi=[w for c,w in allv if c>=thr]
    print('legacy conf>=%d n=%d median %.0f mean %.0f  quartiles'%(thr,len(hi),statistics.median(hi),statistics.mean(hi)) if hi else 'none', statistics.quantiles(hi,n=4) if len(hi)>4 else '')
    dw=[]
    for d,hx in L:
        b=bytes.fromhex(hx)
        for i in range(192):
            p=b[4+4*i:8+4*i]
            if p[0]>=thr:
                w=(p[1]<<2)|(p[2]>>6); w=w-1024 if w>=512 else w; dw.append(w)
    print('dcc12  conf>=%d n=%d median %.0f mean %.0f'%(thr,len(dw),statistics.median(dw),statistics.mean(dw)), statistics.quantiles(dw,n=4))
