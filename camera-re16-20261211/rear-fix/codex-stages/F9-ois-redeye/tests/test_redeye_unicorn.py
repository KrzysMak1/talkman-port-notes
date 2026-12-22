#!/usr/bin/env python3
"""Unicorn ARM32 verification of Windows qccamcore8992.sys red-eye reduction.

Proves 1:1 against real Windows binaries:
1. CTuningData::GetAECTuningParameters (0x43b1bc, ITuningDataAlg slot 0 at this+0x04)
   returns Chromatix + 0x7e28 (where 0xe854-byte Chromatix sits at CTuningData + 0x1c).
2. qccamrearsensor_primarySMIApp8992.sys VA 0x4524f8 (file 0x502f8) Chromatix has:
   +0xd4e4 (AECTuning+0x56bc) = 393 (u16 led_auto_threshold)
   +0xd4ec (AECTuning+0x56c4) = 4.0f (LED flux, read by CAECProperty::SetLEDFluxInformation 0x54860c)
   +0xe400 (AECTuning+0x65d8) = 0 (enable -> stock Windows disables hardware LED red-eye train!)
   +0xe404 (AECTuning+0x65dc) = 3 (count_minus_1 -> 4 pulses, i = 0..3)
   +0xe408 (AECTuning+0x65e0) = 15 (off_ms)
   +0xe40c (AECTuning+0x65e4) = 10 (unused by 0x41e2dc)
   +0xe410 (AECTuning+0x65e8) = 100 (on_ms)
   +0xe414 (AECTuning+0x65ec) = 100 (unused by 0x41e2dc)
3. RunSnapShotFlashRedEyeReduction (0x41e2dc) executed in Unicorn:
   - stock enable=0, flash_req=1, prop=1 -> rc=0, 0 pulses, 0 ms
   - forced enable=1, flash_req=1, prop=1 -> rc=0, exactly 4 pulses of
     (LED mode=3, sleep 100 ms, LED mode=0, sleep 15 ms) + final sleep 300 ms
   - forced enable=1, flash_req=0, prop=1 -> rc=0, 0 pulses
   - forced enable=1, flash_req=1, prop=0 -> rc=0, 0 pulses
"""
import struct
import sys
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "camera-re16-20261211/.pylib"))
sys.path.insert(0, str(WORK / "camera-re16-20261211/v2/tests"))
from pe_unicorn_v2 import ArmPeEmulator, BIN_CORE, BIN_REAR
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_LR, UC_ARM_REG_PC

BIN_FRONT = WORK / "local-resources/extracted/windows-camera-dsp/qccamfrontsensor_secondarySMIApp8992.sys"
CLARK_SNAP = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib/libchromatix_mot_imx230_snapshot.so"

# 1. Verify binary Chromatix blobs
rear_raw = BIN_REAR.read_bytes()
front_raw = BIN_FRONT.read_bytes()
chrom_rear = rear_raw[0x502f8 : 0x502f8 + 0xe854]
chrom_front = front_raw[0x502f8 : 0x502f8 + 0xe854]
assert len(chrom_rear) == 0xe854
assert struct.unpack_from("<H", chrom_rear, 0xd4e4)[0] == 393
assert struct.unpack_from("<f", chrom_rear, 0xd4ec)[0] == 4.0

re_rear = struct.unpack_from("<7i", chrom_rear, 0xe3fc)
re_front = struct.unpack_from("<7i", chrom_front, 0xe3fc)
assert re_rear == (0, 0, 3, 15, 10, 100, 100), f"unexpected rear: {re_rear}"
assert re_front == re_rear, f"front mismatch: {re_front}"
if CLARK_SNAP.exists():
    clark = CLARK_SNAP.read_bytes()
    re_clark = struct.unpack_from("<7i", clark, 0x3004 + 0xe3fc)
    assert re_clark == re_rear, f"clark mismatch: {re_clark}"
print(f"PASS binary Chromatix +0xe3fc..+0xe414 = {re_rear} (rear == front == Clark snapshot)")

# 2. Verify CTuningData::GetAECTuningParameters (0x43b1bc) in Unicorn
emu = ArmPeEmulator(BIN_CORE)
ctuning = emu.alloc(0x24000)
out_ptr = emu.alloc(16)
chrom_va = ctuning + 0x1c
emu.write(chrom_va, chrom_rear)
# CTuningData::CTuningData stores chrom_va at [ctuning + 0x228f0]
emu.write_u32(ctuning + 0x228f0, chrom_va)
# ITuningDataAlg* pAlg = ctuning + 0x04
p_alg = ctuning + 0x04
rc = emu.call(0x43b1bc, (p_alg, out_ptr))
assert rc == 0, f"GetAECTuningParameters rc={rc}"
aec_tuning_va = emu.read_u32(out_ptr)
delta = aec_tuning_va - chrom_va
assert delta == 0x7e28, f"expected 0x7e28, got {delta:#x}"
# Cross-check LED flux (+0x56c4) and red-eye (+0x65d8..+0x65ec) through returned pointer
assert struct.unpack("<f", emu.read(aec_tuning_va + 0x56c4, 4))[0] == 4.0
assert struct.unpack("<6i", emu.read(aec_tuning_va + 0x65d8, 24)) == (0, 3, 15, 10, 100, 100)
print(f"PASS Unicorn 0x43b1bc GetAECTuningParameters: Chromatix+{delta:#x} (flux=4.0, redeye=(0,3,15,10,100,100))")

# 3. Verify RunSnapShotFlashRedEyeReduction (0x41e2dc) in Unicorn
# Stub addresses in unused scratch area (returning via BX LR)
STUB_BASE = emu.alloc(0x1000)
BX_LR = struct.pack("<H", 0x4770)

