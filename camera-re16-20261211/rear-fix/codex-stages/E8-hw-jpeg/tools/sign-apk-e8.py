#!/usr/bin/env python3
"""Sign the E8 APK with the owner's existing key (same procedure as lumia-camera-app/sign-apk-re16.py);
the password is read from signing/password by apksigner and is never printed."""
from pathlib import Path
import subprocess, hashlib, json
base = Path('$WORK/lumia-camera-app')
e8 = Path(__file__).resolve().parent.parent
java = Path('$PROJECT/narzedzia/jdk17/bin/java')
tool = base / 'sdk/build-tools/36.0.0/lib/apksigner.jar'
apk = base / 'Aparat-Lumia-9662-e8.apk'
unsigned = base / 'build-re16-e8/opencamera/app/build/outputs/apk/release/app-release-unsigned.apk'
subprocess.run([str(java), '-jar', str(tool), 'sign', '--ks', str(base / 'signing/lumia-camera.jks'),
                '--ks-pass', 'file:' + str(base / 'signing/password'), '--ks-key-alias', 'lumia-camera',
                '--out', str(apk), str(unsigned)], check=True)
r = subprocess.run([str(java), '-jar', str(tool), 'verify', '--verbose', '--print-certs', str(apk)],
                   check=True, capture_output=True, text=True)
(e8 / 'logs/apk-signature-9662.txt').write_text(r.stdout)
x = {'apk': apk.name, 'bytes': apk.stat().st_size, 'sha256': hashlib.sha256(apk.read_bytes()).hexdigest(),
     'signature': 'PASS'}
(e8 / 'logs/apk-validation-9662.json').write_text(json.dumps(x, indent=2) + '\n')
print(json.dumps(x))
