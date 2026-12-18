"""Shared ARM32 Thumb-2 PE loader for Unicorn-based Windows camera verification."""
import struct
from pathlib import Path
from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB, UC_PROT_ALL
from unicorn.arm_const import (
    UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
    UC_ARM_REG_SP, UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_CPSR,
    UC_ARM_REG_C1_C0_2, UC_ARM_REG_FPEXC, UC_ARM_REG_S0, UC_ARM_REG_S1,
    UC_ARM_REG_D0, UC_ARM_REG_D1, UC_ARM_REG_D2, UC_ARM_REG_D3,
    UC_ARM_REG_D4, UC_ARM_REG_D5, UC_ARM_REG_D6, UC_ARM_REG_D7,
)

WORK = Path("$WORK")
BIN_CORE = WORK / "local-resources/extracted/windows-camera-audio/qccamcore8992.sys"
BIN_ISP = WORK / "local-resources/extracted/windows-camera-audio/qccamisp8992.sys"
BIN_AVS = WORK / "local-resources/extracted/windows-camera-audio/qccamavs8992.sys"
BIN_FLASH = WORK / "local-resources/extracted/windows-camera-flash/qccamflash8992.sys"
BIN_REAR = WORK / "local-resources/extracted/windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys"
BIN_MFT = WORK / "camera-parity-20261113/gamma/windows-user-pipeline/LumiaDeviceMFT.dll"
BIN_ICAROS = WORK / "camera-parity-20261113/gamma/windows-user-pipeline/Icaros.dll"

STACK_BASE = 0x7F000000
STACK_SIZE = 0x00100000
HEAP_BASE = 0x70000000
HEAP_SIZE = 0x01000000
SENTINEL_LR = 0x7FFF0001  # Thumb return trap address


def align_up(v, a=0x1000):
    return (v + a - 1) & ~(a - 1)


class ArmPeEmulator:
    def __init__(self, pe_path: Path):
        self.pe_path = Path(pe_path)
        self.raw = self.pe_path.read_bytes()
        self.mu = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
        self._enable_vfp()
        self.image_base, self.image_size = self._map_pe()
        # Map stack, heap, and sentinel trap page
        self.mu.mem_map(STACK_BASE, STACK_SIZE, UC_PROT_ALL)
        self.mu.mem_map(HEAP_BASE, HEAP_SIZE, UC_PROT_ALL)
        self.mu.mem_map(SENTINEL_LR & ~0xFFF, 0x1000, UC_PROT_ALL)
        self.heap_ptr = HEAP_BASE

    def _enable_vfp(self):
        # Enable CP10 & CP11 full access + FPEXC.EN = 1
        cpacr = self.mu.reg_read(UC_ARM_REG_C1_C0_2)
        self.mu.reg_write(UC_ARM_REG_C1_C0_2, cpacr | (0xF << 20))
        self.mu.reg_write(UC_ARM_REG_FPEXC, 0x40000000)

    def _map_pe(self):
        pe_off = struct.unpack_from("<I", self.raw, 0x3C)[0]
        assert self.raw[pe_off:pe_off + 4] == b"PE\0\0"
        nsec = struct.unpack_from("<H", self.raw, pe_off + 6)[0]
        opt_sz = struct.unpack_from("<H", self.raw, pe_off + 20)[0]
        opt_off = pe_off + 24
        image_base = struct.unpack_from("<I", self.raw, opt_off + 28)[0]
        size_of_image = struct.unpack_from("<I", self.raw, opt_off + 56)[0]
        size_of_hdrs = struct.unpack_from("<I", self.raw, opt_off + 60)[0]

        mapped_sz = align_up(size_of_image)
        self.mu.mem_map(image_base, mapped_sz, UC_PROT_ALL)
        self.mu.mem_write(image_base, self.raw[:size_of_hdrs])
        sec_off = opt_off + opt_sz
        for i in range(nsec):
            s = sec_off + i * 40
            vsz, vrva, rsz, rptr = struct.unpack_from("<IIII", self.raw, s + 8)
            if rsz > 0:
                chunk = self.raw[rptr:rptr + rsz]
                self.mu.mem_write(image_base + vrva, chunk)
        return image_base, mapped_sz

    def alloc(self, size: int, init: bytes = None) -> int:
        addr = self.heap_ptr
        self.heap_ptr = align_up(self.heap_ptr + max(size, 16), 16)
        self.mu.mem_write(addr, b"\x00" * size)
        if init is not None:
            self.mu.mem_write(addr, init)
        return addr

    def write(self, addr: int, data: bytes):
        self.mu.mem_write(addr, data)

    def read(self, addr: int, size: int) -> bytes:
        return bytes(self.mu.mem_read(addr, size))

    def call(self, va: int, args=(), stack_args=(), fp_regs=None, max_insn=500000):
        sp = STACK_BASE + STACK_SIZE - 0x1000
        if stack_args:
            # Push stack arguments (raw bytes or uint32/double)
            buf = bytearray()
            for item in stack_args:
                if isinstance(item, bytes):
                    buf.extend(item)
                elif isinstance(item, float):
                    buf.extend(struct.pack("<d", item))
                else:
                    buf.extend(struct.pack("<I", item & 0xFFFFFFFF))
            sp -= align_up(len(buf), 8)
            self.mu.mem_write(sp, bytes(buf))

        self.mu.reg_write(UC_ARM_REG_SP, sp)
        self.mu.reg_write(UC_ARM_REG_LR, SENTINEL_LR)
        cpsr = self.mu.reg_read(UC_ARM_REG_CPSR)
        self.mu.reg_write(UC_ARM_REG_CPSR, cpsr | 0x20)  # Thumb bit

        regs = [UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3]
        for r, v in zip(regs, args):
            self.mu.reg_write(r, v & 0xFFFFFFFF)
        if fp_regs:
            for r, v in fp_regs.items():
                self.mu.reg_write(r, v)

        start = (va & ~1) | 1
        end = SENTINEL_LR & ~1
        self.mu.emu_start(start, end, count=max_insn)
        return self.mu.reg_read(UC_ARM_REG_R0)
