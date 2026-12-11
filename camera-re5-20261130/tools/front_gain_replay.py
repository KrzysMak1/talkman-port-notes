#!/usr/bin/env python3
"""Compare the Ducati exposure callbacks with the original Windows gain routine."""

import argparse
import hashlib
import json
from pathlib import Path
import struct
import subprocess
import sys

WORK = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(WORK / 'windows-rear-camera-20261030/pythonlib'),
                str(WORK / 'camera-resume-20261104/nvm')]
from primary_runtime import Decoder
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import (UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_R1,
                               UC_ARM_REG_R2)

SENSOR = WORK / 'local-resources/extracted/windows-camera-dsp/qccamfrontsensor_secondarySMIApp8992.sys'


def return_to_caller(vm, *_):
    vm.reg_write(UC_ARM_REG_PC, vm.reg_read(UC_ARM_REG_LR))


def run_windows(total_q8_values):
    vm = Decoder(SENSOR)
    # Original signed and unsigned division runs. Skip only the debug writer.
    vm.u.hook_add(UC_HOOK_CODE, return_to_caller, begin=0x41f5c4, end=0x41f5c4)
    config = vm.alloc(0x200)
    vm.w32(0x83b3ac, config)
    smia = json.loads((WORK / 'camera-feature-restore/front-smia-readonly/register-words.json').read_text())
    limit_and_coef = [int(smia[f'{reg:04x}'], 16) for reg in range(0x84, 0x94, 2)]
    assert limit_and_coef == [0, 240, 16, 0, 0, 256, 65535, 256]
    vm.u.mem_write(config + 0x28, struct.pack('<7H', *limit_and_coef[:3], *limit_and_coef[4:]))
    # Safe Android bounds from real R08 results. SMIA direct digital mode.
    vm.u.mem_write(config + 0x48, struct.pack('<IHHH', 2, 256, 511, 1))
    vm.u.mem_write(config + 0x164, bytes.fromhex(smia['0016'])[::-1])
    vm.u.mem_write(config + 0x16d, bytes.fromhex(smia['0002'])[1:])
    out = vm.alloc(8)
    rows = []
    for total in total_q8_values:
        analog = min(total, 2048)
        digital = total * 256 // analog
        vm.call(0x412ea0, analog, out, out + 2, digital, out + 4, out + 6)
        actual_a, reg_a, actual_d, reg_d = struct.unpack('<4H', vm.u.mem_read(out, 8))
        assert actual_a == 65536 // (256 - reg_a) and actual_d == reg_d
        rows.append((reg_a, reg_d))
    return rows


def replay_orientation():
    vm = Decoder(SENSOR)
    vm.u.hook_add(UC_HOOK_CODE, return_to_caller, begin=0x41f5c4, end=0x41f5c4)
    config = vm.alloc(0x200)
    settings = vm.alloc(0xa0)
    vm.w32(0x83b3ac, config)
    vm.w32(0x831ecc + 0xa0, settings)
    writes = []

    def intercept(vm, *_):
        writes.append((vm.reg_read(UC_ARM_REG_R1), vm.reg_read(UC_ARM_REG_R2)))
        return_to_caller(vm)

    vm.u.hook_add(UC_HOOK_CODE, intercept, begin=0x40f0ec, end=0x40f0ec)
    result = []
    for wanted, expected in ((0, []), (1, [(0x0101, 1)]), (2, [(0x0101, 2)]),
                             (3, [(0x0101, 3)]), (7, []), (0, [(0x0101, 0)])):
        writes.clear()
        vm.w32(settings + 0x3c, wanted)
        vm.call(0x411084)
        assert writes == expected, (wanted, writes)
        result.append(dict(state=wanted, writes=[(hex(r), v) for r, v in writes]))
    return result


def native(binary, flag, inputs):
    raw = subprocess.check_output([binary, flag], input=inputs)
    gains = [tuple(map(int, row.split()[:2])) for row in raw.splitlines()]
    return raw, gains


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('baseline')
    parser.add_argument('candidate')
    args = parser.parse_args()
    total_q8 = range(256, 4097)
    vectors = [(t / 256, 80 + t % 100) for t in total_q8]
    # Exercise fractional round-down, unity, 8x and 16x and caps beyond 16x.
    fractions = [(1.067, 65527), (1.144, 1), (7.999, 300), (8.001, 300),
                 (15.999, 300), (16.5, 800), (128.0, 800)]
    vectors += fractions
    inputs = ''.join(f'{gain:.10f} {lines}\n' for gain, lines in vectors).encode()
    baseline, old_gains = native(args.baseline, '0', inputs)
    disabled, _ = native(args.candidate, '0', inputs)
    enabled, gains = native(args.candidate, '1', inputs)
    assert disabled == baseline, 'Default exposure callbacks changed'
    expected = run_windows([int(gain * 256) for gain, _ in vectors if gain <= 16])
    differences = [(vectors[i][0], list(old), list(win))
                   for i, (old, win) in enumerate(zip(old_gains, expected)) if old != win]
    for i, (got, win) in enumerate(zip(gains, expected)):
        assert got == win, (vectors[i], got, win)
    assert enabled.splitlines()[-2:] == baseline.splitlines()[-2:]
    assert len(differences) > 0
    print(json.dumps({
        'file': str(SENSOR.relative_to(WORK)),
        'file_sha256': hashlib.sha256(SENSOR.read_bytes()).hexdigest(),
        'va': '0x412ea0', 'file_offset': '0x122a0',
        'unicorn_windows_vs_native_cases': len(expected),
        'compared_i2c_gain_bytes': len(expected) * 10,
        'default_cases_equal': len(vectors),
        'baseline_different_cases': len(differences),
        'baseline_examples': differences[:12],
        'maximum_android_minus_windows_absolute': [max(abs(old[i] - win[i])
                for old, win in zip(old_gains, expected)) for i in range(2)],
        'orientation': dict(va='0x411084', file_offset='0x10484', cases=replay_orientation()),
    }, indent=2))


if __name__ == '__main__':
    main()
