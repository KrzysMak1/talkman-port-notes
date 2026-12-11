"""Original ordinary-preview frame ordering with corrected hardware/tuning ABI.
Explicit capability fixtures; no production actuation or full-mode claim.
"""
from corrected_aec_oracle import AEC as Base
from awb_solver_oracle import AWB
import struct
class AEC(Base):
 def __init__(self,front=0,**kwargs):
  kwargs.setdefault('isp_gain_cap',3.99);super().__init__(front,**kwargs);d=self.d
  cfg=d.alloc(64);d.u.mem_write(cfg+12,struct.pack('<HH',64,48))
  full=d.call(0x48e878,self.caps,cfg,self.geometry);assert full
  self.results=full
 def process(self,bg,hist,**kw):
  wb=AWB.frame(self,bg,hist,**kw);d=self.d;c=self.config;r=self.results
  # Exact ordinary valid BG/BHIST preview inputs, BF unavailable. Hardware
  # event/mode/lock/flash dispatch is not synthesized by this numerical oracle.
  for off,value in [(0xaa,1),(0xab,1),(0xac,0)]:d.u.mem_write(c+off,bytes([value]))
  for off in [0x54,0x58,0x90,0x94]:d.w32(c+off,d.r32(c+off)+1)
  d.call(0x4960f0,c,r+8)
  d.call(0x48efa4,r,self.awb+8)
  skip=d.u.mem_read(self.awb+0x78,1)[0];d.u.mem_write(c+0xb7,bytes([skip]))
  if not skip:
   d.w32(c+0x74,d.r32(c+0x74)+1);d.w32(c+0x90,0);d.u.mem_write(c+0xb4,b'\0')
  d.call(0x4960f0,c,r+8)
  enabled=d.u.mem_read(c+0xa4,1)[0]
  if enabled and d.r32(c+0x4c)!=5:
   d.call(0x48cc5c,self.settings,d.r32(c+0x3c))
   d.u.mem_write(self.stats+0x163,b'\0\0');d.u.mem_write(self.stats+0x2e6,b'\1');d.u.mem_write(self.stats+0x2e5,b'\1')
   d.call(0x4953ec,self.stats,r,d.r32(c+0x3c))
   inp=d.call(0x494104,self.stats);prev=d.call(0x48eca8,r)
   d.w32(c+0xc,d.r32(c+0x3c));d.u.mem_write(c+0x15,bytes([int(d.r32(c+0x4c)in[3,4,5])]))
   if d.u.mem_read(c+0xb5,1)[0]:d.u.mem_write(c+0x14,b'\1')
   d.call(0x4891b0,self.aec,inp,self.settings+4,prev,c+8,self.commands+0xa4,budget=30000000)
   cap=d.r32(self.settings+0x394 if d.u.mem_read(self.settings+0x328,1)[0]else self.settings+0x38c)
   d.call(0x48ee84,r,self.aec+0x120,cap);d.w32(c+0x5c,d.r32(c+0x5c)+1);d.u.mem_write(c+0xae,b'\0')
  out=bytes(d.u.mem_read(self.aec+0x120,116))
  return dict(AWB=wb,AE_output=out.hex(),AE_words=list(struct.unpack('<29I',out)),analysis=bytes(d.u.mem_read(self.aec+0x258,196)).hex(),controller_state=bytes(d.u.mem_read(c,0xb8)).hex(),enabled=enabled,AWB_skip=skip,core_error=d.r32(d.r32(self.aec+8)+4))
