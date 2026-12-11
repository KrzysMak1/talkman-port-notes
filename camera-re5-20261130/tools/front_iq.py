#!/usr/bin/env python3
"""Inventory and replay the private Windows front DCC using the existing PE tools."""

import hashlib
import json
from pathlib import Path
import re
import runpy
import sys

WORK = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(WORK / p) for p in ('camera-resume-20261104/front-color',
                'camera-re-20261129/r01', 'windows-ref-tools')]
from inspect_front import Front
from decode import ANDROID, DCC, hardware_subblocks, load_ltm, parse_dcc, rgb_tables
from replay import tuning_runtime
import lumia_makernote as maker
from pedis import PE

DCC_NAME = '0A214000.dcc'
REPLAY_ROOT = WORK / 'camera-resume-20261104/front-color'
ARC_SAMPLE = WORK.parent / 'outputs/windows-ref-session/by-test'

# Original serializer VAs for the decoded Windows object and its subblocks.
SERIALIZERS = {
    1: (0x40, 0x45bcb0, 'sensor'), 2: (0x6c, 0x45c150, 'CCM'),
    3: (0xd0, 0x45cb3c, 'LSC'), 4: (0x120, 0x45d254, 'AWB'),
    5: (0x1b0, 0x45ddc4, 'AEC'), 6: (0x230, 0x45eb58, 'pedestal'),
    8: (0x288, 0x45f1b8, 'linearization'), 9: (0x2c4, 0x45f684, 'DPC'),
    0xa: (0x320, 0x45fed0, 'NR/BM3D'), 0xb: (0x3b0, 0x460a18, 'sharpening'),
    0xc: (0x418, 0x4680d0, 'AF hardware'), 0xd: (0x444, 0x46123c, 'CNS'),
    0xf: (0x510, 0x46370c, 'tone/color'), 0x11: (0x6c8, 0x464c54, 'live NR'),
    0x12: (0x71c, 0x465374, 'still NR'),
}


def iq_records(raw, origin):
    if raw[0] == 0:
        return hardware_subblocks(raw, origin)
    # 0x4d0888..0x4d0908 accepts the longer FE9B header and U32 size at 0x10.
    assert raw[0] == 1 and int.from_bytes(raw[1:5], 'little') == len(raw)
    records = []
    pos = 6
    for _ in range(raw[5]):
        kind = raw[pos]
        width = 4 if kind == 0x10 else 2
        size = int.from_bytes(raw[pos + 1:pos + 1 + width], 'little')
        assert 2 + width <= size <= len(raw) - pos
        records.append(dict(type=kind, size=size, file_offset=origin + pos,
                            relative_offset=pos, version=raw[pos + 1 + width],
                            sha256=hashlib.sha256(raw[pos:pos + size]).hexdigest()))
        pos += size
    assert pos == len(raw)
    return records


def field_values(fields):
    values = {}
    for field in fields:
        name = field['name']
        if 'value' in field:
            values[name] = field['value']
        elif 'values' in field:
            data = field['values']
            values[name] = dict(count=len(data), first=data[:8],
                               sha256=field['raw_sha256']) if len(data) > 24 else data
    return values


def replay_tables(blocks):
    d = Front().load()
    core = PE(WORK / 'local-resources/extracted/windows-camera-audio/qccamcore8992.sys')
    profiles = {}
    for kind in (6, 0xfe9b):
        previous = json.loads((REPLAY_ROOT / f'front-parameters-{kind:04x}.json').read_text())
        reference = {int(row['object_offset'], 16): field_values(row['fields']) for row in previous}
        obj = d.get(kind)
        origin, raw = blocks[kind]
        records = iq_records(raw, origin)
        value_count = 0
        for row in records:
            descriptor = SERIALIZERS.get(row['type'])
            if descriptor is None:
                continue
            offset, va, name = descriptor
            assert d.r32(d.r32(obj + offset) + 0x1c) & ~1 == va
            old = d.r32(obj + offset + 4)
            d.w32(obj + offset + 4, d.writer)
            d.records = []
            try:
                assert d.call(va, obj + offset, obj, 0, 0) == 0
                fields = field_values(d.records)
            finally:
                d.w32(obj + offset + 4, old)
            assert fields == reference[offset], (kind, name)
            row.update(component=name, object_offset=offset, serializer_va=va,
                       serializer_file_offset=core.off(va), values=fields)
            value_count += len(fields)
        profiles[f'{kind:04x}'] = dict(block=origin, size=len(raw),
                                       matched_typed_fields=value_count, records=records)
    return profiles


