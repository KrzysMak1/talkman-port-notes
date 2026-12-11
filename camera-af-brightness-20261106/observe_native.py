"""Actual AF-port events, real preview; no debugger or saved photographs."""
import json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=20).stdout.strip()
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
path=P/'private/native-observer.log';sh('am force-stop org.lineageos.lumiacameracheck')
with path.open('w')as f:
 reader=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','TalkmanWindowsAF:I','LumiaLensCheck:I','AndroidRuntime:E'],stdout=f,stderr=subprocess.STDOUT)
 try:
  sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
  sh('am start -n org.lineageos.lumiacameracheck/.LensCheckActivity --ei camera 0 --es steps read,af,read,read,read --es preview 640x480 --ez buffers true')
  for _ in range(120):
   text=path.read_text()
   if 'DONE' in text:break
   if 'FATAL EXCEPTION' in text or 'OPEN_ERROR' in text:raise RuntimeError(text[-2000:])
   time.sleep(.25)
  else:raise RuntimeError('preview did not complete: '+path.read_text()[-3000:])
 finally:
  reader.terminate();reader.wait(timeout=3);sh('am force-stop org.lineageos.lumiacameracheck')
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
assert before==after,(before,after)
assert 'AF_MEASURE_STATS' in path.read_text(),path.read_text()[-3000:]
(P/'native-observer-validation.json').write_text(json.dumps(dict(status='PASS',before=before,after=after,photos_saved=False,debugger=False),indent=2)+'\n')
print('\n'.join(x for x in path.read_text().splitlines()if'AF_MEASURE' in x))
