"""Check the real Windows post-pass, including reset and the two mode weights."""
import struct

from frame_oracle import FrameLSC
from unicorn.arm_const import UC_ARM_REG_S0

def run(core, lux, enabled, mode):
    core.u.reg_write(UC_ARM_REG_S0, struct.unpack("<I", struct.pack("<f", lux))[0])
    assert core.call(0x4D5420, core.core, 5003, 512, -1, -1,
                     core.no_ls_analysis, 0, enabled, mode, 0, budget=10000000) == 0
    result = core.core + 0x5C
    strength = struct.unpack("<f", core.u.mem_read(result + 0x18, 4))[0]
    table = struct.unpack("<I", core.u.mem_read(result + 0x2C, 4))[0]
    corner = struct.unpack("<f", core.u.mem_read(table, 4))[0]
    return strength, corner

core = FrameLSC().prepare_frame()
cold = run(core, 0, 0, 0)
hot = run(core, 999, 0, 0)
assert cold != hot
for mode, previous in [(0, .85), (5, .90)]:
    core.u.mem_write(core.core + 0xAC, b"\0")
    core.u.mem_write(core.core + 0x138, b"\0" * 4)
    assert run(core, 0, 1, mode) == cold
    actual = run(core, 999, 1, mode)
    for result, old, new in zip(actual, cold, hot):
        assert abs(result - (old * previous + new * (1 - previous))) < 1e-6
    print(f"PASS LSC post-pass: AWB mode {mode}, history weight {previous}")

expected = ((0, 0), (-60, 0), (-67, 1), (-59, 1), (-58, 0),
            (67, 1), (59, 1), (58, 0))
corners = []
for score, active in expected:
    result = core.frame(5003, 512, 100, score, -1)
    assert core.u.mem_read(core.core + 0x134, 1)[0] == active
    corners.append(result["channels"]["R"]["values"][0])
assert corners[0] == corners[1] == corners[4] == corners[7]
assert corners[2] == corners[3] != corners[0]
assert corners[5] == corners[6] != corners[0]
print("PASS original illuminant hysteresis: enter at ±67, retain at ±59, exit at ±58")
