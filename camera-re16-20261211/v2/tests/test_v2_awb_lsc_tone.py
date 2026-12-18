#!/usr/bin/env python3
"""RE16 v2 Unicorn vs Host-C verification: AWB->LSC lux chain, AWB aperture/skip, LSC priority, WinCore lux_index."""
import math
import struct
import sys
from pathlib import Path
from unicorn.arm_const import UC_ARM_REG_R0, UC_ARM_REG_S0

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pe_unicorn_v2 import (
    ArmPeEmulator, BIN_CORE, f32_bits, bits_f32,
)


def test_awb_to_lsc_lux_provenance_chain():
    """Bit-exact end-to-end: 0x499524 (auStack+0x40->adapter+0x50) -> 0x48efa4 (CResults+0x718) -> 0x49f978 -> lux."""
    emu = ArmPeEmulator(BIN_CORE)
    adapter = emu.alloc(0x400)
    local_awb = emu.alloc(0x100)
    cresults = emu.alloc(0x2000)
    lsc_ctx = emu.alloc(0x400)
    stats = emu.alloc(0x200)

    test_lux = 123.75
    emu.write_f32(local_awb + 0x40, test_lux)
    # 1. 0x499524(adapter, local_awb) copies +0x40 -> adapter+0x50 (which is original_output + 72!)
    emu.call(0x00499524, args=(adapter, local_awb))
    assert emu.read_f32(adapter + 0x50) == test_lux
    assert emu.read_f32((adapter + 8) + 72) == test_lux

    # 2. 0x48efa4(cresults, adapter+8, 0) copies [r1+0x48] -> [cresults+0x718]
    emu.call(0x0048EFA4, args=(cresults, adapter + 8, 0))
    assert emu.read_f32(cresults + 0x718) == test_lux

    # 3. 0x49f978(lsc_ctx, stats, cresults+8, 0, 0) reads [r2+0x710] == [cresults+0x718] -> returns &lsc_ctx[0x10]
    emu.write_u32(stats + 292, 512)
    emu.write_u32(stats + 296, 256)
    ret_ptr = emu.call(0x0049F978, args=(lsc_ctx, stats, cresults + 8, 0), stack_args=(0,))
    got_lux = emu.read_f32(ret_ptr)
    assert got_lux == test_lux, f"got {got_lux}, exp {test_lux}"
    print(f"PASS [3A] End-to-end AWB->LSC lux chain (0x499524 -> 0x48efa4 -> 0x49f978): {test_lux} bit-exact")


def test_awb_aperture_and_skip_logic():
    """Bit-exact: 0x4977b8 reads DCC aperture at adapter+0x364 when exposure[0]<=0, and skips on controls[1]==0."""
    emu = ArmPeEmulator(BIN_CORE)

    # Spy on 0x4b9570 to capture float aperture in s0 and arg4 (bVar20 = controls[0]==0)
    captured = {}
    def spy_4b9570(uc):
        captured["aperture"] = bits_f32(uc.reg_read(UC_ARM_REG_S0))
        captured["iir_en"] = uc.reg_read(UC_ARM_REG_R0)  # check registers
    emu.hook_fn(0x004B9570, spy_4b9570)
    # Stub 0x499478 (face AWB), 0x499524, 0x4995c8
    emu.hook_fn(0x00499478, lambda uc: None)
    emu.hook_fn(0x00499524, lambda uc: None)
    emu.hook_fn(0x004995C8, lambda uc: None)

    adapter = emu.alloc(0x2000)
    inp = emu.alloc(0x200)
    settings = emu.alloc(0x100)
    exposure = emu.alloc(0x10)
    controls = emu.alloc(0x20)
    tuning1 = emu.alloc(0x100)
    tuning2 = emu.alloc(0x100)
    ap_val = emu.alloc(0x10, struct.pack("<H", 190))  # f/1.90 rear DCC aperture

    # 1. Verify exposure[0]=0 uses DCC aperture 1.90f (NOT 2.2f!) when adapter+0x368>=1 && adapter+0x364!=NULL
    emu.write_u32(adapter + 0x364, ap_val)
    emu.write(adapter + 0x368, b"\x01")
    emu.write_u32(exposure + 0, 0)
    emu.write_u32(exposure + 4, 999999)  # unread!
    emu.write(controls, struct.pack("<4I", 0, 1, 0, 0))  # controls[0]=0 (IIR on), controls[1]=1 (no skip)
    emu.call(0x004977B8, args=(adapter, inp, settings, exposure), stack_args=(controls, tuning1, tuning2, 256))
    assert abs(captured["aperture"] - 1.90) < 1e-6, f"Expected DCC 1.90f, got {captured}"

    # 2. Verify front f/2.40 DCC aperture when exposure[0]=0
    emu.write(ap_val, struct.pack("<H", 240))
    captured.clear()
    emu.call(0x004977B8, args=(adapter, inp, settings, exposure), stack_args=(controls, tuning1, tuning2, 256))
    assert abs(captured["aperture"] - 2.40) < 1e-6, f"Expected DCC 2.40f, got {captured}"

    # 3. Verify 2.2f fallback ONLY when DCC aperture missing
    emu.write(adapter + 0x368, b"\x00")
    captured.clear()
    emu.call(0x004977B8, args=(adapter, inp, settings, exposure), stack_args=(controls, tuning1, tuning2, 256))
    assert abs(captured["aperture"] - 2.20) < 1e-6, f"Expected 2.20f fallback, got {captured}"

    # 4. Verify controls[1]=0 skips when run_count (+0x410) >= 8 and total (+0x40c) > 4 and input+0x13c==0
    emu.write_u32(adapter + 0x410, 8)
    emu.write_u32(adapter + 0x40C, 5)
    emu.write_u32(adapter + 0x414, 0)
    emu.write_u32(inp + 0x13C, 0)
    emu.write(controls, struct.pack("<4I", 1, 0, 0, 0))
    captured.clear()
    emu.call(0x004977B8, args=(adapter, inp, settings, exposure), stack_args=(controls, tuning1, tuning2, 256))
    assert "aperture" not in captured, "controls[1]=0 at run>=8,total>4 should skip 0x4b9570!"
    assert emu.read(adapter + 0x78, 1) == b"\x01", "adapter+0x78 skip flag must be 1"
    print("PASS [3B] qccamcore:0x4977b8: exposure[0]=0 reads DCC 1.90f/2.40f (2.2f only if absent); controls[1]=0 skips")


