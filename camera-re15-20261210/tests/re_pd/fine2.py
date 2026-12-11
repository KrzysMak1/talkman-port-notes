import collections
L=[l.split() for l in open('grid_motor.txt')]+[l.split() for l in open('grid_dist.txt')]
for lo in (128,64,16):
    c=collections.Counter()
    for d,hx in L:
        b=bytes.fromhex(hx)
        for i in range(192):
            p=b[4+4*i:8+4*i]
            if p[0]>=lo:
                w=(p[1]<<2)|(p[2]>>6); w=w-1024 if w>=512 else w; c[w]+=1
    print('conf>=',lo,'total',sum(c.values()))
    m=collections.Counter(); [m.update({w%32:n}) for w,n in c.items()]; print(' W%32',[m[k] for k in range(32)])
    print(' top W',c.most_common(16))
