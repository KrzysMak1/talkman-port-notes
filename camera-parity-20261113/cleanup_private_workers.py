import subprocess,json
A=["adb","-s","<SERIAL>"]
for pid in [3835,3897]:
 r=subprocess.run(A+["shell","cat /proc/"+str(pid)+"/cmdline"],capture_output=True)
 if r.returncode:continue
 assert b"/data/local/tmp/parity-awb-20261113/talkman-stock-awbd-v2\0/data/vendor/camera/talkman-awb-test-kelvin-"in r.stdout,(pid,r.stdout)
 subprocess.run(A+["shell","kill "+str(pid)],check=True,capture_output=True)
print("Stopped only two private math-test workers")
