#!/usr/bin/env python3
"""Run the RE5 ARM32 replay against all Seven Clark descriptors."""
import os
from pathlib import Path
import subprocess
import sys

out = Path(__file__).resolve().parents[1]
work = out.parents[1]
old = work / 'camera-re5-20261130'
sys.path[:0] = [str(old / 'tools')]
from sensor_registers import CLARK, REAR, Sensor
from replay_pdaf import load_elf
from elftools.elf.elffile import ELFFile

sensor = work / 'android-19/device/msft/talkman/camera/sensors/imx230_long_exposure'
android = work / 'android-19'
build = out / 'build'
source = Path(sys.argv[1]).resolve()
image = build / 'wrapper-probe.elf'
fixture = (old / 'tests/pdaf_wrapper_probe.c').read_text()
(build / 're5-shims.h').write_text(fixture.split('int run_pdaf_probe(', 1)[0])
red = source == sensor
command = [android / 'prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang',
           '--target=armv7a-linux-androideabi29', f'--sysroot={android / "out/soong/ndk/sysroot"}',
           '-fuse-ld=lld', '-nostdlib', '-mthumb', '-fPIE', '-pie', '-fno-builtin',
           '-fno-stack-protector', '-ffunction-sections', '-fdata-sections', '-fvisibility=hidden',
           '-Os', '-Wall', '-Wextra', '-Werror', '-Wl,--gc-sections,-e,run_pdaf_probe',
           f'-I{build}', f'-I{source}', f'-I{sensor}', f'-I{old / "tests"}',
           f'-I{android / "system/core/libcutils/include"}', out / 'tests/wrapper_probe.c',
           sensor / 'windows_geometry.c', '-o', image]
if red:
    command.insert(1, '-DPDAFALL_RED')
subprocess.run(command, cwd=work, env={**os.environ, 'TMPDIR': str(build)}, check=True)

d = Sensor(REAR)
clark, candidate = 0x60000000, 0x61000000
load_elf(d, CLARK, clark)
d.u.mem_map(candidate, 0x20000)
with image.open('rb') as binary:
    elf = ELFFile(binary)
    entry = candidate + elf.header.e_entry
    for segment in elf.iter_segments():
        if segment['p_type'] == 'PT_LOAD' and segment['p_filesz']:
            d.u.mem_write(candidate + segment['p_vaddr'], segment.data())

library = clark + 0x6008
baseline = bytes(d.u.mem_read(library, 0x1900))
res = library + 0xb84
lut = library + 0xea4 + 12

def table(size_ptr):
    ptr = d.r32(size_ptr)
    count = int.from_bytes(d.u.mem_read(size_ptr + 4, 2), 'little')
    return ptr, count, bytes(d.u.mem_read(ptr, count * 8))

def flag(mode):
    return d.r32(library + 0xc70 + 56 * mode + 0x2c)

for all_modes, corruption in ((1, None), (0, None), (1, 'lut'), (1, 'table')):
    d.u.mem_write(library, baseline)
    originals = [table(res + 20 * i) for i in range(7)]
    if corruption == 'lut':
        d.u.mem_write(lut + 140 * 6 + 5, b'\x12')
    if corruption == 'table':
        d.u.mem_write(originals[6][0], b'\x23\x31')
    before = bytes(d.u.mem_read(library, len(baseline)))
    result = d.call(entry, library, all_modes)
    if corruption:
        assert result != 0
        assert bytes(d.u.mem_read(library, len(before))) == before
    else:
        assert result == 0
        for i, (ptr, count, original) in enumerate(originals):
            actual_ptr, actual_count, actual = table(res + 20 * i)
            on = i != 4 if all_modes else i == 2
            assert actual_ptr != ptr and actual_count == count + 1
            assert actual == original + bytes((0x23, 0x31, on, 0, 0, 0, 0, 0)), f'3123 in mode {i}'
            if all_modes:
                assert flag(i) == on, f'PDAF flag in mode {i}'
    d.u.mem_write(originals[6][0], originals[6][2])
if not red:
    d.u.mem_write(library, baseline)
    assert d.call(entry, library, 2) == 0
    for i, size in ((0, (5344, 3744)), (1, (4992, 3744)), (2, (5344, 3008)), (5, (5344, 3008))):
        assert tuple(int.from_bytes(d.u.mem_read(library + 0xc70 + 56 * i + j, 2), 'little')
                     for j in (0, 2)) == size
    for i in range(7):
        assert table(res + 20 * i)[2].count(bytes((0x23, 0x31, i != 4, 0, 0, 0, 0, 0))) == 1
        assert flag(i) == (i != 4)
    print('PASS windowsgeometry=1/fullraw=1 together with the PDAF schedule')
print('PASS RE5 ARM32 replay: six PDAF tables and flags, HFR clear, RE5 delta, atomic reject of invalid LUT and table')
