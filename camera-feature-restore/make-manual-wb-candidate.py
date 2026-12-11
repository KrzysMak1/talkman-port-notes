"""Exact Clark manual-RGB adapter: keep actual gains, mark derived CCT unknown.

This donor has no gains-to-CCT callback (live call at13d68 jumped toNULL).
The manual RGB values are already stored at4888/488c/4890 and are consumed by
the existing manual ISP-update and bus-metadata paths. Only the unsupported
derived-CCT call is replaced. No automatic WB, image bytes or sensor writes
are synthesized. CCT mode still needs its own implementation and is untested.
"""
import hashlib
import json
import pathlib
import struct
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB

root = pathlib.Path(__file__).resolve().parent
src = root.parent/'research/clark-vendor/proprietary/vendor/lib/libmmcamera2_stats_modules.so'
out = root/'manual-wb-candidate'
out.mkdir(exist_ok=True)
b = src.read_bytes()
assert hashlib.sha256(b).hexdigest() == 'cc31eeb3a4aaec594c98eea16a1d9a610320448b90b737d48b15619b59d12d93'
assert b[:7] == b'\x7fELF\x01\x01\x01' and struct.unpack_from('<H',b,18)[0]==40
phoff = struct.unpack_from('<I',b,28)[0]
phsize, phnum = struct.unpack_from('<HH',b,42)
loads = [struct.unpack_from('<8I',b,phoff+phsize*i) for i in range(phnum)]
def offset(va, size):
    matches = [off+va-base for kind,off,base,pa,n,mem,flags,align in loads
               if kind==1 and base<=va and va+size<=base+n]
    assert len(matches)==1
    return matches[0]

va = 0x13d66
pos = offset(va,4)
assert b[offset(0x13d60,12):offset(0x13d60,12)+12].hex() == '009754f80e606069b04765e3'
original = b[pos:pos+4]
# movs r0,#0; str r0,[r7] -- r7 is the derived float-CCT output location.
replacement = bytes.fromhex('00203860')
md = Cs(CS_ARCH_ARM,CS_MODE_THUMB)
decode = lambda data:[dict(address=hex(i.address),mnemonic=i.mnemonic,operands=i.op_str)
                     for i in md.disasm(data,va)]
assert [(i.mnemonic,i.op_str) for i in md.disasm(original,va)] == [('ldr','r0, [r4, #0x14]'),('blx','r6')]
assert [(i.mnemonic,i.op_str) for i in md.disasm(replacement,va)] == [('movs','r0, #0'),('str','r0, [r7]')]
patched = b[:pos]+replacement+b[pos+4:]
assert len(patched)==len(b) and sum(x!=y for x,y in zip(b,patched))==4
(out/src.name).write_bytes(patched)
(out/'manifest.json').write_text(json.dumps(dict(
    source=str(src),source_sha256=hashlib.sha256(b).hexdigest(),
    candidate_sha256=hashlib.sha256(patched).hexdigest(),bytes=len(b),
    virtual_address=hex(va),file_offset=pos,before_hex=original.hex(),
    after_hex=replacement.hex(),before_instructions=decode(original),
    after_instructions=decode(replacement),
    validation='OFFLINE_ONLY_UNTIL_REAL_MANUAL_GAIN_CAPTURE',
    unavailable_derived_CCT=0,automatic_white_balance_unchanged=True),indent=2)+'\n')
print('PASS: four-byte adapter created; exact original and replacement decoded')
