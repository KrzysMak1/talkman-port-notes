"""Unmodified Windows front IQ/LSC math with this module's real factory OTP."""
from pathlib import Path
import sys,json,hashlib,struct
P=Path(__file__).resolve().parent;R=P.parents[1]
sys.path[:0]=[str(R/'work/camera-resume-20261104/front-color')]
from inspect_front import Front
from frame_oracle import FrameLSC
class FrontLSC(FrameLSC):
 load=Front.load
 def convert_lsc(self,opaque=0):
  opaque=getattr(self,'opaque',opaque)
  self.load();raw=bytearray((P/'private/front-owner-parsed-nvm.bin').read_bytes())
  assert hashlib.sha256(raw).hexdigest()=='47fb88096e006c0bd48af4d18184cb5c8a7cb7f117bd78d6ec5734d77bde8c2b'
  struct.pack_into('<I',raw,8,opaque);self.nvm=self.alloc(len(raw));self.u.mem_write(self.nvm,bytes(raw));iq=self.get(6)
  self.lsc=self.call(0x49cc30,iq,self.nvm,0,0,budget=30000000);assert self.lsc
  color=self.call(0x482848,iq,self.get(0x21),self.nvm,0,0,budget=30000000);assert color
  cfg=self.alloc(64);self.u.mem_write(cfg+12,struct.pack('<HH',1,1))
  self.front_awb=self.call(0x497048,color+0x9c,color+0x2f4,color+0x30c,color+0x4f8,color+0x500,cfg);assert self.front_awb
  return self
 def cct(self,red,blue):
  point=self.alloc(4);self.u.mem_write(point,struct.pack('<hh',red,blue));projection=self.alloc(20);self.u.mem_write(projection,b'\xff\xff'+b'\0'*18)
  curves=self.front_awb+0x3a4;self.call(0x4a785c,point,projection,curves);response=struct.unpack('<hh',self.u.mem_read(point,4));count=self.u.mem_read(curves,1)[0]
  value=self.alloc(4);self.u.mem_write(value,b'\xff'*4)
  assert self.call(0x4a8048,self.r32(self.front_awb+0x2e0),count,256,response[0],256,response[1],0xffffffff,0xffffffff,value,0)==0
  return struct.unpack('<h',self.u.mem_read(value,2))[0]
if __name__=='__main__':
 d=FrontLSC().prepare_frame();rows=[]
 print('Original front LSC reference',d.reference,'live-gain CCT',d.cct(158,114),flush=True)
 for cct,gain in [(2500,256),(2856,256),(4000,256),(5003,256),(6504,256),(7504,256),(d.cct(158,114),256),(d.cct(158,114),2048),(d.cct(158,114),8192)]:
  row=d.frame(cct,gain);rows.append(row);print('PASS original front LSC',cct,gain,'strength',row['scale'],'R',row['channels']['R']['minimum'],row['channels']['R']['maximum'],flush=True)
 (P/'front-per-frame-original-fixtures.json').write_text(json.dumps(rows,indent=2)+'\n')
 info=dict(reference=list(d.reference),raw_owner_sha256=hashlib.sha256((P/'private/front-owner-nvm.bin').read_bytes()).hexdigest(),parsed_owner_sha256=hashlib.sha256((P/'private/front-owner-parsed-nvm.bin').read_bytes()).hexdigest(),cct_for_live_response_158_114=d.cct(158,114),source_DCC='0A214000.dcc',original_converter='0x49cc30',original_generator='0x4d4d94',original_frame='0x4d5420',fixtures=len(rows))
 (P/'front-lsc-oracle.json').write_text(json.dumps(info,indent=2)+'\n')
