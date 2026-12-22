"""Path A. A program is not an embedded sensor sample."""
import sys,struct
from pathlib import Path
root=Path(__file__).resolve().parents[4]
sys.path[:0]=[str(root/'.pylib'),str(root/'v2/tests')]
from pe_unicorn_v2 import *
from w8_reference import ref,ct,U,Exposure
counter=U()
program=Exposure(32000,512,333,319)
e=ArmPeEmulator(BIN_CORE)
ctx,stats,sensor,vt,owner,iface,result,isp=[e.alloc(0x800) for _ in range(8)]
for a,b in [(ctx+16,sensor),(sensor,vt),(ctx+32,owner),(owner+4,iface),(iface+24,result),
            (ctx+0x244,32000),(ctx+0x24c,512),(ctx+0x250,333),(ctx+0x254,319),(isp+28,319)]:
    e.write_u32(a,b)
def read(u):
    e.write(u.reg_read(UC_ARM_REG_R1),sample)
    u.reg_write(UC_ARM_REG_R0,0)
e.write_u32(vt+0x6ac,e.make_thumb_stub(read))
e.hook_fn(0x426700,lambda u:None)
e.hook_fn(0x444760,lambda u:e.write_u32(u.reg_read(UC_ARM_REG_R0),0))
e.hook_fn(0x442e80,lambda u:u.reg_write(UC_ARM_REG_R0,isp))
def run(et=32000,ag=512,dg=333,pre=319,flash=0,fired=0,mode=0,bypass=0):
    global sample
    sample=struct.pack('<IHHxB18x',et,ag,dg,fired)
    e.write_u32(ctx+0x31c,flash)
    e.write_u32(ctx+0x318,bypass)
    e.write_u32(stats+0x130,pre)
    assert e.call(0x539028,(ctx,stats,mode))==0
    assert e.mu.reg_read(UC_ARM_REG_PC)==0x7fff0000
    assert e.read_u32(stats+0x128)==(333*319 if mode==4 else dg*pre)>>8
    actual=e.read(stats+0x145,1)[0]
    expected=ref.exposure_pending(ct.byref(counter),program,Exposure(et,ag,dg,pre),
                                  319,flash,fired,mode,bypass)
    assert (actual,e.read_u32(ctx+0x314))==(expected,counter.value)
    return actual
for kwargs in ({'ag':511},{'dg':334},{'et':32001},{'pre':318},{'flash':2}):
    assert run()==0
    actual=[run(**kwargs) for _ in range(12)]
    print(kwargs,actual)
    assert actual==[1]*10+[0,1]
assert run(flash=2,fired=1,et=31000)==0
assert run(ag=511,mode=4)==0
print('PASS 0x539028 same program, different embedded inputs, flash override and mode 4')

from random import Random
rng=Random(539028)
for i in range(512):
    run(32000+rng.randrange(2),512-rng.randrange(2),333+rng.randrange(2),
        319-rng.randrange(2),rng.randrange(4),rng.randrange(2),
        rng.choice([0,1,4]),rng.randrange(2))
print('PASS C vs ARM: pending + counter, 67 scripted and 512 random samples')
