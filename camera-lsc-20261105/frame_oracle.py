"""Run the unchanged per-frame Windows LSC algorithm on explicit math fixtures."""
from pathlib import Path
import hashlib,json,math,struct
from lsc_oracle import LSC,P
from unicorn.arm_const import UC_ARM_REG_S0

class FrameLSC(LSC):
 def prepare_frame(self,crop_width=0,crop_height=0):
  self.convert_lsc()
  self.reference=struct.unpack('<HH',self.u.mem_read(self.lsc+0x70,4))
  self.core=self.call(0x4d4d94,self.lsc+4,crop_width,crop_height,17,13,*self.reference,self.lsc+0x54,budget=30000000)
  assert self.core
  self.no_ls_analysis=self.alloc(0x100)
  return self
 def frame(self,cct,gain_q8,lux=-1.0,delta0=0,delta1=0):
  # 0x4018dc pushes a 4-byte cookie: include it when deriving stack arguments.
  self.u.reg_write(UC_ARM_REG_S0,struct.unpack('<I',struct.pack('<f',lux))[0])
  status=self.call(0x4d5420,self.core,cct,gain_q8,delta0,delta1,self.no_ls_analysis,0,0,0,0,budget=10000000)
  assert status==0,hex(status)
  result=self.core+0x5c;raw=bytes(self.u.mem_read(result,60))
  w,h=struct.unpack_from('<II',raw,0xc);assert (w,h)==(17,13),(w,h)
  assert raw[0x14]==1,'original LSC result marked invalid'
  # Original debug exporter0x448e04 names R:+2c Gr:+30 B:+34 Gb:+38.
  # 0x45b718/0x45b7b8 preserve that order during serialization.
  channels={}
  for name,off in [('R',0x2c),('Gr',0x30),('Gb',0x38),('B',0x34)]:
   ptr=struct.unpack_from('<I',raw,off)[0];data=bytes(self.u.mem_read(ptr,w*h*4))
   values=struct.unpack('<221f',data);assert all(math.isfinite(v) and v>=.99 for v in values)
   channels[name]=dict(values=values,sha256=hashlib.sha256(data).hexdigest(),minimum=min(values),maximum=max(values))
  return dict(cct=cct,gain_q8=gain_q8,lux=lux,delta0=delta0,delta1=delta1,
              scale=struct.unpack_from('<f',raw,0x18)[0],width=w,height=h,channels=channels)

if __name__=='__main__':
 d=FrameLSC().prepare_frame();rows=[]
 for cct,gain,lux in [(2500,256,-1),(2856,256,-1),(4000,256,-1),(4085,256,-1),
                      (5003,256,-1),(6504,256,-1),(7504,256,-1),(4085,2048,-1),
                      (4085,8192,-1),(4085,256,5),(4085,256,100)]:
  r=d.frame(cct,gain,lux);rows.append(r)
  print('PASS',cct,gain,lux,'scale',r['scale'],'R',r['channels']['R']['minimum'],r['channels']['R']['maximum'],flush=True)
 (P/'per-frame-original-fixtures.json').write_text(json.dumps(rows,indent=2)+'\n')
