#!/usr/bin/env python3
"""Extract exact Ducati SMIA register tables from the user's stock Windows DCC.

Offline only. Does not open a phone, emit commands, or guess register values.
The last 000000 record in these DCC register blocks is a terminator, not a
write to the read-only MODEL_ID register. IQ blocks are retained as metadata;
they are NOT claimed to be Android chromatix structures.
"""
from pathlib import Path
import hashlib
import json
import struct

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'local-resources/extracted/windows-camera-dsp/dcc'
OUT = Path(__file__).resolve().parent

def sha(data):
    return hashlib.sha256(data).hexdigest()

def parse(path):
    data = path.read_bytes()
    assert struct.unpack_from('>I', data)[0] == 31
    assert struct.unpack_from('>I', data, 4)[0] == len(data)
    count = struct.unpack_from('<I', data, 52)[0]
    assert count == 19
    offset = 56 + count * 6
    blocks = []
    for index in range(count):
        kind, size = struct.unpack_from('>HI', data, 56 + index * 6)
        assert size > 0 and offset + size <= len(data) - 4
        raw = data[offset:offset + size]
        block = {'id': kind, 'offset': offset, 'size': size, 'sha256': sha(raw)}
        if kind in (0, 1, 2, 4, 5) or 0xff00 <= kind <= 0xff07:
            assert len(raw) % 3 == 0 and raw[-3:] == b'\0\0\0'
            regs = [list(struct.unpack_from('>HB', raw, pos))
                    for pos in range(0, len(raw) - 3, 3)]
            assert all(address != 0 for address, value in regs)
            block['registers'] = regs
            block['sentinel_excluded'] = True
            if kind >= 0xff00:
                regmap = dict(regs)
                word = lambda address: (regmap[address] << 8) | regmap[address + 1]
                block['mode'] = {
                    'width': word(0x034c), 'height': word(0x034e),
                    'line_length_pck': word(0x0342),
                    'crop_x_start': word(0x0344), 'crop_y_start': word(0x0346),
                    'crop_x_end': word(0x0348), 'crop_y_end': word(0x034a),
                    'input_bits': regmap[0x0112], 'output_bits': regmap[0x0113],
                    'binning': regmap[0x0900], 'binning_type': regmap[0x0901],
                    'pre_pll_div': word(0x0304), 'pll_multiplier': word(0x0306),
                    'vt_sys_div': word(0x0302), 'vt_pixel_div': word(0x0300),
                    'op_sys_div': word(0x030a), 'op_pixel_div': word(0x0308),
                }
                mode = block['mode']
                mode['mclk_hz'] = 9_600_000
                mode['pll_output_hz'] = mode['mclk_hz'] * mode['pll_multiplier'] // mode['pre_pll_div']
                mode['vt_pixel_clock_hz'] = mode['pll_output_hz'] // mode['vt_sys_div'] // mode['vt_pixel_div']
                mode['op_pixel_clock_hz'] = mode['pll_output_hz'] // mode['op_sys_div'] // mode['op_pixel_div']
                mode['csi_format'] = 'RAW10' if mode['output_bits'] == 10 else 'DPCM10_8'
        blocks.append(block)
        offset += size
    assert offset == len(data) - 4
    return {'source': str(path), 'sha256': sha(data), 'size': len(data),
            'opaque_trailer_hex': data[-4:].hex(), 'blocks': blocks}

def main():
    parsed = [parse(SOURCE / name) for name in ('0A214000.dcc', '0A214001.dcc')]
    first = {block['id']: block for block in parsed[0]['blocks']}
    second = {block['id']: block for block in parsed[1]['blocks']}
    register_blocks = [block for block in parsed[0]['blocks'] if 'registers' in block]
    for block in register_blocks:
        assert block['registers'] == second[block['id']]['registers'], (
            'Ducati revisions disagree', block['id'])
    assert len(first[0]['registers']) == 805
    assert all(len(first[0xff00 + i]['registers']) == 49 for i in range(8))
    header = [
        '/* Generated from original Ducati Windows DCC. No schematic included. */',
        '/* See dcc-register-manifest.json for exact offsets and hashes. */',
        '#ifndef DUCATI_DCC_TABLES_H', '#define DUCATI_DCC_TABLES_H',
    ]
    for block in register_blocks:
        name = {0: 'init', 1: 'block_1', 2: 'block_2', 4: 'block_4', 5: 'limits'}.get(
            block['id'], 'mode_%d' % (block['id'] - 0xff00))
        # Empty DCC lists are not legal zero-length C arrays. They are metadata.
        if not block['registers']:
            header.append('/* Ducati %s: empty DCC register list. */' % name)
            continue
        header.append('static struct ducati_reg ducati_dcc_%s[] = {' % name)
        header.extend('    {0x%04x, 0x%02x, 0},' % tuple(reg) for reg in block['registers'])
        header.append('};')
    header += ['#endif', '']
    (OUT / 'ducati_dcc_tables.h').write_text('\n'.join(header))
    manifest = {'status': 'PASS_OFFLINE_EXTRACTION', 'sources': parsed,
                'register_lists_equal_across_revisions': True,
                'init_register_count': 805, 'mode_register_count': 49,
                'mode_count': 8, 'iq_format_converted': False,
                'hardware_writes_performed': False,
                'generated_header_sha256': sha((OUT / 'ducati_dcc_tables.h').read_bytes()),
                'notes': ['MCLK 9.6 MHz inferred from DCC PLL values plus live SMIA 6-12 MHz PLL input, 2000 MHz PLL output and 168 MHz VT pixel limits.',
                          'DCC modes 4-7 output DPCM10-to-8; do not configure those as uncompressed RAW10.',
                          'DCC final four bytes are opaque metadata, not a verified CRC.']}
    (OUT / 'dcc-register-manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
    print('Validated two stock DCC containers: 805 init registers, 8 x 49 mode registers; all lists identical across Ducati revisions.')

if __name__ == '__main__':
    main()
