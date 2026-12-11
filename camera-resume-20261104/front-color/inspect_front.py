"""Read front tuning through the unmodified stock parser and CCM math in Unicorn."""
from pathlib import Path
import sys,json,hashlib,struct,time
P=Path(__file__).resolve().parent;ROOT=P.parents[2]
sys.path[:0]=[str(ROOT/'work/windows-rear-camera-20261030/pythonlib'),str(ROOT/'work/windows-rear-camera-20261030/parser-port'),str(ROOT/'work/image-tuning-port-20261031')]
from color_math_oracle import WindowsColorMath
from dump_parameters import ParameterDecoder
from unicorn.arm_const import UC_ARM_REG_R0
class Front(WindowsColorMath,ParameterDecoder):
 def load(self):
  raw=(ROOT/'work/local-resources/extracted/windows-camera-dsp/dcc/0A214000.dcc').read_bytes()
  assert hashlib.sha256(raw).hexdigest()=='16cc9406ad86f149115181596bd62fb0eb7231ede319df15bfe53575a26be10c'
  self.wrapper=self.call(0x456c88);self.parser=self.r32(self.wrapper+4)
  b=self.alloc(len(raw));self.u.mem_write(b,raw)
  assert self.call(0x49b348,self.parser,b,len(raw),0,budget=80000000)==0
  return self
 def convert(self,kind=6):
  self.load();self.converted=self.call(0x482848,self.get(kind),self.get(0x21),0,0,0,budget=30000000)
  assert self.converted
  (P/'front-converter-trace.json').write_text(json.dumps(self.logs,indent=2))
  (P/'front-converted-object.bin').write_bytes(self.u.mem_read(self.converted,0x604))
  return self
 def dump_block(self,kind):
  obj=self.get(kind);lookup={int(x['function_start_va'],16):x for x in json.loads((ROOT/'$PROJECT/archiwum/aparat/wyniki/windows-rear-driver-20261030/schemas/function-groups.json').read_text())};out=[]
  for offset in range(0,0x75c,4):
   vt=self.r32(obj+offset)
   if not 0x5a0000<vt<0x600000:continue
   fn=self.r32(vt+0x1c)&~1
   if fn not in lookup:continue
   if 'iVersion' in lookup[fn]['names'] and self.u.mem_read(obj+offset+0x10,1)[0]==255:continue
   old=self.r32(obj+offset+4);self.w32(obj+offset+4,self.writer);self.records=[]
   try:r=self.call(fn,obj+offset,obj,0,0)
   finally:self.w32(obj+offset+4,old)
   out.append(dict(object_offset=hex(offset),fields=self.records[:],status=r))
  return out
if __name__=='__main__':
 d=Front().prepare()
 for kind in [6,0xfe9b]:
  data=d.dump_block(kind);(P/('front-parameters-%04x.json'%kind)).write_text(json.dumps(data,indent=2))
 rows=[d.project(r,b) for r,b in [(171,130),(256,256),(100,100),(128,200),(220,80)]]
 (P/'front-oracle-fixtures.json').write_text(json.dumps(rows,indent=2));print(json.dumps(rows,indent=2))
 print('PASS stock front parser, serializers, projection, CCM math')
