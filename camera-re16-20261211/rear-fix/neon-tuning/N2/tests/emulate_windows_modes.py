#!/usr/bin/env python3
"""Unicorn Path A emulator for qccamrearsensor_primarySMIApp8992.sys mode pipeline.

Executes the real ARM Thumb-2 Windows driver code on 0AEACA05.dcc (0xFF00..0xFF11):
  1. cam_drv_SMIApp_compute_output_modes (0x00411f7c)
  2. SMIApp_InitializeSensorMode         (0x00406b20)
  3. Aspect-group insertion sort         (0x00406a58)
  4. Zoom/FOV ratio computation          (0x004068bc)
  5. FindSensorMode                      (0x004049a4)

Proves which of the 18 DCC modes Windows 10 Mobile actually publishes vs skips
(including 0xFF11 RAW14 iHDR) and exact operational roles, zoom factors, clocks,
and mode selection for still, preview, video, HFR, and 2x center-crop.
"""
import json
import struct
import sys
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "camera-re16-20261211/.pylib"))

from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB, UC_HOOK_CODE
from unicorn.arm_const import (
    UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
    UC_ARM_REG_SP, UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_S0,
    UC_ARM_REG_C1_C0_2, UC_ARM_REG_FPEXC,
)

PE_PATH = WORK / "local-resources/extracted/windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys"
DCC_PATH = WORK / "local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc"
BLOCKS_PATH = WORK / "local-resources/dcc-blocks.json"

STOP_ADDR = 0x000F0000


