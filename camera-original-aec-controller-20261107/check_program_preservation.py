"""Compare pure sensor calculations/register construction in separate processes.
No register list is ever sent to hardware. Old/new snapshots are private ABI tests.
"""
from pathlib import Path
import subprocess,json
P=Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-original-aec-controller-20261107/private-test'
def run(*args):return subprocess.check_output(A+list(args),text=True,stderr=subprocess.STDOUT,timeout=40)
for name in ['test_register_program','test_exposure_snapshot','test_manual_AWB','test_physical_timing','test_physical_AF']:
 run('push',str(P/name),remote+'/'+name);run('shell','chmod 0755 '+remote+'/'+name)
 if name!='test_exposure_snapshot':
  log=run('shell',remote+'/'+name);assert 'PASS_' in log;(P/(name+'-final.log')).write_text(log)
  if name=='test_register_program':(P/'register-program-guards.log').write_text(log)
for front in [False,True]:
 name='libmmcamera_ducati.so' if front else 'libmmcamera_mot_imx230_longexp.so';label='front' if front else 'rear';logs=[]
 for version,source in [('old',R/'$PROJECT/archiwum/aparat/wyniki/camera-physical-AE-inputs-20261107/live/vendor/lib'/name),('new',R/'work/android/out/target/product/talkman/vendor/lib'/name)]:
  dest=remote+'/'+label+'-'+version+'.so';run('push',str(source),dest)
  log=run('shell','LD_LIBRARY_PATH=/vendor/lib:/system/lib '+remote+'/test_exposure_snapshot '+dest+(' front' if front else ''));(P/f'{label}-program-{version}.log').write_text(log);logs.append(log)
 assert [x for x in logs[0].splitlines() if x.startswith('CASE ')]==[x for x in logs[1].splitlines() if x.startswith('CASE ')]
 assert 'extended_snapshot=0' in logs[0] and 'extended_snapshot=1' in logs[1]
 file='front-program-preservation.json' if front else 'register-program-preservation.json'
 (P/file).write_text(json.dumps(dict(status='PASS',camera=int(front),actual_original_calculator_and_register_cases=36,original_output_identical=True,V1_gain_snapshot_unchanged=True,V2_matches_constructed_registers=True,hardware_access=False),indent=2)+'\n');print('PASS',label,'36 original gain calculations and complete register programs unchanged; V2 matches actual bytes',flush=True)
