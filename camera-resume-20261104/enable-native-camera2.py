from pathlib import Path
import subprocess,time,json
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
old={k:sh('getprop '+k) for k in ['persist.camera.HAL3.enabled','persist.camera.talkman.wincolor','persist.camera.talkman.windiag']}
(P/'properties-before-native-enable.json').write_text(json.dumps(old,indent=2))
sh('setprop persist.camera.HAL3.enabled 1; setprop persist.camera.talkman.wincolor 1; setprop persist.camera.talkman.windiag 0; stop cameraserver; stop qcamerasvr; start qcamerasvr; start cameraserver')
for _ in range(40):
 state=sh('dumpsys media.camera')
 if 'Allowed user IDs: 0' in state and 'Number of camera devices: 2' in state and ('device@3.3/legacy/0' in state or 'device@3.2/legacy/0' in state):break
 time.sleep(.5)
else:raise RuntimeError('native Camera2 failed to enumerate both real cameras')
(P/'native-camera2-enabled.txt').write_text(state);print('PASS both real cameras exposed globally through native Camera2')
