import pathlib,sys,contextlib,json,struct,subprocess,hashlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];sys.path.insert(0,str(R/'work/camera-lsc-20261105'));from frame_oracle import FrameLSC;from front_lsc_oracle import FrontLSC
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-original-wb-consumers-20261107';source=json.loads((P/'original-full-WB-color-inputs.json').read_text());rows=[]
def run(*args):return subprocess.run(A+list(args),capture_output=True,text=True,check=True,timeout=40).stdout
run('push',str(P/'test_original_lsc'),remote+'/test_original_lsc');run('shell','chmod 0755 '+remote+'/test_original_lsc')
for front in [0,1]:
 label='front'if front else'rear';oracles=[]
 for meta in [0,1]:
  with(P/f'lsc-{label}-meta{meta}-construction.log').open('w')as log,contextlib.redirect_stdout(log):d=(FrontLSC()if front else FrameLSC()).prepare_frame(2592 if front and meta else 0,1944 if front and meta else 0)
  oracles.append(d)
 cases=[]
 for row in source['rows']:
  if row['sensor']==label and not row['still']:
   for gain in [256,2048,4096 if front else 8192]:
    for meta in [0,1]:cases.append(dict(CCT=row['CCT'],gain=gain,meta=meta,direct=True,source=row['source']))
 for meta in [0,1]:cases.append(dict(CCT=3945 if front else 3695,gain=256,meta=meta,direct=False,source='legacy response fixture'))
 requests=b'';expected=b''
 for seq,row in enumerate(cases,1):
  magic=(0x324f534c if row['meta']else 0x314f534c)if row['direct']else(0x324d534c if row['meta']else 0x3143534c)
  requests+=struct.pack('<5I',magic,seq,row['CCT']if row['direct']else(158 if front else 171),0 if row['direct']else(114 if front else 130),row['gain'])
  result=oracles[row['meta']].frame(row['CCT'],row['gain']);values=[]
  for name in ['R','Gr','B','Gb']:values.extend(result['channels'][name]['values'])
  expected+=struct.pack('<4If884f',magic,seq,0,row['CCT'],result['scale'],*values)
 q=P/f'private/lsc-{label}-requests.bin';q.write_bytes(requests);run('push',str(q),remote+'/'+q.name)
 (P/f'native-lsc-{label}.log').write_text(run('shell',remote+'/test_original_lsc '+str(front)+' '+remote+'/'+q.name+' '+remote+'/lsc-'+label+'-output.bin'))
 out=P/f'private/lsc-{label}-native.bin';run('pull',remote+'/lsc-'+label+'-output.bin',str(out));got=out.read_bytes();(P/f'private/lsc-{label}-expected.bin').write_bytes(expected)
 if got!=expected:raise AssertionError((label,len(got),len(expected),[i for i,(a,b)in enumerate(zip(got,expected))if a!=b][:30]))
 rows.append(dict(sensor=label,status='PASS',cases=cases,compared_float32_values=len(cases)*885,compared_bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest()));print('PASS direct original AWB CCT to original LSC',label,len(cases),'full hardware/metadata math results bit-identical',flush=True)
(P/'original-AWB-CCT-LSC-native-vs-Windows.json').write_text(json.dumps(dict(status='PASS',sensors=rows,production=False,hardware_access=False,lux='Original gain fallback retained; no invented physical lux.',calculation='Original4d5420 consumes CCT from original AWB, without re-estimating CCT from quantized inverse gains; original front border/crop metadata and884 mesh floats preserved.'),indent=2)+'\n')
