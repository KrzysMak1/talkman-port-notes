"""Reproduce the single dependency change; no installation or algorithm patches."""
from pathlib import Path
import hashlib, json, sys
P = Path(__file__).resolve().parent
ROOT = P.parents[2]
sys.path.insert(0, str(ROOT / 'work/image-tuning-port-20261031/pythonlib'))
import lief
original = P / 'original-daemon'
assert hashlib.sha256(original.read_bytes()).hexdigest() == '57e85d1e1e09fa9a08113413c89e039008299cc23bfa7d2cc0d2d6f9fd9fbb9e'
before = lief.parse(str(original))
libraries = list(before.libraries)
assert 'libtalkman_camera_compat.so' not in libraries
before.add_library('libtalkman_camera_compat.so')
output = P / 'mm-qcamera-daemon.reproduced'
before.write(str(output))
after = lief.parse(str(output))
assert list(after.libraries) == ['libtalkman_camera_compat.so'] + libraries
expected = json.loads((P / 'daemon-dependency-patch.json').read_text())
actual = hashlib.sha256(output.read_bytes()).hexdigest()
assert actual == expected['patched_sha256'], actual
print('PASS dependency-only daemon patch reproduced byte-for-byte:', actual)
