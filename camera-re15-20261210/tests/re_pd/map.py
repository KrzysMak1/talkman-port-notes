import statistics as st, collections
L=[l.split() for l in open('grid_motor.txt')]+[l.split() for l in open('grid_dist.txt')]
acc=collections.defaultdict(list); n=collections.Counter()
for d,hx in L:
    b=bytes.fromhex(hx)
    for i in range(192):
        p=b[4+4*i:8+4*i]
        n[i]+= (p[0]>0)
        if p[0]>=64:
            w=(p[1]<<2)|(p[2]>>6); w=w-1024 if w>=512 else w; acc[i].append(w)
print('median W (conf>=64) per cell; rows=12, cols=16 (index = row*16+col assumed); n shown if <30 as .')
for r in range(12):
    print(' '.join(('%4d'%st.median(acc[r*16+c])) if len(acc[r*16+c])>=30 else '   .' for c in range(16)))
print('count of frames with conf>0 per cell (max',len(L),')')
for r in range(12):
    print(' '.join('%4d'%(n[r*16+c]*100//len(L)) for c in range(16)))
