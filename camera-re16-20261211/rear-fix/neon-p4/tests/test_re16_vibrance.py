#!/usr/bin/env python3
"""Offline test for RE16 P4 #1 (LUKA 14): persist.vendor.camera.talkman.re16.vibrance.
Verifies:
  [1A] Windows DCC 0006/0f (rear 0x2ea92 & front 0x0bd06) vibrance/skin/YBoost/Clarity tables
  [1B] Real Unicorn ARM32 Icaros.dll:0x1013bd28 vs C skin hue mask & 5 CCW SCE40 triangles
  [1C] Host C on real windows_saturation.h + windows_vibrance_sce40.h:
       - truncating (ag*dg)>>8 vs rounding
       - exact SCE40 34-word VFE44 register packing (qccamisp8992.sys:0x425e10)
       - skin core < edge < outside scaling across ISO 50..6400
"""
import math
import struct
import sys
from pathlib import Path

sys.path.insert(0, "$WORK/camera-re16-20261211/v2/tests")
from pe_unicorn_v2 import ArmPeEmulator, BIN_ICAROS, CAM, WORK, run_host_c

DCC_REAR = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-rear.dcc"
DCC_FRONT = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-front.dcc"


def test_dcc_0006_0f_tables():
    for name, path, off, exp_face_pct in (
        ("rear", DCC_REAR, 0x2EA92, 40),
        ("front", DCC_FRONT, 0x0BD06, 50),
    ):
        b = path.read_bytes()[off : off + 970]
        nb = b[712]
        assert nb == 8, f"{name} nb={nb}"
        steps = struct.unpack_from("<8H", b, 713)
        vib = struct.unpack_from("<8H", b, 729)
        skin = struct.unpack_from("<8H", b, 745)
        assert steps == (256, 512, 1024, 2048, 4096, 8192, 16384, 32768), (name, steps)
        assert vib == (35, 35, 35, 35, 40, 30, 20, 10), (name, vib)
        assert skin == (15, 15, 15, 15, 15, 10, 10, 10), (name, skin)
        # Clarity fields follow DarkSatThr=15, BrightSatThr=220
        thr_off = 928 if name == "rear" else 886
        assert b[thr_off] == 15 and b[thr_off + 1] == 220
        assert b[thr_off + 2] == 30, f"{name} iClarityAmount={b[thr_off+2]}"
        assert b[thr_off + 3] == exp_face_pct, f"{name} iClarityFacePct={b[thr_off+3]}"
    print("PASS [1A] Windows DCC 0006/0f rear & front: Vibrance/Skin/Clarity tables verified byte-for-byte")


