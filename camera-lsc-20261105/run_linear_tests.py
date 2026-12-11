import subprocess,json
from pathlib import Path
A=['adb','-s','<SERIAL>'];P=Path(__file__).resolve().parent;base='/data/local/tmp/talkman-stock-lsc-nov05/'
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=15).stdout.strip()
subprocess.run(A+['push',str(P/'test-linear-consumer'),base+'test-linear-consumer'],capture_output=True,check=True);sh('chmod 700 '+base+'test-linear-consumer')
old=sh('getprop persist.camera.talkman.winlinear');rows=[]
try:
 for sensor,gain,option in [(0,256,1),(1,256,1),(0,2048,1),(1,2048,1),(0,4096,1),(1,4096,1),(0,256,0),(1,256,0),(0,256,2),(1,256,2),(0,256,4),(1,256,4)]:
  sh('setprop persist.camera.talkman.winlinear '+('0' if option==0 else '1'))
  r=subprocess.run(A+['shell',base+'test-linear-consumer '+base+'candidate-linear.so '+str(sensor)+' '+str(gain)+' '+str(option)],capture_output=True,text=True,timeout=15)
  row=dict(sensor=sensor,gain=gain,mode=option,exit_code=r.returncode,output=r.stdout+r.stderr);rows.append(row);print(row,flush=True)
  assert r.returncode==0,row
finally:
 sh('setprop persist.camera.talkman.winlinear '+(old or '0'))
 (P/'actual-linearization-consumer-tests.json').write_text(json.dumps(rows,indent=2)+'\n')
