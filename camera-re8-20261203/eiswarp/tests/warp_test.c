#include "talkman_wineis_warp.h"
#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

int main(void)
{
    const wineis_geometry mode = {1920, 1080, 2112, 1188};
    const float identity[9] = {1, 0, 0, 0, 1, 0, 0, 0, 1};
    float native[9];
    assert(wineis_c2d_matrix(&mode, identity, native));
    assert(memcmp(native, identity, sizeof(native)) == 0);

    const float perspective[9] = {.9f, .02f, 4, -.04f, .9f, -8, 0x1p-14f, -0x1p-15f, 1};
    assert(wineis_c2d_matrix(&mode, perspective, native));
    assert(native[0] == perspective[0] && native[6] == perspective[6]);
    assert(fabsf(native[2] - (perspective[2] + perspective[1] * .5f * (1920.f/1080 - 1))) < 1e-6f);
    const wineis_geometry aligned = {1920, 1080, 2112, 1216};
    assert(wineis_c2d_matrix(&aligned, perspective, native));

    float invalid[9];
    memcpy(invalid, identity, sizeof(invalid));
    invalid[6] = .002f;
    assert(!wineis_c2d_matrix(&mode, invalid, native));
    invalid[6] = NAN;
    assert(!wineis_c2d_matrix(&mode, invalid, native));
    memcpy(invalid, identity, sizeof(invalid));
    invalid[2] = 150;
    assert(!wineis_c2d_matrix(&mode, invalid, native));

    const wineis_geometry padded = {1920, 1080, 2176, 1200};
    assert(!wineis_c2d_matrix(&padded, identity, native));
    assert(wineis_warp_fresh(0x10003, 30, 20000000, 0x10003, 30, 25000000));
    assert(!wineis_warp_fresh(0x20003, 30, 20000000, 0x10003, 30, 25000000));
    assert(!wineis_warp_fresh(0x10003, 29, 20000000, 0x10003, 30, 25000000));
    assert(!wineis_warp_fresh(0x10003, 30, 20000000, 0x10003, 30, 210000000));
    assert(!wineis_warp_fresh(0x10003, 30, 20000000, 0x10003, 30, 19000000));

    wineis_sample samples[] = {{{1,2,3}, 5000000}, {{4,5,6}, 10000000},
                               {{7,8,9}, 15000000}, {{10,11,12}, 20000000}};
    wineis_window window;
    assert(wineis_warp_window(samples, 4, 8000000, 18000000, &window));
    assert(window.count == 4 && window.samples[3].rate[2] == 12);
    assert(!wineis_warp_window(samples, 3, 8000000, 18000000, &window));
    assert(!wineis_warp_window(samples, 4, 1, 18000000, &window));
    samples[2].ns = 11000000;
    samples[3].ns = 30000000;
    assert(!wineis_warp_window(samples, 4, 8000000, 18000000, &window));
    puts("PASS C2D conversion, geometry, exact ID, age and gyro coverage gates");
}
