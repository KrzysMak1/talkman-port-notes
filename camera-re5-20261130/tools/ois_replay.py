#!/usr/bin/env python3
"""Replay the original SMIApp OIS dispatcher with I2C and delay boundaries hooked."""
import json
from pathlib import Path
import struct
import sys

WORK = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(WORK / p) for p in (
    'camera-re-20261129/r01', 'camera-re3-20261130/tools',
    'camera-resume-20261104/nvm', 'windows-rear-camera-20261030/pythonlib',
    'windows-rear-camera-20261030/parser-port', 'windows-ref-tools/re')]
from decode import DCC, parse_dcc, sha
from pedis import PE
from primary_runtime import Decoder
from replay_pdaf import ret
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2,
                               UC_ARM_REG_R3, UC_ARM_REG_SP)

SENSOR = DCC.parent / 'qccamrearsensor_primarySMIApp8992.sys'
DCC_PATH = DCC / '0AEACA05.dcc'


def run():
    raw = DCC_PATH.read_bytes()
    inventory = parse_dcc(raw)
    sensor = Decoder(SENSOR)
    pe = PE(SENSOR)
    u = sensor.u
    events = []
    fail_at = None
    ready_value = 1

    def hook(address, fn):
        u.hook_add(UC_HOOK_CODE, fn, begin=address, end=address)

    def bus(_u, _addr, _size, _arg, read):
        slave, register, address_size, count, sp = (u.reg_read(reg) for reg in (
            UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3, UC_ARM_REG_SP))
        assert (slave, address_size) == (0x7c, 2)
        addr = sensor.r32(sp + 4)
        if read:
            assert (register, count) == (0x0524, 1)
            events.append(['poll-read', f'{register:04x}', f'{ready_value:02x}'])
            u.mem_write(addr, bytes([ready_value]))
        else:
            data = bytes(u.mem_read(addr, count))
            events.extend(['write', f'{register + i:04x}', f'{v:02x}'] for i, v in enumerate(data))
        ret(u, 5 if register == fail_at else 0)

    hook(0x41f458, lambda *_: ret(u))
    hook(0x40b88c, lambda *_: ret(u))
    hook(0x40b5f4, lambda *args: bus(*args, False))
    hook(0x40b594, lambda *args: bus(*args, True))

    config = sensor.alloc(0x200)
    sensor.w32(0x83b3ac, config)
    sensor.w32(config + 0x148, 1)
    u.mem_write(config + 0x164, struct.pack('<H', 0xeaca))
    u.mem_write(config + 0x16d, b'\x0a')
    sensor.w32(0x83a3d0, 4)  # firmware-ready fixture
    arg = sensor.alloc(4)
    result = {}
    for tag in range(0x14, 0x1a):
        offset, block = inventory[tag]
        buf = sensor.alloc(len(block))
        u.mem_write(buf, block)
        entry = 0x83a5e0 + (tag - 4) * 8
        sensor.w32(entry, buf)
        u.mem_write(entry + 4, struct.pack('<H', len(block) // 3 - 1))

    for mode, name, tag in ((0, 'wizjer', 0x15), (1, 'zdjęcie', 0x17),
                            (2, 'wideo', 0x16), (3, 'standby', 0x14)):
        offset, block = inventory[tag]
        sensor.w32(0x460d9c, 3 if mode != 3 else 0)
        sensor.w32(arg, mode)
        events.clear()
        assert sensor.call(0x40decc, arg, 0, 0) == 0
        expected = [
            ['poll-read' if block[i:i+2] == b'\x05\x24' else 'write',
             block[i:i+2].hex(), f'{block[i+2]:02x}']
            for i in range(0, len(block) - 3, 3)]
        poll = [['poll-read', '0524', '01']]
        assert events == (expected if mode == 3 else poll + expected), (name, events)
        result[name] = dict(mode=mode, dcc_block=f'{tag:04x}', dcc_file_offset=hex(offset), events=events[:])

    transitions = []
    for previous, mode in ((0, 1), (0, 2), (1, 0), (2, 0), (2, 1), (2, 3)):
        sensor.w32(0x460d9c, previous)
        sensor.w32(arg, mode)
        events.clear()
        assert sensor.call(0x40decc, arg, 0, 0) == 0
        transitions.append(dict(previous=previous, requested=mode, events=events[:]))

    events.clear()
    sensor.w32(arg, 2)
    sensor.w32(0x460d9c, 3)
    fail_at = 0x0521
    assert sensor.call(0x40decc, arg, 0, 0) == 5
    assert events[-1] == ['write', '0521', '06']
    result['write_error'] = events[:]
    fail_at = None
    ready_value = 0
    events.clear()
    rc = sensor.call(0x416320)
    assert rc == 0 and len(events) == 99
    result['poll_without_ready'] = dict(rc=rc, reads=len(events))
    return dict(input_sha256={DCC_PATH.name: sha(raw), SENSOR.name: sha(pe.b)},
                file_offsets={hex(va): hex(pe.off(va)) for va in
                              (0x40decc, 0x4138dc, 0x414bcc, 0x416320)},
                cases=result, transitions=transitions)


if __name__ == '__main__':
    print(json.dumps(run(), ensure_ascii=False, indent=2))
