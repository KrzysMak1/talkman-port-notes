"""Unmodified original PE vs native ARM, real recorded BG/BHIST.
Exposure/control/cap/mode sequences are explicit isolated software fixtures.
"""
import contextlib,hashlib,json,pathlib,struct,subprocess,sys
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];OLD=R/'work/camera-awb-solver-20261107'
sys.path.insert(0,str(OLD));from awb_solver_oracle import AWB
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-wb-presets-20261107'
def run(*args):return subprocess.run(A+list(args),capture_output=True,text=True,check=True,timeout=45).stdout
run('shell','mkdir -p '+remote);run('push',str(P/'test_original_awb'),remote+'/test-original-awb');run('shell','chmod 0755 '+remote+'/test-original-awb')
rows=[]
for front in [0,1]:
 name='front'if front else'rear'
 # All prior 80 AUTO requests must remain bit-identical to protocol1.
 oldreq=(OLD/'private'/('awb-'+name+'-requests.bin')).read_bytes();oldnative=(OLD/'private'/('awb-'+name+'-native.bin')).read_bytes();new=bytearray(oldreq)
 for off in range(0,len(new),128596):struct.pack_into('<I',new,off+4,2)
 baseline=P/'private'/('auto-'+name+'-requests.bin');baseline.write_bytes(new);run('push',str(baseline),remote+'/'+baseline.name)
 log=run('shell',remote+'/test-original-awb '+str(front)+' '+remote+'/'+baseline.name+' '+remote+'/auto-'+name+'.bin');(P/('native-auto-'+name+'.log')).write_text(log)
 auto=P/'private'/('auto-'+name+'-native.bin');run('pull',remote+'/auto-'+name+'.bin',str(auto));assert auto.read_bytes()==oldnative
 with(P/('oracle-construction-'+name+'.log')).open('w')as log,contextlib.redirect_stdout(log):d=AWB(front)
 data=b'';expected=b'';samples=[]
 files=sorted((OLD/'private'/('completed-'+name+'-late')).glob('*-bg.bin'))
 for file in files:
  bg=file.read_bytes();hist=file.with_name(file.name.replace('-bg','-hist')).read_bytes();frame=int(file.stem.split('-')[1])
  for mode,kelvin in [(m,0)for m in [0,1,2,3,4,5,0]for repeat in range(8)]:
   seq=len(samples)+1;control=1;cap=256;exposure,analog,digital=33333,256,256
   data+=struct.pack('<12I',0x31425757,2,seq,frame,exposure,analog,digital,control,cap,mode,kelvin,0)+bg[:124452]+hist
   d.d.w32(d.settings+0xac,mode)
   if mode==6:d.d.w32(d.settings+0xb0,kelvin)
   result=d.frame(bg,hist,control=control,cap=cap,exposure_us=exposure,analog=analog,digital=digital)
   expected+=struct.pack('<4I',0x31425757,seq,frame,0)+bytes.fromhex(result['raw'])+struct.pack('<I',result['grid_fnv'])
   samples.append(dict(source=file.name,mode=mode,kelvin=kelvin,**{k:v for k,v in result.items()if k not in ['raw','traces']}))
 inp=P/'private'/('awb-'+name+'-requests.bin');out=P/'private'/('awb-'+name+'-native.bin');inp.write_bytes(data);(P/'private'/('awb-'+name+'-expected.bin')).write_bytes(expected)
 run('push',str(inp),remote+'/'+inp.name)
 log=run('shell',remote+'/test-original-awb '+str(front)+' '+remote+'/'+inp.name+' '+remote+'/'+out.name);(P/('native-presets-'+name+'.log')).write_text(log)
 run('pull',remote+'/'+out.name,str(out));got=out.read_bytes()
 if got!=expected:
  mismatch=next((i for i,(a,b)in enumerate(zip(got,expected))if a!=b),None);raise AssertionError((name,len(got),len(expected),mismatch))
 rows.append(dict(sensor=name,status='PASS',unchanged_AUTO_cases=len(oldnative)//132,cases=len(samples),compared_bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest(),samples=samples));print('PASS original preset AWB',name,len(samples),'frames; AUTO unchanged',len(oldnative)//132,flush=True)
(P/'original-WB-native-vs-Windows.json').write_text(json.dumps(dict(status='PASS',sensors=rows,hardware_access=False,production_installed=False,scope='Original mode0..5 math, owner NVM and DCC, full112-byte outputs and normalized-grid hash, sequential transitions. Live mapping excludes candle and explicit Kelvin until caller-control ABI is bound. No optical equality claim.'),indent=2)+'\n')
