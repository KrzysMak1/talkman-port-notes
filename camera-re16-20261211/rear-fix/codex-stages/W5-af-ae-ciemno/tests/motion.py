"""Porównanie jednolitego ściemniania ze zmianą położenia tekstury, bez telefonu."""
from windows import *
with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
    af_oracle.P=Path(tmp)
    p=Probe().prepare_af().prepare_frame()
p.monitor()
p.frame(7,active=0)
scene=p.r32(p.controller+8)
rgb=p.r32(scene+0x18)
rings=[p.r32(rgb+i) for i in [0x18,0x1c]]
def head(r):
    return p.r32(r+0x10)+4*p.r32(r+0xc)
def store(where,value):
    p.u.mem_write(where,struct.pack('<f',value))
def value(where):
    return struct.unpack('<f',p.u.mem_read(where,4))[0]
print('capacities',*[p.r32(r+4) for r in rings])
assert [p.r32(r+4) for r in rings]==[4,4]
g=p.alloc(0x60)
planes=[p.alloc(64*48) for _ in range(3)]
p.u.mem_write(g,struct.pack('<3I',*planes))
p.u.mem_write(g+0x4e,struct.pack('<HH',64,48))
for n,(scale,dx) in enumerate([(1,0)]*5+[(.5,0)]*4+[(.5,4)]*5):
    grid=bytes(int((20+((x+dx)%16)*7+(y%9)*9)*scale) for y in range(48) for x in range(64))
    for ptr in planes:p.u.mem_write(ptr,grid)
    p.call(0x4f26f0,rgb,g,budget=4000000)
    if n==4:p.call(0x4f2b34,rgb)
    if 5<=n<=8:assert value(head(rings[1]))==0
    if n>=9:assert value(head(rings[1]))>=1
    print(n,scale,dx,*[value(head(r)) for r in rings])
for sim,mv in [(.82,.29),(.82,.31),(.84,.31)]:
    store(scene+0x1c,sim)
    store(head(rings[0]),mv)
    result=p.call(0x4e41ec,scene,0)
    assert result==int(sim>.83 or mv<.30)
    print('short',sim,mv,result)
for sim,mv,scan in [(.69,.49,0),(.71,.49,0),(.71,.51,0),(.69,.99,1),(.71,1.01,1)]:
    store(scene+0x30,sim)
    store(head(rings[1]),mv)
    result=p.call(0x4e4274,scene,0,scan)
    assert result==int(mv<=(1 if scan else .5) and (scan or sim>=.7))
    print('long',sim,mv,scan,result)
# Oryginalny zapis AFResults i harmonogram Run3A w trybie VF.
r=p.alloc(0x2000)
c=p.call(0x495e10,p.u.mem_read(p.converted+0x1f8,1)[0])
print('config mode/af',p.r32(c+0x3c),p.r32(c+0x44),p.r32(c+4))
for mode in (0,1,2):
    for status in (1,2,3,4,5,6):
        p.w32(c+0x44,mode)
        p.u.mem_write(c+0xaa,b'\1\1\1')
        p.w32(p.af+0x7c,status)
        p.call(0x48f160,r,p.af+0x7c)
        p.call(0x4960f0,c,r+8)
        hold=mode==1 and status in (2,3)
        assert tuple(p.u.mem_read(c+0xa4,3))==(int(not hold),1,int(mode!=0))
        assert p.u.mem_read(c+0x38,1)[0]==hold
        print('VF',mode,status,*p.u.mem_read(c+0xa4,3),*p.u.mem_read(c+0x37,4))
