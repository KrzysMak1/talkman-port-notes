"""Independent original global AWB channel-mean/lux machine execution."""
import struct
from unicorn.arm_const import *
def original_lux(d,cdfs,exposure,aperture_hundredths):
 desc=d.alloc(0x50);working=d.alloc(0x200);debug=d.alloc(0x1780)
 for i,data in enumerate(cdfs):
  assert len(data)==1024;p=d.alloc(1024);d.u.mem_write(p,data);d.w32(desc+0x14+i*4,p)
 d.w32(desc+0x38,exposure);sp=d.stack+0xff000;d.u.reg_write(UC_ARM_REG_SP,sp)
 for off,value in [(4,0),(8,desc),(0x14,debug),(0x30,working)]:d.w32(sp+off,value)
 d.u.reg_write(UC_ARM_REG_R5,desc)
 factor=struct.unpack('<f',struct.pack('<f',.01))[0]
 d.u.reg_write(UC_ARM_REG_S16,struct.unpack('<I',struct.pack('<f',aperture_hundredths*factor))[0])
 d.u.emu_start(0x4ba9ad,0x4baa92,count=100000);assert d.u.reg_read(UC_ARM_REG_PC)==0x4baa92
 lux=struct.unpack('<f',d.u.mem_read(working+0x30,4))[0]
 rounded=int(struct.unpack('<f',struct.pack('<f',lux+.5))[0])
 return lux,rounded
