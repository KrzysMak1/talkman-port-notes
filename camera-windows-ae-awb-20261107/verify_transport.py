"""Independent original-PE histogram + complete AF calls vs native IPC.

Only the histograms are recorded hardware measurements. BF, WB and lens in
this test are explicitly SOFTWARE fixtures; this never controls an actuator.
"""
import ast,contextlib,hashlib,json,pathlib,struct,sys
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
sys.path[:0]=[str(R/'work/camera-autofocus-20261106'),str(R/'work/camera-resume-20261104/nvm')]
import af_oracle
from owner_color_oracle import Owner
from lux_oracle import original_lux
namespace=dict(R=R,Owner=Owner,struct=struct)
source=ast.parse((R/'work/camera-autofocus-20261106/verify_original_histogram.py').read_text())
functions=ast.Module(body=[s for s in source.body if isinstance(s,ast.FunctionDef)and s.name in ['f32','oracle','frame']],type_ignores=[])
exec(compile(functions,'independent-original-histogram-oracle','exec'),namespace)
def fnv(data):
 h=2166136261
 for v in data:h=((h^v)*16777619)&0xffffffff
 return h
raw=(P/'private/measured-transport.bin').read_bytes();stride=20592+112;assert len(raw)==61*stride
destination=P/'private/oracle';destination.mkdir(exist_ok=True);af_oracle.P=destination
with (destination/'construction.log').open('w')as log,contextlib.redirect_stdout(log):
 d=af_oracle.Autofocus().prepare_af().prepare_frame();hist=namespace['oracle'](0)
analysis_address=d.alloc(196);expected=b'';actual=b'';metrics=[]
for n in range(61):
 q=raw[n*stride:n*stride+20592];reply=raw[n*stride+20592:(n+1)*stride]
 magic,version,command,sequence,frame,physical,busy,pixels=struct.unpack_from('<8I',q)
 assert version==4 and command==(1 if n==0 else 2)
 flags=struct.unpack_from('<I',q,40)[0];s=d.statistics;active=command==2
 d.u.mem_write(s+0x2e4,bytes([active]));d.w32(s+0x2dc,physical);d.u.mem_write(s+0x2e0,bytes([busy]));d.w32(s+0x29c,pixels)
 d.u.mem_write(s+0x314,b'\1\0\1\1\1' if active else b'\0'*5)
 d.u.mem_write(d.control,b'\1'+b'\0'*7 if active else b'\0'*8)
 checksum=0;lux_valid=lux_level=0;analysis=d.aec+0x194;d.u.mem_write(d.ae,q[128:148])
 if active:
  h,v=struct.unpack_from('<II',q,344+4);d.u.mem_write(s+0x2a0,bytes([h*v]))
  for c,qc in enumerate([0,2,3,1]):
   d.u.mem_write(d.sums[c],q[344+16+qc*1008:344+16+(qc+1)*1008])
   d.u.mem_write(d.fv[c],q[344+4048+qc*2016:344+4048+(qc+1)*2016])
  assert flags==100
  red,blue=struct.unpack_from('<II',q,16488)
  result,metric=namespace['frame'](hist,q[16496:20592],red,blue)
  analysis_data=result[4:200];checksum=fnv(analysis_data);d.u.mem_write(analysis_address,analysis_data);analysis=analysis_address
  exposure=struct.unpack_from('<I',q,52)[0]
  lux_value,lux_level=original_lux(hist,[result[200+c*1024:200+(c+1)*1024]for c in range(3)],exposure,190)
  lux_valid=1;d.w32(d.ae,lux_level)
  metrics.append(dict(frame=frame,analysis_fnv=f'{checksum:08x}',lux=lux_value,lux_level=lux_level,**metric))
 inp=d.call(0x4943e8,s);config=d.call(0x48d610,d.settings)
 d.call(0x48b500,d.af,int(active),inp,0,config,d.ae,d.control,analysis,budget=20000000)
 accepted=int(bool(d.u.mem_read(d.r32(d.af+8)+0x14,1)[0]));d.call(0x48b9d8,d.af,config,budget=20000000)
 reference=struct.pack('<4I',magic,sequence,0,frame)+bytes(d.u.mem_read(d.af+0x7c,32))+bytes(d.u.mem_read(d.af+0x9c,24))+bytes(d.u.mem_read(d.af+0xb8,24))+struct.pack('<4I',accepted,checksum,lux_valid,lux_level)
 assert reference==reply,(n,next((i for i,(a,b)in enumerate(zip(reference,reply))if a!=b),None))
 expected+=reference;actual+=reply
report=dict(status='PASS',original_AF_frames=61,original_histogram_frames=60,bit_identical_reply_bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest(),independently_checked_histogram_mean_and_percentiles=True,hardware_access=False,software_fixture=['BF contrast surface','lens feedback','WB 171/130','analog/digital gain components'],histograms='16 measured real ISP44 frames, replayed',optical_parity=False,metrics=metrics)
(P/'original-PE-with-lux-vs-native-v4.json').write_text(json.dumps(report,indent=2)+'\n')
print('PASS independent original PE:61 complete AF frames,60 histogram/lux analyses,6832 bit-identical reply bytes.')
