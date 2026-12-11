#!/usr/bin/env python3
"""Replay Lumia BLC, hardware BPC and LSC on the host. Emit hashes, not tables."""
import contextlib
import hashlib
import json
from pathlib import Path
import re
import struct
import sys

sys.dont_write_bytecode = True
WORK = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(WORK / p) for p in (
    'camera-re3-20261130/tools', 'camera-lsc-20261105', 'camera-re-20261129/r01',
    'windows-rear-camera-20261030/pythonlib', 'windows-ref-tools/re')]
from blacklevel_oracle import BlackLevel
from decode import hardware_subblocks, parse_dcc
from frame_oracle import FrameLSC
from pedis import PE
from replay_pdaf import BIN, load_elf, ret
from unicorn import UC_HOOK_CODE
from validate_complete_profiles import CompleteParameters, canonical


def digest(data):
    return hashlib.sha256(data).hexdigest()


def fp32(number):
    return struct.unpack('<f', struct.pack('<f', number))[0]


def word32(number):
    return struct.unpack('<I', struct.pack('<f', number))[0]


def values(component, key):
    field = named_field(component, key)
    return field.get('values', field.get('value'))


def named_field(component, key):
    return next(field for field in component['fields'] if field['name'] == key)


def occurrences(component, key, payload, origin):
    field = named_field(component, key)
    pattern = re.escape(bytes.fromhex(field['raw_hex']))
    return [hex(origin + match.start()) for match in re.finditer(pattern, payload)]


class ImagingParameters(CompleteParameters):
    def parse(self, _):
        # Same original factory and profile getter as CompleteParameters.
        result = self.alloc(4)
        status = self.call(0x446b4c, self.r32(self.parser + 0x10), 6, result)
        assert status == 0
        return self.r32(result), status, self.payload


def decode_iq():
    path = WORK / 'local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc'
    origin, raw = parse_dcc(path.read_bytes())[6]
    d = ImagingParameters().load()
    d.payload = raw
    reference = WORK / 'windows-rear-camera-20261030/parser-port/complete-parameters-0006.json'
    with contextlib.redirect_stdout(sys.stderr):
        result = d.dump('0006-hardware_configuration.bin')
    assert canonical(result) == canonical(json.loads(reference.read_text()))
    components = {component['object_offset']: component for component in result['components']}
    shading, pedestal, dpc, spatial = [components[off] for off in ('0xd0', '0x230', '0x2c4', '0x658')]
    keys = ('iDetectStillTemperature', 'iCorrectStillTemperature',
            'iDetectStillTemperatureVF', 'iCorrectStillTemperatureVF',
            'iMaxAdjacentBadPixelsTemperature')
    planes = {}
    for key in keys:
        data = values(dpc, key)
        assert len(data) == 162
        chunks = [data[i:i+54] for i in range(0, len(data), 54)]
        planes[key] = dict(rows=6, cols=9, identical=(chunks[0] == chunks[1] == chunks[2]),
                           min=min(data), max=max(data),
                           file_occurrences=occurrences(dpc, key, raw, origin))
    return dict(block_file=hex(origin), block_sha256=digest(raw),
                archive_fields_equal=len(canonical(result)),
                iq_subblocks=hardware_subblocks(raw, origin),
                lens_shading={key: values(shading, key) for key in (
                    'iWidth', 'iHeight', 'iCieIlluminants', 'iNVMIlluminantMapIndex')},
                scalar_pedestal={key: values(pedestal, key) for key in (
                    'iAGPedestal', 'iDGPedestal', 'iETPedestal', 'iTemperaturePedestal')},
                software_dpc=dict(temperature=values(dpc, 'iTemperatures'),
                                  gain_q8=values(dpc, 'iTotalGainValues'), planes=planes),
                spatial=dict(temp=values(spatial, 'iTempStepValues'),
                             gain_q8=values(spatial, 'iGainStepValues'),
                             time_knots=values(spatial, 'iExpStepValues'),
                             active=values(spatial, 'iDo2DPedestalCorrection'),
                             dark_frame=values(spatial, 'iUseDarkFrameGrid'),
                             nvm_grid=values(spatial, 'iUseNVMGrid'),
                             grid=[values(spatial, 'iPedestalGridWidth'), values(spatial, 'iPedestalGridHeight')],
                             scale_set=sorted(set(values(spatial, 'iScaleFactorLUT'))),
                             base_set=sorted(set(values(spatial, 'iBasePedestal')))))


