#include <assert.h>
#include <stdio.h>
#include "rear_start.h"
#include "startup_wb.h"
#include "lsc_live_pair.h"

int main(void)
{
    struct talkman_rear_ae_start state = {0};
    const uint64_t start = 1000000;
    /* Preserve fast initial metering, then bound gain in either direction. */
    assert(talkman_rear_start_gain(&state, start, 1987, 1.15f, 16.f) == 1.15f);
    assert(talkman_rear_start_gain(&state, start + 630000, 3312, 8.f, 16.f) == 8.f);
    float gain = talkman_rear_start_gain(&state, start + 670000, 3312, 10.f, 16.f);
    assert(gain > 8.f && gain <= 8.49f);
    float lower = talkman_rear_start_gain(&state, start + 710000, 3312, 6.f, 16.f);
    assert(lower < gain && lower >= gain / 1.061f);
    /* Compensate a new integration time with gain, preserving the shutter. */
    float shorter = talkman_rear_start_gain(&state, start + 750000, 2700, 8.f, 16.f);
    assert(shorter * 2700 >= lower * 3312 / 1.061f);
    assert(talkman_rear_start_gain(&state, start + 1100000, 3312, 5.f, 16.f) == 5.f);
    assert(talkman_rear_start_gain(&state, start + 4000000, 3312, 10.f, 16.f) == 10.f);
    assert(talkman_rear_start_gain(&state, start + 4040000, 3312, 5.f, 16.f) == 5.f);
    state = (struct talkman_rear_ae_start){0};
    assert(talkman_rear_start_gain(&state, start + 4050000, 1987, 2.f, 16.f) == 2.f);

    struct talkman_awb_request q = {.windows_mode = 0};
    uint32_t rear_seed[3] = {383, 256, 493};
    uint32_t front_seed[3] = {256, 275, 400};
    uint32_t measured[3] = {256, 305, 831};
    q.histogram[2][3] = q.histogram[3][5] = 1000;
    assert(talkman_start_wb_defer(0, &q, rear_seed, 100000));
    assert(talkman_start_wb_defer(1, &q, front_seed, 100000));
    assert(!talkman_start_wb_defer(1, &q, measured, 100000));
    assert(!talkman_start_wb_defer(0, &q, rear_seed, 500000));
    q.windows_mode = 3;
    assert(!talkman_start_wb_defer(0, &q, rear_seed, 100000));
    q.windows_mode = 0;
    q.histogram[2][3] = q.histogram[3][5] = 0;
    q.histogram[2][60] = q.histogram[3][50] = 1000;
    assert(!talkman_start_wb_defer(1, &q, front_seed, 100000));
    assert(talkman_lsc_start_native_gain(start, start + 300000, 0));
    assert(!talkman_lsc_start_native_gain(start, start + 300000, 1));
    assert(!talkman_lsc_start_native_gain(start, start + 750000, 0));
    assert(!talkman_lsc_start_native_gain(0, start, 0));
    puts("PASS rear startup gain ramp and early AWB fallback publication");
}
