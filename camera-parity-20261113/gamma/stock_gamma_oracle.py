"""Original sensor Chromatix -> original raw getter -> original VFE selection.

Fixture exposure indices exercise original math. No live scene input or parity
claim is inferred from them. No phone services or images are modified.
"""
from pathlib import Path
import sys,struct,json,hashlib
P=Path(__file__).resolve().parent;R=P.parents[2]
sys.path[:0]=[str(R/'work/windows-rear-camera-20261030/parser-port')]
from emulate_dcc import Decoder
import pefile
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_PC,UC_ARM_REG_LR
INDEXES=[0,100,117,118,119,137,156,157,200,353,354,355,374,393,394,395,500]
def sha(x):return hashlib.sha256(x).hexdigest()
def source(front):
 name='qccamfrontsensor_secondarySMIApp8992.sys'if front else'qccamrearsensor_primarySMIApp8992.sys'
 path=R/'work/local-resources/extracted/windows-camera-dsp'/name
 pe=pefile.PE(str(path));base=pe.OPTIONAL_HEADER.ImageBase;data=pe.get_memory_mapped_image()
 # Original sensor CTL code4024a0 checks requested304/version, sizee854,
 # then copies from this exact static symbol; it is not a guessed curve.
 chroma=data[0x4524f8-base:0x4524f8-base+0xe854]
 assert struct.unpack_from('<H',chroma)[0]==0x304
 (P/(('front' if front else 'rear')+'-stock-chromatix.bin')).write_bytes(chroma)
 return chroma,dict(file=name,source_sha256=sha(path.read_bytes()),version=0x304,copy_size=0xe854,source_address='0x4524f8',raw_settings_offset=12)
class Gamma:
 def __init__(self,front):
  self.d=Decoder();d=self.d;self.chroma,self.manifest=source(front)
  obj=d.alloc(0x30000);status=d.alloc(4)
  assert d.call(0x439c98,obj,0,0,status)==obj and d.r32(status)==0
  d.u.mem_write(obj+0x1c,self.chroma)
  out=d.alloc(4);assert d.call(0x43b2c0,obj+8,out)==0
  self.raw=d.r32(out);assert self.raw==obj+0x28
  assert bytes(d.u.mem_read(self.raw,0x6600))==self.chroma[12:12+0x6600]
  self.state=d.alloc(0x5000);common=d.alloc(0x8010)
  d.w32(common+0x8000,0x4002000a);d.w32(self.state+0xd8c,common)
  self.service=d.alloc(8);self.vtable=d.alloc(0xa0);d.w32(self.service,self.vtable)
  self.callback=0x39000000;d.u.mem_map(self.callback,4096);d.u.mem_write(self.callback,b'\x70\x47');d.w32(self.vtable+0x9c,self.callback|1)
  d.w32(self.state+0xd90,self.service);self.index=0;self.calls=0
  def get_index(u,address,size,arg):
   assert u.reg_read(UC_ARM_REG_R0)==self.service
   d.w32(u.reg_read(UC_ARM_REG_R1),self.index);self.calls+=1
   u.reg_write(UC_ARM_REG_R0,0);u.reg_write(UC_ARM_REG_PC,u.reg_read(UC_ARM_REG_LR))
  d.u.hook_add(UC_HOOK_CODE,get_index,begin=self.callback,end=self.callback)
  self.out=d.alloc(0x600);self.wrapper=d.alloc(8);d.w32(self.wrapper+4,self.state)
 def frame(self,index):
  d=self.d;self.index=index;self.calls=0
  assert d.u.mem_read(self.raw+0x4204,1)[0]==0 # stock selector uses exposure index
  assert d.call(0x52c4e0,self.state,self.raw,self.out)==0 and self.calls==1
  curves=bytes(d.u.mem_read(self.out,0x600));vals=struct.unpack('<768H',curves)
  for c in range(3):
   row=vals[c*256:(c+1)*256];assert min(row)>=0 and max(row)<=4095 and all(a<=b for a,b in zip(row,row[1:]))
  d.call(0x52c77c,self.wrapper,self.out)
  packed=b''.join(bytes(d.u.mem_read(self.state+off,1024))for off in [0x1e18,0x1618,0x1a18])
  for c in range(3):
   row=vals[c*256:(c+1)*256];expected=[(v+(max(-2048,min(2047,(row[i+1] if i<255 else 4096)-v))<<12))&0xffffffff for i,v in enumerate(row)]
   assert struct.pack('<256I',*expected)==packed[c*1024:(c+1)*1024]
  return curves+packed,dict(index=index,curves_sha256=sha(curves),packed_sha256=sha(packed),samples=[vals[i]for i in [0,1,16,64,128,255]])
if __name__=='__main__':
 rows=[]
 for front in [False,True]:
  g=Gamma(front);parts=[];tests=[]
  for index in INDEXES:
   b,row=g.frame(index);parts.append(b);tests.append(row)
  name='front'if front else'rear';raw=b''.join(parts)
  (P/(name+'-stock-gamma-expected.bin')).write_bytes(raw)
  rows.append(dict(sensor=name,source=g.manifest,fixture_exposure_indices=tests,output_bytes=len(raw),sha256=sha(raw)))
 result=dict(status='PASS_ORIGINAL_HOST_ORACLE',original_functions=['sensor CTL4024a0','tuning ctor439c98','raw getter43b2c0','VFE selector52c4e0','downsample52c308','packer52c77c'],sensors=rows,live_scene_input_bound=False,deployed=False)
 (P/'stock-gamma-original-oracle.json').write_text(json.dumps(result,indent=2)+'\n')
 print('PASS original sensor tables/raw getter/selector/packer',2*len(INDEXES),'fixture cases; live scene binding not established')
