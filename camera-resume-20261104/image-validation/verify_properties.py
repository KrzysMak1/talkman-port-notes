"""Check camera defaults in the actual non-Treble system image, not source only."""
from pathlib import Path
import json, subprocess

P = Path(__file__).resolve().parent
result = {}
for name, image_path in [('system', '/system/build.prop'), ('vendor', '/build.prop')]:
    proc = subprocess.run(['debugfs', '-R', 'cat ' + image_path, str(P / (name + '.raw.img'))],
                          text=True, capture_output=True, check=True)
    props = {}
    for line in proc.stdout.splitlines():
        if '=' in line and not line.startswith('#'):
            key, value = line.split('=', 1)
            props[key] = value
    result[name] = {k: v for k, v in props.items() if k.startswith('persist.camera.')}
required = {'persist.camera.HAL3.enabled': '1',
            'persist.camera.talkman.wincolor': '1',
            'persist.camera.talkman.ownercolor': '1',
            'persist.camera.talkman.nativehal1': '1'}
for key, value in required.items():
    assert result['system'].get(key) == value, (key, result)
result.update(status='PASS', required=required,
              reason='BOARD_PROPERTY_OVERRIDES_SPLIT_ENABLED is disabled; camera defaults must be in system.prop')
(P / 'properties-verification.json').write_text(json.dumps(result, indent=2) + '\n')
print('PASS required native Camera1/Camera2 and Windows base-color defaults in system image')
