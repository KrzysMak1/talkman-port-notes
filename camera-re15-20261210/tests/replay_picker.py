"""Install the compiled callback and run it against the actual Clark picker."""
import os
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

out = Path(__file__).resolve().parents[1]
work = out.parent
sys.path.insert(0, str(work / 'camera-re5-20261130/tools'))
from sensor_registers import CLARK, REAR, Sensor, DCC_FILE, parse_dcc
from replay_pdaf import load_elf, ret
from elftools.elf.elffile import ELFFile
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_R1

android = work / 'android-19'
original = android / 'device/msft/talkman/camera/sensors/imx230_long_exposure'
clang = android / 'prebuilts/clang/host/linux-x86/clang-r416183b1'
scratch = tempfile.TemporaryDirectory(prefix='talkman-re14-replay.', dir='/tmp')
build = Path(scratch.name)
image = build / 'picker-probe.elf'
builtins, = (clang / 'lib64/clang').glob('*/lib/linux/libclang_rt.builtins-arm-android.a')
subprocess.run([clang/'bin/clang', '--target=armv7a-linux-androideabi29',
                f'--sysroot={android/"out/soong/ndk/sysroot"}', '-fuse-ld=lld',
                '-nostdlib', '-mthumb', '-fPIE', '-pie', '-fno-builtin',
                '-fno-stack-protector', '-Os', '-Wall', '-Wextra', '-Werror',
                '-Wl,-e,run_picker_probe', f'-I{original}',
                f'-I{android/"system/core/libcutils/include"}', out/'tests/picker_probe.c',
                original/'winmodes.c', original/'windows_geometry.c', builtins, '-o', image],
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
    dcc_ptr = 0
    if flags & 8 and corrupt != 'missing':
        data = bytearray(DCC_FILE.read_bytes()[:0x1600])
        if corrupt == 'dcc':
            data[0x0b8f] ^= 1
        dcc_ptr = d.alloc(len(data))
        d.u.mem_write(dcc_ptr, bytes(data))
    before = bytes(d.u.mem_read(ops, 16))
    assert d.call(entry, lib, base, flags, dcc_ptr) == 0
    after = bytes(d.u.mem_read(ops, 16))
    assert before[4:] == after[4:]
    if not flags & 9 or corrupt in ('callback', 'table', 'dcc', 'missing', 'incomplete', 'sensor', 'lock'):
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

def pick(d, width, height, mask, hfr=0, fps=30.0, fixed=0.0, hdr=0):
    context, holder, state, result = (d.alloc(n) for n in (8,8,0x200,4))
    d.w32(context, holder)
    d.w32(holder+4, base+0x6008)
    d.w32(context+4, state)
    d.u.mem_write(state+0x188, struct.pack('<HH',width,height))
    d.u.mem_write(state+0x1a4, struct.pack('<f',fps))
    d.u.mem_write(state+0x1b8, struct.pack('<II',mask,hfr))
    d.w32(state+0x1c4, hdr)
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

lib = base + 0x6008
clark = fixture(6)
assert clark.u.mem_read(lib + 0xea0, 2) == b'\x07\0'
blocks = parse_dcc(DCC_FILE.read_bytes())
for corrupt in ('dcc', 'missing', 'incomplete', 'sensor', 'lock'):
    # No absolute callback or table publication on failure.
    flags = {'incomplete': 10, 'lock': 46, 'sensor': 78}.get(corrupt, 14)
    d = fixture(flags, corrupt)
    assert d.u.mem_read(lib + 0xea0, 2) == b'\x07\0'
    assert d.r32(base + 0x9c18) == base + 0x1711

def regs(d, slot):
    setting = lib + 0xb84 + 20 * slot
    ptr = d.r32(setting)
    count, = struct.unpack('<H', d.u.mem_read(setting + 4, 2))
    return {a: v for a, v, _ in struct.iter_unpack('<HHI', d.u.mem_read(ptr, 8 * count))}

for phase in (0, 1):
    d = fixture(14 | phase * 16)
    assert d.u.mem_read(lib + 0xea0, 2) == b'\x0a\0'
    assert pick(d, 1440, 1080, 0xc02) == 8
    assert pick(d, 1920, 1080, 0x802) == 7
    assert pick(d, 4992, 3744, 0x80a) == 9
    assert pick(d, 4992, 3744, 0x80a, hdr=1) == 5
    assert pick(d, 1920, 1080, 0x802, hdr=1) == 5
    assert pick(d, 5344, 3008, 0x80a) == 2
    assert pick(d, 5344, 3008, 0x90a) < 7
    assert pick(d, 5344, 3744, 0x10a) == 0
    assert pick(d, 3840, 2160, 0x81a) < 7
    assert pick(d, 1920, 1080, 0x802, fps=60) < 7
    for dcc_id, slot, binning, geometry in (
            (2, 2, 1, (112, 16, 320, 248)),
            (3, 9, 1, (0, 0, 312, 312)),
            (11, 7, 2, (56, 32, 160, 120)),
            (12, 8, 2, (32, 24, 152, 152))):  # RE15: pitch %8, origin %4
        tables = regs(d, slot)
        source = regs(clark, 0 if dcc_id == 3 else 2)
        _, data = blocks[0xff00 + dcc_id - 1]
        dcc = dict(struct.iter_unpack('>HB', data[:-3]))
        for address in (*range(0x344, 0x350), *range(0x408, 0x410),
                        0x112, 0x113, 0x114, 0x900, 0x901, 0x902, 0x3013):
            assert tables[address] == dcc[address], (dcc_id, hex(address))
        # 0309 (OPPXCK_DIV) is the output bits per pixel: 8 for DPCM, else Clark's 10.
        # The default variant also moves the OP PLL to the Windows OP point (see README).
        moved = {0x309: 8, 0x30e: 0x01, 0x30f: 0x7c, 0x820: 0x0b, 0x821: 0xe0} if binning == 2 else {}
        for address in (*range(0x340, 0x344), *range(0x301, 0x311), *range(0x820, 0x824)):
            assert tables.get(address) == moved.get(address, source.get(address)), (dcc_id, hex(address))
        assert tables[0x309] == tables[0x113] == (8 if binning == 2 else 10), dcc_id
        assert tables[0x112] == 0x0a, dcc_id
        assert tables[0x3123] == phase
        # Finding 3: 0x3121 is written only with the phase grid; otherwise the
        # donor's value stays (no PDAF register change when nativepdaf=0).
        assert tables.get(0x3121) == (1 if phase else source.get(0x3121)), (dcc_id, phase)
        if phase:
            assert tables[0x31b0] == 0
            assert tuple(256*tables[a] + tables[a+1] for a in range(0x3150,0x3158,2)) == geometry
        assert d.r32(lib + 0xc70 + 56*slot + 44) == phase
        vc = bytes(d.u.mem_read(lib + 0xea4 + 140*slot + 12, 7))
        assert vc == (bytes.fromhex('03003005013602') if binning == 2
                      else bytes.fromhex('03002b02013602')), vc.hex()
print("PASS RE14 ARM32 on Clark ELF: four DCC programs, 24 MHz PLL guards, selector, CSI routing, PDAF isolation, atomic fallback")


# ---- v26 CAMIF fix: output pixel divider, preview variants, fail-safe -------------
elf_symbols = {}
with image.open('rb') as binary:
    for symbol in ELFFile(binary).get_section_by_name('.symtab').iter_symbols():
        elf_symbols[symbol.name] = symbol['st_value']

def probe_state(d):
    raw = bytes(d.u.mem_read(probe + elf_symbols['probe_state'], 20 + 64))
    threads, unlink_pending, unlink_failed, pending_exists, failed_exists = struct.unpack('<5I', raw[:20])
    text = lambda b: b.split(b'\0')[0].decode()
    return dict(threads=threads, unlink_pending=unlink_pending, unlink_failed=unlink_failed,
                pending=text(raw[20:52]) if pending_exists else None,
                failed=text(raw[52:84]) if failed_exists else None)

VARIANT = {'default': 0, 'dpcm': 1, 'dpcm_clark': 2, 'raw10': 3, 'off': 4, 'bogus': 5}
BASE = 14  # winmodes + geometry + nativemodes

def install(variant='default', extra=0):
    return fixture(BASE | extra | VARIANT[variant] << 10)

def dcc_block(dcc_id):
    return dict(struct.iter_unpack('>HB', blocks[0xff00 + dcc_id - 1][1][:-3]))

def vc_of(d, slot):
    return bytes(d.u.mem_read(lib + 0xea4 + 140*slot + 12, 7))

DPCM_VC, RAW_VC = bytes.fromhex('03003005013602'), bytes.fromhex('03002b02013602')
OP_DPCM = {0x30e: 0x01, 0x30f: 0x7c, 0x820: 0x0b, 0x821: 0xe0}

# Every variant: 0309 follows the CSI output format (bits per pixel), stills stay Clark RAW10.
for variant in VARIANT:
    d = install(variant)
    assert d.u.mem_read(lib + 0xea0, 2) == b'\x0a\0', variant
    for slot in (2, 9):
        t = regs(d, slot)
        assert t[0x309] == 10 and t[0x112] == 0x0a and t[0x113] == 0x0a, (variant, slot)
        assert vc_of(d, slot) == RAW_VC
    for slot, dcc_id, raw_dcc in ((7, 11, 4), (8, 12, 5)):
        t, clark_t = regs(d, slot), regs(clark, 2)
        if variant in ('default', 'dpcm', 'dpcm_clark'):
            assert (t[0x112], t[0x113], t[0x309]) == (0x0a, 0x08, 8), (variant, slot)
            assert vc_of(d, slot) == DPCM_VC
            for a, v in OP_DPCM.items():
                assert t[a] == (v if variant != 'dpcm_clark' else clark_t[a]), (variant, slot, hex(a))
            # OP pixel clock: 24 MHz / 12 * MPY * 4 lanes / OPPXCK_DIV (Windows DCC 11/12: 379.2 MHz).
            mpy, link = 256 * t[0x30e] + t[0x30f], 256 * t[0x820] + t[0x821]
            op = 24e6 / t[0x30d] * mpy * 4 / t[0x309]
            assert variant == 'dpcm_clark' or (mpy == 380 and link == 4 * mpy * 2 and abs(op - 380e6) < 1e6), op
            assert variant != 'dpcm_clark' or abs(op - 710e6) < 1e6, op
        elif variant == 'raw10':
            # Windows DCC 4/5: the same window and binning in plain RAW10, dt 0x2b.
            w = dcc_block(raw_dcc)
            assert (t[0x112], t[0x113], t[0x309]) == (0x0a, 0x0a, 10), slot
            assert vc_of(d, slot) == RAW_VC
            for a in (*range(0x344, 0x350), *range(0x408, 0x410), 0x900, 0x901, 0x902):
                assert t[a] == w[a] == dcc_block(dcc_id)[a], (slot, hex(a))
            for a in (*range(0x301, 0x311), *range(0x820, 0x824)):
                assert t.get(a) == clark_t.get(a), (slot, hex(a))
        else:  # off, bogus: inert duplicates of slot 2; Clark never selects them
            assert t == regs(d, 2) and vc_of(d, slot) == RAW_VC, (variant, slot)
    if variant in ('off', 'bogus'):
        for width, height, mask in ((1440, 1080, 0xc02), (1920, 1080, 0x802)):
            assert pick(d, width, height, mask) < 7, variant
        assert pick(d, 4992, 3744, 0x80a) == 9 and pick(d, 5344, 3008, 0x80a) == 2
        assert probe_state(d)['threads'] == 0
    else:
        assert pick(d, 1440, 1080, 0xc02) == 8 and pick(d, 1920, 1080, 0x802) == 7, variant
        assert pick(d, 4992, 3744, 0x80a) == 9 and pick(d, 5344, 3008, 0x80a) == 2

# Fail-safe: a binned pick arms the marker, stills do not.
d = install()
assert probe_state(d) == dict(threads=0, unlink_pending=0, unlink_failed=0, pending=None, failed=None)
assert pick(d, 4992, 3744, 0x80a) == 9 and pick(d, 5344, 3008, 0x80a) == 2
assert probe_state(d)['pending'] is None and probe_state(d)['threads'] == 0
assert pick(d, 1440, 1080, 0xc02) == 8
assert probe_state(d)['pending'] == 'dpcm' and probe_state(d)['threads'] == 1
d = install('raw10')
assert pick(d, 1920, 1080, 0x802) == 7 and probe_state(d)['pending'] == 'raw10'

# The previous daemon died inside the grace period (marker "dpcm" left behind):
# dpcm is blamed and stays off; the camera falls back to the legacy preview.
d = install('default', 128)
state = probe_state(d)
assert state['failed'] == 'dpcm' and state['pending'] is None and state['unlink_pending'] == 1, state
assert pick(d, 1440, 1080, 0xc02) < 7 and pick(d, 1920, 1080, 0x802) < 7
assert pick(d, 4992, 3744, 0x80a) == 9 and probe_state(d)['threads'] == 0
assert regs(d, 8) == regs(d, 2)
# A different variant gets its chance and clears the verdict; the record is kept for dpcm only.
d = install('raw10', 128)
state = probe_state(d)
assert state['failed'] is None and state['unlink_failed'] == 1, state
assert pick(d, 1440, 1080, 0xc02) == 8 and probe_state(d)['pending'] == 'raw10'
# Failed marker from an earlier run: same variant stays off, other variants are retried.
d = install('dpcm_clark', 256)
assert probe_state(d)['failed'] == 'dpcm_clark' and pick(d, 1440, 1080, 0xc02) < 7
d = install('default', 512)
assert probe_state(d)['failed'] is None and pick(d, 1440, 1080, 0xc02) == 8
# A crash with the variant switched to off must not poison anything.
d = install('off', 128)
assert pick(d, 1440, 1080, 0xc02) < 7
print("PASS RE14 CAMIF fix on Clark ELF: 0309 follows the output format, OP point 380 Mpixel/s, variants dpcm/dpcm_clark/raw10/off, guard trip and reset")
