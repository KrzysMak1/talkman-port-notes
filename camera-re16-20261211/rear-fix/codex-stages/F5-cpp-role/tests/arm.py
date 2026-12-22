"""Call the installed ARM32 load_chromatix in Unicorn, not just its host build."""
import re
import subprocess
from roles import OUT, V, FIVE, KEY, ON, LEGACY, P, expected, providers
from test_cpp_abi import (ArmPeEmulator, BIN_CORE, Clark, LIB, asf_clark,
                          asf_windows, callback, word)
import struct


def load(path, props):
    vm = Clark(path)  # zero load bias, so relative relocations already hold their targets
    assert vm.raw[:5] == b'\x7fELF\1' and vm.raw[18:20] == b'\x28\x00'
    elf = subprocess.check_output(['readelf', '-WSrs', path], text=True)
    entry = int(re.search(r'\d+: (\w+) +\d+ FUNC +GLOBAL .* load_chromatix$', elf, re.M)[1], 16)
    got = int(re.search(r'\.got +PROGBITS +(\w+) +\w+ 000008 ', elf)[1], 16)
    assert vm.read(got + 4, 4) == word(0)
    vm.write(got + 4, word(vm.alloc(4, word(0x12345678))))  # __stack_chk_guard
    logs = []

    def string(addr):
        return vm.read(addr, 128).split(b'\0')[0].decode()

    def getprop(key, out, *_):
        value = props.get(string(key), '').encode()
        vm.write(out, value + b'\0')
        return len(value)

    def log(_, tag, fmt, name):
        assert string(tag) == 'TalkmanCPP'
        logs.append((string(fmt), string(name)))
        return 0

    imports = {
        '__system_property_get': getprop,
        '__android_log_print': log,
        'strcmp': lambda a, b, *_: int(string(a) != string(b)),
        'memcpy': lambda dst, src, n, _: vm.write(dst, vm.read(src, n)) or dst,
        'memset': lambda dst, val, n, _: vm.write(dst, bytes([val & 255]) * n) or dst,
    }
    for slot, name in re.findall(r'^(\w+) +\w+ R_ARM_JUMP_SLOT +\w+ +(\w+)@', elf, re.M):
        if name in ('__cxa_finalize', '__stack_chk_fail'):
            continue
        target = vm.alloc(4)
        if name == 'pthread_once':
            vm.write(target, b'\x08\x47')  # bx r1: one getter call in a fresh VM
        else:
            callback(vm, target, imports[name])
        vm.write(int(slot, 16), word(target | 1))
    result = vm.call(entry)
    assert word(result) == vm.read(got, 4)
    return vm.read(result, 0x884c), logs


def packer(block):
    return asf_clark(Clark(LIB / 'libmmcamera2_cpp_module.so'), bytes(block))


def verify_packing(role, win, old, block):
    # Confirm the complete Clark ASF state, including the last two Q4 fields.
    previous, actual, reference = map(packer, (old, block, win))
    legacy = previous(1, 1)[0x28d:0x28f]
    for gain in (1, 1.5, 2, 2.7, 4.4, 8.8, 16, 19, 32):
        for scale in (.5, 1, 2):
            c = actual(gain, scale)
            assert c == reference(gain, scale), (role, gain, scale)
            assert c[0x28d:0x28f] == b'\0\0'
    print('PASS 27 Clark ASF states', role, 'Q4 P4/F5', legacy.hex(), '0000')


def verify_tail(win):
    # Change one input float at a time. Observe both binaries, independent of the header.
    for index in (0, 1):
        block = bytearray(win)
        offset = 0x1d9c + 4 * index
        struct.pack_into('<f', block, offset, 0.9375)
        clark = packer(block)(1, 1)
        windows = asf_windows(ArmPeEmulator(BIN_CORE), bytes(block))(1, 1)[0]
        assert clark[0x28d:0x28f] == windows[0xe:0x10] == bytes((15, 0) if not index else (0, 15))
        print('PASS ASF 0.9375 -> 15', hex(offset), 'Clark', hex(0x28d+index), 'Windows', hex(0xe+index))


win, donors = providers()
verify_tail(win)
for sensor, roles in [('mot_imx230', donors), ('ov5693', ('preview', 'video', 'snapshot', 'liveshot'))]:
    for role in roles:
        name = f'libchromatix_{sensor}_cpp_{role}.so'
        path = OUT / 'vendor/lib' / name
        raw = donors[role] if sensor == 'mot_imx230' else (V / 'proprietary/vendor/lib' / name).read_bytes()[0x3004:0x3004+0x884c]
        assert load(path, {}) == (raw, []), name
        block, logs = load(path, ON)
        if role in FIVE:
            assert block == expected(raw, win), name
            assert len(logs) == 1 and 'cpproles=1' in logs[0][0] and logs[0][1] == role
            assert load(path, {**ON, **LEGACY, P+'cppext': '1'}) == (block, logs)
            old, _ = load(path, {KEY: '0', P+'cppext': '2'})
            assert expected(old, win) == block
            verify_packing(role, win, old, block)
        else:
            assert (block, logs) == (raw, []), name
        print('PASS ARM32', name, 'Windows rows' if role in FIVE else 'unaffected')
