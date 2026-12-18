"""RE16 v2 shared ARM32 Thumb-2 PE loader + host C compiler helper."""
import math
import os
import struct
import subprocess
import tempfile
from pathlib import Path
from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB, UC_PROT_ALL, UC_HOOK_CODE
from unicorn.arm_const import (
    UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
    UC_ARM_REG_R4, UC_ARM_REG_R5, UC_ARM_REG_R6, UC_ARM_REG_R7,
    UC_ARM_REG_R8, UC_ARM_REG_R9, UC_ARM_REG_R10, UC_ARM_REG_R11,
    UC_ARM_REG_SP, UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_CPSR,
    UC_ARM_REG_C1_C0_2, UC_ARM_REG_FPEXC,
    UC_ARM_REG_S0, UC_ARM_REG_S1, UC_ARM_REG_S2, UC_ARM_REG_S3,
    UC_ARM_REG_D0, UC_ARM_REG_D1, UC_ARM_REG_D2, UC_ARM_REG_D3,
)

WORK = Path("$WORK")
CAM = WORK / "android-19/device/msft/talkman/camera"
BIN_CORE = WORK / "local-resources/extracted/windows-camera-audio/qccamcore8992.sys"
BIN_ISP = WORK / "local-resources/extracted/windows-camera-audio/qccamisp8992.sys"
BIN_AVS = WORK / "local-resources/extracted/windows-camera-audio/qccamavs8992.sys"
BIN_FLASH = WORK / "local-resources/extracted/windows-camera-flash/qccamflash8992.sys"
BIN_REAR = WORK / "local-resources/extracted/windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys"
BIN_MFT = WORK / "camera-parity-20261113/gamma/windows-user-pipeline/LumiaDeviceMFT.dll"
BIN_ICAROS = WORK / "camera-parity-20261113/gamma/windows-user-pipeline/Icaros.dll"
DCC_REAR = WORK / "local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc"

STACK_BASE = 0x7F000000
STACK_SIZE = 0x00100000
HEAP_BASE = 0x70000000
HEAP_SIZE = 0x01000000
TRAP_PAGE = 0x7FFF0000
SENTINEL_LR = TRAP_PAGE | 1


def align_up(v, a=0x1000):
    return (v + a - 1) & ~(a - 1)


def f32_bits(x: float) -> int:
    return struct.unpack("<I", struct.pack("<f", x))[0]


def bits_f32(b: int) -> float:
    return struct.unpack("<f", struct.pack("<I", b & 0xFFFFFFFF))[0]


def f64_bits(x: float) -> int:
    return struct.unpack("<Q", struct.pack("<d", x))[0]


def bits_f64(b: int) -> float:
    return struct.unpack("<d", struct.pack("<Q", b & 0xFFFFFFFFFFFFFFFF))[0]


class ArmPeEmulator:
    def __init__(self, pe_path: Path):
        self.pe_path = Path(pe_path)
        self.raw = self.pe_path.read_bytes()
        self.mu = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
        self._enable_vfp()
        self.image_base, self.image_size = self._map_pe()
        self.mu.mem_map(STACK_BASE, STACK_SIZE, UC_PROT_ALL)
        self.mu.mem_map(HEAP_BASE, HEAP_SIZE, UC_PROT_ALL)
        self.mu.mem_map(TRAP_PAGE, 0x1000, UC_PROT_ALL)
        self.heap_ptr = HEAP_BASE
        self._stub_ptr = TRAP_PAGE + 0x100
        self._hooks = []

    def _enable_vfp(self):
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
                self.mu.mem_write(image_base + vrva, self.raw[rptr:rptr + rsz])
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

    def read_u32(self, addr: int) -> int:
        return struct.unpack("<I", self.read(addr, 4))[0]

    def read_i32(self, addr: int) -> int:
        return struct.unpack("<i", self.read(addr, 4))[0]

    def read_f32(self, addr: int) -> float:
        return struct.unpack("<f", self.read(addr, 4))[0]

    def write_u32(self, addr: int, val: int):
        self.write(addr, struct.pack("<I", val & 0xFFFFFFFF))

    def write_f32(self, addr: int, val: float):
        self.write(addr, struct.pack("<f", val))

    def make_thumb_stub(self, callback):
        """Allocate a `bx lr` stub in TRAP_PAGE and attach a Python callback."""
        addr = self._stub_ptr
        self._stub_ptr += 4
        self.mu.mem_write(addr, b"\x70\x47")  # bx lr
        def _cb(uc, address, size, ud):
            callback(uc)
        h = self.mu.hook_add(UC_HOOK_CODE, _cb, begin=addr, end=addr)
        self._hooks.append(h)
        return addr | 1

    def hook_fn(self, va: int, callback):
        """Intercept a function VA, run callback(uc), then return to LR."""
        va_even = va & ~1
        def _cb(uc, address, size, ud):
            callback(uc)
            lr = uc.reg_read(UC_ARM_REG_LR)
            uc.reg_write(UC_ARM_REG_PC, lr)
        h = self.mu.hook_add(UC_HOOK_CODE, _cb, begin=va_even, end=va_even)
        self._hooks.append(h)
        return h

    def call(self, va: int, args=(), stack_args=(), fp_regs=None, max_insn=500000, stop_va=None):
        sp = STACK_BASE + STACK_SIZE - 0x1000
        if stack_args:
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
        self.mu.reg_write(UC_ARM_REG_CPSR, cpsr | 0x20)
        for r, v in zip([UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3], args):
            self.mu.reg_write(r, v & 0xFFFFFFFF)
        if fp_regs:
            for r, v in fp_regs.items():
                self.mu.reg_write(r, v)
        start = (va & ~1) | 1
        end = (stop_va & ~1) if stop_va is not None else (SENTINEL_LR & ~1)
        self.mu.emu_start(start, end, count=max_insn)
        return self.mu.reg_read(UC_ARM_REG_R0)


def run_host_c(c_source: str, include_dirs=(), extra_c=(), ldflags=("-lm",)) -> str:
    """Compile and execute a host C harness against our Android camera headers."""
    with tempfile.TemporaryDirectory(prefix="re16v2_") as td:
        src = Path(td) / "harness.c"
        exe = Path(td) / "harness"
        src.write_text(c_source)
        cmd = ["cc", "-O2", "-std=gnu11", str(src), *[str(p) for p in extra_c]]
        for inc in include_dirs:
            cmd.extend(["-I", str(inc)])
        cmd.extend(["-o", str(exe), *ldflags])
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            raise RuntimeError(f"Host C compile failed:\n{res.stderr}")
        run = subprocess.run([str(exe)], capture_output=True, text=True)
        if run.returncode != 0:
            raise RuntimeError(f"Host C runtime failed ({run.returncode}):\n{run.stderr}\n{run.stdout}")
        return run.stdout
