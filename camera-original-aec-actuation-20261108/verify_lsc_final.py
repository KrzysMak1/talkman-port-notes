from pathlib import Path
import subprocess,shutil
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(c):return subprocess.check_output(A+['shell',c],text=True,timeout=20).strip()
sh('setprop persist.camera.talkman.lscdiag 1; setprop persist.camera.talkman.windiag 1')
try:
 for camera in [0,1]:
  label=f'final-calibration-diag-{camera}';subprocess.run(['python',str(P/'run_session.py'),label,str(camera),'Camera2CheckActivity','--ez','saveCalibration','true'],check=True)
  d=P/f'private/public-calibration-{camera}';shutil.copy2(P/f'sessions/{label}.log',d/f'camera{camera}.log');subprocess.run(A+['pull',f'/data/user/0/org.lineageos.lumiacameracheck/cache/current-public-lsc-{camera}.bin',str(d/'public-lsc.bin')],check=True,capture_output=True)
 subprocess.run(['python',str(P/'verify_public_metadata.py')],check=True)
finally:sh('setprop persist.camera.talkman.lscdiag 0; setprop persist.camera.talkman.windiag 0; setprop persist.camera.talkman.aecprobe 0')
subprocess.run(['python',str(P/'collect_shadow.py')],check=True)