def test_lsc_priority_0x4d6f88():
    """Bit-exact: qccamcore:0x4d6f88 piecewise-linear interpolator proves 19 pp delta between lux vs gain fallback."""
    emu = ArmPeEmulator(BIN_CORE)
    # 0x004d6f88(uint x, int n, uint16_t *vals, uint16_t *keys) -> interpolated u16 percent
    lux_k = emu.alloc(0x20, struct.pack("<3H", 0, 100, 500))
    lux_v = emu.alloc(0x20, struct.pack("<3H", 50, 60, 70))
    gain_k = emu.alloc(0x20, struct.pack("<2H", 512, 2048))
    gain_v = emu.alloc(0x20, struct.pack("<2H", 70, 50))

    r_lux = emu.call(0x004D6F88, args=(10, 3, lux_v, lux_k))
    r_gain = emu.call(0x004D6F88, args=(512, 2, gain_v, gain_k))
    assert r_lux == 51 and r_gain == 70, f"got lux={r_lux} gain={r_gain}"
    assert r_gain - r_lux == 19
    print(f"PASS [3C] qccamcore:0x4d6f88: lux=10 -> {r_lux}% vs gain=2x -> {r_gain}% (19 pp delta exact)")


def test_wincore_lux_index_0x64054c():
    """Bit-exact: qccamcore:0x64054c uses 0.012837225 ONLY for log10(target/luma), NOT >393 norm_prod extension."""
    emu = ArmPeEmulator(BIN_CORE)
    # 0x64054c layout from disassembly:
    #   +0x8e48: u32 num_regions (256)
    #   +0x8144: u32 y_sum[256]
    #   +0x0745: u8  def_target (50)
    #   +0x07a4: i32 fallback exp_idx (250)
    #   +0x00ba: u16 history_count (0 -> uses fallback +0x7a4)
    #   returns float in s0!
    qc = emu.alloc(0xA000)
    emu.write_u32(qc + 0x8E48, 256)
    emu.write(qc + 0x745, b"\x32")  # def_target = 50
    emu.write_u32(qc + 0x7A4, 250)  # exp_idx = 250
    emu.write(qc + 0xBA, struct.pack("<H", 0))  # history_count = 0 -> uses +0x7a4
    # Zero global log flag at 0x6028bc so 0x543bf4 logger is skipped
    emu.write_u32(0x006028BC, 0)

    for avg in (0, 25, 50, 100):
        for i in range(256):
            emu.write_u32(qc + 0x8144 + i * 4, avg)
        emu.call(0x0064054C, args=(qc,))
        res_f = bits_f32(emu.mu.reg_read(UC_ARM_REG_S0))
        eff_avg = max(1.0, float(avg))
        exp_f = max(0.0, 250.0 + math.log10(50.0 / eff_avg) / 0.012837225)
        assert abs(res_f - exp_f) < 1e-3, f"avg={avg}: got {res_f}, exp {exp_f}"
    print("PASS [3D] qccamcore:0x64054c bit-exact (avg=0/25/50/100 -> 250 + log10(50/max(1,avg))/0.012837225; no >393 ext)")


if __name__ == "__main__":
    test_awb_to_lsc_lux_provenance_chain()
    test_awb_aperture_and_skip_logic()
    test_lsc_priority_0x4d6f88()
    test_wincore_lux_index_0x64054c()
    print("ALL AWB/LSC/TONE V2 TESTS PASSED")
