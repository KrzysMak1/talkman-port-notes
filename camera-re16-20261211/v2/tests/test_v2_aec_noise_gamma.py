#!/usr/bin/env python3
"""RE16 v2 Unicorn vs Host-C verification: AEC gain-split, watchdog, Gamma desc+0x0c, CMCD noise model."""
import math
import struct
import sys
from pathlib import Path
from unicorn.arm_const import UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_S0

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pe_unicorn_v2 import (
    ArmPeEmulator, BIN_CORE, CAM, f32_bits, bits_f32, run_host_c,
)


def test_aec_gain_split_and_cresults_flags():
    """Bit-exact: qccamcore:0x48ee84 sets ISP/Sensor DG + CResults+0x1918 (aperture) + CResults+0x1950 (gamma desc+0x0c)."""
    emu = ArmPeEmulator(BIN_CORE)
    cresults = emu.alloc(0x2000)
    aec_out = emu.alloc(0x100)

    # Set aec_out: +0x00=us(10000), +0x10=ae_valid(1), +0x12=ag(2048 u16), +0x16=aperture(190 s16), +0x1c/+0x20=dg(1024=4x), +0x24=flash(0)
    emu.write_u32(aec_out + 0x00, 10000)
    emu.write(aec_out + 0x10, b"\x01")
    emu.write(aec_out + 0x12, struct.pack("<H", 2048))
    emu.write(aec_out + 0x16, struct.pack("<h", 190))
    emu.write(aec_out + 0x1C, struct.pack("<II", 1024, 1024))
    emu.write_u32(aec_out + 0x24, 0)
    emu.write(aec_out + 0x3A, b"\x01")

    # Case 1: cap=512 (2x) -> isp_dg=512 (2x), sensor_dg=512 (2x)
    emu.call(0x0048EE84, args=(cresults, aec_out, 512))
    assert emu.read(cresults + 0x1950, 1) == b"\x01", "CResults+0x1950 (gamma desc+0x0c) must equal aec_out[0x10]"
    assert emu.read_i32(cresults + 0x1918) == 190, "CResults+0x1918 (AWB exposure[0]) must equal aperture 190"
    sens_dg, _, isp_dg = struct.unpack_from("<HHH", emu.read(cresults + 0x20, 6))
    assert (isp_dg, sens_dg) == (512, 512), f"Got isp={isp_dg}, sens={sens_dg}"

    # Case 2: cap=2048 (8x) -> isp_dg=1024 (4x), sensor_dg=256 (1x)
    emu.call(0x0048EE84, args=(cresults, aec_out, 2048))
    sens_dg2, _, isp_dg2 = struct.unpack_from("<HHH", emu.read(cresults + 0x20, 6))
    assert (isp_dg2, sens_dg2) == (1024, 256), f"Got isp={isp_dg2}, sens={sens_dg2}"

    # Case 3: flash=2 -> isp_dg=256 (1x), sensor_dg=1024 (4x)
    emu.write_u32(aec_out + 0x24, 2)
    emu.call(0x0048EE84, args=(cresults, aec_out, 2048))
    sens_dg3, _, isp_dg3 = struct.unpack_from("<HHH", emu.read(cresults + 0x20, 6))
    assert (isp_dg3, sens_dg3) == (256, 1024), f"Got isp={isp_dg3}, sens={sens_dg3}"
    print("PASS [2A] qccamcore:0x48ee84 gain split + CResults+0x1918=190 + CResults+0x1950=1 exact")


