from pathlib import Path
import subprocess,json,re
P=Path(__file__).resolve().parent;A=["adb","-s","<SERIAL>"]
def sh(s):return subprocess.check_output(A+["shell",s],text=True).strip()
old=sh("getprop persist.camera.talkman.windiag");rows=[]
try:
 sh("setprop persist.camera.talkman.windiag 1")
 for camera,name in [("0","rear"),("1","front")]:
  label="kelvin-consumers-transport-"+name
  subprocess.run(["python3",str(P/"run_session.py"),label,camera,"LensCheckActivity","--es","steps","read,kelvin4500,read,capture,kelvin6500,read,wbauto,read","--es","preview","640x480","--ez","buffers","true","--es","picture","640x480"],check=True)
  text=(P/"sessions"/(label+".log")).read_text();portion=text.split("COMMAND 1 kelvin4500",1)[1].split("COMMAND 6 wbauto",1)[0]
  assert "ORIGINAL_KELVIN_PUBLISHED" in portion
  assert "originalWB=1" in portion,"Full original CCM was not consumed"
  assert "originalAWB=1" in portion,"Full original LSC was not consumed"
  assert "PASS_MEMORY_JPEG" in portion
  rows.append(dict(sensor=name,status="PASS",source="actual native manual RGB/CCT publication",CCM_original_full_WB=True,LSC_original_full_WB=True,JPEG_decoded_in_memory=True,photos_saved=False))
finally:sh("setprop persist.camera.talkman.windiag "+(old or "0"))
(P/"kelvin-consumer-verification.json").write_text(json.dumps(dict(status="PASS",sensors=rows,original_diagnostic_property_restored=True),indent=2)+"\n")
