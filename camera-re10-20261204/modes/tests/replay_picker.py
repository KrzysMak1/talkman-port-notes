"""Install the compiled callback and run it against the actual Clark picker."""
import os
from pathlib import Path
import struct
import subprocess
import sys

out = Path(__file__).resolve().parents[1]
work = out.parents[1]
sys.path.insert(0, str(work / 'camera-re5-20261130/tools'))
from sensor_registers import CLARK, REAR, Sensor
from replay_pdaf import load_elf, ret
from elftools.elf.elffile import ELFFile
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_R1

android = work / 'android-19'
original = android / 'device/msft/talkman/camera/sensors/imx230_long_exposure'
candidate = out / 'src' / original.relative_to(work)
clang = android / 'prebuilts/clang/host/linux-x86/clang-r416183b1'
build = out / 'build'
image = build / 'picker-probe.elf'
builtins, = (clang / 'lib64/clang').glob('*/lib/linux/libclang_rt.builtins-arm-android.a')
subprocess.run([clang/'bin/clang', '--target=armv7a-linux-androideabi29',
                f'--sysroot={android/"out/soong/ndk/sysroot"}', '-fuse-ld=lld',
                '-nostdlib', '-mthumb', '-fPIE', '-pie', '-fno-builtin',
                '-fno-stack-protector', '-Os', '-Wall', '-Wextra', '-Werror',
                '-Wl,-e,run_picker_probe', f'-I{original}', f'-I{candidate}',
                f'-I{android/"system/core/libcutils/include"}', out/'tests/picker_probe.c',
                candidate/'winmodes.c', original/'windows_geometry.c', builtins, '-o', image],
               cwd=work, env={**os.environ, 'TMPDIR': str(build)}, check=True)

base, probe = 0x60000000, 0x61000000

def fixture(flags, corrupt=None):
    d = Sensor(REAR)
    load_elf(d, CLARK, base)
    d.u.mem_map(probe, 0x20000)
    with image.open('rb') as binary:
        elf = ELFFile(binary)
        entry = probe + elf.header.e_entry
        for segment in elf.iter_segments():
            if segment['p_type'] == 'PT_LOAD' and segment['p_filesz']:
                d.u.mem_write(probe + segment['p_vaddr'], segment.data())
    lib, ops = base + 0x6008, base + 0x9c18
    # RE3 loader resolves R_ARM_RELATIVE. Relocation 0x9c1c is R_ARM_ABS32.
    assert d.r32(ops+4) == 0
    d.w32(ops+4, base+0xe39)
    assert (d.r32(lib+0x1734), d.r32(ops), d.r32(ops+4), d.r32(ops+8)) == (
            ops, base+0x1711, base+0xe39, base+0x189d)
    if corrupt == 'callback':
        d.w32(ops, base+0x1713)
    if corrupt == 'table':
        d.w32(lib+0xb84+6*20, 0)
    if corrupt == 'pdaf':
        d.w32(lib+0xc70+2*56+44, 1)
    if corrupt == 'fll':
        # The first/only 0x0341 pair in mode2.
        setting = lib+0xb84+2*20
        ptr = d.r32(setting)
        count = struct.unpack('<H',d.u.mem_read(setting+4,2))[0]
        for n in range(count):
            if struct.unpack('<H',d.u.mem_read(ptr+n*8,2))[0] == 0x0341:
                d.u.mem_write(ptr+n*8+2, b'\x00')
                break
        else:
            raise AssertionError('missing FLL')
    before = bytes(d.u.mem_read(ops, 16))
    assert d.call(entry, lib, base, flags) == 0
    after = bytes(d.u.mem_read(ops, 16))
    assert before[4:] == after[4:]
    if not flags & 1 or corrupt in ('callback', 'table'):
        assert before == after
    else:
        assert before != after
    d.w32(base + 0x5f88, d.alloc(4))
    def property_get(u, *_):
        u.mem_write(u.reg_read(UC_ARM_REG_R1), b'0\0')
        ret(u, 1)
    d.u.hook_add(UC_HOOK_CODE, property_get, begin=base+0xca0, end=base+0xca0)
    for thunk in (0xc7c, 0xcac):
        d.u.hook_add(UC_HOOK_CODE, lambda u, *_: ret(u), begin=base+thunk, end=base+thunk)
    return d

def pick(d, width, height, mask, hfr=0, fps=30.0, fixed=0.0):
    context, holder, state, result = (d.alloc(n) for n in (8,8,0x200,4))
    d.w32(context, holder)
    d.w32(holder+4, base+0x6008)
    d.w32(context+4, state)
    d.u.mem_write(state+0x188, struct.pack('<HH',width,height))
    d.u.mem_write(state+0x1a4, struct.pack('<f',fps))
    d.u.mem_write(state+0x1b8, struct.pack('<II',mask,hfr))
    d.u.mem_write(state+0x38, struct.pack('<ff',fixed,fixed))
    assert d.call(d.r32(base+0x9c18), context, result) == 0
    return d.r32(result)

fixture(5,'callback')
fixture(1,'table')
assert pick(fixture(6),5344,3008,0x00a) == 0
assert pick(fixture(3),5344,3008,0x00a) == 0  # Geometry has not run.
for bad in ('pdaf','fll'):
    assert pick(fixture(7,bad),5344,3008,0x00a) == 0
d = fixture(7)
assert pick(d,5344,3008,0x00a) == 2
assert pick(d,5344,3008,0x10a) == 0
assert pick(d,5344,3008,0x00a,fps=60.0) == 0
assert pick(d,5344,3008,0x00a,hfr=1) == 0
assert pick(d,3840,2160,0x81a) == 2
assert pick(d,4992,3744,0x00a,fixed=30.0) == 2  # FullRAW prevents override.
assert pick(fixture(5),4992,3744,0x00a,fixed=30.0) == 0
print("PASS ARM32 Unicorn: genuine Clark callback, property, geometry, RAW/HFR/PDAF/FLL guards")
