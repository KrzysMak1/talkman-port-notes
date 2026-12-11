import pathlib,struct,json,contextlib
from controller_aec_oracle import AEC
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];rows=[]
for front in [0,1]:
 for isp_cap in [3.99]:
  with(P/f'controller-AEC-{front}-{isp_cap}-construction.log').open('w')as log,contextlib.redirect_stdout(log):a=AEC(front,isp_gain_cap=isp_cap)
  d=a.d;settings=bytes(d.u.mem_read(a.settings,0x3ac));samples=[]
  for file in sorted((R/'work/camera-original-aec-live-20261107/private/physical-capture').glob(f'aec-physical-camera{front}-*.bin'),key=lambda p:int(p.name.split('-frame')[1].split('-')[0])):
   q=file.read_bytes()[:128596];h=struct.unpack_from('<12I',q);v=a.process(q[48:124500]+bytes(248872-124452),q[124500:],control=h[7],cap=h[8],exposure_us=h[4],analog=h[5],digital=h[6]);b=bytes.fromhex(v['AE_output'])
   fields=dict(time_us=struct.unpack_from('<I',b)[0],analog_q8=struct.unpack_from('<H',b,0x12)[0],digital_q8=struct.unpack_from('<I',b,0x1c)[0],converged=b[0x39],distance=struct.unpack_from('<b',b,0x40)[0],ISO=struct.unpack_from('<I',b,0x44)[0]);samples.append(dict(frame=h[3],fields=fields,result=v))
  rows.append(dict(front=front,isp_cap_explicit_fixture=isp_cap,settings_prefix=list(struct.unpack_from('<32I',settings)),settings_388=d.r32(a.settings+0x388),samples=samples));print(front,isp_cap,'settings',list(struct.unpack_from('<16I',settings)),'scalar',d.r32(a.t+0x4f4),'AE',[r['fields']for r in samples],flush=True)
(P/'controller-original-AEC-exploration.json').write_text(json.dumps(rows,indent=2)+'\n')
