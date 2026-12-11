"""Run the actual original temporal gamma adapter; fixture inputs, no live claim."""
from pathlib import Path
import sys,struct,json,hashlib
P=Path(__file__).resolve().parent;R=P.parents[2]
sys.path.insert(0,str(R/'work/camera-lsc-20261105'))
from gamma_oracle import Gamma
# Each run has a fresh adapter. Controls are explicit test fixtures, not an
# assertion that an Android preview bit equals original gamma control.
GAINS=[(256,256)]*3+[(2048,256)]*5+[(2048,1024)]*5+[(512,256)]*5
CASES=[(ag,dg,flag,control,ev)for flag in [0,1]for control in [0,255]for ev in [0.,1.,-1.]for ag,dg in GAINS]
rows=[]
for front in [False,True]:
 g=Gamma(front);d=g.d;inp=d.alloc(12);settings=d.alloc(0x3ac);d.call(0x48c71c,settings)
 out=d.alloc(0x30);raw=d.alloc(256);desc=d.alloc(0x100);vfe=d.alloc(0xc00);result=d.alloc(0xc10);ctx=d.alloc(0xb8)
 d.u.mem_write(out+0x10,struct.pack('<4I',0,256,8,raw));d.w32(ctx+0x48,result+0x60)
 d.u.mem_write(desc,struct.pack('<5I',1,0,0x1040001a,0x1050000e,0xc00));d.w32(desc+0x80,vfe)
 controlp=d.alloc(4);parts=[];tests=[]
 for start in range(0,len(CASES),len(GAINS)):
  adapter=d.call(0x48bab8,g.tuning);assert adapter
  for idx,(ag,dg,flag,control,ev)in enumerate(CASES[start:start+len(GAINS)]):
   d.u.mem_write(inp,struct.pack('<3I',flag,ag,dg));d.u.mem_write(settings+0x150,struct.pack('<f',ev));d.w32(controlp,control)
   d.call(0x48bba8,adapter,inp,settings+0x140,out,controlp)
   byte=bytes(d.u.mem_read(raw,256));d.call(0x48f41c,0,out+0x10,result)
   assert d.call(0x4810f0,0,desc,0,ctx)==0
   block=bytes(d.u.mem_read(vfe,0xc00));valid=b''.join(block[x:x+512]for x in [0,0x400,0x800])
   parts.append(byte+valid)
   tests.append(dict(sequence=start//len(GAINS),frame=idx,flag=flag,control=control,ev=ev,ag=ag,dg=dg,sha256=hashlib.sha256(parts[-1]).hexdigest()))
  d.call(0x48bb54,adapter,0)
 data=b''.join(parts);name='front'if front else'rear';(P/(name+'-temporal-gamma-expected.bin')).write_bytes(data)
 rows.append(dict(sensor=name,cases=len(tests),bytes=len(data),sha256=hashlib.sha256(data).hexdigest(),frames=tests))
(P/'temporal-gamma-original-oracle.json').write_text(json.dumps(dict(status='PASS_ORIGINAL_ADAPTER',sensors=rows,cases_per_sensor=len(CASES),live_inputs_bound=False),indent=2)+'\n')
print('PASS_ORIGINAL_TEMPORAL_GAMMA',len(CASES)*2,'frames,12 fresh sequences/sensor')
