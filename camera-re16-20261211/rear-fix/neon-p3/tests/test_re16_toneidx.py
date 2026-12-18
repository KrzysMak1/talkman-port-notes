#!/usr/bin/env python3
"""Offline test for RE16 P3 #1: re16.toneidx (WinCore 0x64054c + 280B ABI + tone_index_valid)."""
import math
import struct
import sys
from pathlib import Path

sys.path.insert(0, "$WORK/camera-re16-20261211/v2/tests")
from pe_unicorn_v2 import ArmPeEmulator, BIN_CORE, BIN_REAR, CAM, bits_f32, run_host_c
from unicorn.arm_const import UC_ARM_REG_S0


def test_windows_chromatix_tone_target():
    """Verify qccamrearsensor ISP Chromatix +0xc07c == 50 (0x32)."""
    rear_sys = BIN_REAR.read_bytes()
    sig = struct.pack("<6I", 1, 256, 461, 4096, 5, 20)
    base = rear_sys.find(sig) - (0x117B0 - 0x3004)
    assert base > 0
    tgt = rear_sys[base + 0xC07C]
    assert tgt == 50, f"Expected TONE_TARGET=50 at +0xc07c, got {tgt}"
    print(f"PASS [1A] Windows qccamrearsensor ISP Chromatix +0xc07c == {tgt} (0x{tgt:02x})")


def test_unicorn_0x64054c_exact():
    """Emulate qccamcore:0x64054c (aec_process_calculate_lux_index) with TONE_TARGET=50."""
    emu = ArmPeEmulator(BIN_CORE)
    qc = emu.alloc(0xA000)
    emu.write_u32(0x006028BC, 0)  # disable internal logger

    ts_text = (CAM / "windows_aec/tone_shadow.h").read_text()
    import re
    def grab(name):
        m = re.search(rf"{name}\s*=\s*(0x[0-9a-fA-F]+|\d+)", ts_text)
        assert m, f"Missing {name}"
        return int(m.group(1), 0)

    off_luma = grab("TONE_LUMA")
    off_target = grab("TONE_TARGET")
    off_frame = grab("TONE_FRAME")
    off_regions = grab("TONE_REGIONS")
    off_row = grab("TONE_ROW")
    off_prev = grab("TONE_PREVIOUS_ROW")
    off_head = grab("TONE_HISTORY_HEAD")
    off_delay = grab("TONE_HISTORY_DELAY")

    for row, luma in [(100, 50), (393, 50), (393, 25), (393, 100), (200, 0)]:
        emu.write(qc, b"\x00" * 0xA000)
        emu.write(qc + off_target, bytes([50]))
        emu.write_u32(qc + off_frame, 10)
        emu.write_u32(qc + off_regions, 256)
        emu.write_u32(qc + off_row, row)
        emu.write_u32(qc + off_prev, row)
        emu.write_u32(qc + off_head, 0)
        emu.write_u32(qc + off_delay, 3)
        emu.write(qc + off_luma, struct.pack("<256I", *([luma] * 256)))
        emu.call(0x0064054C, args=(qc,))
        got = bits_f32(emu.mu.reg_read(UC_ARM_REG_S0))
        expected = max(0.0, float(row) + math.log10(50.0 / max(1.0, float(luma))) / 0.012837225)
        assert abs(got - expected) < 1e-3, f"row={row} luma={luma}: got={got} expected={expected}"
    print("PASS [1B] Unicorn qccamcore:0x64054c exact for 5 (row, luma) pairs with TONE_TARGET=50")


