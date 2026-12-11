from pathlib import Path
import subprocess
P=Path(__file__).resolve().parent;A=["adb","-s","<SERIAL>"]
def sh(s):return subprocess.check_output(A+["shell",s],text=True).strip()
old=sh("getprop persist.camera.talkman.windiag")
try:
 sh("setprop persist.camera.talkman.windiag 1")
 subprocess.run(["python3",str(P/"run_session.py"),"diagnose-color-transport","0","LensCheckActivity","--es","steps","read,kelvin4500,read,read,wbauto,read","--es","preview","640x480","--ez","buffers","true"],check=True)
finally:sh("setprop persist.camera.talkman.windiag "+(old or "0"))
