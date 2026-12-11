"""Recover original gain-dependent base gamma and verify the real VFE44 packer.

Host-only original ARM execution. This is the original base curve, not a claim
that Windows scene-dependent tone mapping has been ported into Android.
"""
from pathlib import Path
import struct,json,hashlib
from blacklevel_oracle import BlackLevel,P
class Gamma:
 def __init__(self,front=False):
  self.d=BlackLevel(front).d;self.front=front;d=self.d
  path=P/'private/front-owner-parsed-nvm.bin' if front else P.parents[1]/'work/camera-resume-20261104/nvm/original-parsed-nvm.bin'
  raw=path.read_bytes();nvm=d.alloc(len(raw));d.u.mem_write(nvm,raw)
  self.color=d.call(0x482848,d.get(6),d.get(0x21),nvm,0,0,budget=30000000);assert self.color
  self.tuning=self.color+0x500;self.core=d.call(0x4b6930);assert self.core
 def frame(self,analog,digital):
  d=self.d;t=self.tuning;kind='DG' if digital>256 else 'AG';offset=0x4c if digital>256 else 0x1c
  count=d.u.mem_read(t+offset,1)[0];steps=d.r32(t+offset+4);values=d.r32(t+(0x68 if digital>256 else 0x64))
  assert 1<=count<=64 and steps and values
  gamma=d.call(0x4b699c,count,steps,values,digital if digital>256 else analog);gamma=max(20,gamma)
  out=d.alloc(256);d.call(0x4b6ac4,self.core,out,256,8,gamma,255)
  curve=bytes(d.u.mem_read(out,256));assert curve[0]==0 and all(a<=b for a,b in zip(curve,curve[1:]))
  # Preserve the original base curve exactly in this evidence. The mapping
  # between NIPS byte curves and VFE44 twelve-bit tables is not assumed here.
  return dict(sensor=int(self.front),analog_q8=analog,digital_q8=digital,lookup=kind,gamma=gamma,
              curve_u8=list(curve),curve_sha256=hashlib.sha256(curve).hexdigest(),hardware_scaling_proven=False)
 def pack_hardware(self,curve_u12):
  d=self.d;assert len(curve_u12)==256 and all(0<=v<=4095 for v in curve_u12)
  state=d.alloc(0x4000);wrapper=d.alloc(8);d.w32(wrapper+4,state)
  tables=d.alloc(1536);d.u.mem_write(tables,struct.pack('<768H',*(curve_u12*3)))
  d.call(0x52c77c,wrapper,tables)
  packed=[]
  for off in [0x1e18,0x1618,0x1a18]:
   words=struct.unpack('<256I',d.u.mem_read(state+off,1024));expected=[]
   for i,v in enumerate(curve_u12):
    delta=(curve_u12[i+1] if i<255 else 4096)-v;delta=max(-2048,min(2047,delta))
    expected.append((v+(delta<<12))&0xffffffff)
   assert tuple(expected)==words
   packed.append(list(words))
  return packed
if __name__=='__main__':
 rows=[]
 for front in [False,True]:
  g=Gamma(front)
  for ag,dg in [(256,256),(512,256),(1024,256),(2048,256),(4096,256),(2048,512),(2048,1024),(2048,2048)]:
   row=g.frame(ag,dg);row['original_VFE44_packer_independently_verified']=True
   # Tests the actual hardware consumer's integer ABI with exact chosen
   # input. This does not prove an unverified NIPS-to-VFE conversion.
   g.pack_hardware([v<<4 for v in row['curve_u8']]);rows.append(row)
   print('Original gamma sensor',int(front),'AG/DG',ag,dg,'gamma',row['gamma'],'samples',[row['curve_u8'][i] for i in [0,1,16,64,128,255]],flush=True)
 (P/'original-gamma-fixtures.json').write_text(json.dumps(rows,indent=2)+'\n')
