from pathlib import Path
import subprocess,json,struct,hashlib
P=Path(__file__).resolve().parent;A=["adb","-s","<SERIAL>"];remote="/data/local/tmp/parity-awb-20261113";source=json.loads((P/"original-Kelvin-color-probe.json").read_text());rows=[]
subprocess.run(A+["push",str(P/"test_original_color"),remote+"/test_original_color"],check=True,capture_output=True)
for front,name in [(0,"rear"),(1,"front")]:
 cases=[r for r in source if r["sensor"]==name];requests=b"";expected=b""
 for i,r in enumerate(cases):
  magic=0x32534343 if r["still"] else 0x32564343
  requests+=struct.pack("<4I",magic,i+1,r["analog_q8"],r["digital_q8"])+bytes.fromhex(r["raw_hex"])
  expected+=struct.pack("<3I9iI",magic,i+1,0,*r["matrix"],r["desaturation"])+bytes.fromhex(r["original_WB92"])
 f=P/(name+"-kelvin-color-requests.bin");f.write_bytes(requests);subprocess.run(A+["push",str(f),remote+"/"+f.name],check=True,capture_output=True)
 log=subprocess.check_output(A+["shell","chmod 700 "+remote+"/test_original_color && "+remote+"/test_original_color "+str(front)+" "+remote+"/"+f.name+" "+remote+"/"+name+"-kelvin-color-native.bin"],text=True,timeout=30);(P/(name+"-kelvin-color-native.log")).write_text(log)
 out=P/(name+"-kelvin-color-native.bin");subprocess.run(A+["pull",remote+"/"+out.name,str(out)],check=True,capture_output=True)
 got=out.read_bytes();assert got==expected,(name,len(got),len(expected),next((i for i,(a,b)in enumerate(zip(got,expected))if a!=b),None))
 rows.append(dict(status="PASS",sensor=name,cases=len(cases),bytes=len(expected),sha256=hashlib.sha256(expected).hexdigest(),original_signed_sentinel_preserved=True));print("PASS_KELVIN_FULL_ORIGINAL_COLOR",name,len(cases),flush=True)
(P/"kelvin-color-native-vs-original.json").write_text(json.dumps(dict(status="PASS",sensors=rows,hardware_access=False,source="Original full112-byte mode6 WB ->48efa4 CResults ->48fef8 ->4b767c real signed-sentinel CCT branch -> native144-byte full replies incl reconstructedWB92"),indent=2)+"\n")