def test_unicorn_icaros_skin_mask():
    emu = ArmPeEmulator(BIN_ICAROS)
    obj = emu.alloc(0x200)
    lut = emu.alloc(512 * 4)
    for r in range(512):
        emu.write_u32(lut + r * 4, r + 20)
    emu.write_u32(obj + 0x20, 8)
    emu.write_f32(obj + 0x128, 0.35)      # DCC 35 / 100
    emu.write_f32(obj + 0x12C, 0.15)      # DCC 15 / 100
    emu.write_f32(obj + 0x130, 0.80)      # ctor default
    emu.write_u32(obj + 0x134, lut)
    emu.write_u32(obj + 0x13C, 255)
    emu.write_f32(obj + 0x140, -0.25881904)
    emu.write_f32(obj + 0x144, -0.34202014)
    emu.write_f32(obj + 0x148, -0.81915206)
    emu.write_f32(obj + 0x14C, -0.86602540)

    angles = [45, 100, 107, 115, 128, 140, 147, 160, 240]
    exp_w = [1.0, 1.0, 0.80, 0.15, 0.15, 0.15, 0.80, 1.0, 1.0]
    n = len(angles)
    width = 2 * n - 1
    total = width + n + 4
    u_arr = [128] * total
    v_arr = [128] * total
    for i, deg in enumerate(angles):
        rad = math.radians(deg)
        u_arr[width + i] = int(round(128 + 60 * math.cos(rad)))
        v_arr[width + i] = int(round(128 + 60 * math.sin(rad)))

    u_in = emu.alloc(total * 2, struct.pack(f"<{total}H", *u_arr))
    v_in = emu.alloc(total * 2, struct.pack(f"<{total}H", *v_arr))
    u_out = emu.alloc(total * 2)
    v_out = emu.alloc(total * 2)
    assert emu.call(0x1013BD28, args=(obj, u_in, v_in, u_out), stack_args=(v_out, width)) == 0
    got_u = struct.unpack(f"<{n}H", emu.read(u_out + width * 2, n * 2))
    got_v = struct.unpack(f"<{n}H", emu.read(v_out + width * 2, n * 2))
    for deg, w, ui, vi, uo, vo in zip(angles, exp_w, u_arr[width:], v_arr[width:], got_u, got_v):
        du, dv = ui - 128, vi - 128
        r_int = int(math.sqrt(du * du + dv * dv) + 0.5)
        r_new = r_int + 20.0 * 0.35 * w
        exp_du = -int((-du / r_int) * r_new) if du < 0 else int((du / r_int) * r_new)
        exp_dv = -int((-dv / r_int) * r_new) if dv < 0 else int((dv / r_int) * r_new)
        assert uo == 128 + exp_du and vo == 128 + exp_dv, (
            f"deg={deg}: got=({uo},{vo}) exp=({128+exp_du},{128+exp_dv})"
        )
    print(f"PASS [1B] Unicorn Icaros:0x1013bd28 with DCC (0.35/0.15/0.80) matches across {angles} deg")


