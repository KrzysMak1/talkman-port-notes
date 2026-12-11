"""Read-only ARM32 PE string-reference audit of stock camera drivers."""
import pathlib
import struct
import sys
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB
from capstone.arm import ARM_OP_IMM, ARM_OP_MEM, ARM_REG_PC

src, dst = map(pathlib.Path, sys.argv[1:3])
b = src.read_bytes()
pe = struct.unpack_from('<I', b, 0x3c)[0]
assert b[pe:pe+4] == b'PE\0\0'
machine, count = struct.unpack_from('<HH', b, pe+4)
assert machine == 0x1c4, hex(machine)
opt_size = struct.unpack_from('<H', b, pe+20)[0]
opt = pe+24
assert struct.unpack_from('<H', b, opt)[0] == 0x10b
base = struct.unpack_from('<I', b, opt+28)[0]
sections = []
for i in range(count):
    off = opt+opt_size+i*40
    name = b[off:off+8].rstrip(b'\0').decode()
    vs, va, size, raw = struct.unpack_from('<4I', b, off+8)
    flags = struct.unpack_from('<I', b, off+36)[0]
    sections.append((name, base+va, b[raw:raw+size], flags))

def read(address, count=4):
    for name, start, data, flags in sections:
        if start <= address < start+len(data):
            return data[address-start:address-start+count]
    return b''

def string(address):
    raw = read(address, 400).split(b'\0')[0]
    return raw.decode() if len(raw)>=5 and all(32<=x<127 for x in raw) else ''

md = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
md.detail = md.skipdata = True
lines = []
for name, start, data, flags in sections:
    if not flags & 0x20000000:
        continue
    low = {}
    lines.append(f'\nSECTION {name} base={start:08x}')
    for ins in md.disasm(data, start):
        note = ''
        if ins.id:
            ops = ins.operands
            if ins.mnemonic == 'movw' and len(ops)==2 and ops[1].type==ARM_OP_IMM:
                low[ops[0].reg] = (ops[1].imm, ins.address)
            if ins.mnemonic == 'movt' and len(ops)==2 and ops[1].type==ARM_OP_IMM:
                old = low.get(ops[0].reg)
                if old and ins.address-old[1]<64:
                    address = old[0] | (ops[1].imm<<16)
                    text = string(address)
                    if text:
                        note = f' ; {address:08x} {text}'
            if ins.mnemonic == 'ldr' and len(ops)==2 and ops[1].type==ARM_OP_MEM and ops[1].mem.base==ARM_REG_PC:
                literal = read(((ins.address+4)&~3)+ops[1].mem.disp)
                if len(literal)==4:
                    address = int.from_bytes(literal,'little')
                    text = string(address)
                    if text:
                        note = f' ; {address:08x} {text}'
        lines.append(f'{ins.address:08x}: {ins.mnemonic:10s} {ins.op_str}{note}')
dst.write_text('\n'.join(lines)+'\n')
print(src.name, len(lines), 'instructions; image base', hex(base))
