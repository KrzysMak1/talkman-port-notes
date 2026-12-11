"""Record the exact installed-donor rolloff ELF ABI for comparison, without patching."""
from pathlib import Path
import json,hashlib,sys
P=Path(__file__).resolve().parent;ROOT=P.parents[1]
sys.path.insert(0,str(ROOT/'work/windows-rear-camera-20261030/pythonlib'))
from elftools.elf.elffile import ELFFile
import capstone
file=ROOT/'work/android/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_mesh_rolloff44.so'
md=capstone.Cs(capstone.CS_ARCH_ARM,capstone.CS_MODE_THUMB)
rows=[]
with file.open('rb') as stream:
    elf=ELFFile(stream)
    for sym in elf.get_section_by_name('.dynsym').iter_symbols():
        if not sym.name.startswith('mesh_rolloff44_'):continue
        start=sym['st_value']&~1;size=sym['st_size']
        if not size:continue
        seg=next(s for s in elf.iter_segments() if s['p_type']=='PT_LOAD'
                 and s['p_vaddr']<=start<s['p_vaddr']+s['p_filesz'])
        offset=start-seg['p_vaddr']+seg['p_offset']
        stream.seek(offset);code=stream.read(size)
        name='Android-'+sym.name+'.asm'
        (P/name).write_text('\n'.join(f'{i.address:08x}: {i.mnemonic:12s} {i.op_str}' for i in md.disasm(code,start))+'\n')
        rows.append(dict(symbol=sym.name,address=hex(start),bytes=size,disassembly=name))
(P/'Android-rolloff-ABI.json').write_text(json.dumps(dict(
    source=str(file),sha256=hashlib.sha256(file.read_bytes()).hexdigest(),
    symbols=rows,patched=False,live_table_compatibility_verified=False),indent=2)+'\n')
print('Recorded exact Android rolloff binary:',len(rows),'exported functions; no patches')
