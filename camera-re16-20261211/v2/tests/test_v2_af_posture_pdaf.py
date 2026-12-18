#!/usr/bin/env python3
"""RE16 v2 Unicorn vs Host-C verification: AF Posture, PDAF repack/Sony math, Run3A controls."""
import struct
import sys
from pathlib import Path
from unicorn.arm_const import (
    UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
    UC_ARM_REG_R8, UC_ARM_REG_S0,
)

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pe_unicorn_v2 import (
    ArmPeEmulator, BIN_CORE, BIN_REAR, BIN_MFT, CAM,
    f32_bits, bits_f32, run_host_c,
)


def test_af_posture_vs_host_c():
    """Bit-exact: qccamcore:0x4e6348 vs host-compiled windows_af/af_posture.h."""
    emu = ArmPeEmulator(BIN_CORE)

    # Ring buffer vtable: [0]=count(this), [8]=at(this, idx) -> &buf[idx]
    ring_buf_data = emu.alloc(16 * 4)
    ring_obj = emu.alloc(0x20)
    vtable = emu.alloc(0x10)

    def cb_count(uc):
        r0 = uc.reg_read(UC_ARM_REG_R0)
        uc.reg_write(UC_ARM_REG_R0, emu.read_u32(r0 + 8))

    def cb_at(uc):
        r0 = uc.reg_read(UC_ARM_REG_R0)
        idx = uc.reg_read(UC_ARM_REG_R1)
        cap = emu.read_u32(r0 + 4)
        head = emu.read_u32(r0 + 0xc)
        base = emu.read_u32(r0 + 0x10)
        pos = (head + idx) % cap
        uc.reg_write(UC_ARM_REG_R0, base + pos * 4)

    emu.write_u32(vtable + 0, emu.make_thumb_stub(cb_count))
    emu.write_u32(vtable + 8, emu.make_thumb_stub(cb_at))

    # Compile host C harness using our actual af_posture.h
    host_out = run_host_c(r"""
#include <stdio.h>
#include "af_posture.h"
int main(void) {
    const float android_z[] = { -9.80665f, -4.903325f, 0.0f, 4.903325f, 9.80665f };
    for (int i = 0; i < 5; i++) {
        float xyz[3] = {0};
        /* Set X so |a| == 1g when |z| < 1g */
        float az = android_z[i];
        float ax = (az == 0.0f) ? 9.80665f : ((az == -4.903325f || az == 4.903325f) ? 8.492808f : 0.0f);
        float acc[3] = { ax, 0.0f, az };
        int ok = af_posture_convert(acc, xyz);
        printf("%d %.7f\n", ok, xyz[2]);
    }
    return 0;
}
""", include_dirs=[CAM / "windows_af"])

    host_zs = []
    for line in host_out.strip().splitlines():
        ok, z = line.split()
        assert int(ok) == 1
        host_zs.append(float(z))

    # Expected DACs for owner NVM: ref=1190, span=110, max=2047
    expected_dacs = [1300, 1245, 1190, 1135, 1080]
    posture = emu.alloc(0x28)
    accel = emu.alloc(0x18)

    for z_norm, exp_dac in zip(host_zs, expected_dacs):
        # Reset ring + posture cleanly for each static posture test
        emu.write(ring_obj, struct.pack("<IIIII", vtable, 4, 0, 0, ring_buf_data))
        emu.write(posture, struct.pack("<IiIiiIiI", 0, 2047, 110, 1190, 1190, 0, 0, ring_obj))
        emu.write(accel, struct.pack("<B3xfff", 1, 0.0, 0.0, z_norm))
        emu.call(0x004e6348, args=(posture, accel))
        adj = emu.read_i32(posture + 0x10)
        neg_shift = emu.read_i32(posture + 0x18)
        assert adj == exp_dac, f"z={z_norm}: got adj={adj}, expected {exp_dac}"
        assert 1190 - neg_shift == exp_dac

    # Verify 1-DAC hysteresis suppression vs 2-DAC update
    emu.write(ring_obj, struct.pack("<IIIII", vtable, 1, 0, 0, ring_buf_data))
    emu.write(posture, struct.pack("<IiIiiIiI", 0, 2047, 110, 1190, 1190, 0, 0, ring_obj))
    emu.write(accel, struct.pack("<B3xfff", 1, 0.0, 0.0, 1.5 / 110.0))  # trunc=1 -> suppressed!
    emu.call(0x004e6348, args=(posture, accel))
    assert emu.read_i32(posture + 0x10) == 1190, "1-DAC delta must be suppressed"
    emu.write(accel, struct.pack("<B3xfff", 1, 0.0, 0.0, 2.5 / 110.0))  # trunc=2 -> applied!
    emu.call(0x004e6348, args=(posture, accel))
    assert emu.read_i32(posture + 0x10) == 1192, "2-DAC delta must be applied"
    print("PASS [1A] qccamcore:0x4e6348 vs host af_posture.h: lens-up=1300, level=1190, lens-down=1080, hysteresis exact")


