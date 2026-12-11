import sys, re
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/"windows-rear-camera-20261030/pythonlib"))
from elftools.elf.elffile import ELFFile
from capstone import *
root=Path(__file__).resolve().parents[3]
f=(root/"work/research/clark-vendor/proprietary/vendor/lib/libmmcamera2_stats_modules.so").open("rb");elf=ELFFile(f)
sec=elf.get_section_by_name(".text");base=sec["sh_addr"];buf=sec.data();md=Cs(CS_ARCH_ARM,CS_MODE_THUMB|CS_MODE_LITTLE_ENDIAN)
md.skipdata=True
start=int(sys.argv[1],16);end=int(sys.argv[2],16);symbols={s["st_value"]&~1:s.name for s in elf.get_section_by_name(".dynsym").iter_symbols() if s["st_value"]}
for ins in md.disasm(buf[start-base:end-base],start):
 txt=f"{ins.address:08x}: {ins.mnemonic:<10} {ins.op_str}"
 if ins.mnemonic in ("bl","blx"):
  try:txt+=" ; "+symbols.get(int(ins.op_str.lstrip("#"),16),"")
  except ValueError:pass
 print(txt)
