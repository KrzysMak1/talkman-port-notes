#!/usr/bin/env python3
"""Wykonuje instrukcje ARM z lokalnych binariów, bez uruchamiania usług."""
import json
import struct
import sys

from decode import (ANDROID, DCC, HERE, WORK, downsample_android, hardware_subblocks,
                    load_ltm, parse_dcc, rgb_tables)

sys.path[:0] = [str(WORK / "windows-rear-camera-20261030/pythonlib"),
                str(WORK / "camera-lsc-20261105")]
from gamma_oracle import Gamma
from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB
from unicorn.arm_const import UC_ARM_REG_PC, UC_ARM_REG_LR, UC_ARM_REG_SP
from unicorn.arm_const import UC_ARM_REG_C1_C0_2, UC_ARM_REG_FPEXC, UC_CPU_ARM_CORTEX_A15
from unicorn.arm_const import UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2


def android_replay(ltm):
    path = ANDROID / "libmmcamera_isp_gamma44.so"
    binary = path.read_bytes()
    u = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
    u.ctl_set_cpu_model(UC_CPU_ARM_CORTEX_A15)
    u.reg_write(UC_ARM_REG_C1_C0_2, 0xf00000)
    u.reg_write(UC_ARM_REG_FPEXC, 0x40000000)
    u.mem_map(0, 0x10000)
    u.mem_write(0, binary[:0x7698])
    u.mem_map(0x10000, 0x10000)
    # 0x2cfa–0x2d02 i 0x2d94–0x2d9c ładują ten sam slot GOT kanarka.
    got_addresses = [0x2d02 + struct.unpack_from("<I", binary, 0x2dac)[0],
                     0x2d9c + struct.unpack_from("<I", binary, 0x2db0)[0]]
    for address in got_addresses:
        u.mem_write(address, struct.pack("<I", 0x10000))
    cases = 0
    for profile in ("mot_imx230_snapshot", "mot_imx230_default_video", "ov5693_snapshot", "ov5693_video"):
        elf = (ANDROID / f"libchromatix_{profile}.so").read_bytes()
        chroma = ltm.elf_offset(elf, 0x4004, ltm.CHROMATIX_SIZE)
        for triplet in rgb_tables(elf[chroma:]):
            for samples in triplet:
                u.mem_write(0x11000, struct.pack("<512H", *samples))
                for register, value in [(UC_ARM_REG_R0, 0x11400), (UC_ARM_REG_R1, 0x11000),
                                        (UC_ARM_REG_R2, 2), (UC_ARM_REG_SP, 0x18000),
                                        (UC_ARM_REG_LR, 0x19001)]:
                    u.reg_write(register, value)
                u.emu_start(0x2cf5, 0x19000, count=20000)
                if u.reg_read(UC_ARM_REG_PC) != 0x19000:
                    raise RuntimeError("Funkcja ELF nie wróciła")
                expected = struct.pack("<256H", *downsample_android(samples))
                if u.mem_read(0x11400, len(expected)) != expected:
                    raise ValueError(f"Niezgodny downsampling {profile}")
                cases += 1
    return cases


def tuning_runtime():
    rows = {}
    for name, front in (("rear", False), ("front", True)):
        engine = Gamma(front)
        d, tuning = engine.d, engine.tuning
        gains = {}
        for kind, count_off, values_off in (("AG", 0x1c, 0x64), ("DG", 0x4c, 0x68)):
            count = d.u.mem_read(tuning + count_off, 1)[0]
            steps = d.r32(tuning + count_off + 4)
            values = d.r32(tuning + values_off)
            if not 1 <= count <= 64 or not steps or not values:
                raise ValueError(f"Zły format {name}/{kind}")
            raw_steps = bytes(d.u.mem_read(steps, 2 * count))
            raw_values = bytes(d.u.mem_read(values, count))
            step_values = struct.unpack(f"<{count}H", raw_steps)
            # Udowadnia interpretację Q8: dokładnie na każdym kroku oryginał zwraca przypisany indeks.
            selected = [d.call(0x4b699c, count, steps, values, step) for step in step_values]
            if selected != list(raw_values):
                raise ValueError(f"Kroki nie odpowiadają indeksom dla {name}/{kind}")
            gains[kind] = dict(count_offset=hex(count_off), values_ptr_offset=hex(values_off),
                               gain_q8=step_values, gamma_index=list(raw_values))
        dcc = DCC / ("0A214000.dcc" if front else "0AEACA05.dcc")
        offset, data = parse_dcc(dcc.read_bytes())[6]
        joined = bytes(gains["AG"]["gamma_index"] + gains["DG"]["gamma_index"])
        position = data.index(joined)
        if data.find(joined, position + 1) != -1:
            raise ValueError(f"Niejednoznaczne przesunięcie dla {name}")
        subtype = next(row for row in hardware_subblocks(data, offset)
                       if row["relative_offset"] <= position < row["relative_offset"] + row["size"])
        gains.update(dcc_file=str(dcc.relative_to(WORK)), gamma_bytes_file_offset=hex(offset + position),
                     gamma_subblock=subtype)
        rows[name] = gains
    return rows


def main():
    ltm = load_ltm()
    cases = android_replay(ltm)
    core = ltm.PE(ltm.CORE)
    sensor, _ = ltm.sensor_data("rear", ltm.SENSORS["rear"])
    result = dict(android_gamma_elf_cases=cases, bytes_equal=cases * 512,
                  windows_runtime=tuning_runtime(), windows_ltm=ltm.verify_arm(core, sensor))
    (HERE / "replay.json").write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n")
    print(f"Android gamma44: {cases} przypadków, {cases * 512} zgodnych bajtów. Windows: {list(result['windows_runtime'])}, LTM wykonane.")


if __name__ == "__main__":
    main()
