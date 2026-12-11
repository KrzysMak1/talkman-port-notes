from pathlib import Path
import subprocess,json,sys,time
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];mode=sys.argv[1]
assert mode in ['identify','page0','pages']
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=30).stdout.strip()
assert sh('cat /sys/class/video4linux/v4l-subdev16/name')=='ducati'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
boot=sh('cat /proc/sys/kernel/random/boot_id');exe='/data/local/tmp/talkman-stock-lsc-nov05/read-front-nvm'
subprocess.run(A+['push',str(P/'read-front-nvm'),exe],check=True,capture_output=True)
sh('chmod 700 '+exe+'; am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; stop cameraserver; stop qcamerasvr')
try:
 proc=subprocess.run(A+['shell',exe+' '+mode],capture_output=True,text=True,timeout=15)
 data=dict(mode=mode,exit_code=proc.returncode,output=proc.stdout,stderr=proc.stderr,boot_unchanged=sh('cat /proc/sys/kernel/random/boot_id')==boot)
 (P/'private'/('front-nvm-'+mode+'.json')).write_text(json.dumps(data,indent=2)+'\n')
 print(json.dumps({k:v for k,v in data.items() if k!='output'},indent=2));print('\n'.join(l for l in proc.stdout.splitlines() if not l.startswith('FRONT_NVM_')))
finally:
 sh('start qcamerasvr; start cameraserver')
