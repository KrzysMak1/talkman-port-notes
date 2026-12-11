from pathlib import Path
import subprocess,time,json,datetime
P=Path(__file__).resolve().parent/'private';A=['adb','-s','<SERIAL>'];out=(P/'live-kernel-and-crash.log').open('a');collector=subprocess.Popen(A+['logcat','-T','1','-b','kernel','-b','crash','-v','monotonic'],stdout=out,stderr=subprocess.STDOUT)
try:
 while True:
  r=subprocess.run(A+['shell','cat /proc/sys/kernel/random/boot_id; cat /proc/uptime'],capture_output=True,text=True,timeout=8)
  with (P/'boot-monitor.jsonl').open('a') as f:f.write(json.dumps(dict(host=datetime.datetime.now().astimezone().isoformat(),state=r.stdout.strip(),error=r.stderr.strip()))+'\n')
  time.sleep(5)
finally:collector.terminate();collector.wait(timeout=5);out.close()
