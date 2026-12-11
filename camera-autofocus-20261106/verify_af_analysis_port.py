"""Verify AF+histogram transport against complete original frame calls.

The actuator and contrast surface are software fixtures. The brightness block
comes from a real rear histogram replayed through original Windows analysis.
No real motor command or assertion of optical accuracy is made here.
"""
import hashlib,json,pathlib,struct,sys
P=pathlib.Path(__file__).resolve().parent;sys.path.insert(0,str(P))
from af_oracle import Autofocus

d=Autofocus().prepare_af().prepare_frame()
d.u.mem_write(d.statistics+0x314,b'\0'*5)
measured=(P/'private/rear-original-analysis-v2.bin').read_bytes()
assert len(measured)==196
analysis=d.alloc(196);d.u.mem_write(analysis,measured)
d.u.mem_write(d.control,b'\0'*8)
physical=901;expected=b'';last=None
for n in range(61):
 s=d.statistics;active=n>0;frame=max(0,n-1)
 if active:
  d.u.mem_write(s+0x314,b'\1\0\1\1\1')
  target=struct.unpack_from('<I',last,24)[0]
  if 621<=target<=1481:physical=target
  h,v=struct.unpack_from('<II',last,64)
  regions=h*v;assert 0<regions<=252
  d.u.mem_write(s+0x2a0,bytes([regions]))
  contrast=max(1000,1000000-(physical-1100)**2*4)
  for ch in range(4):
   d.u.mem_write(d.sums[ch],struct.pack('<252I',*([128*1024]*252)))
   d.u.mem_write(d.fv[ch],struct.pack('<252Q',*([contrast]*252)))
  d.u.mem_write(d.control,b'\1'+b'\0'*7)
 d.u.mem_write(s+0x2e4,bytes([active]));d.w32(s+0x2dc,physical);d.u.mem_write(s+0x2e0,b'\0')
 inp=d.call(0x4943e8,s);config=d.call(0x48d610,d.settings)
 d.call(0x48b500,d.af,int(active),inp,0,config,d.ae,d.control,analysis,budget=20000000)
 accepted=int(bool(d.u.mem_read(d.r32(d.af+8)+0x14,1)[0]))
 d.call(0x48b9d8,d.af,config,budget=20000000)
 last=struct.pack('<4I',0x31464157,n,0,frame)+bytes(d.u.mem_read(d.af+0x7c,32))+bytes(d.u.mem_read(d.af+0x9c,24))+bytes(d.u.mem_read(d.af+0xb8,24))+struct.pack('<II',accepted,0)
 assert len(last)==104
 expected+=last
actual=(P/'private/af-analysis-v2-measured-global-histogram.bin').read_bytes()
assert actual==expected,(len(actual),len(expected),next((i for i,(a,b) in enumerate(zip(actual,expected)) if a!=b),None))
report=dict(status='PASS',version=2,original_full_frame_calls=61,bit_identical_reply_bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest(),measured_input='real rear whole-frame Bayer histogram, original Windows analysis; explicit WB fixture',software_inputs=['contrast surface and lens feedback','AE20 constructor defaults','motion unavailable','full viewport, original single autofocus'],hardware_motor_output=False,optical_parity=False,production_installed=False)
(P/'original-AF-analysis-transport-native-vs-Unicorn.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
