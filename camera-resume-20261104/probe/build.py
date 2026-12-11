from pathlib import Path
import subprocess,zipfile
p=Path(__file__).resolve().parent;root=p.parents[2];a=root/'work/android';jdk=a/'prebuilts/jdk/jdk11/linux-x86/bin';jar=a/'prebuilts/sdk/30/public/android.jar';sdk=root/'work/lumia-camera-app/sdk/build-tools/36.0.0';out=p/'out';out.mkdir(exist_ok=True);classes=out/'classes';classes.mkdir(exist_ok=True);dex=out/'dex';dex.mkdir(exist_ok=True)
def run(v):subprocess.run([str(x) for x in v],check=True)
run([jdk/'javac','-source','8','-target','8','-classpath',jar,'-d',classes,p/'LensCheckActivity.java',p/'Camera2CheckActivity.java',p/'Camera2ControlCheckActivity.java',p/'Camera2AFCheckActivity.java',p/'Camera2WBCheckActivity.java',p/'Camera2WBPresetsCheckActivity.java']);run([jdk/'jar','cf',out/'classes.jar','-C',classes,'.']);run([jdk/'java','-cp',a/'prebuilts/sdk/tools/linux/lib/d8.jar','com.android.tools.r8.D8','--lib',jar,'--min-api','24','--output',dex,out/'classes.jar']);run([sdk/'aapt2','link','-I',jar,'--manifest',p/'AndroidManifest.xml','-o',out/'unsigned.apk'])
with zipfile.ZipFile(out/'unsigned.apk','a') as z:z.write(dex/'classes.dex','classes.dex')
run([jdk/'java','-jar',a/'prebuilts/sdk/tools/linux/lib/apksigner.jar','sign','--key',a/'build/make/target/product/security/testkey.pk8','--cert',a/'build/make/target/product/security/testkey.x509.pem','--out',out/'LumiaLensCheck.apk',out/'unsigned.apk'])
