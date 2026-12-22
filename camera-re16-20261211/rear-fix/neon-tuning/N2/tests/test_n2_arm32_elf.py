#!/usr/bin/env python3
"""
N2 ARM32 ELF verification in Unicorn Engine.

Loads the REAL built ARM32 `libmmcamera_mot_imx230_longexp.so` and the REAL
`libmmcamera_mot_imx230_clark.so`, executes `sensor_open_lib()` and the
installed `pick_with_windows_policy()` across all N2 scenarios:
  A. Default (`re16.nativemodes=0`, `nativemodes=0`) -> 7 Clark modes, 0 edits
  B. Legacy  (`re16.nativemodes=0`, `nativemodes=1`) -> 10 slots, 4 base modes, ext untouched
  C. N2 L1 DPCM (`re16.nativemodes=1`, `nativepreview=dpcm`) -> 10 slots, all 9 Windows + slot 5 Clark iHDR
  D. N2 L2 DPCM (`re16.nativemodes=2`) -> 2x center-crop selection (DCC 16/17, slots 1/3)
  E. N2 L3 DPCM (`re16.nativemodes=3`) -> 1.5x center-crop selection (DCC 15, slot 6)
  F. N2 L1 RAW10 (`re16.nativemodes=1`, `nativepreview=raw10`) -> RAW10 on slots 1/3/4/6/7/8
Also checks ELF32/ARM headers, exported symbols, and binary string markers across all 4 built modules.
"""

import os
import re
import struct
import sys
import tempfile
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "camera-re16-20261211/.pylib"))

from unicorn import Uc, UC_ARCH_ARM, UC_MODE_ARM, UC_HOOK_CODE, UC_HOOK_MEM_UNMAPPED
from unicorn.arm_const import (
    UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
    UC_ARM_REG_SP, UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_CPSR,
    UC_ARM_REG_C1_C0_2, UC_ARM_REG_FPEXC, UC_ARM_REG_C13_C0_3,
    UC_CPU_ARM_MAX,
)

OUT = WORK / "android-19/out/target/product/talkman"
WRAPPER_SO = OUT / "vendor/lib/libmmcamera_mot_imx230_longexp.so"
CLARK_SO = OUT / "vendor/lib/libmmcamera_mot_imx230_clark.so"
SENSOR_ACK_SO = OUT / "vendor/lib/libtalkman_sensor_ack.so"
WIN_AF_SO = OUT / "vendor/lib/libtalkman_windows_af.so"
HAL_SO = OUT / "vendor/lib/hw/camera.msm8992.so"
DCC_HOST = WORK / "local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc"

# Offsets in struct ducati_sensor_lib (clark_sensor_abi.h)
OFF_RES = 0x0B84       # struct ducati_settings_array (10 * 20 + 4)
OFF_MODES = 0x0C70     # struct ducati_modes (10 * 56 + 4)
OFF_CSI = 0x0EA4       # struct ducati_csi_array (10 * 140 + 4)
OFF_CROPS = 0x1420     # struct ducati_crops (10 * 8 + 4)
OFF_OPS_PTR = 0x1734   # struct clark_ops *


def read_cstr(mu, addr, limit=512):
    if addr == 0:
        return ""
    out = bytearray()
    for i in range(limit):
        try:
            b = mu.mem_read(addr + i, 1)[0]
        except Exception:
            break
        if b == 0:
            break
        out.append(b)
    return out.decode("latin1", errors="replace")


def parse_elf32_arm(path: Path):
    data = path.read_bytes()
    assert data[:4] == b"\x7fELF", f"Not ELF: {path}"
    ei_class, ei_data = data[4], data[5]
    assert ei_class == 1 and ei_data == 1, f"Not ELF32 LE: {path}"
    e_type, e_machine, _ver, _entry, e_phoff, e_shoff, _flags, _ehsz, e_phentsize, e_phnum, e_shentsize, e_shnum, e_shstrndx = struct.unpack_from(
        "<HHIIIIIHHHHHH", data, 16
    )
    assert e_machine == 40 and e_type == 3, f"Not ARM32 DYN: {path} (machine={e_machine}, type={e_type})"

    phdrs = []
    for i in range(e_phnum):
        p_type, p_offset, p_vaddr, p_paddr, p_filesz, p_memsz, p_flags, p_align = struct.unpack_from(
            "<8I", data, e_phoff + i * e_phentsize
        )
        phdrs.append((p_type, p_offset, p_vaddr, p_filesz, p_memsz))

    shdrs = []
    for i in range(e_shnum):
        sh = struct.unpack_from("<10I", data, e_shoff + i * e_shentsize)
        shdrs.append({
            "sh_name": sh[0], "sh_type": sh[1], "sh_flags": sh[2], "sh_addr": sh[3],
            "sh_offset": sh[4], "sh_size": sh[5], "sh_link": sh[6], "sh_info": sh[7],
            "sh_addralign": sh[8], "sh_entsize": sh[9],
        })
    shstr_off = shdrs[e_shstrndx]["sh_offset"]
    for sh in shdrs:
        end = data.find(b"\x00", shstr_off + sh["sh_name"])
        sh["name"] = data[shstr_off + sh["sh_name"]:end].decode("latin1")
    return data, phdrs, shdrs


def decode_sleb128(buf, pos):
    val, shift = 0, 0
    while True:
        b = buf[pos]
        pos += 1
        val |= (b & 0x7F) << shift
        shift += 7
        if not (b & 0x80):
            if b & 0x40:
                val -= 1 << shift
            return val, pos


def decode_android_rel(blob):
    assert blob[:4] == b"APS2", f"Unexpected ANDROID_REL magic: {blob[:4]!r}"
    pos = 4
    total, pos = decode_sleb128(blob, pos)
    offset, pos = decode_sleb128(blob, pos)
    rels = []
    while len(rels) < total:
        grp_size, pos = decode_sleb128(blob, pos)
        grp_flags, pos = decode_sleb128(blob, pos)
        grp_r_offset_delta = 0
        if grp_flags & 2:
            grp_r_offset_delta, pos = decode_sleb128(blob, pos)
        grp_r_info = 0
        if grp_flags & 4:
            grp_r_info, pos = decode_sleb128(blob, pos)
        for _ in range(grp_size):
            if grp_flags & 2:
                offset += grp_r_offset_delta
            else:
                delta, pos = decode_sleb128(blob, pos)
                offset += delta
            if grp_flags & 4:
                info = grp_r_info
            else:
                info, pos = decode_sleb128(blob, pos)
            rels.append((offset & 0xFFFFFFFF, info & 0xFFFFFFFF))
    return rels