def load_pe(mu, pe_bytes):
    pe_off, = struct.unpack_from("<I", pe_bytes, 0x3C)
    num_sec, = struct.unpack_from("<H", pe_bytes, pe_off + 6)
    opt_sz, = struct.unpack_from("<H", pe_bytes, pe_off + 20)
    img_base, = struct.unpack_from("<I", pe_bytes, pe_off + 24 + 28)
    size_img, = struct.unpack_from("<I", pe_bytes, pe_off + 24 + 56)
    map_sz = ((size_img + 0xFFFF) // 0x10000) * 0x10000
    mu.mem_map(img_base, map_sz)
    mu.mem_write(img_base, pe_bytes[:0x400])
    for i in range(num_sec):
        soff = pe_off + 24 + opt_sz + i * 40
        vsz, rva, rsz, raw = struct.unpack_from("<4I", pe_bytes, soff + 8)
        if rsz:
            mu.mem_write(img_base + rva, pe_bytes[raw : raw + min(rsz, vsz or rsz)])
    return img_base


def read_cstr(mu, addr, maxlen=160):
    if addr < 0x10000:
        return ""
    try:
        raw = bytes(mu.mem_read(addr, maxlen))
    except Exception:
        return ""
    return raw.split(b"\0", 1)[0].decode("ascii", "replace")


def main():
    pe = PE_PATH.read_bytes()
    dcc = DCC_PATH.read_bytes()
    blocks = {
        b["id"]: b
        for e in json.load(open(BLOCKS_PATH))
        if e["path"] == "0AEACA05.dcc"
        for b in e["blocks"]
    }

    mu = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
    # Enable VFP/NEON (CP10/CP11 + FPEXC.EN)
    c1 = mu.reg_read(UC_ARM_REG_C1_C0_2)
    mu.reg_write(UC_ARM_REG_C1_C0_2, c1 | (0xF << 20))
    mu.reg_write(UC_ARM_REG_FPEXC, 0x40000000)

    load_pe(mu, pe)
    # Stack, heap, scratch, stop stub
    mu.mem_map(STOP_ADDR, 0x10000)
    mu.mem_map(0x10000000, 0x00400000)  # heap + mode buffers + wrapper obj
    mu.mem_map(0x20000000, 0x00100000)  # stack

    logs = []
    heap_ptr = [0x10200000]

    def hook_code(uc, address, size, user_data):
        if address == 0x0041F458:
            # Trace print: r1 = fmt, r2/r3/stack = args
            fmt = read_cstr(uc, uc.reg_read(UC_ARM_REG_R1))
            r2 = uc.reg_read(UC_ARM_REG_R2)
            r3 = uc.reg_read(UC_ARM_REG_R3)
            sp = uc.reg_read(UC_ARM_REG_SP)
            s0, s1, s2, s3 = struct.unpack("<4I", bytes(uc.mem_read(sp, 16)))
            logs.append((fmt, r2, r3, s0, s1, s2, s3))
            uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR))
        elif address == 0x0041FB14:
            # Platform chip ID helper -> MSM8992 (0xFB -> 0x14)
            uc.reg_write(UC_ARM_REG_R0, 0x14)
            uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR))
        elif address == 0x1000FF00:
            # Allocator callback *DAT_0083b340(size)
            sz = uc.reg_read(UC_ARM_REG_R0)
            p = heap_ptr[0]
            heap_ptr[0] = (p + sz + 15) & ~15
            uc.reg_write(UC_ARM_REG_R0, p)
            uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR))

    mu.hook_add(UC_HOOK_CODE, hook_code, begin=0x0041F458, end=0x0041F458)
    mu.hook_add(UC_HOOK_CODE, hook_code, begin=0x0041FB14, end=0x0041FB14)
    mu.hook_add(UC_HOOK_CODE, hook_code, begin=0x1000FF00, end=0x1000FF00)

    # MSM8992 init (0x40a72a..0x40a756): chip_id=0x14 sets hq_video_max_pclk (0x449ca4) = 0x258 (600 MHz)
    mu.mem_write(0x00449CA4, struct.pack("<I", 600))

    def call(addr, r0=0, r1=0, r2=0, r3=0, stack_args=(), s0=None):
        sp = 0x20080000
        if stack_args:
            sp -= 4 * len(stack_args)
            mu.mem_write(sp, struct.pack(f"<{len(stack_args)}I", *stack_args))
        mu.reg_write(UC_ARM_REG_SP, sp)
        mu.reg_write(UC_ARM_REG_R0, r0)
        mu.reg_write(UC_ARM_REG_R1, r1)
        mu.reg_write(UC_ARM_REG_R2, r2)
        mu.reg_write(UC_ARM_REG_R3, r3)
        if s0 is not None:
            mu.reg_write(UC_ARM_REG_S0, struct.unpack("<I", struct.pack("<f", s0))[0])
        mu.reg_write(UC_ARM_REG_LR, STOP_ADDR | 1)
        mu.emu_start(addr | 1, STOP_ADDR, timeout=5_000_000, count=2_000_000)
        return mu.reg_read(UC_ARM_REG_R0)

    # ---- Step 1: Prepare SMIA++ sensor limits struct (*DAT_0083b3ac) for IMX230 (0x0A, 0xEACA) ----
    limits = 0x10010000
    mu.mem_write(0x0083B3AC, struct.pack("<I", limits))
    mu.mem_write(0x0083B340, struct.pack("<I", 0x1000FF00 | 1))  # alloc cb
    # Manufacturer=0x0A (Sony), Model=0xEACA (IMX230)
    mu.mem_write(limits + 0x164, struct.pack("<H", 0xEACA))
    mu.mem_write(limits + 0x16D, struct.pack("<B", 0x0A))
    # Dual-channel PLL scaling: IMX230 uses dual VT/OP pixel clocks (2x per 0x412510)?
    # Check IMX230 clocks in native_modes.h:
    #   DCC 2: pre=1, mult=124, vt_pix=5, vt_sys=2, ext=9.6 MHz -> 9.6*124*10/(1*5*2) = 1190.4 MHz? Wait:
    #   9.6*124 / (5*2) = 119.04 MHz * 4 = 476.16 MHz!!
    #   Look at 0x412510: if *(int*)(limits+0xc4)==1: vt *= *(u8*)(limits+0xa8), op *= *(u8*)(limits+0xc8)
    #   476160 / 119040 = 4! And for DCC 11 (vt_pix=4, vt_sys=2, mult=124): 9.6*124/(4*2) = 148.8 MHz * 4 = 595.2 MHz!
    #   For DCC 11 OP (op_pix=8, op_sys=1, mult=79): 9.6*79/(8*1) = 94.8 MHz * 4 = 379.2 MHz!
    #   EXACT MATCH: +0xc4=1, +0xa8=4 (4-lane/4-pipe VT mult), +0xc8=4 (OP mult)!
    mu.mem_write(limits + 0xC4, struct.pack("<I", 1))
    mu.mem_write(limits + 0xA8, struct.pack("<B", 4))
    mu.mem_write(limits + 0xC8, struct.pack("<B", 4))
    # IMX230 SMIA analog gain limits (+0x28..+0x34): min=0, max=448, step=1, m0=0, c0=512, m1=-1, c1=512
    # +0x48..+0x50: digital gain min=256, max=1024, step=1
    mu.mem_write(limits + 0x28, struct.pack("<HHHhhhh", 0, 448, 1, 0, 512, -1, 512))
    mu.mem_write(limits + 0x48, struct.pack("<IHHH", 1, 256, 1024, 1))
    # IMX230 SMIA integration/frame limits (measured from IMX230 / Clark: margin=20, min_fll=234, max_fll=65535, llp=6024..65535, min_blank=86)
    mu.mem_write(limits + 0x40, struct.pack("<HHHH", 1, 20, 0, 0))
    mu.mem_write(limits + 0x168, struct.pack("<HH", 0, 0))
    # Non-binned limits (0x83b3d0) and binned limits (0x83b3a0):
    # [min_fll, max_fll, min_llp, max_llp, min_frame_blank, max_frame_blank] -> 3 x u32 = 12 bytes
    mu.mem_write(0x0083B3D0, struct.pack("<HHHHHH", 234, 65535, 6024, 65535, 86, 65535))
    mu.mem_write(0x0083B3A0, struct.pack("<HHHHHH", 234, 65535, 6024, 65535, 86, 65535))
    mu.mem_write(0x0083B380, struct.pack("<I", 960))     # ext_clk x100 = 9.6 MHz
    mu.mem_write(0x0083B390, struct.pack("<I", 3))       # 4 CSI lanes (lane_mode=3)
    mu.mem_write(0x0083B39C, struct.pack("<I", 600))     # max pixel rate Mpix/s

    # Populate CDCC mode pointer table at 0x0083a6c0 (18 blocks: 0xFF00..0xFF11)
    # Entry i: [0x83a6c0 + i*8] = ptr to reg triples, [0x83a6c4 + i*8] = num_regs (u16)
    mu.mem_write(0x00831F1C, struct.pack("<I", 18))
    mu.mem_write(0x00831EDF, struct.pack("<B", 0))
    dcc_buf = 0x10020000
    for i in range(18):
        b = blocks[0xFF00 + i]
        raw = dcc[b["offset"] : b["offset"] + b["size"]]
        nreg = (len(raw) - 3) // 3  # exclude trailing 00 00 00 sentinel
        addr = dcc_buf + i * 0x200
        mu.mem_write(addr, raw)
        mu.mem_write(0x0083A6C0 + i * 8, struct.pack("<IH", addr, nreg))

    cdcc_modes_out = 0x10040000
    rc = call(0x00411F7C, r0=cdcc_modes_out)
    print(f"cam_drv_SMIApp_compute_output_modes(0x411f7c) rc={rc}, count={mu.mem_read(0x00831EDF, 1)[0]}")

    # Print any non-supported format messages
    for fmt, r2, r3, s0, s1, s2, s3 in logs:
        if "non-supported" in fmt or "ERROR" in fmt:
            print("  [411f7c LOG]", fmt, (r2, r3))
    logs.clear()

    # Dump parsed 0xa4-byte structs from 0x411f7c
    cdcc_summary = []
    for i in range(18):
        raw = bytes(mu.mem_read(cdcc_modes_out + i * 0xA4, 0xA4))
        woi_w, woi_h, op_w, op_h = struct.unpack_from("<4H", raw, 0)
        fmt_enum, = struct.unpack_from("<I", raw, 0x58)
        bitmask, lane_mode, ext_clk, vt_khz, op_khz = struct.unpack_from("<5I", raw, 0x60)
        llp, = struct.unpack_from("<H", raw, 0x7C)
        max_fps100, = struct.unpack_from("<H", raw, 0x94)
        bin_fac, sub_fac = struct.unpack_from("<BB", raw, 0x98)
        cdcc_summary.append({
            "dcc": i + 1, "block": f"0x{0xff00+i:04x}",
            "woi": [woi_w, woi_h], "op": [op_w, op_h],
            "fmt_enum": fmt_enum, "bitmask": bitmask,
            "lane_mode": lane_mode, "ext_clk": ext_clk,
            "vt_khz": vt_khz, "op_khz": op_khz, "llp": llp,
            "max_fps100": max_fps100, "bin_fac": bin_fac, "sub_fac": sub_fac,
        })

    # ---- Step 2: Run SMIApp_InitializeSensorMode (0x406b20) + sort (0x406a58) + zoom (0x4068bc) ----
    wrapper = 0x10080000  # size ~0x30000
    mu.mem_write(0x008390C0, struct.pack("<I", wrapper))
    # Descriptor *DAT_008390c8 points to camera_details struct:
    # +0x00: u16 num_modes, +0x04: ptr to cdcc_modes_out, +0x08: caps bitmask (bit 2 = DPCM supported!),
    # +0x12: u16 max_gain, +0x28: pixel_order (0=RGGB), +0x3e: u8 dpcm_dt (0x30), +0x54: u8 flag
    details = 0x10070000
    mu.mem_write(0x008390C8, struct.pack("<I", details))
    mu.mem_write(details + 0x00, struct.pack("<H", 18))
    mu.mem_write(details + 0x04, struct.pack("<I", cdcc_modes_out))
    mu.mem_write(details + 0x08, struct.pack("<I", 0x00000007))  # RAW10 + RAW8 + DPCM 10->8
    mu.mem_write(details + 0x12, struct.pack("<H", 2048))
    mu.mem_write(details + 0x28, struct.pack("<I", 0))
    mu.mem_write(details + 0x3E, struct.pack("<B", 0x30))
    # Wrapper fields: +0x2b788? Check sensor model at [r6 + r5] -> let's find offset of sensor model
    # From 0x40738e: ldr r2, [r6, r5]; cmp r2, #0xeaca (r5 is loaded earlier in 0x4072..)
    # Set wrapper + 0x3c = 0 (orientation), +0x2e728 = 0
    mu.mem_write(wrapper + 0x2B77C, struct.pack("<I", 18))

    published = 0
    pub_list = []
    skipped_list = []
    for cdcc_idx in range(18):
        logs.clear()
        call(0x00406B20, r0=wrapper, r1=published, r2=cdcc_idx)
        slot_base = wrapper + published * 0x8A4
        op_modes, = struct.unpack("<I", bytes(mu.mem_read(slot_base + 0x94, 4)))
        if op_modes != 0:
            call(0x00406A58, r0=wrapper, r1=published)
            pub_list.append((published, cdcc_idx))
            published += 1
        else:
            reason = [f for f, *_ in logs if "skipping" in f or "due to" in f]
            skipped_list.append((cdcc_idx, reason))

    mu.mem_write(wrapper + 0x2B77C, struct.pack("<I", published))
    # Run zoom calculator 0x4068bc!
    call(0x004068BC, r0=wrapper)

    print(f"\nPublished by Windows SMIApp wrapper: {published}/18 modes (skipped: {len(skipped_list)})")
    for cdcc_idx, reason in skipped_list:
        print(f"  SKIPPED DCC {cdcc_idx+1} (0x{0xff00+cdcc_idx:04x}): {reason}")

    print("\nWrap  DCC#  Block   WOI        Out        Fmt  Bitmask  OpModes     MaxFPS  MinFI_us  Zoom    VT_MHz  OP_MHz  DT    DF")
    win_modes = []
    for widx, cdcc_idx in pub_list:
        sb = wrapper + widx * 0x8A4
        c = cdcc_summary[cdcc_idx]
        op_modes, = struct.unpack("<I", bytes(mu.mem_read(sb + 0x94, 4)))
        pclk_hz, = struct.unpack("<I", bytes(mu.mem_read(sb + 0x7C, 4)))
        vt_hz, = struct.unpack("<I", bytes(mu.mem_read(sb + 0x874, 4)))
        out_fmt, = struct.unpack("<I", bytes(mu.mem_read(sb + 0x878, 4)))
        out_w, out_h = struct.unpack("<II", bytes(mu.mem_read(sb + 0x880, 8)))
        min_fi, = struct.unpack("<I", bytes(mu.mem_read(sb + 0x8A8, 4)))
        woi_w, woi_h = struct.unpack("<HH", bytes(mu.mem_read(sb + 0x8D4, 4)))
        zoom, = struct.unpack("<f", bytes(mu.mem_read(sb + 0x8E8, 4)))
        csi_dt, = struct.unpack("<I", bytes(mu.mem_read(sb + 0x11C, 4)))
        csi_df, = struct.unpack("<I", bytes(mu.mem_read(sb + 0x124, 4)))
        print(
            f"{widx:4d}  {cdcc_idx+1:4d}  0x{0xff00+cdcc_idx:04x}  "
            f"{woi_w:4d}x{woi_h:<4d}  {out_w:4d}x{out_h:<4d}  "
            f"{out_fmt:3d}  0x{c['bitmask']:04x}   0x{op_modes:08x}  "
            f"{c['max_fps100']/100:6.2f}  {min_fi:8d}  {zoom:6.3f}  "
            f"{vt_hz/1e6:6.2f}  {pclk_hz/1e6:6.2f}  0x{csi_dt:02x}  {csi_df:2d}"
        )
        win_modes.append({
            "wrap_idx": widx, "dcc": cdcc_idx + 1, "block": f"0x{0xff00+cdcc_idx:04x}",
            "woi": [woi_w, woi_h], "out": [out_w, out_h],
            "out_fmt": out_fmt, "bitmask": c["bitmask"], "op_modes": op_modes,
            "max_fps": round(c["max_fps100"] / 100.0, 2), "min_fi_us": min_fi,
            "zoom": round(zoom, 4), "vt_hz": vt_hz, "op_hz": pclk_hz,
            "csi_dt": csi_dt, "csi_df": csi_df,
        })

    # ---- Step 3: Query FindSensorMode (0x4049a4) for key Android/Windows use cases ----
    # Signature from 0x4045d4:
    #   r0 = opMode (1=VF, 2=STILL, 4=VIDEO, 8=HS_STILL)
    #   r1 = req_w, r2 = req_h, r3 = min_w
    #   s0 = zoom (float)
    #   stack: [min_h, flags_or_unk, frame_interval_us, &out_mode, extra_flags, ..., ...]
    out_slot_addr = 0x1000F000
    queries = [
        ("VF 16:9 1920x1080 30fps zoom=1.0", 1, 1920, 1080, 33333, 1.0, 0),
        ("VF 16:9 1920x1080 30fps zoom=2.0", 1, 1920, 1080, 33333, 2.0, 0),
        ("VF 4:3  1440x1080 30fps zoom=1.0", 1, 1440, 1080, 33333, 1.0, 0),
        ("VF 4:3  1440x1080 30fps zoom=2.0", 1, 1440, 1080, 33333, 2.0, 0),
        ("STILL 16:9 5344x3008 zoom=1.0",    2, 5344, 3008, 66666, 1.0, 0),
        ("STILL 4:3  4992x3744 zoom=1.0",    2, 4992, 3744, 66666, 1.0, 0),
        ("STILL native 5344x3744 zoom=1.0",  2, 5344, 3744, 66666, 1.0, 0),
        ("STILL 16:9 2672x1504 zoom=2.0",    2, 2672, 1504, 66666, 2.0, 0),
        ("STILL 4:3  2496x1872 zoom=2.0",    2, 2496, 1872, 66666, 2.0, 0),
        ("VIDEO 4K   3840x2160 30fps z=1.0", 4, 3840, 2160, 33333, 1.0, 0),
        ("VIDEO 1080p 1920x1080 30fps z=1",  4, 1920, 1080, 33333, 1.0, 0),
        ("VIDEO 1080p 1920x1080 30fps z=2",  4, 1920, 1080, 33333, 2.0, 0),
        ("VIDEO 1080p 1920x1080 60fps z=1",  4, 1920, 1080, 16666, 1.0, 0),
        ("VIDEO 720p 1280x720 120fps z=auto",4, 1280,  720,  8333, 0.0, 0),
        ("VIDEO 720p 1280x720 120fps z=1.05",4, 1280,  720,  8333, 1.05, 0),
        ("VIDEO 1080p 1792x1008 60fps z=1.5",4, 1792, 1008, 16666, 1.5, 0),
    ]
    print("\n=== FindSensorMode (0x004049a4) Unicorn Path A decisions ===")
    decisions = []
    for label, opm, rw, rh, fi_us, zm, xflags in queries:
        mu.mem_write(out_slot_addr, struct.pack("<I", 0xFFFFFFFF))
        # In 0x4045d4: [sp]=min_h, [sp+4]=r5+0xc, [sp+8]=r5+0x10, [sp+0xc]=&out, [sp+0x10]=..., [sp+0x14]=...
        # From 0x4049a4 decomp:
        #   in_stack_00000004 = min_h (after push?) Wait: in 0x4045d4:
        #   [sp+0]=min_h, [sp+4]=min_h_or_unk, [sp+8]=fi_us? Let's check exact offsets in 0x4049a4!
        #   Look at 0x404630..0x40463c:
        #     [sp+0x00] = r5+0x1c (min_h)
        #     [sp+0x04] = r5+0x0c (extra_flags / unk)
        #     [sp+0x08] = r5+0x10 (fi_us)
        #     [sp+0x0c] = &out_mode
        #     [sp+0x10] = [wrapper+0x2e500]
        #     [sp+0x14] = [wrapper+0x2e504]
        #   And in 0x4049a4: in_stack_00000004 = [sp+0] (min_h), in_stack_0000000c = [sp+8] (fi_us),
        #   in_stack_00000010 = [sp+0xc] (&out), in_stack_00000014 = [sp+0x10] (flags)
        rc = call(
            0x004049A4,
            r0=opm, r1=rw, r2=rh, r3=0,
            stack_args=(0, 0, fi_us, out_slot_addr, xflags, 0),
            s0=zm,
        )
        chosen, = struct.unpack("<I", bytes(mu.mem_read(out_slot_addr, 4)))
        if rc == 0 and chosen < len(win_modes):
            m = win_modes[chosen]
            desc = f"wrap={chosen:2d} DCC {m['dcc']:2d} ({m['block']}) {m['out'][0]}x{m['out'][1]} zoom={m['zoom']:.2f} fmt={m['out_fmt']} op=0x{m['op_modes']:08x}"
        else:
            desc = f"NOT FOUND (rc={rc})"
        print(f"  {label:<36s} -> {desc}")
        decisions.append({"query": label, "rc": rc, "chosen": chosen if rc == 0 else None,
                          "dcc": win_modes[chosen]["dcc"] if rc == 0 and chosen < len(win_modes) else None})

    out_json = WORK / "camera-re16-20261211/rear-fix/neon-tuning/N2/logs/windows-modes-unicorn.json"
    out_json.write_text(json.dumps({
        "cdcc_parsed": cdcc_summary,
        "published_count": published,
        "skipped": skipped_list,
        "published_modes": win_modes,
        "find_sensor_mode_decisions": decisions,
    }, indent=2))
    print(f"\nSaved {out_json}")

    # Strict Path A verification assertions against 0AEACA05.dcc + qccamrearsensor
    assert published == 17, f"expected 17 published modes, got {published}"
    assert [s[0] for s in skipped_list] == [17], f"expected only CDCC index 17 (0xFF11 RAW14 iHDR) skipped, got {skipped_list}"
    assert cdcc_summary[17]["fmt_enum"] == 0xFF and cdcc_summary[17]["block"] == "0xff11"
    expected_decisions = {
        "VF 16:9 1920x1080 30fps zoom=1.0": 11,
        "VF 16:9 1920x1080 30fps zoom=2.0": 16,
        "VF 4:3  1440x1080 30fps zoom=1.0": 12,
        "VF 4:3  1440x1080 30fps zoom=2.0": 17,
        "STILL 16:9 5344x3008 zoom=1.0": 2,
        "STILL 4:3  4992x3744 zoom=1.0": 3,
        "STILL native 5344x3744 zoom=1.0": 1,
        "STILL 16:9 2672x1504 zoom=2.0": 6,
        "STILL 4:3  2496x1872 zoom=2.0": 7,
        "VIDEO 4K   3840x2160 30fps z=1.0": 8,
        "VIDEO 1080p 1920x1080 30fps z=1": 8,
        "VIDEO 1080p 1920x1080 30fps z=2": 16,
        "VIDEO 1080p 1920x1080 60fps z=1": 10,
        "VIDEO 720p 1280x720 120fps z=auto": 14,
        "VIDEO 720p 1280x720 120fps z=1.05": 14,
        "VIDEO 1080p 1792x1008 60fps z=1.5": 15,
    }
    for row in decisions:
        want = expected_decisions[row["query"]]
        assert row["rc"] == 0 and row["dcc"] == want, f"mismatch for {row['query']}: got {row}, want DCC {want}"
    print("PASS: emulate_windows_modes.py (17/18 published, 0xFF11 RAW14 iHDR skipped, 16/16 FindSensorMode exact)")


if __name__ == "__main__":
    main()
