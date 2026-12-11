#!/usr/bin/env python3
"""Single-source verification for the mode-2 patch and optional R02 proposal."""
import os
from pathlib import Path
import shlex
import subprocess
import sys

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parent
ANDROID = WORK / 'android-19'
BUILD = OUT / 'build'
KOBJ = ANDROID / 'out/target/product/talkman/obj/KERNEL_OBJ'
KSRC = Path('android-19/kernel/mmo/msm8994')
SENSOR = Path('android-19/device/msft/talkman/camera/sensors/imx230_long_exposure')
sys.path.insert(0, str(OUT / 'tools'))
from sensor_registers import CLARK, REAR, Sensor
from replay_pdaf import load_elf
from elftools.elf.elffile import ELFFile


def run(cmd, cwd=WORK, **opts):
    return subprocess.run(cmd, cwd=cwd, env={**os.environ, 'TMPDIR': str(BUILD)}, check=True, **opts)


def dry_run(patch):
    with patch.open() as stream:
        run(('patch', '-p1', '--dry-run', '--fuzz=0'), stdin=stream)


def compile_wrapper():
    clang = ANDROID / 'prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang'
    sysroot = ANDROID / 'out/soong/ndk/sysroot'
    run((clang, '--target=armv7a-linux-androideabi29', f'--sysroot={sysroot}', '-fPIC',
         '-Os', '-Wall', '-Wextra', '-Werror', '-ffp-contract=off', f'-I{SENSOR}',
         '-Iandroid-19/system/core/libcutils/include', '-c',
         OUT / 'src' / SENSOR / 'imx230_longexp_wrapper.c', '-o',
         BUILD / 'imx230_longexp_wrapper.o'))
    print('PASS imx230_longexp_wrapper ARM32', flush=True)


def compile_kernel():
    rel = Path('drivers/media/platform/msm/camera_v2/sensor/msm_sensor.c')
    cmd_file = KOBJ / rel.parent / '.msm_sensor.o.cmd'
    cmdline = cmd_file.read_text().splitlines()[0].split(' := ', 1)[1]
    cmd = [part for part in shlex.split(cmdline) if not part.startswith('-Wp,-MD,')]
    assert cmd[-3] == '-o' and Path(cmd[-1]).name == rel.name
    for label, src_tree in [('baseline', WORK), ('proposed', OUT / 'src')]:
        cmd[-1] = str(src_tree / KSRC / rel)
        cmd[-2] = str(BUILD / f'msm_sensor-temp-{label}.o')
        result = run(cmd, KOBJ, text=True, capture_output=True)
        assert not result.stderr, result.stderr
        print(f'PASS msm_sensor {label} GCC AArch64 rc={result.returncode} stderr={result.stderr!r}', flush=True)


def replay_wrapper():
    clang = ANDROID / 'prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang'
    elf = BUILD / 'pdaf-wrapper-probe.elf'
    run((clang, '--target=armv7a-linux-androideabi29',
         f'--sysroot={ANDROID / "out/soong/ndk/sysroot"}', '-fuse-ld=lld',
         '-nostdlib', '-mthumb', '-fPIE', '-pie', '-fno-builtin', '-fno-stack-protector',
         '-ffunction-sections', '-fdata-sections', '-fvisibility=hidden',
         '-Os', '-Wall', '-Wextra', '-Werror', '-Wl,--gc-sections,-e,run_pdaf_probe',
         f'-I{OUT / "src" / SENSOR}', f'-I{SENSOR}',
         '-Iandroid-19/system/core/libcutils/include',
         OUT / 'tests/pdaf_wrapper_probe.c', '-o', elf))
    with elf.open('rb') as image:
        entry = ELFFile(image).header.e_entry
    d = Sensor(REAR)
    clark, candidate = 0x60000000, 0x61000000
    load_elf(d, CLARK, clark)
    # Standalone test PIE has no imports. Map its load segments directly.
    d.u.mem_map(candidate, 0x20000)
    with elf.open('rb') as image:
        for segment in ELFFile(image).iter_segments():
            if segment['p_type'] == 'PT_LOAD' and segment['p_filesz']:
                d.u.mem_write(candidate + segment['p_vaddr'], segment.data())
    library = clark + 0x6008
    resolutions = library + 0xb84
    pdaf_offset = 0xc70 + 2 * 56 + 0x2c
    baseline = bytes(d.u.mem_read(library, 0x1900))
    assert d.r32(resolutions + 10 * 20) == 7
    for properties, enable, invalid_lut, duplicate in (
            (0, False, False, False), (2, False, False, False),
            (1, True, False, False), (3, True, False, False),
            (3, False, True, False), (3, True, False, True)):
        d.u.mem_write(library, baseline)
        if invalid_lut:
            d.u.mem_write(library + 0xea4 + 2 * 140 + 17, b'\x00')
        initial_tables = []
        for mode in range(7):
            desc = resolutions + mode * 20
            ptr = d.r32(desc)
            count = int.from_bytes(d.u.mem_read(desc + 4, 2), 'little')
            initial_tables.append((ptr, count, bytes(d.u.mem_read(ptr, count * 8))))
        if duplicate:
            # Last mode must also validate before *any* descriptor is changed.
            d.u.mem_write(initial_tables[-1][0], b'\x23\x31')
        assert d.call(candidate + entry, library, properties) == 0
        assert d.r32(library + pdaf_offset) == enable
        for mode, (ptr, count, original) in enumerate(initial_tables):
            desc = resolutions + mode * 20
            current = d.r32(desc)
            size = int.from_bytes(d.u.mem_read(desc + 4, 2), 'little')
            if properties == 3 and not invalid_lut and not duplicate:
                assert current != ptr and size == count + 1
                assert bytes(d.u.mem_read(current, size * 8)) == (
                    original + bytes((0x23, 0x31, mode == 2, 0, 0, 0, 0, 0)))
            else:
                assert current == ptr and size == count
        if duplicate:
            d.u.mem_write(initial_tables[-1][0], initial_tables[-1][2])
    print('PASS PDAF wrapper ARM32 in Unicorn: default-off, both gates, reject mismatch, all 7 Clark mode tables')


def main():
    BUILD.mkdir(exist_ok=True)
    dry_run(OUT / 'patches/04-pdaf-bottom.patch')
    dry_run(OUT / 'proposals/03-sensor-temperature-kernel.patch')
    compile_wrapper()
    replay_wrapper()
    compile_kernel()
    oracle = run((sys.executable, '-B', OUT / 'tools/sensor_registers.py'), capture_output=True).stdout
    assert oracle == (OUT / 'evidence/sensor-registers.json').read_bytes()
    print('PASS Unicorn mode bits, temperature writes and byte comparisons')


if __name__ == '__main__':
    main()