def decode_relr32(blob):
    addrs = []
    where = 0
    for i in range(0, len(blob), 4):
        entry, = struct.unpack_from("<I", blob, i)
        if (entry & 1) == 0:
            where = entry
            addrs.append(where)
            where += 4
        else:
            bitmap = entry >> 1
            for bit in range(31):
                if bitmap & (1 << bit):
                    addrs.append(where + 4 * bit)
            where += 4 * 31
    return addrs


def load_elf_so(mu, path: Path, base: int):
    data, phdrs, shdrs = parse_elf32_arm(path)
    max_end = 0
    for p_type, p_offset, p_vaddr, p_filesz, p_memsz in phdrs:
        if p_type == 1 and p_vaddr + p_memsz > max_end:
            max_end = p_vaddr + p_memsz
    alloc_size = ((max_end + 0xFFFF) // 0x10000) * 0x10000
    mu.mem_map(base, alloc_size)
    for p_type, p_offset, p_vaddr, p_filesz, p_memsz in phdrs:
        if p_type == 1 and p_filesz:
            mu.mem_write(base + p_vaddr, data[p_offset:p_offset + p_filesz])

    dynsym_sh = next((s for s in shdrs if s["sh_type"] == 11), None)  # SHT_DYNSYM
    syms = []
    exports = {}
    if dynsym_sh:
        dynstr_sh = shdrs[dynsym_sh["sh_link"]]
        dynstr_off = dynstr_sh["sh_offset"]
        entsz = dynsym_sh["sh_entsize"] or 16
        count = dynsym_sh["sh_size"] // entsz
        for idx in range(count):
            st_name, st_value, st_size, st_info, st_other, st_shndx = struct.unpack_from(
                "<IIIBBH", data, dynsym_sh["sh_offset"] + idx * entsz
            )
            end = data.find(b"\x00", dynstr_off + st_name)
            name = data[dynstr_off + st_name:end].decode("latin1")
            syms.append((name, st_value))
            if st_value and name:
                exports[name] = base + st_value

    plt_slots = {}

    def apply_rel(off, info):
        rtype = info & 0xFF
        sym_idx = info >> 8
        if rtype == 23:  # R_ARM_RELATIVE
            val, = struct.unpack("<I", bytes(mu.mem_read(base + off, 4)))
            mu.mem_write(base + off, struct.pack("<I", base + val))
        elif rtype in (21, 22):  # R_ARM_GLOB_DAT, R_ARM_JUMP_SLOT
            name, st_value = syms[sym_idx]
            if st_value:
                mu.mem_write(base + off, struct.pack("<I", base + st_value))
            else:
                plt_slots[name] = base + off
        elif rtype == 2:  # R_ARM_ABS32
            name, st_value = syms[sym_idx]
            addend, = struct.unpack("<I", bytes(mu.mem_read(base + off, 4)))
            if st_value:
                mu.mem_write(base + off, struct.pack("<I", base + st_value + addend))

    for sh in shdrs:
        st = sh["sh_type"]
        raw = data[sh["sh_offset"]:sh["sh_offset"] + sh["sh_size"]]
        if st == 9:  # SHT_REL
            entsz = sh["sh_entsize"] or 8
            for idx in range(sh["sh_size"] // entsz):
                off, info = struct.unpack_from("<II", raw, idx * entsz)
                apply_rel(off, info)
        elif st == 0x60000001:  # SHT_ANDROID_REL
            for off, info in decode_android_rel(raw):
                apply_rel(off, info)
        elif st in (19, 0x6FFFFF00):  # SHT_RELR, SHT_ANDROID_RELR
            for off in decode_relr32(raw):
                val, = struct.unpack("<I", bytes(mu.mem_read(base + off, 4)))
                mu.mem_write(base + off, struct.pack("<I", base + val))
    return exports, plt_slots, alloc_size


def format_log_msg(mu, fmt_ptr, args):
    fmt = read_cstr(mu, fmt_ptr)
    out = []
    ai = 0
    i = 0
    while i < len(fmt):
        if fmt[i] == "%" and i + 1 < len(fmt):
            if fmt[i + 1] == "%":
                out.append("%")
                i += 2
                continue
            m = re.match(r"%[-+#0 ]*\d*(?:\.\d+)?(ll|l|h|hh|z)?([duxXsfpc])", fmt[i:])
            if m:
                spec = m.group(2)
                length = m.group(1) or ""
                val = args[ai] if ai < len(args) else 0
                ai += 1
                if length == "ll":
                    hi = args[ai] if ai < len(args) else 0
                    ai += 1
                    val = val | (hi << 32)
                if spec == "f":
                    # Variadic float promoted to 8-byte double on ARM EABI (8-byte aligned!)
                    # args[0] is R3, args[1..] is SP+0, SP+4, ... (SP is 8-byte aligned)
                    if ai == 0:
                        ai = 1
                    elif (ai - 1) % 2 == 1:
                        ai += 1
                    lo = args[ai] if ai < len(args) else 0
                    hi = args[ai + 1] if ai + 1 < len(args) else 0
                    ai += 2
                    fval, = struct.unpack("<d", struct.pack("<II", lo, hi))
                    out.append(f"{fval:.2f}")
                elif spec == "s":
                    out.append(read_cstr(mu, val))
                elif spec in ("x", "X", "p"):
                    out.append(f"{val:x}" if spec != "X" else f"{val:X}")
                elif spec == "d":
                    sval = val - (1 << 32) if val >= (1 << 31) and length != "ll" else val
                    out.append(str(sval))
                elif spec == "u":
                    out.append(str(val))
                elif spec == "c":
                    out.append(chr(val & 0xFF))
                else:
                    out.append(str(val))
                i += len(m.group(0))
                continue
        out.append(fmt[i])
        i += 1
    return "".join(out)


def run_scenario(props: dict, label: str):
    mu = Uc(UC_ARCH_ARM, UC_MODE_ARM)
    mu.ctl_set_cpu_model(UC_CPU_ARM_MAX)
    # Enable VFP/NEON (CP10/CP11)
    mu.reg_write(UC_ARM_REG_C1_C0_2, mu.reg_read(UC_ARM_REG_C1_C0_2) | (0xF << 20))
    mu.reg_write(UC_ARM_REG_FPEXC, 0x40000000)

    CLARK_BASE = 0x10000000
    WRAP_BASE = 0x20000000
    STUB_BASE = 0x30000000
    STACK_BASE = 0x40000000
    SCRATCH_BASE = 0x50000000
    TLS_BASE = 0x60000000
    RET_SENTINEL = 0x3000F000

    clark_exp, clark_plt, _ = load_elf_so(mu, CLARK_SO, CLARK_BASE)
    wrap_exp, wrap_plt, _ = load_elf_so(mu, WRAPPER_SO, WRAP_BASE)

    mu.mem_map(STUB_BASE, 0x10000)
    mu.mem_map(STACK_BASE, 0x40000)
    mu.mem_map(SCRATCH_BASE, 0x20000)
    mu.mem_map(TLS_BASE, 0x10000)
    mu.mem_write(TLS_BASE + 0x14, struct.pack("<I", 0xDEADBEEF))
    mu.reg_write(UC_ARM_REG_C13_C0_3, TLS_BASE)
    # Fill stub page with BX LR (ARM)
    mu.mem_write(STUB_BASE, b"\x1e\xff\x2f\xe1" * (0x10000 // 4))
    # Native ARM pthread_once(r0=once_ptr, r1=init_fn) at STUB_BASE + 0x40:
    #   e5902000  ldr r2, [r0]
    #   e3520000  cmp r2, #0
    #   1a000004  bne +16 (done)
    #   e3a02001  mov r2, #1
    #   e5802000  str r2, [r0]
    #   e92d4010  push {r4, lr}
    #   e12fff31  blx r1
    #   e8bd4010  pop {r4, lr}
    # done:
    #   e3a00000  mov r0, #0
    #   e12fff1e  bx lr
    PTHREAD_ONCE_ADDR = STUB_BASE + 0x40
    mu.mem_write(PTHREAD_ONCE_ADDR, struct.pack(
        "<10I",
        0xE5902000, 0xE3520000, 0x1A000004, 0xE3A02001, 0xE5802000,
        0xE92D4010, 0xE12FFF31, 0xE8BD4010, 0xE3A00000, 0xE12FFF1E,
    ))

    logs = []
    roi_base_reg = {}
    roi_ext_reg = {}
    open_fds = {}
    next_fd = [100]
    tmp_dir = Path(tempfile.mkdtemp(prefix="n2_arm32_"))

    def map_path(p: str) -> Path:
        if p in ("/vendor/etc/camera/0AEACA05.dcc", "/vendor/etc/camera/windows-rear.dcc"):
            return DCC_HOST
        if p.startswith("/data/vendor/camera/"):
            return tmp_dir / Path(p).name
        return Path(p)

    stub_handlers = {}
    stub_cursor = [STUB_BASE + 0x100]

    def alloc_stub(name, fn):
        addr = stub_cursor[0]
        stub_cursor[0] += 8
        stub_handlers[addr] = (name, fn)
        return addr

    # Fake dlopen handles
    HANDLE_CLARK = 0xCAFE0001
    HANDLE_ACK = 0xCAFE0002

    def h_noop_0(mu): return 0
    def h_pthread_once(mu):
        once_ptr = mu.reg_read(UC_ARM_REG_R0)
        init_fn = mu.reg_read(UC_ARM_REG_R1)
        done, = struct.unpack("<I", bytes(mu.mem_read(once_ptr, 4)))
        if not done:
            mu.mem_write(once_ptr, struct.pack("<I", 1))
            call_fn(init_fn)
        return 0

    def h_property_get(mu):
        key = read_cstr(mu, mu.reg_read(UC_ARM_REG_R0))
        dst = mu.reg_read(UC_ARM_REG_R1)
        default = read_cstr(mu, mu.reg_read(UC_ARM_REG_R2))
        val = props.get(key, default)
        b = val.encode("latin1") + b"\x00"
        mu.mem_write(dst, b)
        return len(val)

    def h_property_get_bool(mu):
        key = read_cstr(mu, mu.reg_read(UC_ARM_REG_R0))
        default = mu.reg_read(UC_ARM_REG_R1)
        if key not in props:
            return 1 if default else 0
        v = props[key].lower()
        return 1 if v in ("1", "y", "yes", "true", "on") else 0

    def h_dlopen(mu):
        name = read_cstr(mu, mu.reg_read(UC_ARM_REG_R0))
        if "clark" in name:
            return HANDLE_CLARK
        if "sensor_ack" in name:
            return HANDLE_ACK
        return 0

    def h_roi_tables(mu):
        ptr = mu.reg_read(UC_ARM_REG_R0)
        wide, full, start, stop = struct.unpack("<4I", bytes(mu.mem_read(ptr, 16)))
        roi_base_reg.update({"wide": wide, "full": full, "start": start, "stop": stop})
        return 0

    def h_roi_tables_ext(mu):
        ptr = mu.reg_read(UC_ARM_REG_R0)
        c16, c17, c15 = struct.unpack("<3I", bytes(mu.mem_read(ptr, 12)))
        roi_ext_reg.update({"crop16": c16, "crop17": c17, "crop15": c15})
        return 0

    roi_stub = alloc_stub("talkman_sensor_roi_tables_v1", h_roi_tables)
    roi_ext_stub = alloc_stub("talkman_sensor_roi_tables_ext_v1", h_roi_tables_ext)

    def h_dlsym(mu):
        h = mu.reg_read(UC_ARM_REG_R0)
        sym = read_cstr(mu, mu.reg_read(UC_ARM_REG_R1))
        if h == HANDLE_CLARK:
            return clark_exp.get(sym, 0)
        if h == HANDLE_ACK:
            if sym == "talkman_sensor_roi_tables_v1":
                return roi_stub
            if sym == "talkman_sensor_roi_tables_ext_v1":
                return roi_ext_stub
        return 0

    def h_dladdr(mu):
        addr = mu.reg_read(UC_ARM_REG_R0)
        info_ptr = mu.reg_read(UC_ARM_REG_R1)
        if CLARK_BASE <= addr < CLARK_BASE + 0x100000:
            # struct Dl_info { fname, fbase, sname, saddr }
            mu.mem_write(info_ptr, struct.pack("<4I", 0, CLARK_BASE, 0, 0))
            return 1
        return 0

    def h_log(mu):
        tag = read_cstr(mu, mu.reg_read(UC_ARM_REG_R1))
        fmt_ptr = mu.reg_read(UC_ARM_REG_R2)
        sp = mu.reg_read(UC_ARM_REG_SP)
        args = [mu.reg_read(UC_ARM_REG_R3)]
        for off in range(0, 64, 4):
            args.append(struct.unpack("<I", bytes(mu.mem_read(sp + off, 4)))[0])
        msg = format_log_msg(mu, fmt_ptr, args)
        logs.append(f"{tag}: {msg}")
        return 0

    def h_strcmp(mu):
        a = read_cstr(mu, mu.reg_read(UC_ARM_REG_R0))
        b = read_cstr(mu, mu.reg_read(UC_ARM_REG_R1))
        return 0 if a == b else (-1 if a < b else 1)

    def h_strlen(mu):
        return len(read_cstr(mu, mu.reg_read(UC_ARM_REG_R0)))

    def h_memcmp(mu):
        a = bytes(mu.mem_read(mu.reg_read(UC_ARM_REG_R0), mu.reg_read(UC_ARM_REG_R2)))
        b = bytes(mu.mem_read(mu.reg_read(UC_ARM_REG_R1), mu.reg_read(UC_ARM_REG_R2)))
        return 0 if a == b else (-1 if a < b else 1)

    def h_memcpy(mu):
        dst = mu.reg_read(UC_ARM_REG_R0)
        src = mu.reg_read(UC_ARM_REG_R1)
        n = mu.reg_read(UC_ARM_REG_R2)
        if n:
            mu.mem_write(dst, bytes(mu.mem_read(src, n)))
        return dst

    def h_memset(mu):
        dst = mu.reg_read(UC_ARM_REG_R0)
        c = mu.reg_read(UC_ARM_REG_R1) & 0xFF
        n = mu.reg_read(UC_ARM_REG_R2)
        if n:
            mu.mem_write(dst, bytes([c]) * n)
        return dst

    def h_strtol(mu):
        s = read_cstr(mu, mu.reg_read(UC_ARM_REG_R0))
        endptr = mu.reg_read(UC_ARM_REG_R1)
        base = mu.reg_read(UC_ARM_REG_R2)
        m = re.match(r"^\s*([+-]?(?:0x[0-9a-fA-F]+|\d+))", s)
        if not m:
            if endptr:
                mu.mem_write(endptr, struct.pack("<I", mu.reg_read(UC_ARM_REG_R0)))
            return 0
        val = int(m.group(1), base if base else 0)
        if endptr:
            mu.mem_write(endptr, struct.pack("<I", mu.reg_read(UC_ARM_REG_R0) + m.end(1)))
        return val & 0xFFFFFFFF

    def h_access(mu):
        p = map_path(read_cstr(mu, mu.reg_read(UC_ARM_REG_R0)))
        return 0 if p.exists() else 0xFFFFFFFF

    def h_open(mu):
        p = map_path(read_cstr(mu, mu.reg_read(UC_ARM_REG_R0)))
        flags = mu.reg_read(UC_ARM_REG_R1)
        o_creat = bool(flags & 0x40)
        o_trunc = bool(flags & 0x200)
        try:
            if o_creat:
                mode = "r+b" if p.exists() and not o_trunc else "w+b"
            else:
                if not p.exists():
                    return 0xFFFFFFFF
                mode = "rb"
            f = open(p, mode)
            fd = next_fd[0]
            next_fd[0] += 1
            open_fds[fd] = f
            return fd
        except OSError:
            return 0xFFFFFFFF

    def h_pread(mu):
        fd = mu.reg_read(UC_ARM_REG_R0)
        buf = mu.reg_read(UC_ARM_REG_R1)
        count = mu.reg_read(UC_ARM_REG_R2)
        # ARM EABI 64-bit off_t on stack or R3? Check pread (32-bit off_t in Android LP32 -> R3)
        off = mu.reg_read(UC_ARM_REG_R3)
        f = open_fds.get(fd)
        if not f:
            return 0xFFFFFFFF
        pos = f.tell()
        f.seek(off)
        data = f.read(count)
        f.seek(pos)
        if data:
            mu.mem_write(buf, data)
        return len(data)

    def h_read(mu):
        fd = mu.reg_read(UC_ARM_REG_R0)
        buf = mu.reg_read(UC_ARM_REG_R1)
        count = mu.reg_read(UC_ARM_REG_R2)
        f = open_fds.get(fd)
        if not f:
            return 0xFFFFFFFF
        data = f.read(count)
        if data:
            mu.mem_write(buf, data)
        return len(data)

    def h_write(mu):
        fd = mu.reg_read(UC_ARM_REG_R0)
        buf = mu.reg_read(UC_ARM_REG_R1)
        count = mu.reg_read(UC_ARM_REG_R2)
        f = open_fds.get(fd)
        if not f:
            return 0xFFFFFFFF
        data = bytes(mu.mem_read(buf, count))
        f.write(data)
        f.flush()
        return len(data)

    def h_close(mu):
        fd = mu.reg_read(UC_ARM_REG_R0)
        f = open_fds.pop(fd, None)
        if f:
            f.close()
        return 0

    def h_unlink(mu):
        p = map_path(read_cstr(mu, mu.reg_read(UC_ARM_REG_R0)))
        try:
            p.unlink()
            return 0
        except OSError:
            return 0xFFFFFFFF

    def h_clock_gettime(mu):
        ts_ptr = mu.reg_read(UC_ARM_REG_R1)
        mu.mem_write(ts_ptr, struct.pack("<2I", 1000, 0))
        return 0

    def h_stack_fail(mu):
        raise RuntimeError("__stack_chk_fail called!")

    sym_table = {
        "pthread_mutex_lock": h_noop_0,
        "pthread_mutex_unlock": h_noop_0,
        "pthread_once": h_pthread_once,
        "pthread_create": h_noop_0,
        "pthread_detach": h_noop_0,
        "nanosleep": h_noop_0,
        "dlopen": h_dlopen,
        "dlsym": h_dlsym,
        "dladdr": h_dladdr,
        "dlclose": h_noop_0,
        "dlerror": h_noop_0,
        "__android_log_print": h_log,
        "__stack_chk_fail": h_stack_fail,
        "property_get": h_property_get,
        "property_get_bool": h_property_get_bool,
        "strcmp": h_strcmp,
        "strlen": h_strlen,
        "memcmp": h_memcmp,
        "memcpy": h_memcpy,
        "__memcpy_chk": h_memcpy,
        "memmove": h_memcpy,
        "memset": h_memset,
        "strtol": h_strtol,
        "access": h_access,
        "open": h_open,
        "__open_2": h_open,
        "pread": h_pread,
        "read": h_read,
        "write": h_write,
        "__write_chk": h_write,
        "close": h_close,
        "unlink": h_unlink,
        "fcntl": h_noop_0,
        "clock_gettime": h_clock_gettime,
        "__cxa_finalize": h_noop_0,
    }

    for slot_map in (wrap_plt, clark_plt):
        for name, got_addr in slot_map.items():
            if name == "pthread_once":
                mu.mem_write(got_addr, struct.pack("<I", PTHREAD_ONCE_ADDR))
            elif name == "__stack_chk_guard":
                mu.mem_write(got_addr, struct.pack("<I", TLS_BASE + 0x14))
            else:
                fn = sym_table.get(name, h_noop_0)
                mu.mem_write(got_addr, struct.pack("<I", alloc_stub(name, fn)))

    def hook_code(mu, address, size, user_data):
        if address in stub_handlers:
            _, fn = stub_handlers[address]
            ret = fn(mu)
            mu.reg_write(UC_ARM_REG_R0, ret & 0xFFFFFFFF)

    mu.hook_add(UC_HOOK_CODE, hook_code, begin=STUB_BASE, end=STUB_BASE + 0x8000)

    def hook_unmapped(mu, access, addr, size, val, user_data):
        pc = mu.reg_read(UC_ARM_REG_PC)
        lr = mu.reg_read(UC_ARM_REG_LR)
        print(f"[{label}] UNMAPPED access={access} addr=0x{addr:x} size={size} pc=0x{pc:x} lr=0x{lr:x}")
        return False

    mu.hook_add(UC_HOOK_MEM_UNMAPPED, hook_unmapped)

    sp_top = [STACK_BASE + 0x38000]

    def call_fn(addr, r0=0, r1=0, r2=0, r3=0, stack_args=()):
        saved_sp = sp_top[0]
        sp = saved_sp - 0x400
        sp_top[0] = sp
        sp -= 4 * len(stack_args)
        sp &= ~7
        for idx, val in enumerate(stack_args):
            mu.mem_write(sp + 4 * idx, struct.pack("<I", val & 0xFFFFFFFF))
        mu.reg_write(UC_ARM_REG_SP, sp)
        mu.reg_write(UC_ARM_REG_LR, RET_SENTINEL)
        mu.reg_write(UC_ARM_REG_R0, r0 & 0xFFFFFFFF)
        mu.reg_write(UC_ARM_REG_R1, r1 & 0xFFFFFFFF)
        mu.reg_write(UC_ARM_REG_R2, r2 & 0xFFFFFFFF)
        mu.reg_write(UC_ARM_REG_R3, r3 & 0xFFFFFFFF)
        cpsr = mu.reg_read(UC_ARM_REG_CPSR)
        if addr & 1:
            mu.reg_write(UC_ARM_REG_CPSR, cpsr | (1 << 5))
        else:
            mu.reg_write(UC_ARM_REG_CPSR, cpsr & ~(1 << 5))
        mu.emu_start(addr, RET_SENTINEL, count=5_000_000)
        res = mu.reg_read(UC_ARM_REG_R0)
        sp_top[0] = saved_sp
        return res

    lib_ptr = call_fn(wrap_exp["sensor_open_lib"])
    assert lib_ptr != 0, f"{label}: sensor_open_lib returned NULL"

    native_v1 = call_fn(wrap_exp["talkman_sensor_native_modes_v1"])
    re16_v1 = call_fn(wrap_exp["talkman_sensor_re16_nativemodes_v1"])

    res_count, = struct.unpack("<I", bytes(mu.mem_read(lib_ptr + OFF_RES + 10 * 20, 4)))
    modes_count, = struct.unpack("<H", bytes(mu.mem_read(lib_ptr + OFF_MODES + 10 * 56, 2)))
    csi_count, = struct.unpack("<H", bytes(mu.mem_read(lib_ptr + OFF_CSI + 10 * 140, 2)))
    crops_count, = struct.unpack("<H", bytes(mu.mem_read(lib_ptr + OFF_CROPS + 10 * 8, 2)))

    slots = []
    for i in range(modes_count):
        # ducati_mode_info
        raw_m = bytes(mu.mem_read(lib_ptr + OFF_MODES + i * 56, 56))
        w, h, ll, fll, vt, op, binn, _pad, min_fps, max_fps, mode_flags, x_off, y_off, scale, pdaf = struct.unpack(
            "<HHHHIIHHffIIIfI", raw_m[:48]
        )
        # ducati_setting
        regs_ptr, reg_cnt, _p, addr_t, data_t = struct.unpack(
            "<IHHI I", bytes(mu.mem_read(lib_ptr + OFF_RES + i * 20, 16))
        )
        reg_map = {}
        for r in range(reg_cnt):
            ra, rv, _rd = struct.unpack("<HHI", bytes(mu.mem_read(regs_ptr + r * 8, 8)))
            reg_map[ra] = rv
        # ducati_csi: csid.lut at offset 12 (count:u8, vc[16] * 3 bytes)
        csi_base = lib_ptr + OFF_CSI + i * 140
        csid_clk, = struct.unpack("<I", bytes(mu.mem_read(csi_base + 8, 4)))
        lut_cnt = mu.mem_read(csi_base + 12, 1)[0]
        vc0 = tuple(mu.mem_read(csi_base + 13, 3))
        vc1 = tuple(mu.mem_read(csi_base + 16, 3)) if lut_cnt > 1 else None
        vc2 = tuple(mu.mem_read(csi_base + 19, 3)) if lut_cnt > 2 else None
        slots.append({
            "slot": i, "w": w, "h": h, "ll": ll, "fll": fll, "vt": vt, "op": op,
            "bin": binn, "max_fps": max_fps, "mode_flags": mode_flags,
            "x": x_off, "y": y_off, "regs": reg_map, "regs_ptr": regs_ptr,
            "lut_cnt": lut_cnt, "vc0": vc0, "vc1": vc1, "vc2": vc2, "csid_clk": csid_clk,
        })

    ops_ptr, = struct.unpack("<I", bytes(mu.mem_read(lib_ptr + OFF_OPS_PTR, 4)))
    pick_fn, = struct.unpack("<I", bytes(mu.mem_read(ops_ptr, 4)))

    next_native_slot = [2]

    def hook_clark_pick(mu, address, size, user_data):
        out_p = mu.reg_read(UC_ARM_REG_R1)
        mu.mem_write(out_p, struct.pack("<I", next_native_slot[0]))
        mu.reg_write(UC_ARM_REG_R0, 0)

    if pick_fn != CLARK_BASE + 0x1711:
        # After sensor_open_lib verified Clark's 0x1710 prologue, turn 0x1710 into Thumb `bx lr`
        mu.mem_write(CLARK_BASE + 0x1710, b"\x70\x47")
        mu.hook_add(UC_HOOK_CODE, hook_clark_pick, begin=CLARK_BASE + 0x1710, end=CLARK_BASE + 0x1712)

    def pick(mask, w, h, fps_f, hfr=0, native_slot=2):
        ctx_ptr = SCRATCH_BASE + 0x100
        state_ptr = SCRATCH_BASE + 0x200
        out_ptr = SCRATCH_BASE + 0x500
        mu.mem_write(ctx_ptr, struct.pack("<II", lib_ptr, state_ptr))
        mu.mem_write(state_ptr, b"\x00" * 0x200)
        mu.mem_write(state_ptr + 0x188, struct.pack("<HH", w, h))
        mu.mem_write(state_ptr + 0x1A4, struct.pack("<f", fps_f))
        mu.mem_write(state_ptr + 0x1B8, struct.pack("<II", mask, hfr))
        mu.mem_write(out_ptr, struct.pack("<I", 0xFFFFFFFF))
        next_native_slot[0] = native_slot
        rc = call_fn(pick_fn, r0=ctx_ptr, r1=out_ptr)
        picked, = struct.unpack("<I", bytes(mu.mem_read(out_ptr, 4)))
        return rc, picked

    for f in open_fds.values():
        f.close()

    return {
        "native_v1": native_v1,
        "re16_v1": re16_v1,
        "counts": (res_count, modes_count, csi_count, crops_count),
        "slots": slots,
        "logs": logs,
        "roi_base": roi_base_reg,
        "roi_ext": roi_ext_reg,
        "pick_fn": pick_fn,
        "clark_pick": CLARK_BASE + 0x1711,
        "pick": pick,
    }


def reg16(regs, hi_addr):
    return ((regs[hi_addr] & 0xFF) << 8) | (regs[hi_addr + 1] & 0xFF)


def check_elf_markers():
    checks = [
        (WRAPPER_SO, [b"RE16_NATIVEMODES_PICK", b"RE16_NATIVEMODES_TABLE", b"RE16_NATIVEMODES_IHDR",
                      b"persist.vendor.camera.talkman.re16.nativemodes", b"talkman_sensor_re16_nativemodes_v1"]),
        (SENSOR_ACK_SO, [b"talkman_sensor_roi_tables_ext_v1", b"TALKMAN_ROIPROFILE"]),
        (WIN_AF_SO, [b"persist.vendor.camera.talkman.re16.nativemodes"]),
        (HAL_SO, [b"persist.vendor.camera.talkman.re16.nativemodes", b"re16_level=%d"]),
    ]
    for path, markers in checks:
        assert path.exists(), f"Missing built module: {path}"
        blob, _, _ = parse_elf32_arm(path)
        for m in markers:
            assert m in blob, f"Missing marker {m!r} in {path.name}"
    print("PASS: ELF32/ARM headers and N2 markers verified in all 4 built modules")


def main():
    check_elf_markers()

    # A. Default (all props off): 7 Clark modes, picker untouched!
    res_a = run_scenario({}, "default")
    assert res_a["counts"] == (7, 7, 7, 7), f"Default counts changed: {res_a['counts']}"
    assert res_a["native_v1"] == 0 and res_a["re16_v1"] == 0
    assert res_a["pick_fn"] == res_a["clark_pick"], "Default must keep Clark picker untouched"
    print("PASS: Scenario A (default re16.nativemodes=0 -> 7 untouched Clark modes)")

    # B. Legacy nativemodes=1, re16.nativemodes=0
    res_b = run_scenario({"persist.camera.talkman.nativemodes": "1"}, "legacy")
    assert res_b["counts"] == (10, 10, 10, 10)
    assert res_b["native_v1"] == 1 and res_b["re16_v1"] == 0
    assert not res_b["roi_ext"], "Legacy nativemodes=1 must not register extended ROI tables"
    # Slot 4 stays Clark 1336x752 HFR, slot 1 stays windows-geometry 4992x3744 (NOT 2x crop 2672x1504)
    assert (res_b["slots"][4]["w"], res_b["slots"][4]["h"]) == (1336, 752)
    assert (res_b["slots"][1]["w"], res_b["slots"][1]["h"]) == (4992, 3744)
    assert (res_b["slots"][3]["w"], res_b["slots"][3]["h"]) == (4664, 2624)
    assert (res_b["slots"][6]["w"], res_b["slots"][6]["h"]) == (4664, 2624)
    print("PASS: Scenario B (legacy nativemodes=1 -> 4 base Windows modes, extended slots untouched)")

    # C. N2 Level 1 DPCM (re16.nativemodes=1)
    res_c = run_scenario({"persist.vendor.camera.talkman.re16.nativemodes": "1"}, "n2-L1-dpcm")
    assert res_c["counts"] == (10, 10, 10, 10)
    assert res_c["native_v1"] == 1 and res_c["re16_v1"] == 1
    assert any("RE16_NATIVEMODES_IHDR" in line for line in res_c["logs"]), "Missing RE16_NATIVEMODES_IHDR log"
    assert res_c["roi_ext"]["crop16"] == res_c["slots"][1]["regs_ptr"]
    assert res_c["roi_ext"]["crop17"] == res_c["slots"][3]["regs_ptr"]
    assert res_c["roi_ext"]["crop15"] == res_c["slots"][6]["regs_ptr"]

    s = res_c["slots"]
    # Verify exact IMX230 registers & mode_info (y_offset = physical_y - 136 active origin) for every slot!
    # Slot 0: DCC 1 (0xFF00) 5344x3744 (0,136 -> active 0,0) bin 1 RAW10
    assert (s[0]["w"], s[0]["h"], s[0]["x"], s[0]["y"], s[0]["bin"]) == (5344, 3744, 0, 0, 1)
    assert reg16(s[0]["regs"], 0x0112) == 0x0A0A and s[0]["regs"][0x0309] == 10
    assert reg16(s[0]["regs"], 0x0344) == 0 and reg16(s[0]["regs"], 0x0346) == 136
    assert reg16(s[0]["regs"], 0x034C) == 5344 and reg16(s[0]["regs"], 0x034E) == 3744
    assert s[0]["vc0"] == (0, 0x2B, 2)

    # Slot 1: DCC 16 (0xFF0F) 2672x1504 (1336,1256 -> active 1336,1120) bin 1 DPCM 2x crop 16:9
    assert (s[1]["w"], s[1]["h"], s[1]["x"], s[1]["y"], s[1]["bin"]) == (2672, 1504, 1336, 1120, 1)
    assert reg16(s[1]["regs"], 0x0112) == 0x0A08 and s[1]["regs"][0x0309] == 8
    assert reg16(s[1]["regs"], 0x0344) == 1336 and reg16(s[1]["regs"], 0x0346) == 1256
    assert reg16(s[1]["regs"], 0x034C) == 2672 and reg16(s[1]["regs"], 0x034E) == 1504
    assert s[1]["regs"][0x0900] == 0 and s[1]["vc0"] == (0, 0x30, 5)
    assert s[1]["fll"] == 1660 and s[1]["max_fps"] >= 59.9

    # Slot 2: DCC 2 (0xFF01) 5344x3008 (0,504 -> active 0,368) bin 1 RAW10
    assert (s[2]["w"], s[2]["h"], s[2]["x"], s[2]["y"], s[2]["bin"]) == (5344, 3008, 0, 368, 1)
    assert reg16(s[2]["regs"], 0x0112) == 0x0A0A and s[2]["vc0"] == (0, 0x2B, 2)

    # Slot 3: DCC 17 (0xFF10) 2496x1872 (1424,1072 -> active 1424,936) bin 1 DPCM 2x crop 4:3
    assert (s[3]["w"], s[3]["h"], s[3]["x"], s[3]["y"], s[3]["bin"]) == (2496, 1872, 1424, 936, 1)
    assert reg16(s[3]["regs"], 0x0112) == 0x0A08 and s[3]["regs"][0x0309] == 8
    assert reg16(s[3]["regs"], 0x0344) == 1424 and reg16(s[3]["regs"], 0x0346) == 1072
    assert reg16(s[3]["regs"], 0x034C) == 2496 and reg16(s[3]["regs"], 0x034E) == 1872
    assert s[3]["regs"][0x0900] == 0 and s[3]["vc0"] == (0, 0x30, 5)

    # Slot 4: DCC 14 (0xFF0D) 1284x724 (104,560 -> active 104,424) bin 4 DPCM HFR 120fps, 2-VC no PDAF
    assert (s[4]["w"], s[4]["h"], s[4]["x"], s[4]["y"], s[4]["bin"]) == (1284, 724, 104, 424, 4)
    assert reg16(s[4]["regs"], 0x0112) == 0x0A08 and s[4]["regs"][0x0309] == 8
    assert reg16(s[4]["regs"], 0x0344) == 104 and reg16(s[4]["regs"], 0x0346) == 560
    assert s[4]["regs"][0x0900] == 1 and s[4]["regs"][0x0901] == 0x44 and s[4]["regs"][0x0902] == 2
    assert s[4]["fll"] == 830 and s[4]["max_fps"] >= 119.5 and s[4]["mode_flags"] == 2
    assert s[4]["lut_cnt"] == 2 and s[4]["vc0"] == (0, 0x30, 5)

    # Slot 5: Preserved Clark RAW10 iHDR (5344x3008, mode=4, 0x3000=0x65)
    assert (s[5]["w"], s[5]["h"], s[5]["mode_flags"]) == (5344, 3008, 4)
    assert s[5]["regs"].get(0x3000) == 0x65

    # Slot 6: DCC 15 (0xFF0E) 1792x1008 (880,1000 -> active 880,864) bin 2 DPCM 1.5x crop 90fps
    assert (s[6]["w"], s[6]["h"], s[6]["x"], s[6]["y"], s[6]["bin"]) == (1792, 1008, 880, 864, 2)
    assert reg16(s[6]["regs"], 0x0112) == 0x0A08 and s[6]["regs"][0x0309] == 8
    assert reg16(s[6]["regs"], 0x0344) == 880 and reg16(s[6]["regs"], 0x0346) == 1000
    assert s[6]["regs"][0x0900] == 1 and s[6]["regs"][0x0901] == 0x22
    assert s[6]["fll"] == 1106 and s[6]["max_fps"] >= 89.5 and s[6]["vc0"] == (0, 0x30, 5)

    # Slot 7: DCC 11 (0xFF0A) 2672x1504 (0,504 -> active 0,368) bin 2 DPCM 60fps capable
    assert (s[7]["w"], s[7]["h"], s[7]["x"], s[7]["y"], s[7]["bin"]) == (2672, 1504, 0, 368, 2)
    assert s[7]["fll"] == 1660 and s[7]["max_fps"] >= 59.9 and s[7]["vc0"] == (0, 0x30, 5)

    # Slot 8: DCC 12 (0xFF0B) 2496x1872 (176,136 -> active 176,0) bin 2 DPCM
    assert (s[8]["w"], s[8]["h"], s[8]["x"], s[8]["y"], s[8]["bin"]) == (2496, 1872, 176, 0, 2)
    assert s[8]["vc0"] == (0, 0x30, 5)

    # Slot 9: DCC 3 (0xFF02) 4992x3744 (176,136 -> active 176,0) bin 1 RAW10
    assert (s[9]["w"], s[9]["h"], s[9]["x"], s[9]["y"], s[9]["bin"]) == (4992, 3744, 176, 0, 1)
    assert s[9]["vc0"] == (0, 0x2B, 2)

    # Test picker in Level 1
    PREVIEW, STILL, VIDEO, RAW = (1 << 1), (1 << 3), (1 << 4), (1 << 8)
    assert res_c["pick"](RAW | STILL, 5344, 3744, 30.0) == (0, 0)         # DCC 1
    assert res_c["pick"](STILL, 5344, 3008, 30.0) == (0, 2)               # DCC 2
    assert res_c["pick"](STILL, 4992, 3744, 30.0) == (0, 9)               # DCC 3
    assert res_c["pick"](STILL, 5344, 3744, 30.0) == (0, 0)               # DCC 1
    assert res_c["pick"](PREVIEW, 1920, 1080, 30.0) == (0, 7)             # DCC 11
    assert res_c["pick"](PREVIEW, 1440, 1080, 30.0) == (0, 8)             # DCC 12
    assert res_c["pick"](VIDEO | PREVIEW, 3840, 2160, 30.0) == (0, 2)     # DCC 2 HQ 4K
    assert res_c["pick"](VIDEO | PREVIEW, 1920, 1080, 30.0) == (0, 2)     # DCC 2 HQ 1080p
    assert res_c["pick"](VIDEO | PREVIEW, 1920, 1080, 60.0) == (0, 7)     # DCC 11 60fps
    assert res_c["pick"](VIDEO | PREVIEW, 1280, 720, 120.0, hfr=1) == (0, 4)  # DCC 14 HFR
    assert res_c["pick"](VIDEO | PREVIEW, 1792, 1008, 90.0) == (0, 6)     # DCC 15 90fps
    assert res_c["pick"](VIDEO | PREVIEW, 1920, 1080, 30.0, native_slot=5) == (0, 5)  # Clark RAW10 iHDR preserved
    assert res_c["pick"](VIDEO | PREVIEW, 1920, 1080, 30.0, native_slot=6) == (0, 5)  # Clark RAW10 iHDR preserved
    print("PASS: Scenario C (re16.nativemodes=1 DPCM -> all 10 slots, registers, CSI LUT, picker + iHDR fallback exact)")

    # D. N2 Level 2 DPCM (2x center-crop)
    res_d = run_scenario({"persist.vendor.camera.talkman.re16.nativemodes": "2"}, "n2-L2-2xcrop")
    assert res_d["re16_v1"] == 2
    assert res_d["pick"](PREVIEW, 1920, 1080, 30.0) == (0, 1)             # DCC 16 (2x 16:9)
    assert res_d["pick"](PREVIEW, 1440, 1080, 30.0) == (0, 3)             # DCC 17 (2x 4:3)
    assert res_d["pick"](VIDEO | PREVIEW, 1920, 1080, 30.0) == (0, 1)     # DCC 16
    assert res_d["pick"](VIDEO | PREVIEW, 1920, 1080, 60.0) == (0, 1)     # DCC 16 60fps
    assert res_d["pick"](STILL, 2672, 1504, 30.0) == (0, 1)               # DCC 16 crop still
    assert res_d["pick"](STILL, 2496, 1872, 30.0) == (0, 3)               # DCC 17 crop still
    assert res_d["pick"](STILL, 5344, 3008, 30.0) == (0, 2)               # Full still falls back to DCC 2
    assert res_d["pick"](VIDEO | PREVIEW, 1280, 720, 120.0, hfr=1) == (0, 4)  # HFR stays DCC 14
    assert res_d["pick"](RAW | STILL, 5344, 3744, 30.0) == (0, 0)         # RAW stays DCC 1
    print("PASS: Scenario D (re16.nativemodes=2 -> 2x center-crop DCC 16/17 exact)")

    # E. N2 Level 3 DPCM (1.5x center-crop + 2x2 bin)
    res_e = run_scenario({"persist.vendor.camera.talkman.re16.nativemodes": "3"}, "n2-L3-1.5xcrop")
    assert res_e["re16_v1"] == 3
    assert res_e["pick"](PREVIEW, 1920, 1080, 30.0) == (0, 6)             # DCC 15
    assert res_e["pick"](VIDEO | PREVIEW, 1920, 1080, 60.0) == (0, 6)     # DCC 15 60fps
    assert res_e["pick"](PREVIEW, 1440, 1080, 30.0) == (0, 8)             # 4:3 -> DCC 12
    print("PASS: Scenario E (re16.nativemodes=3 -> 1.5x center-crop DCC 15 exact)")

    # F. N2 Level 1 RAW10 variant
    res_f = run_scenario({
        "persist.vendor.camera.talkman.re16.nativemodes": "1",
        "persist.camera.talkman.nativepreview": "raw10",
    }, "n2-L1-raw10")
    sf = res_f["slots"]
    for slot_idx in (1, 3, 4, 6, 7, 8):
        assert reg16(sf[slot_idx]["regs"], 0x0112) == 0x0A0A, f"slot {slot_idx} not RAW10"
        assert sf[slot_idx]["regs"][0x0309] == 10, f"slot {slot_idx} OPPXCK_DIV != 10"
        assert sf[slot_idx]["vc0"] == (0, 0x2B, 2), f"slot {slot_idx} CSI not RAW10"
    print("PASS: Scenario F (re16.nativemodes=1 + nativepreview=raw10 -> RAW10 on all slots)")
    print("ALL N2 ARM32 ELF TESTS PASSED!")


if __name__ == "__main__":
    main()
