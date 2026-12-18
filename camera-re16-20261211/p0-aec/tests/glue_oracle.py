"""Windows CNips3A::Run3A glue oracle (unicorn, original qccamcore8992 code, owner NVM/DCC).

Runs the SAME recorded BG/BHIST statistics through
  variant 'cur'  : the current rehost glue (camera/windows_aec/original_aec_engine.h:160-179 before the P0 patch)
  variant 'win'  : glue re-derived from qccamcore:0x452100 (Run3A), see run3a_glue() below.
and optionally closes the loop (exposure/stat scaling) to compare convergence.
Needs the private oracle harness of earlier rounds (owner NVM) - offline only.
"""
import pathlib,sys,struct,contextlib,io,json
R=pathlib.Path('$PROJECT')
sys.path[:0]=[str(R/'work/camera-re16-20261211/.pylib'),str(R/'work/camera-original-aec-actuation-20261108')]
import original_aec_oracle as O
REQ=R/'work/camera-original-aec-actuation-20261108'
FLAGS=('counters','nob4clear','postae','cap','sidecounters')

def b(d,a,n=1):return int.from_bytes(d.u.mem_read(a,n),'little')

class Eng(O.AEC):
 def run3a_glue(self,q,flags,locked_override=None):
  d=self.d;w=q[160:128756];h=struct.unpack_from('<12I',w);ev,locked=struct.unpack_from('<iI',q,96)
  if locked_override is not None:locked=locked_override
  wb=O.AWB.frame(self,w[48:124500]+bytes(248872-124452),w[124500:],control=h[7],cap=h[8],exposure_us=h[4],analog=h[5],digital=h[6])
  c=self.config;r=self.results;st=self.stats;s=self.settings
  for off in [0x10,0x1a0,0x150]:d.u.mem_write(s+off,struct.pack('<f',ev/6.))
  for off,value in [(0xaa,1),(0xab,1),(0xac,0)]:d.u.mem_write(c+off,bytes([value]))
  cnt=[0x54,0x58,0x90,0x94]+([0x88,0x98,0x9c,0x8c] if 'counters' in flags else [])
  for off in cnt:d.w32(c+off,d.r32(c+off)+1)
  d.call(0x4960f0,c,r+8);d.call(0x48efa4,r,self.awb+8)
  skip=b(d,self.awb+0x78);d.u.mem_write(c+0xb7,bytes([skip]))
  if not skip:
   d.w32(c+0x74,d.r32(c+0x74)+1);d.w32(c+0x90,0)
   if 'nob4clear' not in flags:d.u.mem_write(c+0xb4,b'\0')
  d.call(0x4960f0,c,r+8)
  if 'sidecounters' in flags:
   # Run3A runs CCM (a8) before AE: only its counter side effects exist in this engine.
   if b(d,c+0xa8) and d.r32(c+0x4c)!=5:
    d.w32(c+0x94,0);d.w32(c+0x78,d.r32(c+0x78)+1);d.call(0x4960f0,c,r+8)
  ran=0
  if b(d,c+0xa4) and d.r32(c+0x4c)!=5 and not locked:
   ran=1
   d.call(0x48cc5c,s,d.r32(c+0x3c));d.u.mem_write(st+0x163,b'\0\0');d.u.mem_write(st+0x2e6,b'\1');d.u.mem_write(st+0x2e5,b'\1')
   d.call(0x4953ec,st,r,d.r32(c+0x3c));inp=d.call(0x494104,st);prev=d.call(0x48eca8,r)
   d.w32(c+0xc,d.r32(c+0x3c));d.u.mem_write(c+0x15,bytes([int(d.r32(c+0x4c)in[3,4,5])]))
   if b(d,c+0xb5):d.u.mem_write(c+0x14,b'\1')
   d.call(0x4891b0,self.aec,inp,s+4,prev,c+8,self.commands+0xa4,budget=30000000)
   if 'cap' in flags:
    m=d.r32(c+0x3c)
    if m in(0,1,3):cap=d.r32(s+0x3a0)
    elif m in(2,4,6,7):cap=d.r32(s+(0x394 if b(d,s+0x328) else 0x38c))
    else:cap=d.r32(s+0x39c)
   else:cap=d.r32(s+(0x394 if b(d,s+0x328) else 0x38c))
   d.call(0x48ee84,r,self.aec+0x120,cap);d.w32(c+0x5c,d.r32(c+0x5c)+1);d.u.mem_write(c+0xae,b'\0')
   if 'postae' in flags:
    if b(d,c+0x35):d.u.mem_write(c+0x13,b'\0')
    d.u.mem_write(c+0xaf,b'\0');d.w32(c+0x88,0);d.w32(c+0x6c,d.r32(c+0x6c)+1)
    if b(d,c+0xb4):d.w32(c+0x84,d.r32(c+0x84)+1)
    d.u.mem_write(c+0xb4,bytes([b(d,self.aec+0x16c)]))
    d.call(0x4960f0,c,r+8)
  assert d.r32(d.r32(self.aec+8)+4)==0
  return dict(ran=ran,ae=bytes(d.u.mem_read(self.aec+0x120,116)),wb=wb,d8=bytes(d.u.mem_read(c+8,0xb0)))

def scale_stats(q,f_scene,exp_prod,ref_prod):
 """Scale BG sums and remap BHIST bins by brightness factor f_scene*exp_prod/ref_prod."""
 s=f_scene*exp_prod/ref_prod
 q=bytearray(q);w=160
 bg=w+48;n=(8*15552)//4
 for ch in range(4):
  for i in range(3888):
   o=bg+36+ch*15552+4*i;v=struct.unpack_from('<I',q,o)[0];struct.pack_into('<I',q,o,min(0xffffffff,int(v*s+.5)))
 hist=w+124500
 for ch in range(4):
  src=struct.unpack_from('<256I',q,hist+ch*1024);dst=[0]*256
  for i,v in enumerate(src):dst[min(255,int(i*s+.5))]+=v
  struct.pack_into('<256I',q,hist+ch*1024,*dst)
 return bytes(q)

def set_exposure(q,us,ag,dg):
 q=bytearray(q);struct.pack_into('<III',q,160+16,us,ag,dg);return bytes(q)

def ae_fields(ae):
 return dict(us=struct.unpack_from('<I',ae,0)[0],ag=struct.unpack_from('<H',ae,0x12)[0],dg=struct.unpack_from('<I',ae,0x1c)[0],conv=ae[0x3a],iso=struct.unpack_from('<I',ae,0x44)[0])

def synth(q,level):
 """Uniform scene: every BG cell mean 'level' (raw 10-bit code), BHIST single bin level/4."""
 q=bytearray(q);w=160;bg=w+48
 for ch in range(4):
  for i in range(3888):
   cnt=struct.unpack_from('<I',q,bg+36+(ch+4)*15552+4*i)[0]
   struct.pack_into('<I',q,bg+36+ch*15552+4*i,int(level*cnt+.5))
 hist=w+124500
 for ch in range(4):
  src=struct.unpack_from('<256I',q,hist+ch*1024);tot=sum(src) or 4672512;dst=[0]*256;dst[min(255,int(level/4+.5))]=tot
  struct.pack_into('<256I',q,hist+ch*1024,*dst)
 return bytes(q)
