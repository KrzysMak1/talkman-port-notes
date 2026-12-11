#!/usr/bin/env python3
"""Recover the exact EACA05 AF settings; keep unknown conversions explicit."""
import hashlib
import json
import pathlib
import struct

root = pathlib.Path(__file__).resolve().parent
path = root.parent / 'local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc'
raw = path.read_bytes()
assert hashlib.sha256(raw).hexdigest() == '6fcbdf9d37893224bf864bb16979f631a919cfad97a809788e0da8a161a4d988'
assert struct.unpack_from('>II', raw) == (31, len(raw))
count = struct.unpack_from('<I', raw, 52)[0]
offset = 56 + count * 6
blocks = {}
for index in range(count):
    kind, size = struct.unpack_from('>HI', raw, 56 + index * 6)
    assert size and offset + size <= len(raw) - 4 and kind not in blocks
    blocks[kind] = (offset, raw[offset:offset + size])
    offset += size
assert offset == len(raw) - 4

# Binary order is NOT the named serializer's order. The original binary parser
# (0x4d1434 / 0x4d10d4) places the four RGB-grid ratios AFTER the three
# window groups. Verified by executing it and 0x467870, including word markers.
fields = [
    ('Version', 1), ('LensActuatorType', 1), ('StillOisBehavior', 1),
    ('PostureCompensationPercentage', 1), ('FocusRangeLimitFarEndPct', 1),
    ('FocusRangeLimitNearEndPct', 1), ('FocusLensSettlingTimeMs', 2),
    ('FocusProcessingTimeMs', 2), ('FocusStepLengthAdjustmentPml', 2),
    ('SafeLuxLevelStill', 2), ('UnsafeLuxLevelStill', 2),
    ('LuxLevelHysteresisStill', 2), ('SafeLuxLevelVideo', 2),
    ('UnsafeLuxLevelVideo', 2), ('LuxLevelHysteresisVideo', 2),
    ('FOVBrightnessBiasPml', 2), ('AllowSearchOverFarLimit', 1),
    ('ActuatorMaxPos', 4), ('PdafSensorType', 1),
    ('FocusStepLengthAdjustmentPmlStill', 2),
    ('FocusStepLengthAdjustmentPmlVideo', 2),
    ('FocusStepLengthAdjustmentPmlStillMin', 2),
    ('FocusStepLengthAdjustmentPmlStillMax', 2),
    ('FocusStepLengthAdjustmentPmlVideoMin', 2),
    ('FocusStepLengthAdjustmentPmlVideoMax', 2),
    ('FocusDefaultWindowMaxWidthPct', 2),
    ('FocusDefaultWindowMaxHeightPct', 2),
    ('FocusDefaultWindowMinWidthPct', 2),
    ('FocusDefaultWindowMinHeightPct', 2),
    ('FocusTouchWindowMaxWidthPct', 2),
    ('FocusTouchWindowMaxHeightPct', 2),
    ('FocusTouchWindowMinWidthPct', 2),
    ('FocusTouchWindowMinHeightPct', 2),
    ('FocusFaceWindowMaxWidthPct', 2),
    ('FocusFaceWindowMaxHeightPct', 2),
    ('FocusFaceWindowMinWidthPct', 2),
    ('FocusFaceWindowMinHeightPct', 2),
    ('RgbsGridSceneStableRatioStillPml', 2),
    ('RgbsGridSceneSimilarRatioStillPml', 2),
    ('RgbsGridSceneStableRatioVideoPml', 2),
    ('RgbsGridSceneSimilarRatioVideoPml', 2),
]
absolute, af = blocks[0x21]
assert af[:8] == bytes.fromhex('00530001014f0002') and len(af) == 83
position = 7
values = {}
for name, width in fields:
    values['i' + name] = int.from_bytes(af[position:position + width], 'little')
    position += width
assert position == len(af)
assert values['iFocusLensSettlingTimeMs'] == 20
assert values['iActuatorMaxPos'] == 2047

hw_offset, hw = blocks[6]
assert hw[0] == 0 and int.from_bytes(hw[1:3], 'little') == len(hw)
position = 4
focus = None
while position < len(hw):
    kind, size, version = struct.unpack_from('<BHB', hw, position)
    assert size >= 4 and position + size <= len(hw)
    if kind == 12:
        focus = dict(offset=hw_offset + position, size=size, version=version,
                     hex=hw[position:position + size].hex())
    position += size
assert position == len(hw) and focus['size'] == 27 and focus['version'] == 2

out = root / 'autofocus-windows-oct28'
out.mkdir(exist_ok=True)
report = dict(source=str(path), source_sha256=hashlib.sha256(raw).hexdigest(),
              af_block_offset=absolute, af_block_hex=af.hex(),
              original_windows_af_settings=values, hardware_focus_block=focus,
              field_evidence='Original binary parser 0x4d1434 / 0x4d10d4 followed by named serializer 0x467870; verified with unique word markers',
              status='Exact stock extraction; Android algorithm unit conversion and optical parity require separate validation')
(out / 'stock-settings.json').write_text(json.dumps(report, indent=2) + '\n')
print('PASS: 41 original AF fields, 83/83 bytes consumed; original HW focus block preserved')
