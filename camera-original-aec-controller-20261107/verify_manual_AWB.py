"""Replay genuine manual-mode requests in isolated native and original PE math.
These independently replayed histories are not an exact sensor-frame ACK.
"""
import pathlib,sys,struct,json,subprocess,contextlib,hashlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
sys.path[:0]=[str(R/'work/camera-awb-solver-20261107'),str(R/'work/windows-rear-camera-20261030/pythonlib')]
from awb_solver_oracle import AWB
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-original-aec-controller-20261107/private-test'
def run(*args):return subprocess.run(A+list(args),capture_output=True,text=True,check=True,timeout=40).stdout
source=R/'work/camera-wb-presets-20261107/test_original_awb';run('push',str(source),remote+'/test_original_awb');run('shell','chmod 0755 '+remote+'/test_original_awb')
capture=json.loads((P/'actual-original-manual-AWB.json').read_text());assert capture['status']=='PASS'
rows=[]
for item in capture['cameras']:
 camera=item['camera']
 with (P/f'manual-WB-oracle-{camera}.log').open('w') as stream,contextlib.redirect_stdout(stream):oracle=AWB(camera)
 requests=b'';expected=b'';cases=[]
 for entry in item['genuine_manual_requests']:
  file=P/'private/manual-AWB'/entry['file'];raw=file.read_bytes();assert len(raw) in [128684,128732]
  q=raw[:128596];magic,version,seq,frame,exposure,ag,dg,control,cap,mode,kelvin,reserved=struct.unpack_from('<12I',q)
  assert mode==0 and not kelvin and not reserved
  bg=q[48:124500]+bytes(248872-124452);hist=q[124500:128596]
  result=oracle.frame(bg,hist,control=control,cap=cap,exposure_us=exposure,analog=ag,digital=dg)
  expected+=struct.pack('<4I',magic,seq,frame,0)+bytes.fromhex(result['raw'])+struct.pack('<I',result['grid_fnv']);requests+=q
  cases.append(dict(file=file.name,exposure_us=exposure,analog_q8=ag,digital_q8=dg,original_AWB=result,exact_applied_frame=False))
 source=P/f'private/manual-{camera}-requests.bin';source.write_bytes(requests);run('push',str(source),remote+'/'+source.name)
 log=run('shell',remote+'/test_original_awb '+str(camera)+' '+remote+'/'+source.name+' '+remote+f'/manual-{camera}-WB.bin');(P/f'manual-WB-native-{camera}.log').write_text(log)
 out=P/f'private/manual-{camera}-WB.bin';run('pull',remote+f'/manual-{camera}-WB.bin',str(out));assert out.read_bytes()==expected
 (P/f'private/manual-{camera}-WB-expected.bin').write_bytes(expected)
 rows.append(dict(status='PASS',camera=camera,cases=cases,bit_identical_original_bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest()));print('PASS manual original AWB',camera,len(cases),'real requests; native ARM == original Windows PE',flush=True)
(P/'original-manual-AWB-native-vs-Windows.json').write_text(json.dumps(dict(status='PASS',cameras=rows,production_inputs=True,isolated_replay=True,full_camera_parity=False),indent=2)+'\n')
