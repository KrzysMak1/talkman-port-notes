"""Compare the typed block against unmodified Windows field-transfer code.
Recorded native AEC values are replayed software data; analog/digital pairs
are explicit software fixtures. The real camera HAL is never involved.
"""
import contextlib,hashlib,json,math,pathlib,struct,subprocess,sys
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/'work/camera-resume-20261104/nvm'))
from owner_color_oracle import Owner
from unicorn.arm_const import UC_ARM_REG_R0,UC_ARM_REG_R5,UC_ARM_REG_R8
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-af-ae-20261107'
def adb(*args):return subprocess.run(A+list(args),capture_output=True,text=True,check=True,timeout=30).stdout
def f32(x):return struct.unpack('<f',struct.pack('<f',x))[0]
cases=[]
for file in sorted((R/'work/camera-autofocus-20261106/private/trace').glob('*type-17.bin')):
 data=file.read_bytes();settled=struct.unpack_from('<I',data,8)[0];seconds=struct.unpack_from('<f',data,36)[0];gain=struct.unpack_from('<f',data,28)[0]
 target=int(f32(f32(gain*256)+.5));analog=min(target,2048);digital=256
 # Quantized component pairs retain an explicit calculator-request fixture.
 cases.append(dict(source=file.name,settled=settled,seconds=seconds,gain=gain,analog=analog,digital=digital,time=1000000,now=1000010))
 for a,d in [(256,target),(2048,1024)]:cases.append(dict(source=file.name,settled=settled,seconds=seconds,gain=gain,analog=a,digital=d,time=1000000,now=1000010))
for label,changes in [('stale',dict(now=1200001)),('future',dict(now=999999)),('zero-time',dict(time=0)),('bad-settled',dict(settled=2)),('zero-exp',dict(seconds=0)),('negative-exp',dict(seconds=-1)),('infinite-exp',dict(seconds=math.inf)),('nan-gain',dict(gain=math.nan)),('outside-gain',dict(gain=257)),('too-long',dict(seconds=33)),('invalid-analog',dict(analog=2049)),('invalid-digital',dict(digital=65536)),('mismatched-request',dict(requested=512)),('stale-gain',dict(gain_time=1)),('future-gain',dict(gain_time=1000011)),('missing-gain',dict(gain_time=0)),('bad-gain-version',dict(version=2)),('missing-lines',dict(lines=0)),('quantized-gain',dict(gain=f32(9.96094),analog=2048,digital=318))]:
 q=dict(source='software:'+label,settled=1,seconds=f32(.033333),gain=32.,analog=2048,digital=1024,time=1000000,now=1000010);q.update(changes);cases.append(q)
for q in cases:
 q.setdefault('requested',int(f32(f32(q['gain']*256)+.5))if math.isfinite(q['gain'])else 0)
 for k,v in dict(lines=3319,version=1,gain_time=1000000).items():q.setdefault(k,v)
raw=b''.join(struct.pack('<IffIIIIIQQQ',q['settled'],q['seconds'],q['gain'],q['analog'],q['digital'],q['requested'],q['lines'],q['version'],q['time'],q['now'],q['gain_time'])for q in cases)
inp=P/'private/ae-input-fixtures.bin';inp.write_bytes(raw);out=P/'private/ae-packed-native.bin'
adb('shell','mkdir -p '+remote)
for source,name in [(P/'test_ae_pack','test-ae-pack'),(inp,inp.name)]:adb('push',str(source),remote+'/'+name)
adb('shell','chmod 0755 '+remote+'/test-ae-pack')
log=adb('shell',remote+'/test-ae-pack '+remote+'/'+inp.name+' '+remote+'/'+out.name);(P/'ae-pack-native.log').write_text(log)
adb('pull',remote+'/'+out.name,str(out));native=out.read_bytes();assert len(native)==len(cases)*28
with(P/'private/oracle-load.log').open('w')as log,contextlib.redirect_stdout(log):d=Owner();d.load()
results=d.alloc(0x1b00);engine=d.alloc(32);awb=d.alloc(0x100)
d.w32(engine+0x14,results)
rows=[];blocks=[]
for i,q in enumerate(cases):
 valid=q['settled']<=1 and q['time']>0 and math.isfinite(q['seconds'])and 0<q['seconds']<=32 and math.isfinite(q['gain'])and 1<=q['gain']<=256 and .5<=q['seconds']*1000000<=32000000
 status=0 if valid else 1;mask=0;exp=analog=conv=0
 if valid and q['time']<=q['now']<=q['time']+200000:
  mask=3;exp=int(q['seconds']*1000000+.5);conv=q['settled']
  if q['version']==1 and q['lines'] and q['gain_time'] and q['gain_time']<=q['now']<=q['gain_time']+200000 and 256<=q['analog']<=2048 and 256<=q['digital']<=65535 and q['requested']==int(f32(f32(q['gain']*256)+.5)):mask|=4;analog=q['analog']
 # Original CResults constructor plus original AWB-to-lux setter, then
 # original4526a8..4526e6 typed transfer. No C reimplementation is the oracle.
 d.call(0x48ea2c,results);d.u.mem_write(awb,b'\0'*0x100);d.u.mem_write(awb+0x48,struct.pack('<f',300.0));d.call(0x48efa4,results,awb)
 d.w32(results+0x14,exp);d.u.mem_write(results+0x1c,struct.pack('<H',analog));d.u.mem_write(results+0x42,bytes([conv]));d.u.mem_write(results+0x48,b'\0\0');d.u.mem_write(results+0xb5d,b'\0');d.w32(results+0x34,0)
 d.u.reg_write(UC_ARM_REG_R8,engine);d.u.reg_write(UC_ARM_REG_R0,0)
 d.u.emu_start(0x4526a9,0x4526e6,count=100)
 assert d.u.reg_read(UC_ARM_REG_R5)==results+0x1930
 expected=bytes(d.u.mem_read(results+0x1930,20));got=native[i*28:(i+1)*28]
 got_status,got_mask=struct.unpack_from('<II',got)
 assert bool(got_status)==bool(status)and got_mask==mask and got[8:]==expected,(i,q,got.hex(),expected.hex(),mask)
 rows.append(dict(source=q['source'],mask=mask,exposure_us=exp,analog_q8=analog,converged=conv,rejected=bool(got_status)))
 if mask:blocks.append(expected)
(P/'private/ae-blocks-for-transport.bin').write_bytes(b''.join(blocks))
report=dict(status='PASS',records=len(cases),recorded_native_AEC_messages=117,original_instruction_windows_compared=len(cases),bit_identical_AE_bytes=len(cases)*20,native_sha256=hashlib.sha256(native).hexdigest(),hardware_access=False,components_are_software_fixtures=True,unavailable_original_fields=['Windows AWB-derived lux300 constructor','distance-from-target','auxiliary0e','flash-state'],cases=rows)
(P/'ae-pack-vs-original-Windows.json').write_text(json.dumps(report,indent=2)+'\n');print('PASS',len(cases),'typed AE blocks match original Windows instructions;',len(cases)*20,'bytes.')
