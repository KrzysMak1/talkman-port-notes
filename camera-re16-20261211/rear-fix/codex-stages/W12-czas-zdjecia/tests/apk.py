from pathlib import Path
from zipfile import ZipFile
from hashlib import sha256
import json
w=Path(__file__).resolve().parents[1]
old=w.parent/'W11-luki-dalej/deploy/new/Aparat-Lumia-9667-w11.apk'
apk=w/'deploy/new/Aparat-Lumia-9668-w12.apk'
assert sha256(apk.read_bytes()).hexdigest()==json.loads((w/'logs/apk-validation.json').read_text())['sha256']
with ZipFile(old) as a,ZipFile(apk) as b:
    assert sorted(a.namelist())==sorted(b.namelist())
    changed=sorted(f for f in b.namelist() if a.read(f)!=b.read(f))
    assert set(changed)<={'META-INF/LUMIA-CA.RSA','META-INF/LUMIA-CA.SF','META-INF/MANIFEST.MF','AndroidManifest.xml','classes.dex','assets/dexopt/baseline.profm','assets/dexopt/baseline.prof'},changed
    dex=b.read('classes.dex')
    assert dex==(w/'build/apk/classes.dex').read_bytes()
    for token in (b'ZslHistory;',b'zslTriggerTime',b'zslAppState',b'RE16_ZSL_APP',b'lumia_zsl_app',b'reason=applied',b'lumia_fastshot',b'RE16_SHOT_TIME',b'ARC background failed'):
        assert token in dex,token
    print('PASS APK same file list as 9667, differences:',changed)
for name,marker in [('lib/hw/camera.msm8992.so',b'persist.vendor.camera.talkman.re16.vibcpu'),('bin/talkman-icarosd',b'persist.vendor.camera.talkman.re16.arclscwb'),('bin/talkman-icaros-worker',b'W12_arccache')]:
    p=Path('vendor')/name
    data=(w/'deploy/new'/p).read_bytes()
    assert data==(w.parents[3]/'android-19/out/target/product/talkman'/p).read_bytes()
    assert data[:5]==b'\x7fELF\x01' and data[18:20]==b'\x28\x00' and marker in data and ('icaros-worker' in name or b'persist.vendor.camera.talkman.re16.zslapp' in data)
    print('PASS ELF32 ARM',name)
