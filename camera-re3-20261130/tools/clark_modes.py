"""Read per-mode CSI and selected register programs from the exact Clark ELF."""
import json
from pathlib import Path
import struct
import sys

path = Path(sys.argv[1])
elf = path.read_bytes()
u16 = lambda offset: struct.unpack_from("<H", elf, offset)[0]
u32 = lambda offset: struct.unpack_from("<I", elf, offset)[0]
assert elf[:7] == b"\x7fELF\x01\x01\x01" and elf[0x5008:0x5012] == b"mot_imx230"
start = 0x5008   # sensor_open_lib VA 0x6008, RW segment displacement 0x1000
wanted = {*range(0x3150, 0x3160), 0x31a8, 0x31b0, 0x31b4}
rows = []

def registers(descriptor):
    table = u32(descriptor) - 0x1000
    count = u16(descriptor + 4)
    assert 0 < table and table + 8 * count <= len(elf)
    return [(hex(p), hex(u16(p)), hex(u16(p + 2)))
            for p in range(table, table + count * 8, 8) if u16(p) in wanted]

for i in range(u16(start+0xc70+10*56)):
    mode = start + 0xc70 + 56 * i
    lut = start + 0xea4 + 140 * i + 12
    assert elf[lut] <= 16
    rows.append(dict(mode=i, dimensions=[u16(mode), u16(mode+2)],
                     pdaf_file=hex(mode+44), pdaf=u32(mode+44),
                     lut_file=hex(lut),
                     cid_dt_decode=[list(elf[lut+1+3*n:lut+4+3*n]) for n in range(elf[lut])],
                     registers=registers(start+0xb84+i*20)))
print(json.dumps(dict(library=path.name, modes=rows,
                      init_1_registers=registers(start+0xab8+20)), indent=2))
