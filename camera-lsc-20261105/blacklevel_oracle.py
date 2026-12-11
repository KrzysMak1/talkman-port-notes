"""Original Windows hardware BLC and linearization math, no hardware access.

478ebc (real Windows preview configuration) calls44a4fc for AG/DG black
levels, then44a838 four times. Preserve its physical R/Gr/Gb/B mapping,
white points and RAW10-to-ISP12 flag, rather than approximating a curve.
"""
from pathlib import Path
import json,struct,math
from lsc_oracle import LSC,P
from front_lsc_oracle import FrontLSC
class BlackLevel:
 def __init__(self,front=False):
  self.d=(FrontLSC() if front else LSC()).load();self.iq=self.d.get(6);self.front=front
 def frame(self,analog_q8,digital_q8=256):
  d=self.d;out=d.alloc(8);curve=d.alloc(4*72)
  # The AG table order is R,Gr,Gb,B. Original44a4fc's first two
  # output arguments are reversed; real478ebc assigns them as below.
  status=d.call(0x44a4fc,0,analog_q8,digital_q8,self.iq,out+2,out,out+4,out+6)
  assert status==0,hex(status);black=struct.unpack('<4H',d.u.mem_read(out,8));rows=[]
  for channel,white_offset in enumerate([0x280,0x27e,0x284,0x282]):
   white=struct.unpack('<H',d.u.mem_read(self.iq+white_offset,2))[0];p=curve+72*channel
   assert d.call(0x44a838,0,self.iq,white,black[channel],p+16,p+36,p,0)==0
   raw=bytes(d.u.mem_read(p,72));knees=struct.unpack_from('<8H',raw);base=struct.unpack_from('<9H',raw,16);delta=struct.unpack_from('<9f',raw,36)
   assert all(0<=x<=4095 for x in knees+base) and all(math.isfinite(x) and 0<=x<512 for x in delta)
   assert list(knees)==sorted(knees)
   rows.append(dict(channel=['R','Gr','Gb','B'][channel],white_raw10=white,black_raw10=black[channel],knees=list(knees),base=list(base),delta=list(delta),raw_hex=raw.hex()))
  return dict(sensor=int(self.front),analog_q8=analog_q8,digital_q8=digital_q8,black_raw10=list(black),curves=rows)
if __name__=='__main__':
 rows=[]
 for front in [False,True]:
  d=BlackLevel(front)
  for ag,dg in [(256,256),(512,256),(1024,256),(2048,256),(4096,256),(2048,512),(2048,1024),(2048,2048)]:
   row=d.frame(ag,dg);rows.append(row);print('Original Windows BLC sensor',int(front),'AG/DG',ag,dg,'RAW10',row['black_raw10'],'firstISP12knee',row['curves'][0]['knees'][0],flush=True)
 (P/'original-blacklevel-fixtures.json').write_text(json.dumps(rows,indent=2)+'\n')
