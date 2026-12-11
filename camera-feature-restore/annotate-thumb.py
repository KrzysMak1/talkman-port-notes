#!/usr/bin/env python3
"""Local ARM32 ELF audit with literal-string references; does not modify ELF."""
import pathlib
import sys
from elftools.elf.elffile import ELFFile
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB
from capstone.arm import ARM_OP_MEM, ARM_OP_REG, ARM_OP_IMM, ARM_REG_PC

with open(sys.argv[1], 'rb') as f:
    elf = ELFFile(f)
    section = elf.get_section_by_name('.text')
    code, base = section.data(), section['sh_addr']
    segments = [(x['p_vaddr'], x.data()) for x in elf.iter_segments() if x['p_type'] == 'PT_LOAD']
    symbols = {int(x['st_value']) & ~1: x.name for x in elf.get_section_by_name('.dynsym').iter_symbols() if x['st_value']}

def read(address, count=4):
    for start, data in segments:
        if start <= address < start + len(data):
            return data[address-start:address-start+count]
    return b''

def string(address):
    b = read(address, 220).split(b'\0')[0]
    return b.decode() if len(b) > 3 and all(32 <= x < 127 for x in b) else ''

md = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
md.detail = md.skipdata = True
registers, lines = {}, []
for ins in md.disasm(code, base):
    if ins.address in symbols:
        lines.append('\n' + symbols[ins.address] + ':')
    note = ''
    if ins.id:
        ops = ins.operands
        if ins.mnemonic == 'ldr' and len(ops) == 2 and ops[1].type == ARM_OP_MEM and ops[1].mem.base == ARM_REG_PC:
            ptr = ((ins.address + 4) & ~3) + ops[1].mem.disp
            b = read(ptr)
            if len(b) == 4:
                registers[ops[0].reg] = (int.from_bytes(b, 'little'), ins.address)
        if ins.mnemonic == 'add' and len(ops) == 2 and ops[1].type == ARM_OP_REG and ops[1].reg == ARM_REG_PC and ops[0].reg in registers:
            value, where = registers[ops[0].reg]
            if ins.address - where < 80:
                ptr = (value + ins.address + 4) & 0xffffffff
                s = string(ptr)
                if s:
                    note = f' ; {ptr:08x} {s}'
        if ins.mnemonic in ('bl', 'blx', 'b', 'b.w') and len(ops) == 1 and ops[0].type == ARM_OP_IMM and ops[0].imm in symbols:
            note += ' ; ' + symbols[ops[0].imm]
    lines.append(f'{ins.address:08x}: {ins.mnemonic:10s} {ins.op_str}{note}')
pathlib.Path(sys.argv[2]).write_text('\n'.join(lines))
