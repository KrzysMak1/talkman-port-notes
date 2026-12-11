"""Independent original PE execution on recorded statistics; isolated math only."""
import pathlib,sys,struct,json,contextlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
sys.path[:0]=[str(R/'work/camera-awb-solver-20261107')]
from awb_solver_oracle import AWB
class AEC(AWB):
 def __init__(self,front,limits):
  super().__init__(front);d=self.d;l=limits;iso=110 if front else 80
  assert struct.unpack('<H',d.u.mem_read(d.get(6)+0x496,2))[0]==iso
  self.caps=d.alloc(32);d.u.mem_write(self.caps,struct.pack('<III4HIII',0,l[7],l[8],256,l[9],256,l[10],0,0,iso))
  self.hw=d.alloc(0x600);d.u.mem_write(self.hw+0x14,struct.pack('<I',0x407f5c29))
  assert d.call(0x48bf84,self.settings,self.caps,self.caps,self.caps,d.r32(self.t+0x4f4),self.hw,self.t+4)==0
  self.aec=d.call(0x488524,self.t+4,iso);assert self.aec
  self.config=d.call(0x495e10,d.u.mem_read(self.t+0x1f8,1)[0]);assert self.config
  self.results=d.call(0x48e878,self.caps,self.cfg,self.hw);assert self.results
  self.commands=d.alloc(0xf8);d.call(0x499be0,self.commands,0,self.settings,self.aec+0x120,self.aec+0x194,self.aec+0x258,0)
  bounds=d.alloc(20);d.u.mem_write(bounds,struct.pack('<5i',0,-1,-1,-1,iso*l[11]//256));assert d.call(0x48e490,self.settings,bounds)==0
  d.call(0x48cc5c,self.settings,0)
 def frame_aec(self,q):
  d=self.d;w=q[160:128756];h=struct.unpack_from('<12I',w);ev,locked=struct.unpack_from('<iI',q,96)
  wb=AWB.frame(self,w[48:124500]+bytes(248872-124452),w[124500:],control=h[7],cap=h[8],exposure_us=h[4],analog=h[5],digital=h[6])
  c=self.config;r=self.results
  for off in [0x10,0x1a0,0x150]:d.u.mem_write(self.settings+off,struct.pack('<f',ev/6.))
  for off,value in [(0xaa,1),(0xab,1),(0xac,0)]:d.u.mem_write(c+off,bytes([value]))
  for off in [0x54,0x58,0x90,0x94]:d.w32(c+off,d.r32(c+off)+1)
  d.call(0x4960f0,c,r+8);d.call(0x48efa4,r,self.awb+8)
  skip=d.u.mem_read(self.awb+0x78,1)[0];d.u.mem_write(c+0xb7,bytes([skip]))
  if not skip:d.w32(c+0x74,d.r32(c+0x74)+1);d.w32(c+0x90,0);d.u.mem_write(c+0xb4,b'\0')
  d.call(0x4960f0,c,r+8)
  if d.u.mem_read(c+0xa4,1)[0] and d.r32(c+0x4c)!=5 and not locked:
   d.call(0x48cc5c,self.settings,d.r32(c+0x3c));d.u.mem_write(self.stats+0x163,b'\0\0');d.u.mem_write(self.stats+0x2e6,b'\1');d.u.mem_write(self.stats+0x2e5,b'\1')
   d.call(0x4953ec,self.stats,r,d.r32(c+0x3c));inp=d.call(0x494104,self.stats);prev=d.call(0x48eca8,r)
   d.w32(c+0xc,d.r32(c+0x3c));d.u.mem_write(c+0x15,bytes([int(d.r32(c+0x4c)in[3,4,5])]))
   if d.u.mem_read(c+0xb5,1)[0]:d.u.mem_write(c+0x14,b'\1')
   d.call(0x4891b0,self.aec,inp,self.settings+4,prev,c+8,self.commands+0xa4,budget=30000000)
   cap=d.r32(self.settings+(0x394 if d.u.mem_read(self.settings+0x328,1)[0]else 0x38c))
   d.call(0x48ee84,r,self.aec+0x120,cap);d.w32(c+0x5c,d.r32(c+0x5c)+1);d.u.mem_write(c+0xae,b'\0')
  assert d.r32(d.r32(self.aec+8)+4)==0
  return bytes(d.u.mem_read(self.aec+0x120,116))+bytes.fromhex(wb['raw'])+struct.pack('<4I',wb['grid_fnv'],110 if self.front else 80,struct.unpack('<H',d.u.mem_read(r+0x20,2))[0],struct.unpack('<H',d.u.mem_read(r+0x24,2))[0])
if __name__=='__main__':
 rows=[];D=pathlib.Path(sys.argv[1])if len(sys.argv)>1 else P
 for front in [0,1]:
  data=(D/f'requests-{front}.bin').read_bytes();native=(D/f'replies-{front}.bin').read_bytes();limits=struct.unpack_from('<12I',data,48)
  a=None;key=None
  for n,off in enumerate(range(0,len(data),128760)):
   q=data[off:off+128760];current=(q[24:32],q[48:96])
   if key!=current:
    with(D/f'oracle-{front}-{n}.log').open('w')as log,contextlib.redirect_stdout(log):a=AEC(front,struct.unpack_from('<12I',q,48))
    key=current
   expected=a.frame_aec(q);actual=native[n*280+32:n*280+276];assert actual==expected,(front,n,[(i,x,y)for i,(x,y)in enumerate(zip(expected,actual))if x!=y][:20])
   rows.append(dict(camera=front,index=n,full_AE_116_WB_112_and_split_gains_exact=True))
  print('PASS_ORIGINAL_PE_AEC camera',front,'frames',len(data)//128760,flush=True)
 (D/'independent-original-PE-comparison.json').write_text(json.dumps(dict(status='PASS',cases=rows,hardware_access=False),indent=2)+'\n')
