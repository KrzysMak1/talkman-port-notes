from pathlib import Path
import subprocess,json
P=Path(__file__).resolve().parent;A=["adb","-s","<SERIAL>"]
def sh(s):return subprocess.check_output(A+["shell",s],text=True).strip()
old={k:sh("getprop "+k)for k in ["persist.camera.talkman.windiag","persist.camera.talkman.lscdiag"]}
try:
 for k in old:sh("setprop "+k+" 1")
 for camera in (0,1):
  label="kelvin-start-map-"+str(camera)
  subprocess.run(["python3",str(P/"run_session.py"),label,str(camera),"Camera2CheckActivity","--ei","kelvin","4500","--ez","saveCalibration","true"],check=True)
  subprocess.run(A+["pull","/data/user/0/org.lineageos.lumiacameracheck/cache/kelvin-public-lsc-"+str(camera)+"-4500.bin",str(P/("kelvin-public-lsc-"+str(camera)+".bin"))],check=True,capture_output=True)
finally:
 for k,v in old.items():sh("setprop "+k+" "+(v or "0"))
print("CAPTURED real public Kelvin metadata, photos_saved=false")