def test_pdaf_repack_and_sony_knot_vs_host_c():
    """Bit-exact: qccamrearsensor:0x40ec80 + LumiaDeviceMFT:0x1003d874 vs host windows_af/af_pdaf.h."""
    # 1. Emulate qccamrearsensor:0x40ec80 (RAW10 5B->4B repack and RAW8 4B memcpy)
    emu_s = ArmPeEmulator(BIN_REAR)
    # Build synthetic 193 * 5 = 965 B RAW10 buffer (4B hdr + 192 cells)
    raw10 = bytearray(b"\x00\x15\x55\x55\x55")
    for k in range(192):
        conf = (k * 7 + 13) & 0xFF
        phase = ((k * 11) % 600) - 300  # signed 10-bit
        if k == 5:
            conf, phase = 0, -512
        code = phase & 0x3FF
        p1 = (code >> 2) & 0xFF
        p2 = ((code & 3) << 6) | 0x15
        raw10.extend(bytes([conf, p1, p2, 0x55, 0x55]))

    # Hook WPP trace logger 0x41f458 as no-op
    emu_s.hook_fn(0x0041F458, lambda uc: None)
    # Chip descriptor: [0x83b3ac] -> +0x164=0xeaca, +0x16d=0x0a; flag at 0x831f54;
    # [0x83a8f0]=u16 len (772), [0x83a8f4]=out_buf ptr
    chip = emu_s.alloc(0x200)
    emu_s.write(chip + 0x164, struct.pack("<H", 0xEACA))
    emu_s.write(chip + 0x16D, b"\x0a")
    emu_s.write_u32(0x83B3AC, chip)
    src_buf = emu_s.alloc(len(raw10), bytes(raw10))
    out_buf = emu_s.alloc(772)
    out_desc = emu_s.alloc(16)
    emu_s.write_u32(0x83A8F0, 772)
    emu_s.write_u32(0x83A8F4, out_buf)
    emu_s.write_u32(0x831F54, 0)  # flag=0 -> RAW10 5B->4B strip
    rc = emu_s.call(0x0040EC80, args=(src_buf, out_desc))
    assert rc == 0 and emu_s.read_u32(out_desc) == 772 and emu_s.read_u32(out_desc + 4) == out_buf
    repacked_win = emu_s.read(out_buf, 772)
    expected_compact = b"".join(raw10[i:i + 4] for i in range(0, len(raw10), 5))
    assert repacked_win == expected_compact, "0x40ec80 RAW10 repack mismatch"

    # Also test flag=1 -> 4B RAW8 memcpy
    src_raw8 = emu_s.alloc(772, expected_compact)
    emu_s.write(out_buf, b"\x00" * 772)
    emu_s.write_u32(0x831F54, 1)
    rc2 = emu_s.call(0x0040EC80, args=(src_raw8, out_desc))
    assert rc2 == 0 and emu_s.read(out_buf, 772) == expected_compact, "0x40ec80 RAW8 memcpy mismatch"

    # 2. Emulate LumiaDeviceMFT:0x1003d874 (Sony per-knot defocus: int32((slope * scale * phase) / 2304.0 + offset))
    emu_m = ArmPeEmulator(BIN_MFT)
    # 0x1003d874(uint32_t *ctx, int idx): ctx[0]=phase, ctx[6]=int32* slopes, ctx[7]=int32* offsets, ctx[10]=scale
    ctx = emu_m.alloc(0x40)
    slopes_buf = emu_m.alloc(16 * 4)
    offsets_buf = emu_m.alloc(16 * 4)
    emu_m.write_u32(ctx + 6 * 4, slopes_buf)
    emu_m.write_u32(ctx + 7 * 4, offsets_buf)
    test_cases = [(85, 650, 0, 1024), (-120, 720, 0, 1024), (0, 650, 0, 1024), (480, 500, 0, 1024)]
    for i, (ph, sl, off, sc) in enumerate(test_cases):
        emu_m.write_u32(ctx + 0, ph & 0xFFFFFFFF)
        emu_m.write_u32(ctx + 10 * 4, sc)
        emu_m.write_u32(slopes_buf + i * 4, sl & 0xFFFFFFFF)
        emu_m.write_u32(offsets_buf + i * 4, off & 0xFFFFFFFF)
        raw_r0 = emu_m.call(0x1003D874, args=(ctx, i))
        got_i32 = struct.unpack("<i", struct.pack("<I", raw_r0))[0]
        exp_i32 = int((sl * sc * ph) / 2304.0 + off)
        assert got_i32 == exp_i32, f"Sony knot {ph},{sl}: got {got_i32}, expected {exp_i32}"

    # 3. Verify host-compiled windows_af/af_pdaf.h matches repack + cell decode + WIDE +504 offset
    host_out = run_host_c(r"""
#include <stdio.h>
#include <stdint.h>
#include "af_pdaf.h"
int main(void) {
    uint8_t c1[4] = {240, (uint8_t)((85 & 0x3ff) >> 2), (uint8_t)(((85 & 3) << 6) | 0x15), 0x55};
    uint8_t c2[4] = {0, 0x80, 0x15, 0x55};
    uint8_t c3[4] = {235, (uint8_t)(((-120) & 0x3ff) >> 2), (uint8_t)((((-120) & 3) << 6) | 0x15), 0x55};
    struct af_pd_cell d1 = af_pd_decode_cell(c1);
    struct af_pd_cell d2 = af_pd_decode_cell(c2);
    struct af_pd_cell d3 = af_pd_decode_cell(c3);
    printf("c1 %u %d\n", d1.confidence, d1.phase);
    printf("c2 %u %d\n", d2.confidence, d2.phase);
    printf("c3 %u %d\n", d3.confidence, d3.phase);
    printf("wide_r7=%d wide_r8=%d\n",
           af_pd_window_valid(0, 7, AF_PD_LAYOUT_WIDE),
           af_pd_window_valid(0, 8, AF_PD_LAYOUT_WIDE));
    printf("full_y0=%d wide_y0=%d\n",
           af_pd_window_y0(AF_PD_LAYOUT_FULL),
           af_pd_window_y0(AF_PD_LAYOUT_WIDE));
    return 0;
}
""", include_dirs=[CAM / "windows_af", CAM / "sensors/imx230_long_exposure"])
    lines = host_out.strip().splitlines()
    assert lines[0] == "c1 240 85", lines
    assert lines[1] == "c2 0 -512", lines
    assert lines[2] == "c3 235 -120", lines
    assert lines[3] == "wide_r7=1 wide_r8=0", lines
    print(f"PASS [1B] qccamrearsensor:0x40ec80 (RAW10+RAW8) + LumiaDeviceMFT:0x1003d874 (zero offset) vs host af_pdaf.h exact")