def test_host_c_sce40_and_saturation():
    src = r"""
#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <stdint.h>
#include "windows_saturation.h"
#include "windows_vibrance_sce40.h"

static int point_in_tri(int cr, int cb, const struct talkman_sce40_tri *t) {
    /* CCW cross products in (Cr, Cb) plane */
    for (int i = 0; i < 3; ++i) {
        int j = (i + 1) % 3;
        int ex = t->cr[j] - t->cr[i];
        int ey = t->cb[j] - t->cb[i];
        int px = cr - t->cr[i];
        int py = cb - t->cb[i];
        if (ex * py - ey * px < 0)
            return 0;
    }
    return 1;
}

int main(void) {
    /* 1. Verify truncating (ag * dg) >> 8 differs from rounded (ag * dg + 128) / 256 */
    assert(windows_vibrance_total_gain_q8(257, 257) == ((257u * 257u) >> 8));
    assert(windows_vibrance_total_gain_q8(257, 257) == 258u);
    assert((257u * 257u + 128u) / 256u == 258u);
    assert(windows_vibrance_total_gain_q8(256, 257) == 257u);
    assert(windows_vibrance_total_gain_q8(300, 300) == 351u);
    assert((300u * 300u + 128u) / 256u == 352u);

    /* 2. Verify DCC 0006/0f lookups across gain range */
    uint32_t tq8 = 0;
    float vib = 0, skin = 0, yb = 0;
    windows_vibrance_dcc_params(0, 256, 256, &tq8, &vib, &skin, &yb);
    assert(tq8 == 256 && fabsf(vib - 0.35f) < 1e-5f && fabsf(skin - 0.15f) < 1e-5f && fabsf(yb - 1.0f) < 1e-5f);

    windows_vibrance_dcc_params(0, 4096, 256, &tq8, &vib, &skin, &yb);
    assert(tq8 == 4096 && fabsf(vib - 0.40f) < 1e-5f && fabsf(skin - 0.15f) < 1e-5f && fabsf(yb - 1.0f) < 1e-5f);

    windows_vibrance_dcc_params(0, 2048, 4096, &tq8, &vib, &skin, &yb);
    assert(tq8 == 32768 && fabsf(vib - 0.10f) < 1e-5f && fabsf(skin - 0.10f) < 1e-5f && fabsf(yb - 88.f / 128.f) < 1e-5f);

    /* 3. Verify all 5 SCE40 triangles are strictly CCW and match Icaros 105..150 deg mask */
    for (int i = 0; i < 5; ++i) {
        const struct talkman_sce40_tri *t = &talkman_re16_skin_tris[i];
        int cross = (t->cr[1] - t->cr[0]) * (t->cb[2] - t->cb[0]) -
                    (t->cb[1] - t->cb[0]) * (t->cr[2] - t->cr[0]);
        assert(cross > 0);
    }

    const int test_deg[] = {45, 100, 107, 115, 128, 140, 147, 160, 240};
    const int exp_zone[] = { 5,   5,   0,   1,   2,   3,   4,   5,   5};
    for (unsigned k = 0; k < sizeof(test_deg) / sizeof(test_deg[0]); ++k) {
        double rad = test_deg[k] * 3.14159265358979323846 / 180.0;
        int cb = (int)llround(60.0 * cos(rad));
        int cr = (int)llround(60.0 * sin(rad));
        int hit = 5;
        for (int i = 0; i < 5; ++i) {
            if (point_in_tri(cr, cb, &talkman_re16_skin_tris[i])) {
                hit = i;
                break;
            }
        }
        assert(hit == exp_zone[k]);
        float w = talkman_icaros_skin_hue_weight((float)cb, (float)cr, 0.15f, 0.80f);
        if (hit == 5) assert(fabsf(w - 1.0f) < 1e-5f);
        else if (hit == 0 || hit == 4) assert(fabsf(w - 0.80f) < 1e-5f);
        else assert(fabsf(w - 0.15f) < 1e-5f);
    }

    /* 4. Verify 34-word VFE44 SCE40 register packing & hardware simulation */
    uint32_t words[TALKMAN_VFE44_SCE40_WORDS];
    struct talkman_re16_sce40_scales sc = {0};
    talkman_re16_build_sce40(0.35f, 0.15f, 1.0f, words, &sc);
    assert(sc.core_skin < sc.edge_skin && sc.edge_skin < sc.outside);
    assert(fabsf(sc.outside - 1.147f) < 1e-4f);
    assert(fabsf(sc.edge_skin - 1.1176f) < 1e-4f);
    assert(fabsf(sc.core_skin - 1.02205f) < 1e-4f);

    /* Check Q10 packed A=E, B=D=0, C=F=0, matrix_shift=0, offset_shift=10 */
    for (unsigned z = 0; z < 6; ++z) {
        uint32_t ab = words[10 + z];
        uint32_t de = words[16 + z];
        uint32_t c  = words[22 + z];
        uint32_t f  = words[28 + z];
        int32_t a = (int32_t)(ab & 0xfffu);
        int32_t b = (int32_t)((ab >> 16) & 0xfffu);
        int32_t d = (int32_t)(de & 0xfffu);
        int32_t e = (int32_t)((de >> 16) & 0xfffu);
        assert(b == 0 && d == 0 && a == e);
        assert(a >= 256 && a <= 2046);
        assert(c == 0u && f == (10u << 20));
    }

    /* High ISO (32768 Q8): YBoost desaturation brings chroma < 1.0 */
    talkman_re16_build_sce40(0.10f, 0.10f, 88.f / 128.f, words, &sc);
    assert(sc.core_skin < 0.72f && sc.outside < 0.72f);

    printf("OK SCE40 Q10 out=%.4f edge=%.4f core=%.4f (highISO=%.4f)\n",
           1.147f, 1.1176f, 1.02205f, sc.outside);
    return 0;
}
"""
    out = run_host_c(src, include_dirs=[CAM / "windows_color", CAM / "windows_gamma"], ldflags=["-lm"])
    print(f"PASS [1C] Host C: {out.strip()}")


if __name__ == "__main__":
    test_dcc_0006_0f_tables()
    test_unicorn_icaros_skin_mask()
    test_host_c_sce40_and_saturation()
    print("ALL RE16 P4 #1 (re16.vibrance / LUKA 14) TESTS PASSED")
