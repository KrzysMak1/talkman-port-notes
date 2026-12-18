/* P0 AF verification: posture sign, CAF controls gate, WIDE PD geometry. */
#define _GNU_SOURCE
#undef NDEBUG
#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <string.h>
#include "af_posture.h"
#include "af_caf_controls.h"
#include "af_pdaf.h"

static void posture(void)
{
    const float g = 9.80665f;
    float xyz[3];
    /* Android: screen down (rear lens up) reads -g on Z. */
    const float up[3] = {0, 0, -g}, down[3] = {0, 0, g}, level[3] = {0, g, 0};
    assert(af_posture_convert(up, xyz) && xyz[2] > 0.999f && xyz[2] < 1.001f);
    assert(af_posture_convert(down, xyz) && xyz[2] < -0.999f && xyz[2] > -1.001f);
    assert(af_posture_convert(level, xyz) && xyz[2] == 0.0f && !signbit(xyz[2]) &&
           xyz[1] < -0.999f);
    const float rejected[3] = {0, 0, 2 * g};
    assert(!af_posture_convert(rejected, xyz));
    puts("PASS posture: Android lens-up (-g) -> NIPS Z +1 (Windows gravity convention)");
}

static void controls(void)
{
    assert(af_caf_controls(2, 1) == 4u);
    assert(af_caf_controls(2, 0) == 0u); /* afvideocaf=0: never VideoCapture */
    assert(af_caf_controls(0, 1) == 0u);
    assert(af_caf_controls(1, 1) == 0u);
    puts("PASS CAF controls: VideoCapture only for runmode 2 with afvideocaf=1");
}

static void wide(void)
{
    /* Slopes that grow with the knot row: knot (c,r) = 1000 + 1000 * r. */
    uint16_t slopes[AF_PD_CLARK_SLOPES];
    for (int r = 0; r < 6; ++r)
        for (int c = 0; c < 8; ++c)
            slopes[r * 8 + c] = (uint16_t)(1000 + 1000 * r);
    for (int row = 0; row < 12; ++row) {
        const int sensor_y = 504 + 224 + row * 320 + 160;
        const int32_t expect = af_pd_clark_defocus(slopes, 8, 112 + 160, sensor_y);
        assert(af_pd_window_defocus_q14(slopes, 8, 0, row, AF_PD_LAYOUT_WIDE) == expect);
    }
    /* FULL and LEGACY keep the output == sensor coordinates (no crop). */
    for (int row = 0; row < 12; ++row) {
        assert(af_pd_window_defocus_q14(slopes, 8, 0, row, AF_PD_LAYOUT_FULL) ==
               af_pd_clark_defocus(slopes, 8, 272, 88 + row * 320 + 160));
        assert(af_pd_window_defocus_q14(slopes, 8, 0, row, AF_PD_LAYOUT_LEGACY) ==
               af_pd_clark_defocus(slopes, 8, 272, 224 + row * 320 + 160));
    }
    /* WIDE reads only 3008 output rows: 224 + 8 * 320 = 2784 fits, row 8 does not. */
    int wide_rows = 0, full_rows = 0, legacy_rows = 0;
    for (int row = 0; row < 12; ++row) {
        wide_rows += af_pd_window_valid(0, row, AF_PD_LAYOUT_WIDE);
        full_rows += af_pd_window_valid(0, row, AF_PD_LAYOUT_FULL);
        legacy_rows += af_pd_window_valid(0, row, AF_PD_LAYOUT_LEGACY);
    }
    assert(wide_rows == 8 && full_rows == 12 && legacy_rows == 11);
    /* The old WIDE y (125 + 504 away) clamped to the first knot row: the new
     * y differs for a gradient across rows 0..1 of the knot table. */
    assert(af_pd_window_defocus_q14(slopes, 8, 0, 3, AF_PD_LAYOUT_WIDE) !=
           af_pd_clark_defocus(slopes, 8, 272, 224 + 3 * 320 + 160));
    puts("PASS WIDE PD geometry: +504 crop, 8 valid rows; FULL/LEGACY unchanged");
}

int main(void)
{
    posture();
    controls();
    wide();
    return 0;
}
