import pathlib,subprocess
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True)
try:
 sh('setprop persist.camera.talkman.windiag 1; setprop persist.camera.talkman.lscdiag 1')
 for camera in [0,1]:
  subprocess.run(['python',str(P/'run_calibration_probe.py'),str(camera),'public-calibration-'+str(camera)],check=True)
  subprocess.run(A+['pull',f'/data/user/0/org.lineageos.lumiacameracheck/cache/current-public-lsc-{camera}.bin',str(P/f'private/public-calibration-{camera}/public-lsc.bin')],check=True,capture_output=True)
finally:sh('setprop persist.camera.talkman.windiag 0; setprop persist.camera.talkman.lscdiag 0')
