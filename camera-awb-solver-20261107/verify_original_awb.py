"""Full original AUTO solver: native ARM vs independent original PE.
Real same-frame BG/BHIST recordings; exposure/cap/control SOFTWARE fixtures.
"""
import contextlib,hashlib,json,pathlib,struct,subprocess,time
from awb_solver_oracle import AWB
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-awb-solver-20261107'
def run(*args):return subprocess.run(A+list(args),capture_output=True,text=True,check=True,timeout=45).stdout
run('shell','mkdir -p '+remote);run('push',str(P/'test_original_awb'),remote+'/test-original-awb');run('shell','chmod 0755 '+remote+'/test-original-awb')
rows=[]
for front in [0,1]:
 name='front'if front else'rear'
 with(P/('oracle-construction-'+name+'.log')).open('w')as log,contextlib.redirect_stdout(log):d=AWB(front)
 data=b'';expected=b'';samples=[]
 for file in sorted((P/'private'/('completed-'+name+'-late')).glob('*-bg.bin')):
  bg=file.read_bytes();hist=file.with_name(file.name.replace('-bg','-hist')).read_bytes();frame=int(file.stem.split('-')[1])
  for control in [1,0]:
   for cap in [256,1024]:
    for exposure,analog,digital in [(33333,256,256),(66667,2048,320)]+([(40000,4096,256)]if front else[]):
     seq=len(samples)+1
     data+=struct.pack('<12I',0x31425757,1,seq,frame,exposure,analog,digital,control,cap,0,0,0)+bg[:124452]+hist
     result=d.frame(bg,hist,control=control,cap=cap,exposure_us=exposure,analog=analog,digital=digital)
     expected+=struct.pack('<4I',0x31425757,seq,frame,0)+bytes.fromhex(result['raw'])+struct.pack('<I',result['grid_fnv'])
     samples.append(dict(source=file.name,**{k:v for k,v in result.items()if k not in ['raw','traces']}))
 inp=P/'private'/('awb-'+name+'-requests.bin');out=P/'private'/('awb-'+name+'-native.bin');inp.write_bytes(data)
 run('push',str(inp),remote+'/'+inp.name)
 log=run('shell',remote+'/test-original-awb '+str(front)+' '+remote+'/'+inp.name+' '+remote+'/'+out.name);(P/('native-awb-'+name+'.log')).write_text(log)
 run('pull',remote+'/'+out.name,str(out));got=out.read_bytes()
 if got!=expected:
  mismatch=next((i for i,(a,b)in enumerate(zip(got,expected))if a!=b),None)
  (P/'private'/('awb-'+name+'-expected.bin')).write_bytes(expected)
  raise AssertionError((name,len(got),len(expected),mismatch,got[(mismatch//132)*132:(mismatch//132)*132+16].hex()))
 rows.append(dict(sensor=name,status='PASS',real_same_frame_BG_BHIST_pairs=4,cases=len(samples),compared_bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest(),samples=samples));print('PASS original full AUTO AWB',name,len(samples),'frames;',len(expected),'bit-identical bytes.',flush=True)
(P/'original-AWB-native-vs-Windows.json').write_text(json.dumps(dict(status='PASS',sensors=rows,hardware_access=False,production_installed=False,scope='Original complete AUTO chromatic solver, regional normalization, temporal state, gains/CCT/lux/curve weights. Real recordings combined with explicit exposure/control/cap fixtures; no optical quality claim.'),indent=2)+'\n')