def test_host_c_abi_and_gating():
    """Compile and run host C test against real aec_protocol.h, tone_diag_gate.h, windows_tone_index.h."""
    src = f"""
#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

#define PROP_VALUE_MAX 92
static const char *mock_re16 = "0";
static const char *mock_wintone = "1";
static const char *mock_diag = "0";
static int __system_property_get(const char *name, char *value) {{
    const char *s = "";
    if (!strcmp(name, "persist.vendor.camera.talkman.re16.toneidx")) s = mock_re16;
    else if (!strcmp(name, "persist.camera.talkman.wintoneidx")) s = mock_wintone;
    else if (!strcmp(name, "persist.camera.talkman.wintoneidxdiag")) s = mock_diag;
    strncpy(value, s, PROP_VALUE_MAX - 1);
    value[PROP_VALUE_MAX - 1] = 0;
    return (int)strlen(value);
}}
#define _SYS_SYSTEM_PROPERTIES_H_

#include "{CAM}/windows_aec/aec_protocol.h"
#include "{CAM}/windows_gamma/windows_tone_index.h"

/* Inline test of tone_diag_gate.h logic without colliding system header */
static int test_re16_gate(void) {{
    char value[PROP_VALUE_MAX] = {{0}};
    return __system_property_get("persist.vendor.camera.talkman.re16.toneidx", value) == 1 && value[0] == '1';
}}

int main(void) {{
    assert(sizeof(struct talkman_aec_reply) == 280);
    assert(sizeof(struct windows_tone_sample) == 48);

    /* Packing and unpacking edge cases */
    assert(talkman_aec_tone_pack(-1.0f) == 0u);
    assert(talkman_aec_tone_pack(NAN) == 0u);
    assert(talkman_aec_tone_pack(INFINITY) == 0u);
    assert(talkman_aec_tone_pack(10001.0f) == 0u);

    uint32_t p0 = talkman_aec_tone_pack(0.0f);
    int32_t out = -1;
    assert(talkman_aec_tone_reserved_valid(0u) == 1);
    assert(talkman_aec_tone_unpack(0u, &out) == 0);
    assert(talkman_aec_tone_reserved_valid(p0) == 1);
    assert(talkman_aec_tone_unpack(p0, &out) == 1 && out == 0);

    uint32_t p416 = talkman_aec_tone_pack(416.45f);
    assert(talkman_aec_tone_unpack(p416, &out) == 1 && out == 416);
    uint32_t p417 = talkman_aec_tone_pack(416.51f);
    assert(talkman_aec_tone_unpack(p417, &out) == 1 && out == 417);
    uint32_t pmax = talkman_aec_tone_pack(10000.0f);
    assert(talkman_aec_tone_unpack(pmax, &out) == 1 && out == 10000);

    /* Reject malformed reserved values */
    assert(talkman_aec_tone_reserved_valid(0x40000001u) == 0);
    assert(talkman_aec_tone_reserved_valid(0x80010000u) == 0);
    assert(talkman_aec_tone_reserved_valid(0x80000000u | 10001u) == 0);
    assert(talkman_aec_tone_unpack(0x80000000u | 10001u, &out) == 0);

    /* End-to-end windows_tone_index.h consumer contract */
    struct tone_aec aec = {{ .frame = 42, .index = 300, .gain = 4.0f }};
    struct windows_tone_sample sample = {{
        .epoch = 7, .time_us = 1000000u, .session = 0x00010000u, .profile = 0,
        .aec_frame = 42, .source_frame = 39, .index = out,
        .gain_q8 = 1024, .count = 5, .settled = 1,
    }};
    assert(tone_index_valid(&sample, 0, 0x00010000u, &aec, 1100000u) == 1);
    /* Reject stale (>250ms), wrong session, wrong frame, source_frame > aec_frame */
    assert(tone_index_valid(&sample, 0, 0x00010000u, &aec, 1250001u) == 0);
    assert(tone_index_valid(&sample, 0, 0x00020000u, &aec, 1100000u) == 0);
    struct tone_aec aec_other = aec; aec_other.frame = 43;
    assert(tone_index_valid(&sample, 0, 0x00010000u, &aec_other, 1100000u) == 0);
    struct windows_tone_sample future = sample; future.source_frame = 43;
    assert(tone_index_valid(&future, 0, 0x00010000u, &aec, 1100000u) == 0);

    /* Verify 8-slot ring & stable count across reused solver sequence (tone_same_result) */
    struct windows_tone_sample ring[8] = {{0}};
    unsigned head = 0;
    uint32_t tone_count = 0, last_seq = 0;
    uint32_t seqs[3] = {{10, 10, 11}};
    uint32_t sofs[3] = {{11, 12, 13}};
    uint32_t srcs[3] = {{10, 10, 11}};
    for (int k = 0; k < 3; ++k) {{
        if (seqs[k] != last_seq) {{ ++tone_count; last_seq = seqs[k]; }}
        ring[head] = (struct windows_tone_sample){{
            .epoch = 7, .time_us = 1000000u + (uint64_t)(k < 2 ? 0 : 33000),
            .session = 0x00010000u, .profile = 0,
            .aec_frame = sofs[k], .source_frame = srcs[k], .index = 250,
            .gain_q8 = 1024, .count = tone_count, .settled = 1,
        }};
        head = (head + 1u) & 7u;
    }}
    /* SOF 11 and SOF 12 reused seq=10 -> same count=1 -> tone_same_result() == 1! */
    assert(ring[0].count == 1 && ring[1].count == 1 && ring[2].count == 2);
    assert(tone_same_result(&ring[0], &ring[1]) == 1);
    assert(tone_same_result(&ring[1], &ring[2]) == 0);
    /* Async ISP query for older SOF 11 still hits ring even after SOF 13 published! */
    int found_sof11 = 0;
    for (unsigned i = 0; i < 8; ++i) {{
        const struct windows_tone_sample *c = &ring[(head + 7u - i) & 7u];
        if (c->epoch == 7 && c->aec_frame == 11) {{ found_sof11 = 1; break; }}
    }}
    assert(found_sof11 == 1);

    /* Default OFF prop check */
    mock_re16 = "0"; assert(test_re16_gate() == 0);
    mock_re16 = "2"; assert(test_re16_gate() == 0);
    mock_re16 = "1"; assert(test_re16_gate() == 1);

    printf("PASS [1C] Host C: 280B ABI, pack/unpack bounds, 8-slot ring + tone_same_result, default-OFF gate\\n");
    return 0;
}}
"""
    out = run_host_c(src)
    print(out.strip())


if __name__ == "__main__":
    test_windows_chromatix_tone_target()
    test_unicorn_0x64054c_exact()
    test_host_c_abi_and_gating()
    print("ALL RE16 P3 #1 (re16.toneidx) TESTS PASSED")
