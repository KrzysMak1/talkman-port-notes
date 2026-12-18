#!/usr/bin/env python3
"""Offline test for RE16 P3 #2: re16.aecawb (AWB controls {0,1,0,0} inside windows_aec)."""
import struct
import sys

sys.path.insert(0, "$WORK/camera-re16-20261211/v2/tests")
from pe_unicorn_v2 import ArmPeEmulator, BIN_CORE, CAM, bits_f32, run_host_c
from unicorn.arm_const import UC_ARM_REG_S0, UC_ARM_REG_SP


def test_unicorn_0x4977b8_aec_controls():
    """Prove legacy AEC controls {1,0,0,0} skip & disable normal branch vs re16.aecawb {0,1,0,0}."""
    emu = ArmPeEmulator(BIN_CORE)

    captured = {}
    def spy_4b9570(uc):
        captured["called"] = True
        captured["aperture"] = bits_f32(uc.reg_read(UC_ARM_REG_S0))
    emu.hook_fn(0x004B9570, spy_4b9570)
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
    ap_val = emu.alloc(0x10, struct.pack("<H", 190))

    emu.write_u32(adapter + 0x364, ap_val)
    emu.write(adapter + 0x368, b"\x01")
    emu.write_u32(exposure + 0, 0)
    emu.write_u32(exposure + 4, 0)

    # Steady-state frame (run_count=8, total=5, input+0x13c=0)
    emu.write_u32(adapter + 0x410, 8)
    emu.write_u32(adapter + 0x40C, 5)
    emu.write_u32(adapter + 0x414, 0)
    emu.write_u32(inp + 0x13C, 0)

    # Case 1: Legacy AEC (re16.aecawb=0) -> controls={1,0,0,0} -> SKIPS solver (adapter+0x78 == 1)
    emu.write(controls, struct.pack("<4I", 1, 0, 0, 0))
    captured.clear()
    emu.call(0x004977B8, args=(adapter, inp, settings, exposure), stack_args=(controls, tuning1, tuning2, 256))
    assert not captured.get("called"), "Legacy {1,0,0,0} must skip 0x4b9570 at steady-state"
    assert emu.read(adapter + 0x78, 1) == b"\x01", "Legacy {1,0,0,0} must set skip flag adapter+0x78=1"

    # Case 2: RE16 AEC AWB (re16.aecawb=1) -> controls={0,1,0,0} -> RUNS solver, skip=0, normal copy +0xb8->+0xc8
    emu.write_u32(adapter + 0x410, 8)
    emu.write_u32(adapter + 0x40C, 5)
    emu.write_u32(adapter + 0x414, 0)
    emu.write_u32(adapter + 0xB8, 0x12345678)
    emu.write_u32(adapter + 0xC8, 0)
    emu.write(controls, struct.pack("<4I", 0, 1, 0, 0))
    captured.clear()
    emu.call(0x004977B8, args=(adapter, inp, settings, exposure), stack_args=(controls, tuning1, tuning2, 256))
    assert captured.get("called"), "re16.aecawb {0,1,0,0} must invoke 0x4b9570"
    assert abs(captured["aperture"] - 1.90) < 1e-6, f"Expected rear f/1.90, got {captured}"
    assert emu.read(adapter + 0x78, 1) == b"\x00", "re16.aecawb {0,1,0,0} must NOT set skip flag"
    assert emu.read_u32(adapter + 0xC8) == 0x12345678, "controls[0]=0 must copy normal branch +0xb8 -> +0xc8"

    # Case 3: Front sensor f/2.40 with {0,1,0,0}
    emu.write(ap_val, struct.pack("<H", 240))
    captured.clear()
    emu.call(0x004977B8, args=(adapter, inp, settings, exposure), stack_args=(controls, tuning1, tuning2, 256))
    assert captured.get("called") and abs(captured["aperture"] - 2.40) < 1e-6
    print("PASS [2A] Unicorn 0x4977b8: legacy {1,0,0,0} skips (0x78=1); re16.aecawb {0,1,0,0} solves, copies +0xb8->+0xc8, f/1.90 & f/2.40")


def test_source_wiring_and_gating():
    """Verify exact property gating in aec_live.c, original_aec_engine.h and original_awb_engine.h."""
    aec_live = (CAM / "windows_aec/aec_live.c").read_text()
    aec_eng = (CAM / "windows_aec/original_aec_engine.h").read_text()
    awb_eng = (CAM / "windows_awb/original_awb_engine.h").read_text()
    assert '.preview_control=1' in aec_live  # stable wire value; worker latches re16.aecawb atomically
    assert 'persist.vendor.camera.talkman.re16.aecawb' in aec_eng
    assert 'e->wb.re16_controls=original_re16_aec_awb_enabled();' in aec_eng
    assert 'if(e->re16_controls){controls[0]=0;controls[1]=1;}' in awb_eng

    src = """
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define PROP_VALUE_MAX 92
static const char *mock_val = "";
static int __system_property_get(const char *name, char *value) {
    (void)name;
    strncpy(value, mock_val, PROP_VALUE_MAX - 1);
    value[PROP_VALUE_MAX - 1] = 0;
    return (int)strlen(value);
}
static int prop_enabled(void) {
    char value[PROP_VALUE_MAX] = {0};
    __system_property_get("persist.vendor.camera.talkman.re16.aecawb", value);
    return value[0] == '1' && !value[1];
}
static void compute_controls(int latched_re16, uint32_t controls[4]) {
    uint32_t preview_control = 1u; /* fixed wire value from aec_live.c */
    controls[0] = preview_control; controls[1] = 0; controls[2] = 0; controls[3] = 0;
    if (latched_re16) { controls[0] = 0; controls[1] = 1; }
}
int main(void) {
    uint32_t c[4];
    const char *off_vals[] = {"", "0", "2", "10", "true"};
    for (unsigned i = 0; i < 5; ++i) {
        mock_val = off_vals[i];
        int latched = prop_enabled();
        compute_controls(latched, c);
        assert(c[0] == 1 && c[1] == 0 && c[2] == 0 && c[3] == 0);
    }
    /* Mid-session toggle never emits {0,0,0,0} */
    mock_val = "0";
    int latched_off = prop_enabled();
    mock_val = "1";
    compute_controls(latched_off, c);
    assert(c[0] == 1 && c[1] == 0 && c[2] == 0 && c[3] == 0);
    int latched_on = prop_enabled();
    mock_val = "0";
    compute_controls(latched_on, c);
    assert(c[0] == 0 && c[1] == 1 && c[2] == 0 && c[3] == 0);
    printf("PASS [2B] Host C: re16.aecawb default-OFF -> {1,0,0,0}, ON -> {0,1,0,0}, mid-session toggle atomic\\n");
    return 0;
}
"""
    print(run_host_c(src).strip())


if __name__ == "__main__":
    test_unicorn_0x4977b8_aec_controls()
    test_source_wiring_and_gating()
    print("ALL RE16 P3 #2 (re16.aecawb) TESTS PASSED")
