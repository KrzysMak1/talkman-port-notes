#!/usr/bin/env python3
"""Offline test for RE16 P3 #4: re16.eis (Windows overscan/RS Unicorn + real talkman_wineis.c/re16.h)."""
import struct
import sys

sys.path.insert(0, "$WORK/camera-re16-20261211/v2/tests")
from pe_unicorn_v2 import ArmPeEmulator, BIN_AVS, BIN_CORE, CAM, run_host_c


def test_windows_overscan_table():
    """Verify qccamavs8992.sys overscan table at file 0x404d8 (1080p->2112x1188, 720p->1408x792)."""
    avs = BIN_AVS.read_bytes()
    # Table has entries of (outW, outH, inW, inH) x 10 at file 0x404d8
    entries = [struct.unpack_from("<4I", avs, 0x404D8 + i * 16) for i in range(10)]
    assert entries[8] == (1280, 720, 1408, 792), f"720p overscan mismatch: {entries[8]}"
    assert entries[9] == (1920, 1080, 2112, 1188), f"1080p overscan mismatch: {entries[9]}"
    print("PASS [4A] Windows qccamavs8992.sys overscan table: 720p->1408x792, 1080p->2112x1188 exact")


def test_host_c_real_wineis_and_re16():
    """Compile real eis/talkman_wineis.c + talkman_wineis_warp.c + talkman_wineis_re16.h."""
    eis_dir = CAM / "eis"
    src = f"""
#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

#include "talkman_wineis.h"
#include "talkman_wineis_warp.h"
#include "talkman_wineis_re16.h"

static void make_window(wineis_window *w, uint64_t t0, uint64_t dt, int32_t rx, int32_t ry, int32_t rz) {{
    memset(w, 0, sizeof(*w));
    w->start_ns = t0;
    w->end_ns = t0 + dt;
    w->count = 4;
    for (uint32_t i = 0; i < 4; ++i) {{
        w->samples[i].ns = t0 + (dt * i) / 3;
        w->samples[i].rate[0] = rx;
        w->samples[i].rate[1] = ry;
        w->samples[i].rate[2] = rz;
    }}
}}

int main(void) {{
    /* 1. Default OFF (legacy) vs ON (re16.eis=1) policy helpers */
    assert(wineis_re16_virtual_margin(false) == 0.0);
    assert(fabs(wineis_re16_virtual_margin(true) - 0.025) < 1e-12);

    assert(!wineis_re16_period_valid(16667, false));
    assert(!wineis_re16_period_valid(41667, false));
    assert(wineis_re16_period_valid(33333, false));
    assert(wineis_re16_fps(16667, false) == 30u);
    assert(wineis_re16_max_sof_gap(41667, false) == 70000u);

    assert(wineis_re16_period_valid(16667, true));
    assert(wineis_re16_period_valid(33333, true));
    assert(wineis_re16_period_valid(41667, true));
    assert(!wineis_re16_period_valid(10000, true));
    assert(!wineis_re16_period_valid(100000, true));
    assert(wineis_re16_fps(16667, true) == 60u);
    assert(wineis_re16_fps(33333, true) == 30u);
    assert(wineis_re16_fps(41667, true) == 24u);
    assert(wineis_re16_max_sof_gap(41667, true) == 87334u);
    assert(wineis_re16_max_sof_gap(16667, true) == 37334u);

    /* 2. Dynamic 60 fps and 24 fps bounds */
    uint64_t b60[4], b24[4];
    assert(wineis_bounds(1000000000ull, wineis_re16_fps(16667, true), 0.010f, 0, b60) == WINEIS_OK);
    assert(b60[1] - b60[0] == 16666666ull);
    assert(wineis_bounds(1000000000ull, wineis_re16_fps(41667, true), 0.020f, 0, b24) == WINEIS_OK);
    assert(b24[1] - b24[0] == 41666666ull);

    /* 3. Real double-margin-breach held matrix in talkman_wineis.c with vm=0.025 */
    wineis_state st;
    assert(wineis_init(&st, 1920, 1080, 2112, 1188, wineis_re16_virtual_margin(true)) == WINEIS_OK);
    wineis_geometry geom = {{ 1920, 1080, 2112, 1216 }};
    assert(wineis_warp_geometry(&geom));

    /* Warm up past frame 15 with small motion */
    wineis_result prev = {{0}}, cur = {{0}};
    uint64_t t = 1000000000ull;
    for (uint32_t f = 1; f <= 18; ++f) {{
        wineis_window rs, dr;
        make_window(&rs, t, 33333333ull, 300, -200, 100);
        make_window(&dr, t, 33333333ull, 300, -200, 100);
        assert(wineis_frame(&st, f, 0.016f, &rs, &dr, &prev) == WINEIS_OK);
        t += 33333333ull;
    }}

    /* Apply sudden large jerk (6 rad/s = 393216 Q16) -> triggers double margin breach (held=1) */
    wineis_window rs_jerk, dr_jerk;
    make_window(&rs_jerk, t, 33333333ull, 393216, 393216, 0);
    make_window(&dr_jerk, t, 33333333ull, 393216, 393216, 0);
    int rc = wineis_frame(&st, 19, 0.016f, &rs_jerk, &dr_jerk, &cur);
    assert(rc == WINEIS_OK);
    assert(cur.held == 1);

    /* Verify legacy rejects held while re16 accepts held and produces valid C2D matrix */
    assert(!wineis_re16_accept_result(rc, cur.held, false));
    assert(wineis_re16_accept_result(rc, cur.held, true));
    assert(!wineis_re16_accept_result(WINEIS_MISSING_WINDOW, 0, true));

    float c2d_prev[9], c2d_held[9];
    assert(wineis_c2d_matrix(&geom, prev.matrix, c2d_prev));
    assert(wineis_c2d_matrix(&geom, cur.matrix, c2d_held));
    for (int i = 0; i < 9; ++i)
        assert(fabsf(c2d_prev[i] - c2d_held[i]) < 1e-5f);

    printf("PASS [4B] Host C (real talkman_wineis.c): held=1 kept under re16.eis=1 (rejected at 0), vm=0.025, 24/30/60 fps\\n");
    return 0;
}}
"""
    out = run_host_c(
        src,
        include_dirs=(eis_dir,),
        extra_c=(eis_dir / "talkman_wineis.c", eis_dir / "talkman_wineis_warp.c"),
    )
    print(out.strip())


if __name__ == "__main__":
    test_windows_overscan_table()
    test_host_c_real_wineis_and_re16()
    print("ALL RE16 P3 #4 (re16.eis) TESTS PASSED")
