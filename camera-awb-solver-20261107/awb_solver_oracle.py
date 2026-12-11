"""Unmodified Windows AWB with recorded SAME-FRAME BG/BHIST measurements.
Exposure/control values are explicit software fixtures; no hardware access.
"""
import contextlib,json,pathlib,struct,sys
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
sys.path[:0]=[str(R/'work/camera-resume-20261104/nvm'),str(R/'work/camera-lsc-20261105')]
from owner_color_oracle import Owner
from front_lsc_oracle import FrontLSC
class AWB:
 def __init__(self,front=0):
  self.front=front;self.d=d=FrontLSC()if front else Owner();d.load()
  nvm=(R/'work/camera-lsc-20261105/private/front-owner-parsed-nvm.bin'if front else R/'work/camera-resume-20261104/nvm/original-parsed-nvm.bin').read_bytes()
  n=d.alloc(len(nvm));d.u.mem_write(n,nvm)
  self.t=t=d.call(0x482848,d.get(6),d.get(0x21),n,0,0,budget=30000000);assert t
  self.cfg=d.alloc(64);d.u.mem_write(self.cfg+12,struct.pack('<HH',64,48))
  self.awb=d.call(0x497048,t+0x9c,t+0x2f4,t+0x30c,t+0x4f8,t+0x500,self.cfg);assert self.awb
  self.stats=d.call(0x490ab4);self.desc=d.alloc(0xc0);self.bg=d.alloc(0x3cc28);self.hist=d.alloc(4096)
  self.settings=d.alloc(0x3ac);d.call(0x48c71c,self.settings)
  self.exposure=d.alloc(8);self.controls=d.alloc(16)
  self.bg_buffers=[d.r32(self.stats+a)for a in [0x110,0x114,0x118,0x138]]
  assert all(self.bg_buffers),self.bg_buffers
 def frame(self,bg,hist,control=1,cap=1024,exposure_us=66667,analog=2048,digital=256):
  d=self.d;s=self.stats;p=self.bg;desc=self.desc
  h,v,_,_,pixels,rh,rw=struct.unpack_from('<7I',bg);assert h==64 and v==48 and pixels==rh*rw
  d.u.mem_write(p,bg);d.u.mem_write(self.hist,hist);d.u.mem_write(desc,b'\0'*0xc0)
  for off,value in [(8,1),(0x38,1),(0x3c,8),(0x68,1),(0x6c,2),(0x94,1),(0x98,256),(0xb0,1)]:d.w32(desc+off,value)
  for slot,ch in [(0x40,0),(0x48,2),(0x4c,3),(0x50,1)]:d.w32(desc+slot,p+36+ch*15552);d.w32(desc+slot+20,p+36+(ch+4)*15552)
  for slot,ch in [(0x9c,0),(0xa4,2),(0xa8,3),(0xac,1)]:d.w32(desc+slot,self.hist+ch*1024)
  d.u.mem_write(desc+0x70,struct.pack('<4H',h,v,rw,rh))
  d.call(0x493368,s,desc,budget=4000000) # void: r0 is scratch, not a status.
  assert d.call(0x493a2c,s,desc)==1
  for off,value in [(0x48,exposure_us),(0x4c,analog),(0x50,digital)]:d.w32(s+off,value)
  d.w32(self.exposure,0);d.w32(self.exposure+4,exposure_us*analog*digital//65536)
  d.w32(self.controls,control)
  inp=d.call(0x4942ac,s)
  d.call(0x4977b8,self.awb,inp,self.settings+0xac,self.exposure,self.controls,self.t+0x9c,self.t+0x2f4,cap,budget=30000000)
  raw=bytes(d.u.mem_read(self.awb+8,0x70));words=list(struct.unpack('<28I',raw))
  grids=[bytes(d.u.mem_read(a,h*v))for a in self.bg_buffers]
  hash=2166136261
  for v in b''.join(grids):hash=((hash^v)*16777619)&0xffffffff
  return dict(control=control,cap=cap,exposure_fixture=[exposure_us,analog,digital],CCT=words[6],red_response=words[7],blue_response=words[8],gains_q8=words[11:14],limited_gains_q8=words[:3],lux=struct.unpack_from('<f',raw,0x48)[0],raw=raw.hex(),grid_fnv=hash,normalized_grid_ranges=[(min(x),max(x))for x in grids],traces=d.logs[-5:])
if __name__=='__main__':
 rows=[]
 for front in [0,1]:
  name='front'if front else'rear';d=AWB(front)
  files=sorted((P/'private'/('completed-'+name+'-late')).glob('*-bg.bin'))
  for file in files:
   row=d.frame(file.read_bytes(),file.with_name(file.name.replace('-bg','-hist')).read_bytes());rows.append(dict(sensor=name,source=file.name,**row));print(name,file.name,json.dumps(row),flush=True)
 (P/'original-AWB-oracle.json').write_text(json.dumps(rows,indent=2)+'\n')
