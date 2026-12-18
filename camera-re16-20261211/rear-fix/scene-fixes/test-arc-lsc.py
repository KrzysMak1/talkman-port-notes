"""Check the Camera2 input map and the original Icaros LSC stash writer."""
import struct
import sys
from pathlib import Path

tests = Path(__file__).resolve().parents[2] / "v2/tests"
sys.path.insert(0, str(tests))
from pe_unicorn_v2 import ArmPeEmulator, BIN_ICAROS, CAM, run_host_c
from unicorn.arm_const import UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3

print(run_host_c(r"""
#define _GNU_SOURCE
#include <assert.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>
#include "talkman_arc_lsc_input.inc"

int main(void)
{
    float map[ARC_LSC_POINTS][4], planes[4][ARC_LSC_POINTS];
    int fd = memfd_create("arc-lsc-test", MFD_CLOEXEC);
    assert(fd >= 0);
    for (unsigned i = 0; i < ARC_LSC_POINTS; ++i)
        for (unsigned c = 0; c < 4; ++c)
            map[i][c] = 1.0f + c + i / 256.0f;
    assert(pwrite(fd, map, sizeof(map), 0) == sizeof(map));
    assert(arc_read_lsc(fd, planes));
    for (unsigned i = 0; i < ARC_LSC_POINTS; ++i)
        for (unsigned c = 0; c < 4; ++c)
            assert(planes[c][i] == map[i][c]);
    map[0][0] = NAN;
    assert(pwrite(fd, map, sizeof(map), 0) == sizeof(map));
    assert(!arc_read_lsc(fd, planes));
    assert(ftruncate(fd, sizeof(map) - 1) == 0);
    assert(!arc_read_lsc(fd, planes));
    close(fd);
    puts("PASS interleaved Camera2 map, all 884 floats, nonfinite and truncated rejection");
}
""", include_dirs=[CAM / "windows_arc"]).strip())

emu = ArmPeEmulator(BIN_ICAROS)
events = {}
points = 17 * 13

def key(uc):
    return emu.read(uc.reg_read(UC_ARM_REG_R1), 32).split(b"\0", 1)[0].decode()

def scalar(uc):
    events[key(uc)] = uc.reg_read(UC_ARM_REG_R2)
    uc.reg_write(UC_ARM_REG_R0, 0)

def array(uc):
    assert uc.reg_read(UC_ARM_REG_R3) == points
    values = emu.read(uc.reg_read(UC_ARM_REG_R2), points * 4)
    events[key(uc)] = struct.unpack(f"<{points}f", values)
    uc.reg_write(UC_ARM_REG_R0, 0)

vtable = emu.alloc(0x5c)
emu.write_u32(vtable + 0x1c, emu.make_thumb_stub(scalar))
emu.write_u32(vtable + 0x58, emu.make_thumb_stub(array))
image = emu.alloc(4, struct.pack("<I", vtable))
planes = [tuple(1 + c + i / 256 for i in range(points)) for c in range(4)]
pointers = [emu.alloc(points * 4, struct.pack(f"<{points}f", *plane)) for plane in planes]
grid = emu.alloc(0x3c, struct.pack("<3I2IB23x4I", 0, 0, 0, 17, 13, 1,
                                  pointers[0], pointers[2], pointers[3], pointers[1]))
assert emu.call(0x101e12c0, args=(image, grid)) == 0
assert events == {"LSC.Width": 17, "LSC.Height": 13, "LSC.GainR": planes[0],
                  "LSC.GainGr": planes[2], "LSC.GainB": planes[3], "LSC.GainGb": planes[1]}
print("PASS Icaros 0x101e12c0: original writer transmits dimensions and all four GBRG planes")