def gamma_cpp():
    ltm = load_ltm()
    source, _ = ltm.sensor_data('front', ltm.SENSORS['front'])
    win = [n for c in rgb_tables(source) for t in c for n in t]
    results = {}
    for name in ('snapshot', 'video'):
        path = ANDROID / f'libchromatix_ov5693_{name}.so'
        raw = path.read_bytes()
        start = ltm.elf_offset(raw, 0x4004, ltm.CHROMATIX_SIZE)
        data = raw[start:start + ltm.CHROMATIX_SIZE]
        android = [n for c in rgb_tables(data) for t in c for n in t]
        results[name] = dict(file=str(path.relative_to(WORK)), elf_data_file_offset=start,
                             sha256=hashlib.sha256(raw).hexdigest(), gamma_equal=sum(a == b for a, b in zip(win, android)),
                             gamma_points=len(win), ltm=ltm.tuning(data, start))
    cpp = {path.name: hashlib.sha256(path.read_bytes()).hexdigest()
           for path in sorted(ANDROID.glob('libchromatix_ov5693_cpp_*.so'))}
    return dict(front_gamma_u14=results, cpp_profiles=cpp)


def sensor_tables():
    read_tables = runpy.run_path(str(WORK / 'camera-feature-restore/front-candidate/extract-ducati-dcc.py'))['parse']
    dcc = read_tables(DCC / DCC_NAME)
    header = (WORK / 'android-19/device/msft/talkman/camera/sensors/ducati/ducati_dcc_tables.h').read_text()
    tables = {}
    for row in dcc['blocks']:
        kind = row['id']
        if kind != 0 and not 0xff00 <= kind <= 0xff07:
            continue
        name = 'init' if kind == 0 else f'mode_{kind - 0xff00}'
        section = re.search(r'ducati_dcc_' + name + r'\[\] = \{(.*?)\};', header, re.S)[1]
        regs = [[int(address, 16), int(value, 16)] for address, value in
                re.findall(r'\{0x([0-9a-f]+), 0x([0-9a-f]+), 0\}', section)]
        assert regs == row['registers'], name
        tables[name] = dict(dcc_offset=row['offset'], matches=len(regs),
                            orientation_regs=[value for address, value in regs if address == 0x0101])
    return tables


def snapshots():
    tables = maker.tables(maker.DEFAULT_ICAROS)
    select = ('/SensorOrientation', '/FaceROI.Count', '/Temperature', 'Clarity.FacePercentage',
              '/FilterStrength', '/Threshold3dR', '/Threshold3dG', '/Threshold3dB',
              '/Power', '/Radius', '/Threshold', '/StrLimit')
    result = []
    for path in sorted(ARC_SAMPLE.glob('R16_S7_front-pro-iso*_try1.jpg')):
        header, data = maker.decode(maker.makernote_bytes(path), *tables)
        assert header['length_ok']
        fields = {k: v for k, v, _ in maker.flatten(maker.parse_container(data, *tables))
                  if k.endswith(select) and isinstance(v, (int, float, bool))}
        result.append(dict(image=path.name, file_sha256=hashlib.sha256(path.read_bytes()).hexdigest(), fields=fields))
    return result


def main():
    raw = (DCC / DCC_NAME).read_bytes()
    blocks = parse_dcc(raw)
    other = parse_dcc((DCC / '0A214001.dcc').read_bytes())
    print(json.dumps({
        'file': DCC_NAME, 'sha256': hashlib.sha256(raw).hexdigest(),
        'directory': {f'{k:04x}': dict(file_offset=offset, size=len(block),
                        equal_other_revision=other.get(k, (0, b''))[1] == block)
                      for k, (offset, block) in blocks.items()},
        'profiles': replay_tables(blocks),
        'sensor_register_tables': sensor_tables(),
        'gamma_runtime': tuning_runtime()['front'],
        'clark': gamma_cpp(),
        'windows_front_jpeg': snapshots(),
    }, ensure_ascii=False, indent=2))


if __name__ == '__main__':
    main()
