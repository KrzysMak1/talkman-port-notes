"""Real16:9 public preview; no JPEG/file and no assumed original-AF routing."""
import json,pathlib,re,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
path=P/'private/live-wide-preview.log'
sh('am force-stop org.lineageos.lumiacameracheck')
with path.open('w') as log:
 reader=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','QCamera3HWI:I','QCamera3CropRegionMapper:I','LumiaCamera2AF:I','TalkmanWindowsAF:I','AndroidRuntime:E'],stdout=log,stderr=subprocess.STDOUT)
 try:
  sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
  sh('am start -n org.lineageos.lumiacameracheck/.Camera2AFCheckActivity --es camera 0 --es preview 1280x720 --es roi left')
  for _ in range(110):
   text=path.read_text()
   if 'PASS_PUBLIC_CAMERA2_AF' in text:break
   if 'FAIL ' in text or 'FATAL EXCEPTION' in text:raise RuntimeError(text[-5000:])
   time.sleep(.25)
  else:raise RuntimeError('no completion')
 finally:
  reader.terminate();reader.wait(timeout=3);sh('am force-stop org.lineageos.lumiacameracheck')
text=path.read_text()
assert 'FIRST_REAL_YUV dimensions=1280x720' in text and 'not initialized!' not in text
assert re.search(r'sensor output dimension = [1-9][0-9]* x [1-9][0-9]*',text)
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'));assert before==after
(P/'wide-preview-validation.json').write_text(json.dumps(dict(status='PASS',before=before,after=after,dimensions=re.findall(r'sensor output dimension = (\d+) x (\d+)',text),original_AF_active='ORIGINAL_AF_BEGIN' in text,actual_crop=re.findall(r'PUBLIC_AF_TRIGGER.*crop=(Rect\(.*?\))',text),photos_saved=False,optical_parity=False),indent=2)+'\n')
for line in text.splitlines():
 if any(s in line for s in ['sensor output dimension','FIRST_REAL_YUV','PUBLIC_AF_REGION','PUBLIC_AF_TRIGGER','PASS_PUBLIC_CAMERA2_AF','NATIVE_AF_REQUEST']):print(line)