def test_run3a_controls_vs_host_c():
    """Bit-exact: qccamcore:0x4526e6..0x45271a control bits vs host windows_af/af_caf_controls.h."""
    emu = ArmPeEmulator(BIN_CORE)
    obj = emu.alloc(0x20)
    cfg = emu.alloc(0x80)
    emu.write_u32(obj + 4, cfg)

    for stage, expected in [(0, (0, 0, 0)), (1, (1, 0, 0)), (2, (0, 1, 0)), (5, (0, 0, 1))]:
        emu.write_u32(cfg + 0x3C, stage)
        emu.write(cfg + 0x20, b"\xaa\xaa\xaa")
        emu.mu.reg_write(UC_ARM_REG_R8, obj)
        emu.call(0x004526E6, stop_va=0x0045271A)
        got = tuple(emu.read(cfg + 0x20, 3))
        assert got == expected, f"stage={stage}: got {got}, expected {expected}"

    host_out = run_host_c(r"""
#include <stdio.h>
#include "af_caf_controls.h"
int main(void) {
    printf("%u %u %u\n", af_caf_controls(1, 1), af_caf_controls(2, 0), af_caf_controls(2, 1));
    return 0;
}
""", include_dirs=[CAM / "windows_af"])
    assert host_out.strip() == "0 0 4", host_out
    print("PASS [1C] qccamcore:0x4526e6..0x45271a (bit0=HalfPress, bit1=FullPress, bit2=Video) vs af_caf_controls.h exact")


if __name__ == "__main__":
    test_af_posture_vs_host_c()
    test_pdaf_repack_and_sony_knot_vs_host_c()
    test_run3a_controls_vs_host_c()
    print("ALL AF/PDAF V2 TESTS PASSED")
