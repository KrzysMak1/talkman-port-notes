"""Check the real 0x499478 packer, face reset and preset dispatch."""
import struct

from pe_unicorn_v2 import ArmPeEmulator, BIN_CORE
from unicorn.arm_const import UC_ARM_REG_R0

e = ArmPeEmulator(BIN_CORE)
adapter = e.alloc(0x2000)
packed = e.alloc(50)
e.write_u32(adapter + 0xA8, packed)
face = e.alloc(28, struct.pack("<I4fIf", 0, .25, .125, .5, .25, 1, 0))
e.call(0x499478, args=(adapter, 1, face))
assert e.read(packed, 5) == bytes((63, 31, 127, 63, 1))
assert e.read(adapter + 0xAC, 1) == b"\1"
e.call(0x499478, args=(adapter, 0, 0))
assert e.read(adapter + 0xAC, 1) == b"\1"
e.call(0x499478, args=(adapter, 0xFFFFFFFF, 0))
assert e.read(adapter + 0xAC, 1) == b"\0"

e.hook_fn(0x499524, lambda uc: None)
e.hook_fn(0x4995C8, lambda uc: None)
modes = []
e.hook_fn(0x4B9570, lambda uc: modes.append(uc.reg_read(UC_ARM_REG_R0)))
inp = e.alloc(0x200)
exposure = e.alloc(8)
controls = e.alloc(16, struct.pack("<4I", 0, 1, 0, 0))
tuning = e.alloc(0x200)
for mode in (0, 5):
    settings = e.alloc(16, struct.pack("<4I", mode, 0, face if not mode else 0, int(not mode)))
    e.call(0x4977B8, args=(adapter, inp, settings, exposure),
           stack_args=(controls, tuning, tuning, 256))
    assert modes[-1] == mode
assert modes == [0, 5]
assert e.read(adapter + 0xAC, 1) == b"\1"
print("PASS AWB 0x4977b8: mode 5 and TROI; 0x499478: exact bytes and signed clear")
