"""Owner NVM base-gamma target through every original Windows conversion.

Temporal stabilizer/scene control and live ISP binding are outside this test.
No byte<<4 approximation is used as the expected hardware curve.
"""
from pathlib import Path
import sys,struct,json,hashlib
P=Path(__file__).resolve().parent;R=P.parents[2]
sys.path.insert(0,str(R/'work/camera-lsc-20261105'))
from gamma_oracle import Gamma
GAINS=[(256,256),(512,256),(1024,256),(2048,256),(2048,512),(2048,1024),(2048,2048),(1024,512)]
rows=[]
for front in [False,True]:
 g=Gamma(front);d=g.d
 # Original hardware-target resolver maps actual SoC251 -> enum20 -> type3.
 d.w32(0x609fe4,1);d.w32(0x6164ec,251)
 target=d.alloc(0x5c);assert d.call(0x4201c0,0,target)==0
 assert d.r32(target+0x58)==1 and d.r32(target+0xc)==0x10100003
 output=d.alloc(0xc00);desc=d.alloc(0x100)
 d.u.mem_write(desc,struct.pack('<5I',1,0,0x1040001a,0x1050000e,0xc00));d.w32(desc+0x80,output)
 result=d.alloc(0xc10);context=d.alloc(0xb8);d.w32(context+0x48,result+0x60)
 q=d.alloc(0x30);byte=d.alloc(256);d.u.mem_write(q,struct.pack('<4I',0,256,8,byte))
 tables=d.alloc(0x600);wrapper=d.alloc(8);state=d.alloc(0x5000);d.w32(wrapper+4,state)
 parts=[];tests=[]
 for analog,digital in GAINS:
  target=g.frame(analog,digital);raw=bytes(target['curve_u8']);d.u.mem_write(byte,raw)
  d.call(0x48f41c,0,q,result)
  public=bytes(d.u.mem_read(result+0x27e,512))
  assert struct.unpack('<256H',public)==tuple(v*257 for v in raw)
  assert d.call(0x4810f0,0,desc,0,context)==0
  block=bytes(d.u.mem_read(output,0xc00))
  valid=b''.join(block[off:off+512]for off in [0,0x400,0x800])
  assert struct.unpack('<768H',valid)==tuple(v*257>>4 for v in raw)*3
  d.u.mem_write(tables,valid);d.call(0x52c77c,wrapper,tables)
  packed=b''.join(bytes(d.u.mem_read(state+off,1024))for off in [0x1e18,0x1618,0x1a18])
  parts.append(raw+public+block+packed)
  tests.append(dict(analog_q8=analog,digital_q8=digital,original_gamma=target['gamma'],base_target_sha256=target['curve_sha256'],full_output_sha256=hashlib.sha256(parts[-1]).hexdigest(),differs_from_unproven_byte_shift=any((v*257>>4)!=(v<<4)for v in raw)))
 name='front'if front else'rear';data=b''.join(parts);(P/(name+'-owner-gamma-expected.bin')).write_bytes(data)
 rows.append(dict(sensor=name,cases=tests,bytes=len(data),sha256=hashlib.sha256(data).hexdigest()))
result=dict(status='PASS_ORIGINAL_OWNER_TARGET_CHAIN',sensors=rows,functions=['482848 owner NVM converter','4b699c gain lookup','4b6ac4 base target','48f41c public Gamma16 conversion','4810f0 SoC251 VFE gamma block','52c77c hardware packer'],temporal_stabilizer_bound=False,live_ISP_changed=False)
(P/'owner-gamma-original-oracle.json').write_text(json.dumps(result,indent=2)+'\n')
print('PASS_OWNER_GAMMA_CHAIN 16 actual owner-tuning gain cases; original byte/public16/VFE12/packed output')
