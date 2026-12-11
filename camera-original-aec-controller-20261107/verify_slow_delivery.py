"""Actual slow-frame delivery and public gain readback, not frame/I2C proof."""
import pathlib,json,re,datetime
P=pathlib.Path(__file__).resolve().parent;report=json.loads((P/'actual-original-long-AWB.json').read_text());rows=[]
def stamp(line):return datetime.datetime.strptime('2026-'+line[:18],'%Y-%m-%d %H:%M:%S.%f').timestamp()
for case in report['cases']:
 camera=case['camera'];ns=case['requested_ns'];text=(P/f'private/long-AWB/camera{camera}-{ns}-ns.log').read_text();solvers={};delays=[];gains=[];public=[]
 for line in text.splitlines():
  m=re.search(r'ORIGINAL_AWB_SOLVER profile='+str(camera)+r'.* frame=(\d+)',line)
  if m:solvers[int(m[1])]=stamp(line)
  m=re.search(r'ORIGINAL_AWB_APPLIED profile='+str(camera)+r' source_frame=(\d+).*gainsQ8=(\d+)/(\d+)/(\d+)',line)
  if m:
   gains.append(tuple(int(v)/256 for v in m.group(2,3,4)))
   if int(m[1]) in solvers:delays.append(stamp(line)-solvers[int(m[1])])
  m=re.search(r'wbGains=RggbChannelVector\{R:([\d.,]+), G_even:([\d.,]+), G_odd:([\d.,]+), B:([\d.,]+)\}',line)
  if m:public.append(tuple(float(v.replace(',','.'))for v in m.group(1,2,4)))
 assert gains and any(max(abs(a-b)for a,b in zip(g,p))<.000002 for g in gains for p in public),(camera,ns,'public original gains not observed')
 if ns>=500000000:
  assert any(d>.25 for d in delays),(camera,ns,'slow delivery not observed',delays)
  assert re.search(r'LSC_CCT_SOURCE sensor='+str(camera)+r' originalAWB=1',text),(camera,ns,'original LSC source absent')
 rows.append(dict(camera=camera,requested_ns=ns,status='PASS',public_gains_match_actually_forwarded_original_Q8=True,original_WB_reaches_LSC=bool(re.search(r'LSC_CCT_SOURCE sensor='+str(camera)+r' originalAWB=1',text)),solver_to_forward_delays_ms=[round(v*1000,1)for v in delays],sensor_applied_frame=False))
(P/'slow-frame-public-delivery.json').write_text(json.dumps(dict(status='PASS',cases=rows,full_camera_parity=False),indent=2)+'\n');print('PASS slow-frame original WB delivery and public RGB gains in all6 actual cases; no applied-frame/I2C claim')
