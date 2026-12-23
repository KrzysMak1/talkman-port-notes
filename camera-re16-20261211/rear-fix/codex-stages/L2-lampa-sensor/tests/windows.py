"""Local W10M replay. Trap logging and sensor I/O only. Execute the real queue builder."""
from pathlib import Path
import sys, struct, hashlib
from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB, UC_HOOK_CODE
from unicorn.arm_const import *
d=Path(__file__).resolve().parents[1]
sys.path[:0]=[str(d/'scripts'),str(d.parent/'E6c-flash-emu/scripts')]
from thumb import load,src
from hill_b import HillEmu,D,F
from run_grid import fresh
b,base=load(src)
print(src.name,hashlib.sha256(src.read_bytes()).hexdigest())
u=Uc(UC_ARCH_ARM,UC_MODE_THUMB)
u.mem_map(base,0x700000)
u.mem_write(base,b)
def put(a,*v):u.mem_write(a,struct.pack('<%dI'%len(v),*v))
def get(a,n=1):return struct.unpack('<%dI'%n,u.mem_read(a,n*4))
regs=[UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2,UC_ARM_REG_R3]
writes=[]
def trap(mu,pc,size,user):
    if pc in (0x40f0cc,0x40f138):
        writes.append((mu.reg_read(regs[1]),mu.reg_read(regs[2]),1 if pc==0x40f0cc else 2))
    mu.reg_write(UC_ARM_REG_PC,mu.reg_read(UC_ARM_REG_LR))
for addr in (0x41f458,0x40f0cc,0x40f138):
    u.hook_add(UC_HOOK_CODE,trap,begin=addr,end=addr)
def call(pc,*args):
    writes.clear()
    for r,v in zip(regs,args):u.reg_write(r,v)
    u.reg_write(UC_ARM_REG_SP,0xa80000)
    put(0xa80000,*args[4:])
    u.reg_write(UC_ARM_REG_LR,0xa90001)
    u.emu_start(pc|1,0xa90000,count=20000)
    assert u.reg_read(UC_ARM_REG_PC)==0xa90000
    return u.reg_read(regs[0])
sensor=0x900000
info=0x940000
put(0x83b3ac,info)
put(0x831f34,0x960000)
put(info+0x110,1,100000,1,1,0)
put(0x8390e0,info+0x110)
put(sensor+0x2b77c,1)
put(sensor+0x7c,476160000)
put(sensor+0x88c,3008)
put(sensor+0x8ec,2)
put(sensor+0x2ceec,6024)
put(sensor+0x8d0,50000)
put(sensor+0x20,3)
q=0x970000
put(0x831eb4,q)
put(0x461594,q+16)
def cci(us,hp,sh=0,of=0):
    put(q+16,q+128,0,0,0,16,0)
    ok=call(0x40af80,sensor,us,hp,sh,of,6000)
    if sh or of:
        assert not ok and get(q+28)==(0,)
        return
    assert ok and get(q+28)==(4,) and not writes
    assert get(q,4)==(1,3<<16,0,0)
    cmds=[get(q+128+i*12,3) for i in range(4)]
    rd=3010*6024//4761*10
    assert cmds[0][:2]==(128,(44000+hp*rd)//10) and cmds[1]==(256,0,1)
    assert cmds[2][:2]==(128,(us if hp else 6000+rd)//10) and cmds[3]==(256,0,0)
    print('CCI',hp,us,cmds)
cci(8000,0,1);cci(8000,0,0,1)
cci(8000,0)
put(0x8390c8,0x955000)
put(0x955004,0x956000)
put(0x956082,6024)
assert call(0x40aa00,sensor,8000,0,0,0,6000,0)
assert get(0x83a0b0,3)==(0,0,6000+3010*6024//4761*10)
print('LP SMIA',get(0x83a0b0,3))
out=[]
for ms in (8,20,40,80):
    us=ms*1000
    cci(us,1)
    smia={}
    for clk in (960,2400):
        put(0x83b380,clk)
        put(0x950000,0x950100,0x101,0)
        put(0x950100,0,0,us)
        assert call(0x41450c,0x950000,1)==0
        smia[clk]=[v for a,v,w in writes]
        print('SMIA',clk,ms,[(hex(a),hex(v),w) for a,v,w in writes])
        assert [(a,w) for a,v,w in writes]==[(0xc12,1),(0xc14,2),(0xc16,2),(0xc18,2),(0xc1a,1),(0xc1b,1)]
        assert writes[-1][1]==1 and writes[-2][1]==0
    for phase in (2,4):
        for row in (0,67,111,199):
            i,cap,*ch=next(list(map(int,l.split())) for l in (d.parent/'L1-lampa-blysk/tests/vectors.txt').read_text().splitlines() if l.startswith(str(row)+' 400 '))
            h=fresh(tuple(50*x for x in ch));h.storage_put(12,4)
            h.w8(D['hist_idx'],0);h.w32(D['hist'],500)
            h.call(F['hill_setflash'],(1,2,phase,100,us,0,0,0,0,0,0))
            assert [r for r,v in h.writes[-7:]]==list(range(2,9))
            assert [v for r,v in h.writes[-7:-4]]==ch,h.writes
            for clk in (960,2400):
                out.append([ms,phase,i,*[v for r,v in h.writes[-7:]],*smia[clk],clk])
(d/'build/arm.txt').write_text(''.join(' '.join(map(str,row))+'\n' for row in out))
print('PASS ARM',len(out))

import auto_flash, json
auto_flash.OUT=d/'build/auto.json'
auto_flash.main()
r=json.loads(auto_flash.OUT.read_text())
assert not r['led_auto']['emulation_vs_formula_mismatches']
assert all(not r[k]['mismatches'] for k in ('flash_mode_dispatch','preflash_timeout'))