STUB_GET_FLASH_REQ = STUB_BASE + 0x00
STUB_GET_REDEYE_PROP = STUB_BASE + 0x10
STUB_GET_TUNING_UTIL = STUB_BASE + 0x20
STUB_GET_TUNING_ALG = STUB_BASE + 0x30
for a in (STUB_GET_FLASH_REQ, STUB_GET_REDEYE_PROP, STUB_GET_TUNING_UTIL, STUB_GET_TUNING_ALG):
    emu.write(a, BX_LR)

# Allocate CCameraEngine + vtables + CCameraSettings + TuningDataUtil
engine = emu.alloc(0x3000)
vt_engine = emu.alloc(0x400)
vt_flash_iface = emu.alloc(0x100)
settings = emu.alloc(0x100)
vt_settings = emu.alloc(0x500)
tuning_util = emu.alloc(0x40)
vt_tuning_util = emu.alloc(0x40)
vt_alg = emu.alloc(0x40)

emu.write_u32(engine + 0x00, vt_engine)
emu.write_u32(vt_engine + 0x194, STUB_GET_REDEYE_PROP | 1)
emu.write_u32(engine + 9 * 4, vt_flash_iface)
emu.write_u32(vt_flash_iface + 0x08, STUB_GET_FLASH_REQ | 1)
emu.write_u32(engine + 0x852 * 4, settings)
emu.write_u32(settings + 0x00, vt_settings)
emu.write_u32(vt_settings + 0x3fc, STUB_GET_TUNING_UTIL | 1)
emu.write_u32(tuning_util + 0x00, vt_tuning_util)
emu.write_u32(vt_tuning_util + 0x00, STUB_GET_TUNING_ALG | 1)
# Point ITuningDataAlg vtable slot 0 directly to the REAL 0x43b1bc!
emu.write_u32(p_alg + 0x00, vt_alg)
emu.write_u32(vt_alg + 0x00, 0x43b1bc | 1)

state = {"flash_req": 1, "redeye_prop": 1, "events": []}

def hook_code(uc, addr, size, user_data):
    if addr == STUB_GET_FLASH_REQ:
        out = uc.reg_read(UC_ARM_REG_R1)
        uc.mem_write(out, bytes([state["flash_req"]]))
        uc.reg_write(UC_ARM_REG_R0, 0)
    elif addr == STUB_GET_REDEYE_PROP:
        out = uc.reg_read(UC_ARM_REG_R1)
        uc.mem_write(out, struct.pack("<I", state["redeye_prop"]))
        uc.reg_write(UC_ARM_REG_R0, 0)
    elif addr == STUB_GET_TUNING_UTIL:
        out = uc.reg_read(UC_ARM_REG_R1)
        uc.mem_write(out, struct.pack("<I", tuning_util))
        uc.reg_write(UC_ARM_REG_R0, 0)
    elif addr == STUB_GET_TUNING_ALG:
        out = uc.reg_read(UC_ARM_REG_R1)
        uc.mem_write(out, struct.pack("<I", p_alg))
        uc.reg_write(UC_ARM_REG_R0, 0)
    elif addr == 0x419468:
        # Intercept ConfigureLED(engine, mode)
        mode = uc.reg_read(UC_ARM_REG_R1)
        state["events"].append(("LED", mode))
        uc.reg_write(UC_ARM_REG_R0, 0)
        uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR))
    elif addr == 0x4269f4:
        # Intercept sleep_ms(ms)
        ms = uc.reg_read(UC_ARM_REG_R0)
        state["events"].append(("SLEEP", ms))
        uc.reg_write(UC_ARM_REG_R0, 0)
        uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR))

emu.mu.hook_add(UC_HOOK_CODE, hook_code)

def run_case(chrom_enable, flash_req, redeye_prop):
    emu.write_u32(chrom_va + 0xe400, chrom_enable)
    state["flash_req"] = flash_req
    state["redeye_prop"] = redeye_prop
    state["events"] = []
    rc = emu.call(0x41e2dc, (engine,))
    return rc, list(state["events"])

# Case A: Stock Windows Chromatix (enable=0)
rc, ev = run_case(0, 1, 1)
assert rc == 0 and ev == [], f"Case A failed: rc={rc} ev={ev}"
print("PASS Case A (stock Chromatix enable=0, flash=1, prop=1): 0 pulses, rc=0")

# Case B: Enabled (enable=1) with stock Windows timing values (3, 15, 10, 100, 100)
rc, ev = run_case(1, 1, 1)
expected_b = [
    ("LED", 3), ("SLEEP", 100), ("LED", 0), ("SLEEP", 15),
    ("LED", 3), ("SLEEP", 100), ("LED", 0), ("SLEEP", 15),
    ("LED", 3), ("SLEEP", 100), ("LED", 0), ("SLEEP", 15),
    ("LED", 3), ("SLEEP", 100), ("LED", 0), ("SLEEP", 15),
    ("SLEEP", 300),
]
assert rc == 0 and ev == expected_b, f"Case B failed: rc={rc} ev={ev}"
print("PASS Case B (enable=1, flash=1, prop=1): 4 pulses x (LED=3 100ms, LED=0 15ms) + 300ms = 760ms")

# Case C: flash_req=0
rc, ev = run_case(1, 0, 1)
assert rc == 0 and ev == [], f"Case C failed: rc={rc} ev={ev}"
print("PASS Case C (enable=1, flash=0, prop=1): 0 pulses, rc=0")

# Case D: redeye_prop=0
rc, ev = run_case(1, 1, 0)
assert rc == 0 and ev == [], f"Case D failed: rc={rc} ev={ev}"
print("PASS Case D (enable=1, flash=1, prop=0): 0 pulses, rc=0")
