#!/usr/bin/env python3
"""Replay the private Windows Hill calibration transport with synthetic bytes."""
import contextlib
from io import StringIO
from pathlib import Path
import runpy

out = Path(__file__).resolve().parents[1]
root = out.parents[1]
capture = StringIO()
with contextlib.redirect_stdout(capture):
    replay = runpy.run_path(str(root / "camera-re4-20261130/flashhdr/tools/replay_flash.py"))
assert capture.getvalue().encode() == (out / "evidence/windows-dfc-replay.json").read_bytes()
print("PASS Windows DFC byte roundtrip and original flash replay")

from unicorn.arm_const import UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3

decoder = replay["Decoder"](replay["flash"] / "qccamflash8992.sys")
stub = replay["stub"]
decoder.u.mem_write(0x4449F7, b"\x60")
transactions = []


def write(u):
    transactions.append(("write", u.reg_read(UC_ARM_REG_R0), u.reg_read(UC_ARM_REG_R1),
                         u.reg_read(UC_ARM_REG_R2)))


def ready(u):
    assert (u.reg_read(UC_ARM_REG_R0), u.reg_read(UC_ARM_REG_R1)) == (0x60, 0x0E)
    u.mem_write(u.reg_read(UC_ARM_REG_R2), b"\0")


def read_page(u):
    addr, reg, data, size = (u.reg_read(r) for r in (UC_ARM_REG_R0, UC_ARM_REG_R1,
                                                    UC_ARM_REG_R2, UC_ARM_REG_R3))
    assert (addr, reg, size) == (0x60, 0x10, 0x10)
    page = len([entry for entry in transactions if entry[0] == "read"])
    u.mem_write(data, bytes(range(16 * page, 16 * (page + 1))))
    transactions.append(("read", addr, reg, size))


stub(decoder, 0x4059C8, write, status=1)
stub(decoder, 0x405888, ready, status=1)
stub(decoder, 0x405958, read_page, status=1)
stub(decoder, 0x404198)
assert decoder.call(0x408878) == 1
expected = []
for first in range(0x10, 0x50, 0x10):
    expected.extend((("write", 0x60, 8, 5), ("write", 0x60, 0x0A, first),
                     ("write", 0x60, 0x0B, first + 15), ("write", 0x60, 0x0D, 0xA7),
                     ("read", 0x60, 0x10, 0x10)))
assert transactions == expected
assert bytes(decoder.u.mem_read(0x444AA0, 64)) == bytes(range(64))
print("PASS Hill NVM transport 0x408878: 4 pages x 16 bytes, synthetic payload only")

storage_values = {0x28: 1, 8: 6, 9: 0, 10: 0, 12: 4}


def storage(u):
    index = u.reg_read(UC_ARM_REG_R1)
    u.mem_write(u.reg_read(UC_ARM_REG_R2), bytes([storage_values[index]]))


stub(decoder, 0x406C9C, storage, status=1)
stub(decoder, 0x403930)
assert decoder.call(0x408FD4) == 1
assert decoder.string(0x444AE0).decode() == "06002000"
storage_values[8] = 9
assert decoder.call(0x408FD4) == 1
assert decoder.string(0x444AE0).decode() == "09002000"
print("PASS Hill DFC name 0x408FD4 changes with module storage (06002000 / 09002000)")
