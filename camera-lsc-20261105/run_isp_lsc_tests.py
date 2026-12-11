from pathlib import Path
import subprocess,json,shlex
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];d='/data/local/tmp/talkman-stock-lsc-nov05'
def sh(cmd):return subprocess.run(A+['shell',cmd],capture_output=True,text=True,check=True,timeout=30).stdout.strip()
for source,name in [(P/'test-isp-lsc','test-isp-lsc'),(P/'libtalkman_windows_lsc.so','libtalkman_windows_lsc.so'),
                    (P/'original/libmmcamera_isp_mesh_rolloff44.so','original-rolloff.so'),
                    (P/'libmmcamera_isp_mesh_rolloff44.so','candidate-rolloff.so')]:
 subprocess.run(A+['push',str(source),d+'/'+name],capture_output=True,check=True,timeout=30)
sh('chmod 700 '+d+'/test-isp-lsc')
keys=['persist.camera.talkman.windowsgeometry','persist.camera.talkman.winlsc','persist.camera.talkman.winfrontlsc']
old={k:sh('getprop '+k) for k in keys};rows=[];boot=sh('cat /proc/sys/kernel/random/boot_id')
try:
 for k in keys:sh('setprop '+k+' 0')
 cases=[('original',d+'/original-rolloff.so',0,0),
        ('candidate-disabled',d+'/candidate-rolloff.so',0,0),
        ('candidate-enabled',d+'/candidate-rolloff.so',1,0),
        ('candidate-flash',d+'/candidate-rolloff.so',1,1),
        ('candidate-unsupported-crop',d+'/candidate-rolloff.so',1,2),
        ('candidate16by9',d+'/candidate-rolloff.so',1,3),
        ('candidate-missing-WB-keeps-measured',d+'/candidate-rolloff.so',1,4),
        ('candidate16-sensor-lifecycles',d+'/candidate-rolloff.so',1,5),
        ('front-full',d+'/candidate-rolloff.so',1,6),
        ('front16by9',d+'/candidate-rolloff.so',1,7),
        ('front-binned',d+'/candidate-rolloff.so',1,8),
        ('front-binned16by9',d+'/candidate-rolloff.so',1,9)]
 for label,plugin,enabled,special in cases:
  for k in keys:sh('setprop '+k+' '+str(enabled))
  proc=subprocess.run(A+['shell','LD_LIBRARY_PATH='+d+':/vendor/lib:/system/lib '+shlex.join([d+'/test-isp-lsc',plugin,str(enabled),str(special)])],
                      capture_output=True,text=True,timeout=30)
  row=dict(label=label,exit_code=proc.returncode,output=proc.stdout+proc.stderr);rows.append(row)
  print(row,flush=True)
  assert proc.returncode==0,label
 assert sh('cat /proc/sys/kernel/random/boot_id')==boot
finally:
 for k,value in old.items():sh('setprop '+k+' '+shlex.quote(value))
 (P/'actual-ISP44-consumer-tests.json').write_text(json.dumps(rows,indent=2)+'\n')
