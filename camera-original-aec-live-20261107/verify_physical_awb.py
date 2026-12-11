"""Compare genuine recorded physical-time AWB requests against original PE.
No synthetic inputs are delivered to any production camera endpoint.
"""
import pathlib,sys,struct,json,subprocess,contextlib,hashlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
sys.path[:0]=[str(R/'work/camera-awb-solver-20261107'),str(R/'work/windows-rear-camera-20261030/pythonlib')]
from awb_solver_oracle import AWB
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-original-aec-live-20261107'
def run(*args):return subprocess.run(A+list(args),capture_output=True,text=True,check=True,timeout=40).stdout
run('push',str(R/'work/camera-wb-presets-20261107/test_original_awb'),remote+'/test_original_awb');run('shell','chmod 0755 '+remote+'/test_original_awb')
rows=[]
for camera in [0,1]:
 with(P/f'physical-WB-oracle-{camera}.log').open('w')as stream,contextlib.redirect_stdout(stream):oracle=AWB(camera)
 files=sorted((P/'private/physical-capture').glob(f'aec-physical-camera{camera}-*.bin'),key=lambda p:int(p.name.split('-frame')[1].split('-')[0]));assert len(files)==4
 requests=b'';expected=b'';cases=[]
 for file in files:
  raw=file.read_bytes();assert len(raw)==128636
  q=raw[:128596];magic,version,seq,frame,exposure,ag,dg,control,cap,mode,kelvin,reserved=struct.unpack_from('<12I',q)
  tv,profile,tframe,lines,ll,vt,fl,tr,stamp=struct.unpack_from('<8IQ',raw,128596)
  assert tv==1 and profile==camera and tframe>0 and not tr and stamp>0 and mode==0 and not kelvin and not reserved
  assert exposure==(lines*ll*1000000+vt//2)//vt
  bg=q[48:124500]+bytes(248872-124452);hist=q[124500:128596]
  result=oracle.frame(bg,hist,control=control,cap=cap,exposure_us=exposure,analog=ag,digital=dg)
  expected+=struct.pack('<4I',magic,seq,frame,0)+bytes.fromhex(result['raw'])+struct.pack('<I',result['grid_fnv']);requests+=q
  cases.append(dict(frame=frame,exposure_us=exposure,lines=lines,line_length=ll,vt_clock=vt,frame_length=fl,analog_q8=ag,digital_q8=dg,original_AWB=result,exact_applied_frame=False))
 source=P/f'private/physical-{camera}-requests.bin';source.write_bytes(requests);run('push',str(source),remote+'/'+source.name)
 log=run('shell',remote+'/test_original_awb '+str(camera)+' '+remote+'/'+source.name+' '+remote+f'/physical-{camera}-WB.bin');(P/f'physical-WB-native-{camera}.log').write_text(log)
 out=P/f'private/physical-{camera}-WB.bin';run('pull',remote+f'/physical-{camera}-WB.bin',str(out));assert out.read_bytes()==expected
 (P/f'private/physical-{camera}-WB-expected.bin').write_bytes(expected)
 rows.append(dict(status='PASS',camera=camera,cases=cases,bit_identical_original_bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest()));print('PASS physical-time original AWB',camera,len(files),'real cases; native ARM == original Windows PE',flush=True)
(P/'original-physical-AWB-native-vs-Windows.json').write_text(json.dumps(dict(status='PASS',cameras=rows,production_inputs=True,isolated_replay=True,exposure_source='Actual active native AEC sensor clock/line_length plus matching sensor register PROGRAM lines; not a sensor applied-frame/I2C acknowledgement.',full_camera_parity=False),indent=2)+'\n')