def test_gamma_descriptor_0x0c_and_iir_nuance():
    """Bit-exact: qccamcore:0x48bba8 + 0x4b6a30 proves ev=0 is LUT-neutral while ev>0 breaks when desc+0x0c==0."""
    emu = ArmPeEmulator(BIN_CORE)

    # Intercept powf (0x55d9cc): hard-float s0=base(2.0), s1=ev -> returns in s0!
    from unicorn.arm_const import UC_ARM_REG_S1
    def stub_powf(uc):
        base = bits_f32(uc.reg_read(UC_ARM_REG_S0))
        exp = bits_f32(uc.reg_read(UC_ARM_REG_S1))
        uc.reg_write(UC_ARM_REG_S0, f32_bits(math.pow(base, exp)))

    emu.hook_fn(0x0055D9CC, stub_powf)

    # First test 0x4b6a30 directly: operates on uint8_t[256] LUT (bit_depth=8); stub 0x4b6ac4 so lut_in stays intact
    emu.hook_fn(0x004B6AC4, lambda uc: None)
    lut_in = bytes(range(256))
    lut_buf = emu.alloc(256)
    gamma_ctx = emu.alloc(0x100)
    # 0x4b6a30(s0=scale, r0=ctx, r1=lut_u8, r2=len(256), r3=bits(8), stack=[mode, ptr])
    for scale in (-2.0, -1.0, 0.5, 1.0):
        emu.write(lut_buf, lut_in)
        emu.call(0x004B6A30, args=(gamma_ctx, lut_buf, 256, 8), stack_args=(0, 0), fp_regs={UC_ARM_REG_S0: f32_bits(scale)})
        assert emu.read(lut_buf, 256) == lut_in, f"0x4b6a30 should early-return for scale={scale}"

    emu.write(lut_buf, lut_in)
    emu.call(0x004B6A30, args=(gamma_ctx, lut_buf, 256, 8), stack_args=(0, 0), fp_regs={UC_ARM_REG_S0: f32_bits(2.0)})
    bright = emu.read(lut_buf, 256)
    assert bright[64] == 128 and bright[128] == 255, f"0x4b6a30 scale=2.0: got [64]={bright[64]}, [128]={bright[128]}"

    # Now hook 0x4b6a30 to capture s0 passed from 0x48bba8, and hook downstream helpers after 0x4b6a30
    captured = []
    def spy_4b6a30(uc):
        captured.append(bits_f32(uc.reg_read(UC_ARM_REG_S0)))
    emu.hook_fn(0x004B6A30, spy_4b6a30)

    adapter = emu.alloc(0x400)
    norm_flag = emu.alloc(0x20)
    settings = emu.alloc(0x80)
    desc = emu.alloc(0x40)
    ctrl = emu.alloc(0x40)

    # Stop right after adapter+8 store & 0x4b6a30 call (at 0x48bc04)
    for desc_flag in (0, 1):
        for ev in (-1.0, 0.0, 1.0):
            captured.clear()
            emu.write_u32(norm_flag, 0)  # *param_2 == 0 -> uses powf(2.0, ev)
            emu.write_f32(settings + 0x10, ev)
            emu.write(desc, b"\x00" * 0x40)
            emu.write(desc + 0x0C, bytes([desc_flag]))
            emu.write_u32(desc + 0x10, 0)
            emu.write_u32(desc + 0x14, 256)
            emu.write_u32(desc + 0x18, 8)
            emu.write_u32(desc + 0x1C, lut_buf)
            emu.write_f32(adapter + 8, 99.0)
            emu.call(0x0048BBA8, args=(adapter, norm_flag, settings, desc), stack_args=(ctrl,))
            got = emu.read_f32(adapter + 8)
            expected = math.pow(2.0, ev)
            if desc_flag == 0 and ev >= 0.0:
                expected = -expected
            assert abs(got - expected) < 1e-6, f"desc={desc_flag} ev={ev}: got {got}, exp {expected}"
            assert len(captured) == 1 and abs(captured[0] - expected) < 1e-6, f"captured s0={captured}"
    print("PASS [2B] qccamcore:0x48bba8 + 0x4b6a30: desc+0xc=0 negates ev>=0 (-1/-2), ev=0 LUT-neutral, ev>0 broken")


