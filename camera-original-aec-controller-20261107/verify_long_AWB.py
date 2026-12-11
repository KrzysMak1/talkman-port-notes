"""Independent native ARM/original Windows replay of genuine long-frame inputs."""
import pathlib,sys,struct,json,subprocess,contextlib,hashlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
sys.path[:0]=[str(R/'work/camera-awb-solver-20261107'),str(R/'work/windows-rear-camera-20261030/pythonlib')]
from awb_solver_oracle import AWB
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-original-aec-controller-20261107/private-test'
def run(*args):return subprocess.run(A+list(args),capture_output=True,text=True,check=True,timeout=40).stdout
run('push',str(R/'work/camera-wb-presets-20261107/test_original_awb'),remote+'/test_original_awb');run('shell','chmod 0755 '+remote+'/test_original_awb')
capture=json.loads((P/'actual-original-long-AWB.json').read_text());assert capture['status']=='PASS';rows=[]
for item in capture['cases']:
 camera=item['camera'];ns=item['requested_ns'];entries=item['genuine_requests']
 if not entries:continue
 label=f'{camera}-{ns}'
 with(P/f'long-WB-oracle-{label}.log').open('w')as stream,contextlib.redirect_stdout(stream):oracle=AWB(camera)
 expected=b'';requests=b'';cases=[]
 for entry in entries:
  raw=(P/'private/long-AWB'/entry['file']).read_bytes();assert len(raw)==128732;q=raw[:128596]
  magic,version,seq,frame,exposure,ag,dg,control,cap,mode,kelvin,reserved=struct.unpack_from('<12I',q);assert mode==0 and not kelvin and not reserved
  result=oracle.frame(q[48:124500]+bytes(248872-124452),q[124500:128596],control=control,cap=cap,exposure_us=exposure,analog=ag,digital=dg)
  expected+=struct.pack('<4I',magic,seq,frame,0)+bytes.fromhex(result['raw'])+struct.pack('<I',result['grid_fnv']);requests+=q
  cases.append(dict(file=entry['file'],exposure_us=exposure,coarse=entry['coarse_lines'],shift=entry['shift'],original_AWB=result,sensor_applied_frame=False))
 source=P/f'private/long-{label}-requests.bin';source.write_bytes(requests);run('push',str(source),remote+'/'+source.name)
 log=run('shell',remote+'/test_original_awb '+str(camera)+' '+remote+'/'+source.name+' '+remote+f'/long-{label}-WB.bin');(P/f'long-WB-native-{label}.log').write_text(log)
 out=P/f'private/long-{label}-WB.bin';run('pull',remote+f'/long-{label}-WB.bin',str(out));assert out.read_bytes()==expected
 (P/f'private/long-{label}-WB-expected.bin').write_bytes(expected)
 rows.append(dict(status='PASS',camera=camera,requested_ns=ns,cases=cases,bit_identical_original_bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest()));print('PASS original long-frame AWB',camera,ns,len(cases),'real requests; native ARM == original Windows PE',flush=True)
assert len(rows)==5
(P/'original-long-AWB-native-vs-Windows.json').write_text(json.dumps(dict(status='PASS',cases=rows,production_inputs=True,isolated_replay=True,full_camera_parity=False),indent=2)+'\n')