def bpc():
    d = BlackLevel().d
    bpc_base = 0x62000000
    load_elf(d, 'libmmcamera_isp_bpc44.so', bpc_base)
    sensor = PE(str(WORK / 'local-resources/extracted/windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys'))
    stock_chromatix = sensor.read(0x4524f8, 0xe854)
    assert stock_chromatix == (WORK / 'camera-parity-20261113/gamma/rear-stock-chromatix.bin').read_bytes()
    wrapper, config, offsets, fmax, fmin, private, context = [d.alloc(n) for n in (8, 0x40, 16, 2, 2, 0x610, 0x20)]
    d.w32(wrapper + 4, config)

    def endpoints(data):
        return dict(normal_fmin=data[0x3cac], normal_fmax=data[0x3cad],
                    lowlight_fmin=data[0x3cae], lowlight_fmax=data[0x3caf],
                    normal_offsets=list(struct.unpack_from('<8H', data, 0x3cb0)),
                    lowlight_offsets=list(struct.unpack_from('<8H', data, 0x3cc0)),
                    trigger_control=data[0x3c98],
                    trigger_gain=list(struct.unpack_from('<2f', data, 0x3c9c)),
                    trigger_index=list(struct.unpack_from('<2i', data, 0x3ca4)))

    windows = endpoints(stock_chromatix)
    for mode in ('normal', 'lowlight'):
        maximum = windows[f'{mode}_fmax']
        minimum = windows[f'{mode}_fmin']
        chroma_offsets = windows[f'{mode}_offsets']
        args = struct.pack('<8H', *chroma_offsets)
        d.u.mem_write(offsets, args)
        d.u.mem_write(fmax, struct.pack('<H', maximum))
        d.u.mem_write(fmin, struct.pack('<H', minimum))
        d.call(0x52b4dc, wrapper, offsets, fmax, fmin)
        assert bytes(d.u.mem_read(config + 6, 20)) == struct.pack('<2H', maximum, minimum) + args

    profiles = {}
    for profile in ('snapshot', 'default_video', 'video_4k', 'hfr_120'):
        path = BIN / f'libchromatix_mot_imx230_{profile}.so'
        payload = path.read_bytes()[0x3004:]
        profile_data = endpoints(payload)
        copied = d.alloc(len(payload))
        d.u.mem_write(copied, payload)
        d.w32(context + 0x1c, copied)
        assert d.call(bpc_base + 0x25dc, private, context) == 1
        order = (0x3cac, 0x3cae, 0x3cad, 0x3caf)
        expected = bytes(payload[offset] for offset in order) + payload[0x3cb0:0x3cd0]
        assert bytes(d.u.mem_read(private + 0x5b8, 36)) == expected
        profiles[profile] = profile_data
    return dict(windows=windows, clark=profiles, win_profile_offset=hex(sensor.off(0x4524f8)),
                original_windows_bpc_bytes_compared=40, original_clark_bpc_bytes_compared=144)


def blacklevel():
    oracle = BlackLevel()
    path = WORK / 'camera-lsc-20261105/original-blacklevel-fixtures.json'
    reference = [row for row in json.loads(path.read_text()) if row['sensor'] == 0]
    rows = []
    for fixture in reference:
        row = oracle.frame(fixture['analog_q8'], fixture['digital_q8'])
        assert row == fixture
        curves = b''.join(bytes.fromhex(c['raw_hex']) for c in row['curves'])
        rows.append(dict(ag=row['analog_q8'], dg=row['digital_q8'],
                         raw10=row['black_raw10'], curve_sha256=digest(curves)))
    return rows


def prepare_lsc():
    d = FrameLSC().load()
    nvm_raw = (WORK / 'camera-resume-20261104/nvm/original-parsed-nvm.bin').read_bytes()
    assert digest(nvm_raw) == '<SHA256>'
    nvm = d.alloc(len(nvm_raw))
    d.u.mem_write(nvm, nvm_raw)
    lsc = d.call(0x49cc30, d.get(6), nvm, 0, 0, budget=30000000)
    width, height = struct.unpack('<HH', d.u.mem_read(lsc + 0x70, 4))
    assert (width, height) == (5344, 3744)
    d.core = d.call(0x4d4d94, lsc + 4, 0, 0, 17, 13, width, height,
                    lsc + 0x54, budget=30000000)
    assert d.core
    d.no_ls_analysis = d.alloc(0x100)
    return d


def frame_summary(frame):
    return dict(cct=frame['cct'], gain_q8=frame['gain_q8'], lux=frame['lux'],
                strength=frame['scale'],
                plane_hashes=[channel['sha256'] for channel in frame['channels'].values()])


