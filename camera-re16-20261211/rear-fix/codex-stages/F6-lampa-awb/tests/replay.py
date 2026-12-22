"""Original Hill case 5, compiled ARM32 F6 adapter, original NIPS. No I/O on a device."""
import contextlib, io, struct, sys
from pathlib import Path
from elftools.elf.elffile import ELFFile
s = Path(__file__).resolve().parents[2]
sys.path[:0] = ['camera-awb-solver-20261107',str(s/'E6c-flash-emu/scripts')]
from hill_emu import HillEmu
from awb_solver_oracle import AWB

hill = HillEmu()
req, result, model = hill.alloc(40), hill.alloc(8), hill.alloc(256)
hill.w32(req,5)
hill.w32(req+28,result)
hill.w32(req+32,result+4)
hill.w32(0x444790,model)

def kmd(r,b,default):
    hill.w8(0x444796,default)
    hill.uc.mem_write(model+0xa4,struct.pack('<ff',r,b))
    assert hill.call(0x409dc0,(req,))==1
    return hill.r32(result),hill.r32(result+4)

assert kmd(100.49,170.5,1)==(0,0)
assert kmd(100.49,170.5,0)==(100,171)
print('PASS qccamflash 409dc0 case 5, rounding and default NVM')
with contextlib.redirect_stdout(io.StringIO()):
    a=AWB()
d=a.d
with open(sys.argv[1],'rb') as f:
    elf=ELFFile(f)
    text=elf.get_section_by_name('.text')
    d.u.mem_map(text['sh_addr'],4096)
    d.u.mem_write(text['sh_addr'],text.data())
    syms={x.name:x['st_value'] for x in elf.get_section_by_name('.symtab').iter_symbols()}
p=Path('camera-awb-solver-20261107/private/completed-rear-late')
a.frame((p/'frame-0040-bg.bin').read_bytes(),(p/'frame-0040-hist.bin').read_bytes())
inp=d.call(0x4942ac,a.stats)
assert inp==a.stats+0x6a8
ref=d.alloc(16384)
d.w32(a.controls,1)
d.w32(a.controls+4,1)
planes={addr:bytes(d.u.mem_read(addr,3072)) for addr in a.bg_buffers[:3]}
# Real normalized BG/BHIST. Synthetic ambient darkening for controlled pairs.
for den,impact,gains in [(1,0,[(575,256,347)]*2),(2,107,[(607,256,362),(431,256,446)]),
                         (4,208,[(643,256,377),(350,256,612)]),(8,256,[(655,256,383),(320,256,736)])]:
    for addr,data in planes.items():
        d.u.mem_write(addr,bytes(x//den for x in data))
    d.call(syms['capture'],ref,inp)
    for addr,data in planes.items():
        d.u.mem_write(addr,data)
    for pair,want in zip([(100,171),(205,89)],gains):
        r,b=kmd(*pair,0)
        buf=d.alloc(0x148)
        d.u.mem_write(buf,bytes(d.u.mem_read(inp,0x148)))
        d.call(syms['prepare'],ref,buf,a.awb,r|(b<<8))
        assert bytes(d.u.mem_read(buf+0x12c,1))==b'\1'
        assert d.r32(buf+0x138)==0
        d.call(0x4977b8,a.awb,buf,a.settings+0xac,a.exposure,a.controls,a.t+0x9c,a.t+0x2f4,4096,budget=30000000)
        raw=struct.unpack('<28iB',d.u.mem_read(a.awb+8,113))
        assert raw[28]==0 and raw[20:23]==(impact,r,b) and raw[11:14]==want,raw
        print('PASS 4977b8 mix',pair,'impact',impact,'CCT',raw[6],'gains',want)
