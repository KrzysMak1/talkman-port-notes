"""Feed calculated ISP gains to the original Clark Demux40 event/trigger."""
from pathlib import Path
from io import BytesIO
import json
import struct
import sys

WORK = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(WORK / "camera-re4-20261130/detail/tools"))
from replay_clark import Arm, BASE, ELFFile, LIB, PROFILE
from unicorn.arm_const import (UC_ARM_REG_R0, UC_ARM_REG_R1,
                               UC_ARM_REG_LR, UC_ARM_REG_PC)


class DemuxImage:
    def read_bytes(self):
        data = bytearray((LIB / "libmmcamera_isp_demux40.so").read_bytes())
        elf = ELFFile(BytesIO(data))
        section = elf.get_section_by_name(".rel.dyn")
        symbols = elf.get_section(section["sh_link"])
        for i, reloc in enumerate(section.iter_relocations()):
            if reloc["r_info_type"] == 2 and not symbols.get_symbol(reloc["r_info_sym"])["st_value"]:
                # Arm's import stubs resolve GLOB_DAT to S. For ABS32 with
                # A=0 the same write S is sufficient. Code stays untouched.
                offset, = elf.address_offsets(reloc["r_offset"], 4)
                assert data[offset:offset + 4] == bytes(4)
                info_offset = section["sh_offset"] + i * section["sh_entsize"] + 4
                struct.pack_into("<I", data, info_offset, reloc["r_info_sym"] << 8 | 21)
        return bytes(data)


class Demux(Arm):
    def __init__(self):
        super().__init__(DemuxImage())
        self.alloc = PROFILE + 0x20000
        self.commands = []

    def stub(self, u, address, *_):
        a, b = [u.reg_read(r) for r in (UC_ARM_REG_R0, UC_ARM_REG_R1)]
        name = self.imports[address]
        val = 0
        if name == "malloc":
            val = self.alloc
            self.alloc += (a + 3) & ~3
        elif name == "isp_sub_module_util_store_hw_update":
            assert self.get(b, "HH") == (1, 28)
            data, cfg = self.get(b + 4, "II")
            self.commands.append(dict(cfg=self.get(cfg, "4I"), data=self.get(data, "7I")))
            val = 1
        elif name == "isp_sub_module_util_append_hw_update_list":
            val = 1
        elif name in ("pthread_mutex_lock", "pthread_mutex_unlock", "free"):
            pass
        else:
            return super().stub(u, address)
        u.reg_write(UC_ARM_REG_R0, val)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))


def run():
    path = Path(__file__).resolve().parents[1] / "evidence/gain-replay.json"
    gains = {entry["request"]: entry["split"][-1] for entry in json.loads(path.read_text())}
    arm = Demux()
    module, context, private, event, chroma, request, out, meta = (
        PROFILE + n for n in (0x100, 0x200, 0x5000, 0x6000, 0x7000, 0x8000, 0x9000, 0xa000))
    arm.put(module + 32, "I", 1)
    arm.put(context + 0x312c, "I", private)
    arm.put(context + 28, "I", chroma)
    arm.put(context + 80, "I", 1)
    arm.put(context + 92, "I", 1)
    arm.put(chroma + 72, "4f", 1, 1, 1, 1)
    # Optional extension returns the global gain. Use the original routine
    # and its real field layout with an isolated 1.1x fixture.
    arm.put(private + 0x74, "II", private + 0x78, BASE + arm.symbol("demux40_get_global_gain"))
    arm.put(chroma + 0x7e28, "f", 1.1)
    arm.put(out + 4, "I", meta)
    arm.put(meta + 4, "I", PROFILE + 0x14000)
    arm.put(event + 20, "I", out)
    result = []
    for total, dg, expected in ((8, gains[8], 141), (32, gains[32], 563),
                                (64, gains[64], 1126), (126.78125, gains[126.78125], 2231),
                                (None, 40, 4083)):
        arm.put(event + 20, "I", request)
        arm.put(request, "f", dg)
        assert arm.call(arm.symbol("demux40_set_digital_gain"), module, context, event) == 1
        arm.put(event + 20, "I", out)
        assert arm.call(arm.symbol("demux40_trigger_update"), module, context, event) == 1
        command = arm.commands[-1]
        _, word1, word2, *_ = command["data"]
        lanes = [word1 & 0xfff, word1 >> 16 & 0xfff, word2 & 0xfff, word2 >> 16 & 0xfff]
        assert lanes == [expected] * 4, (total, lanes, command)
        effective, _, _, residual = arm.get(private + 96, "ffIf")
        assert abs(effective * residual - dg) < 0.00001
        result.append(dict(total=total, isp_requested=dg, isp_effective=effective,
                           residual=residual, lanes_q7=lanes, command=command))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    run()
