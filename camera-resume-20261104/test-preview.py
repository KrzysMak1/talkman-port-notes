from pathlib import Path
import subprocess,time,json
p=Path(__file__).resolve().parent;a=['adb','-s','<SERIAL>']
def sh(s):
 r=subprocess.run(a+['shell',s],capture_output=True,text=True,timeout=25);r.check_returncode();return r.stdout.strip()
boot=sh('cat /proc/sys/kernel/random/boot_id');rows=[]
try:
 for label,camera,enabled in [('rear-off',0,0),('rear-windows',0,1),('front-native',1,1)]:
  sh('setprop persist.camera.talkman.wincolor '+str(enabled))
  sh('am start -n org.lineageos.lumiacameracheck/.LensCheckActivity --es steps read,read,read,read --ez buffers true --ei camera '+str(camera))
  time.sleep(7)
  logs=sh('logcat -d -t 1200');(p/'private'/(label+'-logcat.txt')).write_text(logs)
  sh('am force-stop org.lineageos.lumiacameracheck')
  after=sh('cat /proc/sys/kernel/random/boot_id');assert after==boot
  rows.append(dict(label=label,camera=camera,wincolor=enabled,boot_id=after))
  print(label,'done, no phone restart',flush=True)
  time.sleep(.3)
finally:sh('setprop persist.camera.talkman.wincolor 0')
(p/'preview-run.json').write_text(json.dumps(rows,indent=2))
