#!/usr/bin/env python3
"""Compare local sensor register programs and replay the Windows stats-mode branch."""
import hashlib
import json
from pathlib import Path
import struct
import sys

WORK = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(WORK / 'camera-re-20261129/r01'),
                str(WORK / 'camera-re3-20261130/tools'),
                str(WORK / 'windows-ref-tools'), str(WORK / 'windows-ref-tools/re')]
from decode import DCC, parse_dcc
from replay_pdaf import CAM, Sensor, ret
import lumia_makernote as note
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R4,
                               UC_ARM_REG_R5, UC_ARM_REG_R6, UC_ARM_REG_R7,
                               UC_ARM_REG_R8, UC_ARM_REG_R9, UC_ARM_REG_SP)

REAR = CAM / 'windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys'
CLARK = WORK / 'android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_mot_imx230.so'
PACKAGED = WORK / 'android-19/out/target/product/talkman/vendor/lib/libmmcamera_mot_imx230_clark.so'
DCC_FILE = DCC / '0AEACA05.dcc'
SELECT = {0x100, 0x101, 0x138, 0x13a, 0x112, 0x113, 0x114, 0x3006, 0x3007,
          0x3013, 0x3028, 0x3121, 0x3123, 0x3198, 0x31b0, 0x31b4,
          0x31e0, 0x31e1, 0x31e4, *range(0x340, 0x350), *range(0x408, 0x410),
          *range(0x3150, 0x3158), *range(0x31a0, 0x31af)}


def windows_rows(offset, data):
    assert len(data) % 3 == 0 and data[-3:] == b'\0\0\0'
    return [(offset + i, *struct.unpack_from('>HB', data, i)) for i in range(0, len(data) - 3, 3)]


def clark_rows(raw, descriptor):
    pointer, count, address_type, data_type, delay = struct.unpack_from('<IH2xIIH', raw, descriptor)
    start = pointer - 0x1000
    assert 0 < start < len(raw) and start + 8 * count <= len(raw)
    assert address_type == 2 and data_type == 1 and delay <= 100
    return [(i, *struct.unpack_from('<HH', raw, i)) for i in range(start, start + count * 8, 8)]


def selected(rows):
    return [{'file': hex(offset), 'register': f'0x{addr:04x}', 'data': f'0x{data:02x}'}
            for offset, addr, data in rows if addr in SELECT]


