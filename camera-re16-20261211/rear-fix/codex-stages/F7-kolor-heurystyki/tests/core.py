"""Thumb slices and vtable calls from the local qccamcore8992.sys, no phone."""
from pe_unicorn_v2 import *
e=ArmPeEmulator(BIN_CORE)
def copy(u):
    dst,cap,src,n=[u.reg_read(r) for r in [UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2,UC_ARM_REG_R3]]
    assert cap>=n
    e.write(dst,e.read(src,n))
    u.reg_write(UC_ARM_REG_R0,0)
e.hook_fn(0x55ae54,copy)
settings=e.alloc(0x14400)
e.write_u32(settings,0x5e6bc8)
getter,setter=[e.read_u32(e.read_u32(settings)+off) for off in (0x2e8,0x2ec)]
assert (getter,setter)==(0x434681,0x4346ad)
buf,used=e.alloc(256),e.alloc(4)
res=e.alloc(0x2000)
src=e.alloc(256,bytes(range(256)))
uv=e.alloc(256,bytes(range(256)))
desc=res+0x1a6c
e.write(desc,struct.pack('<4I',256,8,src,uv))
def readback():
    assert not e.call(getter,(settings,buf,256,used))
    assert e.read_u32(used)==256
    return e.read(buf,256)
e.write(settings+0x70,b'Q'*256)
assert e.call(setter,(settings,src,255))==14
e.call(0x48f1b8,(0,desc,res+8))
assert e.mu.reg_read(UC_ARM_REG_PC)==0x7fff0000
assert e.read(res+8+0x738,512)==struct.pack('<256H',*(257*i for i in range(256)))
assert readback()==b'Q'*256
assert not e.call(setter,(settings,src,256))
e.write(src,b'Z'*256)
assert readback()==bytes(range(256))
print('PASS +2e8/+2ec separate 256-byte copy, +1a74 -> 48f1b8 did not set CCameraSettings')
e.write_u32(0x609fe4,1)
e.write_u32(0x6164ec,251)
soc=e.call(0x4fb984)
assert soc==20
fac,plugin,nips,wrapper,other=[e.alloc(0x500) for i in range(5)]
e.write_u32(plugin+0x14,fac)
e.write_u32(fac,0x5e89d4)
assert e.read_u32(0x5e89d4+0x30)==0x445dd1
for chip in (12,15,16,23,21,soc):
    e.mu.reg_write(UC_ARM_REG_R4,plugin)
    e.call(0x53883a,(chip,),stop_va=0x5388e6)
    assert e.mu.reg_read(UC_ARM_REG_PC)==0x5388e6
    e.mu.reg_write(UC_ARM_REG_R7,nips)
    e.call(0x451c3c,stack_args=([0]*37+[fac+0xc0]),stop_va=0x451c56)
    assert e.read_u32(fac+0xcc)==e.read_u32(nips+0x330)
    e.mu.reg_write(UC_ARM_REG_R8,nips)
    e.call(0x452346,stop_va=0x452362)
    cap=e.read_u32(e.mu.reg_read(UC_ARM_REG_SP)+12)
    print('platform',chip,'bits',hex(e.read_u32(nips+0x330)),'cap Q8',cap)
    assert cap==(8189 if chip in (20,21) else 1021)
e.write_u32(wrapper+4,nips)
e.write_u32(nips+0x18,other)
e.mu.reg_write(UC_ARM_REG_R6,wrapper)
e.mu.reg_write(UC_ARM_REG_R7,12345)
e.call(0x5390dc,stop_va=0x5390ee)
assert e.read_u32(other+0x330)==12345 and e.read_u32(nips+0x330)==0x41ffeb85
print('PASS SoC 251 -> enum 20 -> factory+0xcc -> CNips3A+0x330 -> arg8, readout separate')
