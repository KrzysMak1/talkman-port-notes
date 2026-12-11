#!/usr/bin/env python3
"""Replay local DCC serializers and BLC, compare the installed donors."""
from contextlib import redirect_stdout
import hashlib
import json
from pathlib import Path
import struct
import sys

WORK = Path(__file__).resolve().parents[3]
for rel in ('camera-re5-20261130/tools', 'camera-lsc-20261105',
            'camera-re4-20261130/flashhdr/tools', 'windows-rear-camera-20261030/pythonlib'):
    sys.path.insert(0, str(WORK / rel))

from front_iq import ANDROID, DCC, iq_records, load_ltm, parse_dcc, replay_tables, sensor_tables
from blacklevel_oracle import BlackLevel
with redirect_stdout(sys.stderr):
    from replay_flash import decode_dfc
from inspect_front import Front
from pedis import PE

def sha(raw):
    return hashlib.sha256(raw).hexdigest()

def fnv(raw):
    h = 2166136261
    for byte in raw:
        h = ((h ^ byte) * 16777619) & 0xffffffff
    return f'{h:08x}'

def profile_fields(raw, blocks):
    expected = replay_tables(blocks)
    windows = Front().load()
    result = {}
    matrices = []
    for kind in (6, 0xfe9b):
        obj = windows.get(kind)
        origin, block = blocks[kind]
        records = {r['type']: r for r in iq_records(block, origin)}
        result[f'{kind:04x}'] = {}
        for record in expected[f'{kind:04x}']['records']:
            field_type = record['type']
            if field_type not in (2, 4, 6, 8):
                continue
            offset, va = record['object_offset'], record['serializer_va']
            pointer = obj + offset + 4
            old = windows.r32(pointer)
            windows.w32(pointer, windows.writer)
            windows.records = []
            try:
                assert windows.call(va, obj + offset, obj, 0, 0) == 0
            finally:
                windows.w32(pointer, old)
            spec = records[field_type]
            file_offset = spec['file_offset']
            payload = raw[file_offset:file_offset + spec['size']]
            fields = {}
            for field in windows.records:
                if 'value' in field:
                    fields[field['name']] = field['value']
                    continue
                if 'raw_hex' not in field:
                    continue
                data = bytes.fromhex(field['raw_hex'])
                pos = payload.find(data)
                count = field['arg_r3']
                width = len(data) // count if count else 0
                if field['writer_virtual_slot'] == '0x40':
                    # Type/len/version, count, 6 illuminant IDs, then 2 arrays
                    # of 6 matrices. Distinguish the two even with equal bytes.
                    assert len(data) == 6 * 9 * 4 and payload[4] == 6
                    pos = 11 + len(data) * (field['name'] == 'iSRGBMatrixAccurate')
                    assert payload[pos:pos + len(data)] == data
                    values = list(struct.iter_unpack('<9i', data))
                    matrices.extend((kind, field['name'], i, m) for i, m in enumerate(values))
                else:
                    if pos >= 0 and payload.find(data, pos + 1) >= 0:
                        pos = -1
                    code = {1: 'B', 2: 'H', 4: 'I'}.get(width)
                    if code and len(data) == width * count:
                        values = list(struct.unpack(f'<{count}{code}', data))
                    else:
                        values = data.hex()
                fields[field['name']] = dict(values=values, bytes=len(data), sha256=sha(data),
                                             file_offset=hex(file_offset + pos) if pos >= 0 else None)
            result[f'{kind:04x}'][record['component']] = dict(
                file_offset=hex(file_offset), size=spec['size'], sha256=sha(payload),
                serializer_file_offset=hex(record['serializer_file_offset']), fields=fields)
    return result, matrices

raw = (DCC / '0A214000.dcc').read_bytes()
blocks = parse_dcc(raw)
assert raw[8:16] == b'0A214000'
vendor_dcc = ANDROID.parent / 'etc/camera/windows-front.dcc'
assert vendor_dcc.read_bytes() == raw
other = parse_dcc((DCC / '0A214001.dcc').read_bytes())
assert all(other[k][1] == blocks[k][1] for k in (6, 0xfe9b, 0x21))
profiles, matrices = profile_fields(raw, blocks)
assert len(matrices) == 24
assert all(abs(sum(matrix[i:i + 3]) - 65536) <= 1
           for _, _, _, matrix in matrices for i in (0, 3, 6))
dcc_labels = {name.decode(): hex(raw.index(name)) for name in (b'|ISP_HW_QC|', b'|ISP_SW_ARC|')}

