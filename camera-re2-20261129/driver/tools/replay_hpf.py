"""Wykonuje generator BF/Scaled BF w WinCore na sztucznym odbiorcy bloków."""
import json
import struct
import subprocess
import sys
from pathlib import Path

DRIVER = Path(__file__).resolve().parents[1]
WORK = DRIVER.parents[1]
sys.path[:0] = [str(WORK / "windows-rear-camera-20261030" / part)
                for part in ("pythonlib", "parser-port")]
from emulate_dcc import Decoder
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3


def replay():
    d = Decoder()
    descriptor = d.alloc(0x100)
    blocks = {}

    def block(u, address, size, user):
        kind, fmt, length = (u.reg_read(reg) for reg in (UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3))
        assert kind in (0x10400009, 0x1040000A, 0x1040000B, 0x1040000C)
        assert kind not in blocks
        ptr = d.alloc(length)
        u.mem_write(ptr, b"\xa5" * length)
        blocks[kind] = fmt, length, ptr
        u.reg_write(UC_ARM_REG_R0, ptr)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))

    d.u.hook_add(UC_HOOK_CODE, block, begin=0x46bcb4, end=0x46bcb4)
    assert d.call(0x4749d8, 0, descriptor) == 0
    return {key: (fmt, bytes(d.u.mem_read(ptr, size))) for key, (fmt, size, ptr) in blocks.items()}


if __name__ == "__main__":
    primary, scaled = 0x1040000A, 0x1040000C
    blocks = replay()
    assert blocks[primary] == blocks[scaled]
    coefficients = list(struct.unpack("<22b", blocks[primary][1]))
    if len(sys.argv) > 1:
        native = subprocess.check_output([sys.argv[1]])
        assert native == struct.pack("<22i", *coefficients)
    print(json.dumps({"function_va": "0x4749d8", "function_file_offset": "0x73dd8",
                      "intercepted_allocator_va": "0x46bcb4",
                      "blocks": {hex(k): {"format": hex(fmt), "hex": payload.hex()}
                                 for k, (fmt, payload) in blocks.items()},
                      "coefficients": coefficients}, indent=2))
