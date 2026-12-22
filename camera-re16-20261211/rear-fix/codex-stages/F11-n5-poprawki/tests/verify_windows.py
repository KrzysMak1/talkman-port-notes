"""Cross-check selected N4 claims against Thumb code at PE virtual addresses."""
from hashlib import sha256
from pathlib import Path
import struct

from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB
import pefile

cs = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
inputs = Path('w10m-emulator-20261214/inputs')
drivers = Path('local-resources/extracted/windows-camera-audio')


def check(path, digest, instructions, refs=()):
    got = sha256(path.read_bytes()).hexdigest()
    print(path.name, got)
    assert got.startswith(digest)
    pe = pefile.PE(str(path), fast_load=True)
    base = pe.OPTIONAL_HEADER.ImageBase
    image = pe.get_memory_mapped_image()
    for va, expected in instructions.items():
        off = va - base
        ins = next(cs.disasm(image[off:off+4], va, count=1))
        asm = ins.mnemonic + ' ' + ins.op_str
        print(f'{va:08x}', asm)
        assert asm == expected, expected
    for va, expected in refs:
        # MS ARMNT MOV32T relocation, a MOVW/MOVT pair pointing into .rdata.
        off = va - base
        lo, hi = cs.disasm(image[off:off+8], va)
        assert (lo.mnemonic, hi.mnemonic) == ('movw', 'movt')
        assert lo.op_str.split(',')[0] == hi.op_str.split(',')[0]
        address = int(lo.op_str.split('#')[1], 0) | (int(hi.op_str.split('#')[1], 0) << 16)
        assert image.startswith(expected.encode(), address - base)
        print(f'{va:08x} -> {address:08x}', expected)
    if path.name == 'LumiaDeviceMFT.dll':
        pd = next(s for s in pe.sections if s.Name.startswith(b'.pdata'))
        funcs = [base+(a & ~1) for a, _ in struct.iter_unpack('<II', pd.get_data()[:pd.Misc_VirtualSize])]
        assert 0x10007a14 in funcs and 0x10007a34 not in funcs


check(inputs/'windows-user-pipeline/LumiaDeviceMFT.dll', '90d9faa7940438d8', {
    0x10007a62: 'cmp r5, #2', 0x10007a7e: 'bl #0x100089f8',
    0x10007ab0: 'cmp r3, #3', 0x10007ab2: 'blo #0x10007b1a',
    0x10007abc: 'bl #0x10009f14', 0x10007ac4: 'bl #0x10008580',
    0x10007af6: 'bl #0x10008e9c', 0x10007dbe: 'mov.w r1, #0x3e8',
    0x1000cb58: 'movs r2, #1', 0x1000cbcc: 'movs r2, #0',
    0x1000902e: 'movs r2, #1', 0x10009036: 'ldr r3, [r3, #0x10]',
    0x1000b376: 'bl #0x1000b4f4', 0x1001b804: 'ldr r3, [r5, #0x60]',
    0x10029312: 'cbnz r5, #0x10029320', 0x1002931c: 'movs r4, #0',
    0x10029320: 'movs r4, #1'
}, [(0x10007a2c, 'CProcessor_Farc::OnProcessMessage'), (0x10008fe6, 'Analyzer_Gpu'),
    (0x1000cb50, 'InitializeDevice'), (0x1000cbc4, 'InitializeShaders'),
    (0x1001cfaa, 'CProcessor_Run3a::OnSetRichCaptureMode'),
    (0x10029266, 'NokiaVPSBracketing'), (0x100292e4, 'PhotoSequence'),
    (0x100292f8, 'VariablePhotoSequence'), (0x1002932c, '%s:%d ### INFO ### UseRawInput')])
check(inputs/'windows-user-pipeline/Icaros.dll', 'd30b51a1827f9af6', {}, [
    (0x100b81fc, 'CARCEngine::BeginTask'), (0x100b8a6e, 'CARCEngine::FeedImage'),
    (0x100b9796, 'CARCEngine::EndTask'), (0x100d8736, 'MultiFrame_RichCapture_Gpu'),
    (0x1012f830, 'CMultiFrameAlgorithm_RichCapture::Process')])
check(drivers/'qccamavs8992.sys', '501ba2af259a032e', {
    0x4ab74e: 'str.w r2, [r5, #0xc0]', 0x4a8cb6: 'ldr.w r2, [r0, #0xc0]',
    0x4a8cba: 'movs r1, #0', 0x4abfa4: 'str.w r3, [r6, #0x1c0]',
    0x4abfaa: 'str.w r3, [r6, #0x1c4]', 0x4a8d42: 'bl #0x42c364'})
check(drivers/'qccamisp8992.sys', '797e94a98bed0376', {
    0x40cbc8: 'cmp lr, r0', 0x40cbca: 'bls #0x40cc1a',
    0x40cc02: 'bhi #0x40cc10', 0x40cc0a: 'str.w lr, [sl, r1]',
    0x40cc0e: 'beq #0x40cc1a',
    0x418b54: 'movs r3, #0xc', 0x418b5e: 'str.w r3, [r0, #0xefc]',
    0x46ab08: 'movw r2, #0x2710', 0x46ab22: 'subs r2, r2, r4',
    0x46ab24: 'sbcs r3, r1', 0x46ab28: 'bl #0x40cb70'})
print('PASS Windows ARM instructions and literals')