ltm = load_ltm()
donors = {}
for mode in ('snapshot', 'video'):
    path = ANDROID / f'libchromatix_ov5693_{mode}.so'
    elf = path.read_bytes()
    base = ltm.elf_offset(elf, 0x4004, ltm.CHROMATIX_SIZE)
    actual = [struct.unpack_from('<9f', elf, base + 0x40a8 + 0x2c * i) for i in range(8)]
    differences = [max(abs(a - b / 65536) for a, b in zip(row, m))
                   for row in actual for _, _, _, m in matrices]
    donors[mode] = dict(file=str(path.relative_to(WORK)), sha256=sha(elf), base=hex(base),
                        ccm_first_file_offset=hex(base + 0x40a8), ccm=actual,
                        fingerprint=fnv(elf[base + 0x4080:base + 0x4184]),
                        same_value_matrices=differences.count(0),
                        matrix_comparisons=len(differences),
                        closest_max_coefficient_difference=min(differences),
                        wb_startup_fields={hex(offset): struct.unpack_from('<f', elf, base + offset)[0]
                                           for offset in (0x6e84, 0x7008, 0x700c)})
common = ANDROID / 'libchromatix_ov5693_common.so'
common_bytes = common.read_bytes()
# load_chromatix at Thumb VA 0x740 returns PC + its PC-relative literal.
getter = ltm.elf_offset(common_bytes, 0x740, 12)
assert common_bytes[getter:getter + 8] == bytes.fromhex('01487844704700bf')
common_va = 0x746 + struct.unpack_from('<I', common_bytes, getter + 8)[0]
common_base = ltm.elf_offset(common_bytes, common_va, 0x864 + 24 * 72)
donors['common'] = dict(file=str(common.relative_to(WORK)), sha256=sha(common_bytes),
                        base=hex(common_base), knee_first_file_offset=hex(common_base+0x864),
                        first_knees=[struct.unpack_from('<H', common_bytes, common_base+0x864+72*i)[0]
                                     for i in range(24)])

root = WORK / 'camera-lsc-20261105'
expected_curves = json.loads((root / 'original-blacklevel-fixtures.json').read_text())
blc = BlackLevel(True)
curves = []
for row in expected_curves:
    if row['sensor'] != 1:
        continue
    actual = blc.frame(row['analog_q8'], row['digital_q8'])
    assert actual == row
    packed = b''.join(bytes.fromhex(c['raw_hex']) for c in actual['curves'])
    curves.append(dict(AG=actual['analog_q8'], DG=actual['digital_q8'],
                       RAW10=actual['black_raw10'], match_bytes=len(packed), fnv=fnv(packed)))
live_blc = []
for ag, dg in ((256, 256), (455, 271), (315, 265), (2048, 511)):
    actual = blc.frame(ag, dg)
    expected_black = 66 if dg == 256 else 64
    assert actual['black_raw10'] == [expected_black] * 4
    packed = b''.join(bytes.fromhex(c['raw_hex']) for c in actual['curves'])
    live_blc.append(dict(AG=ag, DG=dg, RAW10=actual['black_raw10'], fnv=fnv(packed)))
dfc_root = DCC.parents[1] / 'windows-camera-flash'
dfc = {}
for path in sorted(dfc_root.glob('*.dfc')):
    replay = decode_dfc(path)
    dfc[path.name] = {k: replay[k] for k in ('bytes', 'sha256', 'byte_roundtrip')}
    dfc[path.name]['labels'] = [r['label'] for r in replay['sections'] if 'label' in r]
assert len(dfc) == 2

sensor_path = DCC.parent / 'qccamfrontsensor_secondarySMIApp8992.sys'
driver = PE(sensor_path)
identity_va = 0x412f1e
identity_bytes = driver.read(identity_va, 0x14)
assert identity_bytes.hex() == '94f86d310a2b0ad1b4f8642140f2bb339a4204d1'
driver_identity = dict(file=sensor_path.name, sha256=sha(sensor_path.read_bytes()),
                       va=hex(identity_va), file_offset=hex(driver.off(identity_va)),
                       bytes=identity_bytes.hex())

print(json.dumps(dict(driver_identity=driver_identity, dcc_sha256=sha(raw), rom_dcc_byte_equal=True,
                      revision_iq_equal=True, dcc_labels=dcc_labels, sensor_tables=sensor_tables(),
                      profiles=profiles, clark=donors, blc=curves, blc_v21_gain_pairs=live_blc, dfc=dfc), indent=2))
