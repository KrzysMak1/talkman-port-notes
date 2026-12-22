from pathlib import Path
import subprocess, hashlib, json
base=Path(__file__).resolve().parent
java=Path('$PROJECT/narzedzia/jdk17/bin/java')
tool=base/'sdk/build-tools/36.0.0/lib/apksigner.jar'
apk=base/'Aparat-Lumia-9660-re16.apk'
unsigned=base/'build-re16-e5/opencamera/app/build/outputs/apk/release/app-release-unsigned.apk'
subprocess.run([str(java),'-jar',str(tool),'sign','--ks',str(base/'signing/lumia-camera.jks'),'--ks-pass','file:'+str(base/'signing/password'),'--ks-key-alias','lumia-camera','--out',str(apk),str(unsigned)],check=True)
r=subprocess.run([str(java),'-jar',str(tool),'verify','--verbose','--print-certs',str(apk)],check=True,capture_output=True,text=True)
(base/'build-re16-e5/apk-signature-9660.txt').write_text(r.stdout)
x={'apk':apk.name,'bytes':apk.stat().st_size,'sha256':hashlib.sha256(apk.read_bytes()).hexdigest(),'signature':'PASS'}
(base/'build-re16-e5/apk-validation-9660.json').write_text(json.dumps(x,indent=2)+'\n')
print(json.dumps(x))