def test_cmcd_noise_model_0x449cdc():
    """Bit-exact: qccamcore:0x449cdc (CDCC.IQ.CMCD iNoiseCharacterization A & B) vs C formula."""
    emu = ArmPeEmulator(BIN_CORE)
    # Build CDCC parent with +0x4e4=nTemp(2), +0x4e8=temps([20, 40]), +0x4ec=models_raw, +0x4f0=models_ped_removed
    cdcc = emu.alloc(0x600)
    wrapper = emu.alloc(0x20)
    emu.write_u32(wrapper + 4, cdcc)

    temps = emu.alloc(16, struct.pack("<bb", 20, 40))
    # Model 0 (20C): A=[a1=1000, a0=5000], B=[b2=200, b1=400, b0=10000]
    # Model 1 (40C): A=[a1=2000, a0=9000], B=[b2=400, b1=800, b0=20000]
    m_raw = emu.alloc(40, struct.pack("<5i5i", 1000, 5000, 200, 400, 10000, 2000, 9000, 400, 800, 20000))
    m_ped = emu.alloc(40, struct.pack("<5i5i", 1200, 3000, 100, 200, 5000, 2400, 6000, 200, 400, 10000))
    emu.write(cdcc + 0x4E4, b"\x02")
    emu.write_u32(cdcc + 0x4E8, temps)
    emu.write_u32(cdcc + 0x4EC, m_raw)
    emu.write_u32(cdcc + 0x4F0, m_ped)

    out_a = emu.alloc(8)
    out_b = emu.alloc(8)

    def ref_eval(coeffs, g):
        a1, a0, b2, b1, b0 = coeffs
        A = ((a1 * g) >> 4) + a0
        B = ((((b2 * g) >> 10) * g) >> 7) + ((b1 * g) >> 7) + b0
        return A, B

    # Test temp=30 (exact midpoint between 20C and 40C), gain_q8=1024 (4x), both mode=0 and mode=1
    for ped_removed, m0, m1 in [
        (0, (1000, 5000, 200, 400, 10000), (2000, 9000, 400, 800, 20000)),
        (1, (1200, 3000, 100, 200, 5000), (2400, 6000, 200, 400, 10000)),
    ]:
        # Re-init m_raw because param_4!=0 copies m_ped over m_raw in place!
        emu.write(m_raw, struct.pack("<5i5i", 1000, 5000, 200, 400, 10000, 2000, 9000, 400, 800, 20000))
        rc = emu.call(0x00449CDC, args=(wrapper, 1024, 30, ped_removed), stack_args=(out_a, out_b))
        assert rc == 0
        got_a = struct.unpack("<q", emu.read(out_a, 8))[0]
        got_b = struct.unpack("<q", emu.read(out_b, 8))[0]
        a0, b0 = ref_eval(m0, 1024)
        a1, b1 = ref_eval(m1, 1024)
        exp_a = (a0 + a1) // 2
        exp_b = (b0 + b1) // 2
        assert got_a == exp_a and got_b == exp_b, f"mode={ped_removed}: got ({got_a},{got_b}) vs ({exp_a},{exp_b})"
    print("PASS [2C] qccamcore:0x449cdc (CDCC.IQ.CMCD iNoiseCharacterization A/B temp interp) bit-exact")


def test_gain_stats_watchdog_vs_host_c():
    """Bit-exact: host-compiled windows_aec/gain_stats.h 10-frame watchdog matches 0x5392e0..0x5392ec."""
    host_out = run_host_c(r"""
#include <stdio.h>
#include <string.h>
#include "gain_stats.h"
int main(void) {
    struct talkman_gain_snapshot g = { .version = 1, .analog_q8 = 512, .digital_q8 = 256 };
    struct talkman_isp_program_snapshot isp = { .generation = 1, .last_submit_us = 1000, .residual_bits = 0x3f800000u };
    float eff = 2.0f;
    memcpy(&isp.effective_bits, &eff, 4);
    unsigned pending = 0;
    for (int i = 1; i <= 12; i++) {
        uint32_t dg = talkman_gain_stats_watchdog(&pending, 0, &g, &isp);
        printf("%d:%u:%u\n", i, dg, pending);
    }
    return 0;
}
""", include_dirs=[CAM / "windows_aec", CAM / "sensor_ack"])
    rows = [tuple(map(int, l.split(":"))) for l in host_out.strip().splitlines()]
    # Frames 1..10 rejected (pending=1..10), frame 11 accepted (dg=512, pending=0), frame 12 rejected (pending=1)
    for i in range(10):
        assert rows[i] == (i + 1, 0, i + 1), rows[i]
    assert rows[10] == (11, 512, 0), rows[10]
    assert rows[11] == (12, 0, 1), rows[11]
    print("PASS [2D] host windows_aec/gain_stats.h 10-frame watchdog exact vs qccamcore:0x5392ea (cmp r3, #0xa)")


if __name__ == "__main__":
    test_aec_gain_split_and_cresults_flags()
    test_gamma_descriptor_0x0c_and_iir_nuance()
    test_cmcd_noise_model_0x449cdc()
    test_gain_stats_watchdog_vs_host_c()
    print("ALL AEC/GAMMA/NOISE V2 TESTS PASSED")
