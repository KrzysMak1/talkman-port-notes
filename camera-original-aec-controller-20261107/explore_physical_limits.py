"""Offline original settings with actual sensor limits, no production inputs.
Unknown geometry/auxiliary capability fields remain explicitly zero fixtures.
"""
import pathlib,sys,struct,json,contextlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/'$PROJECT/archiwum/aparat/camera-aec-solver-20261107'))
from aec_oracle import AEC
rows=[]
for camera in [0,1]:
 with(P/f'limits-construction-{camera}.log').open('w')as log,contextlib.redirect_stdout(log):a=AEC(camera)
 d=a.d;ll,vt,maxlines,ag,dg=(6024,600000000,398407,2048,4057)if not camera else(2750,124800000,65526,4096,256)
 minimum=(ll*1000000+vt-1)//vt;maximum=maxlines*ll*1000000//vt
 # Existing initialized allocations retained; replace the three captured cap
 # arrays, then let unmodified original mode selector derive its AE limits.
 b=struct.pack('<III4HIII',0,minimum,maximum,256,ag,256,dg,0,0,0)
 for off in [0x208,0x228,0x248]:d.u.mem_write(a.settings+off,b[4:])
 before=bytes(d.u.mem_read(a.settings,0x3ac));d.call(0x48cc5c,a.settings,0);after=bytes(d.u.mem_read(a.settings,0x3ac))
 obj=json.loads((R/'work/camera-original-aec-live-20261107/original-physical-AWB-native-vs-Windows.json').read_text())['cameras'][camera]['cases'];samples=[]
 for f in sorted((R/'work/camera-original-aec-live-20261107/private/physical-capture').glob(f'aec-physical-camera{camera}-*.bin'),key=lambda p:int(p.name.split('-frame')[1].split('-')[0])):
  q=f.read_bytes()[:128596];h=struct.unpack_from('<12I',q);bg=q[48:124500]+bytes(248872-124452);hist=q[124500:]
  res=a.process(bg,hist,cap=h[8],control=h[7],exposure_us=h[4],analog=h[5],digital=h[6]);samples.append(dict(frame=h[3],original_AE_output=res['AE_output'],words=res['AE_words'],analysis=res['analysis'],AEC_core_error=res['core_error']))
 rows.append(dict(camera=camera,minimum_us=minimum,maximum_us=maximum,analog_max_q8=ag,digital_max_q8=dg,settings_before=before.hex(),settings_after=after.hex(),samples=samples,unknown_capability_auxiliary_fields='zeros as explicit offline fixtures; not a production limit packet'))
 print(camera,'physical cap',minimum,maximum,ag,dg,'derived',struct.unpack_from('<12I',after,0x88),'AE',[x['words'][:8]for x in samples],flush=True)
(P/'original-physical-limits-exploration.json').write_text(json.dumps(rows,indent=2)+'\n')
