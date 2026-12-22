"""LumiaDeviceMFT ConfigureArc: collect typed writes at stash boundaries."""
from pathlib import Path
import sys, struct
root=Path(__file__).resolve().parents[4]
sys.path[:0]=[str(root/'.pylib'),str(root/'v2/tests')]
from pe_unicorn_v2 import *
def configure(width,height,zoom):
    e=ArmPeEmulator(BIN_MFT)
    obj,desc,vt=e.alloc(512),e.alloc(128),e.alloc(128)
    pool=e.alloc(8)
    e.write_u32(pool,vt)
    e.write_u32(desc+16,width)
    e.write_u32(desc+20,height)
    stash={}
    def string(addr):return e.read(addr,80).split(b'\0')[0].decode()
    def entry(u):
        a,b,c=[u.reg_read(UC_ARM_REG_R0+i) for i in range(3)]
        ptr=e.alloc(8);e.write_u32(ptr,vt);e.write_u32(c,ptr)
        stash[ptr]=(string(b),{})
        u.reg_write(UC_ARM_REG_R0,0)
    def write(u,offset):
        a,b,c=[u.reg_read(UC_ARM_REG_R0+i) for i in range(3)]
        val=string(c) if offset==0x68 else u.reg_read(UC_ARM_REG_S0) if offset==0x24 else c
        stash[a][1][string(b)]=val
        u.reg_write(UC_ARM_REG_R0,0)
    e.write_u32(vt+0x14,e.make_thumb_stub(entry))
    for off in (0,0xc,0x1c,0x24,0x68):
        e.write_u32(vt+off,e.make_thumb_stub(lambda u,k=off:write(u,k)))
    # Supply the current zoom and accept the format query (no D3D device).
    e.hook_fn(0x1000c848,lambda u:u.reg_write(UC_ARM_REG_S0,f32_bits(zoom)))
    e.hook_fn(0x1000ca38,lambda u:u.reg_write(UC_ARM_REG_R0,0))
    pipe=e.alloc(16,b'Analyzer_Gpu\0')
    try:
        assert e.call(0x1000bf58,(obj,pipe,desc,pool))==0
        assert e.mu.reg_read(UC_ARM_REG_PC)==0x7fff0000
    except Exception:
        print(hex(e.mu.reg_read(UC_ARM_REG_PC)),stash);raise
    st=dict(stash.values())
    print(st)
    assert st['Arc.Task']==dict(PipeName='Analyzer_Gpu',FrameCount=1,FrameName='Reference',FrameId=0,ProcessingComplexityLevel=30,UseGpuAcceleration=1)
    assert st['Arc.Outputs[LowRes]']['SaveOutput']==1
    assert st['Arc.Scaler.Config[LowRes]']==dict(OutputWidth=width,OutputHeight=height,ZoomFactor=f32_bits(zoom))
    assert st['Arc.Scaler']=={'FrameCount':1,'Frame[0].Name':'LowRes','Frame[0].Config':'LowRes','TargetWidth':width,'TargetHeight':height,'ZoomFactor':f32_bits(zoom)}
    return st
if __name__=='__main__':
    for args in [(640,480,2.),(1920,1080,2.1),(4992,3744,4.)]:configure(*args)