def lsc_interpolation(d, tables):
    a, b, out = [d.alloc(16) for _ in range(3)]
    first, second = (1.0, 1.25, 2.0, 3.0), (2.0, 1.75, 4.0, 2.0)
    d.u.mem_write(a, struct.pack('<4f', *first))
    d.u.mem_write(b, struct.pack('<4f', *second))
    cct_vectors = []
    for cct in (2250, 2500, 2750, 3000, 3250, 3500, 3750):
        assert d.call(0x4d6e78, 0, a, b, out, 2, 2, 2500, 3500, cct) == 0
        weight = min(1., max(0., (3500 - cct) / 1000))
        expected = struct.pack('<4f', *(x * weight + y * (1 - weight)
                                       for x, y in zip(first, second)))
        assert bytes(d.u.mem_read(out, 16)) == expected
        cct_vectors.append(dict(kelvin=cct, low_weight=weight, result_sha256=digest(expected)))
    strength_vectors = {}
    for name, (knots, strengths) in tables.items():
        src, dst = d.alloc(2 * len(knots)), d.alloc(2 * len(strengths))
        d.u.mem_write(src, struct.pack(f'<{len(knots)}H', *knots))
        d.u.mem_write(dst, struct.pack(f'<{len(strengths)}H', *strengths))
        strength_vectors[name] = []
        for value in ([(a + b) // 2 for a, b in zip(knots, knots[1:])] + [knots[-1] + 1]):
            expected = strengths[-1]
            for i, stop in enumerate(knots[1:]):
                if value < stop:
                    expected = strengths[i] + int((strengths[i + 1] - strengths[i]) *
                                                  (value - knots[i]) / (stop - knots[i]))
                    break
            assert d.call(0x4d6f88, value, len(knots), dst, src) == expected
            strength_vectors[name].append([value, expected])
    return dict(cct_bounds_k=[2500, 3500], cct_vectors=cct_vectors,
                cct_blend_bytes_compared=16 * len(cct_vectors),
                strength_vectors=strength_vectors)


def lsc_gain():
    # Windows original caller converts gain components in 0x49f978. The
    # current rear wrapper publishes both component and aggregate formats.
    d = prepare_lsc()
    strength = d.r32(d.core + 0xf4)
    tables = {}
    for name, shift in (('gain_q8', 0), ('lux', 12)):
        count = d.u.mem_read(strength + shift, 1)[0]
        tables[name] = [list(struct.unpack(f'<{count}H', d.u.mem_read(d.r32(strength + shift + column), 2*count)))
                        for column in (4, 8)]
    source, result, stats = [d.alloc(n) for n in (0x720, 0x200, 0x1d8)]
    sensor = 0x60000000
    load_elf(d, 'libmmcamera_mot_imx230.so', sensor)
    d.u.hook_add(UC_HOOK_CODE, lambda u, *_: ret(u), begin=sensor+0xc7c, end=sensor+0xc7c)
    exposure = d.alloc(24)
    differences = []
    compared = 0
    for requested in (1, 2, 4, 8, 8.9375, 16, 24, 32, *(n/64 for n in range(64, 1441))):
        assert d.call(sensor + 0x10e8, word32(requested), 1000, exposure) == 0
        ag_reg, _, dg_reg, analog, digital, _ = struct.unpack('<IIIfff', d.u.mem_read(exposure, 24))
        ag = int(fp32(fp32(analog*256) + 0.5))
        dg = int(fp32(fp32(digital*256) + 0.5))
        old = int(fp32(fp32(fp32(analog*digital)*256) + 0.5))
        d.w32(source + 0x124, ag)
        d.w32(source + 0x128, dg)
        out = d.call(0x49f978, result, source, stats, 0, 0)
        win = d.r32(out + 8)
        assert win == (ag * dg) >> 8
        compared += 1
        if old != win:
            differences.append(dict(requested=requested, ag_reg=ag_reg, dg_reg=dg_reg,
                                    ag=ag, dg=dg, old=old, windows=win))
    # Compare complete original Windows grids, including sequences around
    # strength knots where one Q8 step may change the output bytes.
    decisive = []
    for case in differences:
        previous = d.frame(4085, case['old'])
        windows = d.frame(4085, case['windows'])
        if [c['sha256'] for c in previous['channels'].values()] != [c['sha256'] for c in windows['channels'].values()]:
            decisive.append(dict(**case, legacy=frame_summary(previous),
                                 original=frame_summary(windows),
                                 changed_floats=sum(a != b for plane in previous['channels']
                                                    for a, b in zip(previous['channels'][plane]['values'],
                                                                    windows['channels'][plane]['values']))))
        if len(decisive) == 4:
            break
    return dict(strength_tables=tables, interpolation=lsc_interpolation(d, tables),
                clark_calculations=compared, gain_diff_count=len(differences),
                first_differences=differences[:4], byte_differences=decisive,
                sweep=[frame_summary(d.frame(cct, gain, lux)) for cct, gain, lux in
                       [(1000, 256, -1), (2000, 256, -1), (2500, 256, -1),
                        (4085, 256, -1), (6504, 256, -1), (7504, 256, -1),
                        (10000, 256, -1), (4085, 1536, -1),
                        (4085, 2048, -1), (4085, 8192, -1),
                        (4085, 256, 2.5), (4085, 256, 5), (4085, 256, 100),
                        (4085, 8192, 100)]])


def main():
    print(json.dumps(dict(dcc=decode_iq(), blc=blacklevel(), hardware_bpc=bpc(), lsc=lsc_gain()), indent=2))


if __name__ == '__main__':
    main()
