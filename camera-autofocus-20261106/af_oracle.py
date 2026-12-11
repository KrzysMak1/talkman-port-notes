"""Isolated original autofocus execution; no device, motor, or optical claims."""
from pathlib import Path
import sys,struct,json
P=Path(__file__).resolve().parent;R=P.parents[1]
sys.path.insert(0,str(R/'work/camera-resume-20261104/nvm'))
from owner_color_oracle import Owner
class Autofocus(Owner):
 def prepare_af(self):
  self.convert();self.af=self.alloc(0xdc);self.lens=self.alloc(16)
  # Factory module endpoints are independently decoded by original CTuning.
  # Last field remains the original configuration constructor's zero default.
  tuning=bytes(self.u.mem_read(self.converted+0x1f8,88))
  far,infinity,macro,posture,near=struct.unpack_from('<5H',tuning,74)
  assert [far,infinity,macro,posture,near]==[621,901,1190,1300,1481]
  self.u.mem_write(self.lens,struct.pack('<I4HI',0x5e8a98,far,infinity,macro,near,0))
  result=self.call(0x48b200,self.af,self.converted+0x1f8,self.lens)
  assert result==self.af
  result=self.call(0x48b310,self.af,budget=50000000)
  self.controller=self.r32(self.af+4);self.core=self.r32(self.af+12)
  report=dict(status=result,original_adapter=hex(self.af),original_controller=hex(self.controller),original_core=hex(self.core),owner_endpoints=[far,infinity,macro,posture,near],import_counts=dict(self.stats),runtime_on_Android=False,optical_parity=False)
  (P/'original-af-construction.json').write_text(json.dumps(report,indent=2)+'\n')
  assert result==0 and self.controller and self.core,report
  print(json.dumps(report,indent=2),flush=True)
  for name,address,length in [('adapter',self.af,0xdc),('controller',self.controller,0x44),('core',self.core,0x1790)]:
   (P/('original-af-'+name+'.bin')).write_bytes(self.u.mem_read(address,length))
  return self
 def prepare_frame(self):
  self.settings=self.alloc(0x3ac);self.call(0x48c71c,self.settings)
  self.statistics=self.call(0x490ab4);assert self.statistics
  self.aec=self.call(0x488524,self.converted+4,0);assert self.aec
  info={}
  for name,address in [('AFSettings',self.settings+0xbc),('AE194',self.aec+0x194),('AE258',self.aec+0x258),('AFStatistics',self.r32(self.af+8))]:
   raw=bytes(self.u.mem_read(address,96));info[name]=dict(address=hex(address),words=[hex(v) for v in struct.unpack('<24I',raw)])
  (P/'original-af-frame-input-defaults.json').write_text(json.dumps(info,indent=2)+'\n');print(json.dumps(info,indent=2),flush=True)
  self.fv=[self.alloc(252*8) for _ in range(4)];self.sums=[self.alloc(252*4) for _ in range(4)]
  self.u.mem_write(self.statistics+0x2e4,b'\1')
  self.w32(self.statistics+0x29c,1024);self.u.mem_write(self.statistics+0x2a0,b'\xfc')
  # Named original serializer448a8c proves5logicalchannels R,G,Gr,Gb,B.
  # Native Bayer stats supply R,Gr,Gb,B. Leave combinedG absent so original
  #4b6318 performs its own exact Gr+Gb >>8 normalization into14x18 arrays.
  for c,slot in enumerate([0,2,3,4]):self.w32(self.statistics+0x2a4+slot*8,self.sums[c]);self.w32(self.statistics+0x2a8+slot*8,self.fv[c]);self.u.mem_write(self.statistics+0x314+slot,b'\1')
  self.control=self.alloc(8);self.u.mem_write(self.control,b'\1\0\0\0\0\0\0\0')
  # These20bytes belong to CResults+1930, not CStatistics (sizeBE8).
  # Original CResults constructor48ea2c initializes them to300,0,0,0,0.
  self.ae=self.alloc(20);self.u.mem_write(self.ae,struct.pack('<5I',300,0,0,0,0))
  return self
 def synthetic_frame(self,step,peak=1100,full=False):
  position=self.r32(self.controller+0x34)
  if not 621<=position<=1481:position=getattr(self,'fixture_motor_position',901)
  self.fixture_motor_position=position
  stats=self.r32(self.af+8);sum_array=self.r32(stats+4)
  if full:
   regions=self.r32(sum_array+4);assert 0<regions<=252
   self.u.mem_write(self.statistics+0x2a0,bytes([regions]))
  # Original4923f0 copies hardwareAF.index(+170) andbusy(+174) to2dc/2e0;
  # GetAFInput carries them at+44/+48. Feed explicit settled fixture position.
  self.w32(self.statistics+0x2dc,position);self.u.mem_write(self.statistics+0x2e0,b'\0')
  fv=max(1000,1000000-(position-peak)**2*4)
  for c in range(4):
   self.u.mem_write(self.fv[c],struct.pack('<252Q',*([fv]*252)))
   self.u.mem_write(self.sums[c],struct.pack('<252I',*([128*1024]*252)))
  afstats=self.call(0x4943e8,self.statistics);settings=self.call(0x48d610,self.settings)
  result=self.call(0x48b500,self.af,1,afstats,0,settings,self.ae,self.control,self.aec+0x194,budget=10000000)
  if full:self.call(0x48b9d8,self.af,settings,budget=20000000)
  raw=bytes(self.u.mem_read(self.af+0x7c,32));out=list(struct.unpack('<8I',raw))
  stats=self.r32(self.af+8);fv_array=self.r32(stats+8);fv_data=self.r32(fv_array+0x38)
  row=dict(step=step,input_position=position,fixture_focus_value=fv,normalized_fv0=self.r32(fv_data),output_words=out,controller_words=list(struct.unpack('<5I',self.u.mem_read(self.controller+0x30,20))))
  if full:row.update(input_regions=regions,window=list(struct.unpack('<4f2I',self.u.mem_read(self.af+0x9c,24))),next_regions=self.r32(sum_array+4))
  print(row,flush=True);return row
if __name__=='__main__':
 d=Autofocus().prepare_af().prepare_frame();rows=[d.synthetic_frame(i) for i in range(60)]
 (P/'synthetic-AF-search.json').write_text(json.dumps(rows,indent=2)+'\n')
