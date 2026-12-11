"""Bounded host-side log retention across an unexpected USB/phone reset."""
import json,pathlib,subprocess,time,sys
P=pathlib.Path(__file__).resolve().parent;D=P/'private'/(sys.argv[2]if len(sys.argv)>2 else'continuous-monitor');D.mkdir(exist_ok=True)
A=['adb','-s','<SERIAL>'];seconds=int(sys.argv[1])if len(sys.argv)>1 else 240
start=time.monotonic();procs=[];files=[];rows=[]
try:
 for name,cmd in [('logcat.txt',['logcat','-T','1','-b','all','-v','threadtime']),('kernel.txt',['shell','dmesg -w'])]:
  f=(D/name).open('w');files.append(f);procs.append(subprocess.Popen(A+cmd,stdout=f,stderr=subprocess.STDOUT))
 while time.monotonic()-start<seconds:
  p=subprocess.run(A+['shell','cat /proc/sys/kernel/random/boot_id; cat /proc/uptime; pidof mm-qcamera-daemon; pidof talkman-stock-afd; pidof talkman-stock-awbd; pidof talkman-stock-lscd'],capture_output=True,text=True,timeout=8)
  rows.append(dict(elapsed=round(time.monotonic()-start,2),returncode=p.returncode,state=p.stdout.strip(),error=p.stderr.strip()))
  (D/'states.json').write_text(json.dumps(rows,indent=2)+'\n');time.sleep(2)
finally:
 for p in procs:
  if p.poll()is None:p.terminate()
  p.wait(timeout=5)
 for f in files:f.close()
print('Saved bounded host-side logs and',len(rows),'phone-state samples.')