def replay_mode(data, target):
    d = Sensor(REAR)
    d.u.hook_add(UC_HOOK_CODE, lambda u, *_: ret(u), begin=0x41f458, end=0x41f458)
    mode, chip, format_info, dcc, info = (d.alloc(n) for n in (0x174, 0x180, 0x20, len(data), 0x100))
    d.u.mem_write(dcc, data)
    d.u.mem_write(chip + 0x164, struct.pack('<H', 0xeaca))
    d.u.mem_write(chip + 0x168, struct.pack('<HH', 2, 0))
    d.u.mem_write(chip + 0x16d, b'\x0a')
    d.w32(0x83b3ac, chip)
    d.u.mem_write(info + 0xe4, struct.pack('<H', len(data) // 3 - 1))
    allocs = []

    def allocate(u, *_):
        size = u.reg_read(UC_ARM_REG_R0)
        allocs.append(size)
        ret(u, d.alloc(size))

    d.w32(0x83b340, d.stop + 0x101)
    d.u.hook_add(UC_HOOK_CODE, allocate, begin=d.stop + 0x100, end=d.stop + 0x100)
    d.u.mem_write(d.stop + 0x100, b'\x70\x47')
    stack = d.stack + 0xff000
    for reg, value in ((UC_ARM_REG_R4, mode), (UC_ARM_REG_R5, 0x83b3ac),
                       (UC_ARM_REG_R7, dcc), (UC_ARM_REG_R8, format_info),
                       (UC_ARM_REG_R9, info), (UC_ARM_REG_SP, stack)):
        d.u.reg_write(reg, value)
    # Starts with an isolated setup slice and the full DCC loop. Other
    # descriptor addresses are zero in this synthetic mode, apart from 0x3123.
    d.u.emu_start(0x412168 | 1, 0x41222e, count=100000)
    assert bytes(d.u.mem_read(mode + 0x16e, 6)) == struct.pack('<H3xB', 0x3123, target)
    d.u.reg_write(UC_ARM_REG_R5, chip)
    d.u.emu_start(0x4125ec | 1, 0x41269a, count=10000)
    assert bytes(d.u.mem_read(stack + 0xd2, 4)) == struct.pack('<HH', 2, target)
    assert d.r32(stack + 0xd8) == (772 if target else 0)
    assert allocs == ([772] if target else [])
    return {'dcc_3123': target, 'bottom_lines': target, 'allocated_payload': allocs,
            'mode_record': bytes(d.u.mem_read(mode + 0x16e, 6)).hex()}


def temperature_writes():
    d = Sensor(REAR)
    observed = []

    def write(u, *_):
        observed.append([f'0x{u.reg_read(UC_ARM_REG_R1):04x}', u.reg_read(UC_ARM_REG_R2)])
        ret(u)

    d.u.hook_add(UC_HOOK_CODE, write, begin=0x40f0cc, end=0x40f0cc)
    d.u.reg_write(UC_ARM_REG_SP, d.stack + 0xff000)
    d.u.emu_start(0x411e44 | 1, 0x411e5c, count=100)
    d.u.emu_start(0x411ab2 | 1, 0x411abe, count=100)
    expected = [['0x0100', 1], ['0x0138', 1], ['0x0138', 0]]
    assert observed == expected
    return [{'VA': hex(va), 'register': row[0], 'data': row[1]}
            for va, row in zip((0x411e48, 0x411e54, 0x411ab6), observed)]


def temperature_samples():
    samples = WORK.parent / 'outputs/windows-ref-session/by-test'
    tables = note.tables(note.DEFAULT_ICAROS)
    rear = sorted(samples.glob('R08*.dng'))
    front = sorted(samples.glob('*front-pro*.jpg'))
    assert len(rear) == 8 and len(front) == 2
    result = []
    for path in rear + front:
        _, payload = note.decode(note.makernote_bytes(path), *tables)
        entries = note.parse_container(payload, *tables)
        temperatures = [value for key, value, _ in note.flatten(entries)
                        if key.endswith('CameraSensor.Generic/Temperature')]
        embedded, = (e['raw'] for e in note._walk(entries)
                     if e.get('name') == 'EmbeddedDataLines' and 'raw' in e)
        registers = note.embedded_regs(embedded)
        if path in rear:
            temperature = struct.unpack('b', bytes([registers[0x013a]]))[0]
            assert temperatures == [temperature] and registers[0x0138] == 1
            assert len(embedded) == 2 + 2 * 5344
        else:
            assert temperatures == [-128] and 0x0138 not in registers and 0x013a not in registers
        result.append({'sample': path.name, 'maker_temperature_c': temperatures[0],
                       'embedded_bytes': len(embedded), 'reg_0138': registers.get(0x0138),
                       'reg_013a': registers.get(0x013a)})
    return result


def digest(path):
    return {'path': str(path.relative_to(WORK)), 'sha256': hashlib.sha256(path.read_bytes()).hexdigest()}


def main():
    blocks = parse_dcc(DCC_FILE.read_bytes())
    raw = CLARK.read_bytes()
    assert PACKAGED.read_bytes() == raw
    rows_init = [clark_rows(raw, 0x5ac0 + i * 20) for i in range(2)]
    rows_mode = [clark_rows(raw, 0x5b8c + i * 20) for i in range(7)]
    wins = [windows_rows(*blocks[i]) for i in range(0xff00, 0xff12)]
    win_init = windows_rows(*blocks[0])
    win_16_9 = wins[1]
    clark_mode = rows_mode[2]
    assert all([(a, v) for _, a, v in rows if a == 0x3123] == [(0x3123, 1)] for rows in wins)
    assert not any(a in (0x3123, 0x0138, 0x013a) for rows in [*rows_init, *rows_mode] for _, a, _ in rows)
    assert [(a, v) for _, a, v in win_init if a == 0x0138] == [(0x0138, 1)]
    enabled = blocks[0xff01][1]
    disabled = enabled.replace(bytes.fromhex('31 23 01'), bytes.fromhex('31 23 00'))
    assert sum(a != b for a, b in zip(enabled, disabled)) == 1
    clark_dict = {a: v for _, a, v in clark_mode}
    win_dict = {a: v for _, a, v in win_16_9}
    common = clark_dict.keys() & win_dict.keys()
    print(json.dumps({
        'inputs': [digest(p) for p in (REAR, DCC_FILE, CLARK, PACKAGED)],
        'clark_packaged_equals_source': True,
        'windows': {'init': selected(win_init), 'mode_ff01': selected(win_16_9),
                    'all_mode_3123': [selected([r for r in rows if r[1] == 0x3123])[0] for rows in wins]},
        'clark': {'init': [selected(rows) for rows in rows_init], 'mode_2': selected(clark_mode),
                  'mode_counts': [len(rows) for rows in rows_mode],
                  'init_counts': [len(rows) for rows in rows_init],
                  'start': selected(clark_rows(raw, 0x5770)),
                  'stop': selected(clark_rows(raw, 0x5784)),
                  'mode_2_cid_dt_decode': [list(raw[0x5fd1 + 3*i:0x5fd4 + 3*i]) for i in range(raw[0x5fd0])]},
        'mode_comparison': {'clark_unique_registers': len(clark_dict), 'windows_unique_registers': len(win_dict),
                            'common_equal': sum(clark_dict[a] == win_dict[a] for a in common),
                            'common_different': sum(clark_dict[a] != win_dict[a] for a in common)},
        'unicorn': [replay_mode(disabled, 0), replay_mode(enabled, 1)],
        'unicorn_temperature_writes': temperature_writes(),
        'temperature_samples': temperature_samples(),
    }, indent=2))


if __name__ == '__main__':
    main()
