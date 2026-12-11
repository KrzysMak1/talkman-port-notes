"""Verify original math outputs reach actual public Camera2 metadata.
Use bounded temporal correspondence, not a claim of exact applied-frame ID.
"""
import json,pathlib,re,datetime
P=pathlib.Path(__file__).resolve().parent;rows=[]
for camera,label in [(0,'confirmed-presets-rear'),(1,'confirmed-presets-front')]:
 text=(P/'private'/label/f'camera{camera}.log').read_text();assert f'PASS_PUBLIC_CAMERA2_PRESETS camera={camera}'in text
 apps=[];seen={};stage=None
 for line in text.splitlines():
  tm=re.match(r'(\d\d-\d\d \d\d:\d\d:\d\d\.\d+)',line)
  if not tm:continue
  t=datetime.datetime.strptime('2026-'+tm[1],'%Y-%m-%d %H:%M:%S.%f').timestamp()
  m=re.search(r'REQUEST camera=\d stage=(\w+)',line)
  if m:stage=m[1];seen.setdefault(stage,dict(results=0,matches=0,applied=[]))
  m=re.search(r'ORIGINAL_AWB_APPLIED profile=(\d+).*gainsQ8=(\d+)/(\d+)/(\d+).*nativeMode=(\d+) windowsMode=(\d+)',line)
  if m and int(m[1])==camera:
   apps.append((t,tuple(map(int,m.group(2,3,4))),int(m[5]),int(m[6])))
   if stage in seen:seen[stage]['applied'].append(dict(gains=list(map(int,m.group(2,3,4))),nativeMode=int(m[5]),windowsMode=int(m[6])))
  m=re.search(r'RESULT camera=\d stage=(\w+).*gainQ8=(\d+)/(\d+)/(\d+) awbMode=(\d+)',line)
  if m:
   name=m[1];v=tuple(map(int,m.group(2,3,4)));seen[name]['results']+=1
   native={'AUTO':0,'AUTO_AGAIN':0,'INCANDESCENT':2,'FLUORESCENT':3,'DAYLIGHT':5,'CLOUDY':6}[name]
   if any(g==v and n==native and 0<=t-at<=2 for at,g,n,w in apps):seen[name]['matches']+=1
 for name,v in seen.items():
  assert v['results']>=10,(camera,name,v)
  assert v['matches']>=3,(camera,name,v)
  expected={'AUTO':0,'AUTO_AGAIN':0,'INCANDESCENT':3,'FLUORESCENT':4,'DAYLIGHT':1,'CLOUDY':2}[name]
  assert v['applied']and all(a['windowsMode']==expected for a in v['applied']),(camera,name,v)
 rows.append(dict(camera=camera,status='PASS',stages=seen));print('PASS actual Camera2 metadata follows original math',camera,{k:v['matches']for k,v in seen.items()})
(P/'public-preset-delivery.json').write_text(json.dumps(dict(status='PASS',cameras=rows,comparison='Actual public metadata gains match actually applied original results within2seconds. Exact applied frame association not established.',photos_saved=False),indent=2)+'\n')
