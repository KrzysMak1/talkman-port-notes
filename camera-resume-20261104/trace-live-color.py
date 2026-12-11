from pathlib import Path
import subprocess,time
p=Path(__file__).resolve().parent;a=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(a+['shell',s],check=True,capture_output=True,text=True,timeout=20).stdout.strip()
with (p/'private/live-color-stream.txt').open('w') as out:
 collector=subprocess.Popen(a+['logcat','-T','1','-v','threadtime','-s','TalkmanWindowsColor','LumiaLensCheck','AndroidRuntime'],stdout=out,stderr=subprocess.STDOUT,text=True)
 try:
  sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450; setprop persist.camera.talkman.wincolor 1; setprop persist.camera.talkman.windiag 1; am force-stop org.lineageos.lumiacameracheck')
  sh('am start -n org.lineageos.lumiacameracheck/.LensCheckActivity --es steps read,read,read,read,read,read --ei camera 0 --ez buffers true')
  time.sleep(9)
 finally:
  sh('setprop persist.camera.talkman.wincolor 0; setprop persist.camera.talkman.windiag 0; am force-stop org.lineageos.lumiacameracheck')
  collector.terminate();collector.wait(timeout=5)
print((p/'private/live-color-stream.txt').read_text()[-10000:])
