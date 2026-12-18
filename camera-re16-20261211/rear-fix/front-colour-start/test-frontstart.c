#include <assert.h>
#include <stdio.h>
#include "aec_startup.h"

extern struct ducati_sensor_lib *sensor_open_lib(void);

static void put32(void *base, unsigned offset, uint32_t word)
{
    memcpy((uint8_t *)base + offset, &word, sizeof(word));
}

static void test_sensor_modes(void)
{
    const struct ducati_sensor_lib *lib = sensor_open_lib();
    assert(lib->modes.count == 8);
    for (unsigned i = 0; i < lib->modes.count; ++i) {
        const struct ducati_mode_info *mode = lib->modes.mode + i;
        uint8_t ctx[0x9854] = {0}, out[128] = {0};
        put32(ctx, 0, 2);
        put32(ctx, 0x43b0, mode->line_length);
        put32(ctx, 0x43ac, mode->vt_clock);
        put32(ctx, 0x4398, mode->frame_length);
        put32(out, 0, 10);
        put32(out, 0x3c, 1);
        assert(aec_start_apply(ctx, out, lib) == 1);
        assert(aec_start_word(out, 0x20) == 128);
        assert(!aec_start_apply_seed(ctx, out, lib, 1)); /* Native positive reply. */
        assert(aec_start_word(out, 0x20) == 128);
        put32(out, 0x0c, 0);
        put32(out, 0x20, 0);
        assert(aec_start_apply_seed(ctx, out, lib, 1) == 2);
        uint32_t lines = aec_start_word(out, 0x20);
        float gain;
        memcpy(&gain, out + 0x0c, sizeof(gain));
        assert(gain == 1.f && lines > 128 && lines < mode->frame_length);
        struct ducati_exposure exposure;
        assert(!lib->exposure.calculate(gain, lines, &exposure));
        assert(exposure.register_gain == 0 && exposure.sensor_digital_gain == 256);
        assert(exposure.line_count == lines && exposure.digital_gain == 1.f);
        struct ducati_reg regs[16];
        struct ducati_setting program = {.regs = regs};
        assert(!lib->exposure.fill(0, 256, lines, mode->frame_length, 0, 0, &program));
        assert(regs[3].address == 0x0202 && regs[4].address == 0x0203);
        assert((regs[3].value << 8) + (unsigned)regs[4].value == lines);
        assert(regs[6].address == 0x0205 && regs[6].value == 0);
        assert(regs[7].value == 1 && regs[8].value == 0);
    }
}


#define LL 2750u
#define VT 168000000u
/* Exposure product in us x gain for a native request in lines x gain. */
static double prod(uint32_t lines, float gain)
{
    return talkman_front_start_product(lines, LL, VT, gain);
}

static void test_front_start_gate(void)
{
    const uint64_t t0 = 1000000;
    struct talkman_front_start_ae st;
    int takeover;
    /* 611 lines at 1.884x is the native cold start of the front sensor. */
    assert(prod(611, 1.884095f) > 19000 * 0.99 && prod(611, 1.884095f) < 19000 * 1.01 + 400);
    assert(talkman_front_start_product(0, LL, VT, 1.f) == 0 && talkman_front_start_product(10, LL, 0, 1.f) == 0);

    /* The first reply is always the maximum (stats at the noise floor): wait. */
    talkman_front_start_begin(&st, t0);
    double nat[] = {19e3, 19e3, 37e3, 128e3, 277e3, 578e3, 1204e3, 1204e3, 1204e3, 1204e3, 1204e3, 1204e3};
    for (unsigned i = 0; i < 11; ++i) {
        talkman_front_start_note_native(&st, 4 + i, nat[i]);
        const int w = talkman_front_start_gate(&st, t0 + 33333 * (i + 1), 3 + i, 1056e3, nat[i], &takeover);
        /* Native frames 10 and 11 are equal, the run starts at frame 10, so the
         * first admissible statistics frame is 14 (SOF 15 at the earliest). */
        assert(w != TALKMAN_FRONT_START_OPEN && !takeover);
        assert(!st.taken);
    }
    assert(st.run_frame == 10);
    talkman_front_start_note_native(&st, 16, 1204e3);
    assert(talkman_front_start_gate(&st, t0 + 33333 * 13, 13, 1056e3, 1204e3, &takeover) ==
           TALKMAN_FRONT_START_SETTLING);
    assert(talkman_front_start_gate(&st, t0 + 33333 * 13, 14, 1056e3, 1204e3, &takeover) ==
           TALKMAN_FRONT_START_OPEN && takeover == TALKMAN_FRONT_START_BY_SETTLED && st.taken);
    /* Once taken it stays open. */
    assert(talkman_front_start_gate(&st, t0 + 33333 * 20, 1, 1.0, 1.0, &takeover) == TALKMAN_FRONT_START_OPEN && !takeover);

    /* Night: native settles at 280 ms*gain while Windows still remembers the
     * dark start (718): disagree until it is within 1.5x, or the timeout. */
    talkman_front_start_begin(&st, t0);
    for (unsigned f = 4; f < 24; ++f)
        talkman_front_start_note_native(&st, f, 262e3 + 3e3 * (f > 14 ? 0 : 14 - f));
    assert(talkman_front_start_gate(&st, t0 + 500000, 20, 718e3, 262e3, &takeover) == TALKMAN_FRONT_START_DISAGREE);
    assert(talkman_front_start_gate(&st, t0 + 600000, 21, 420e3, 262e3, &takeover) == TALKMAN_FRONT_START_DISAGREE);
    assert(talkman_front_start_gate(&st, t0 + 700000, 22, 390e3, 262e3, &takeover) == TALKMAN_FRONT_START_OPEN);
    /* ... and exactly the agreement limit (inclusive) on either side. */
    talkman_front_start_begin(&st, t0);
    for (unsigned f = 4; f < 20; ++f) talkman_front_start_note_native(&st, f, 100e3);
    assert(talkman_front_start_gate(&st, t0 + 500000, 18, 150.1e3, 100e3, &takeover) == TALKMAN_FRONT_START_DISAGREE);
    assert(talkman_front_start_gate(&st, t0 + 500000, 18, 66.6e3, 100e3, &takeover) == TALKMAN_FRONT_START_DISAGREE);
    assert(talkman_front_start_gate(&st, t0 + 500000, 18, 66.7e3, 100e3, &takeover) == TALKMAN_FRONT_START_OPEN);

    /* Native still moving: never open before the timeout, then by timeout. */
    talkman_front_start_begin(&st, t0);
    double v = 20e3;
    for (unsigned f = 4; f < 30; ++f, v *= 1.2) {
        talkman_front_start_note_native(&st, f, v);
        assert(talkman_front_start_gate(&st, t0 + 30000 * (f - 3), f - 1, v, v, &takeover) ==
               TALKMAN_FRONT_START_SETTLING);
        if (30000 * (f - 3) >= TALKMAN_FRONT_START_WAIT_US) break;
    }
    assert(!st.taken);
    assert(talkman_front_start_gate(&st, t0 + TALKMAN_FRONT_START_WAIT_US, 40, 1e6, 1e5, &takeover) ==
               TALKMAN_FRONT_START_OPEN && takeover == TALKMAN_FRONT_START_BY_TIMEOUT);
    /* Unset start or non-positive products can not hand over. */
    struct talkman_front_start_ae empty = {0};
    assert(talkman_front_start_gate(&empty, t0, 20, 1e5, 1e5, &takeover) == TALKMAN_FRONT_START_SETTLING);
    talkman_front_start_begin(&st, t0);
    assert(talkman_front_start_gate(&st, t0, 20, 0, 1e5, &takeover) == TALKMAN_FRONT_START_SETTLING);
    assert(talkman_front_start_gate(&st, t0, 20, 1e5, 0, &takeover) == TALKMAN_FRONT_START_SETTLING);

    /* Slew: inactive before the hand-over, +-10% per SOF after it, off after
     * 1.2 s, no climb beyond 1.5x native. */
    talkman_front_start_begin(&st, t0);
    assert(talkman_front_start_slew(&st, t0 + 100, 5e5, 1e5) == 5e5);
    st.taken = 1; st.taken_us = t0 + 100000; st.last_product = 100e3;
    assert(talkman_front_start_slew(&st, t0 + 150000, 500e3, 1e6) > 109.99e3 &&
           talkman_front_start_slew(&st, t0 + 150000, 500e3, 1e6) < 110.01e3);
    assert(talkman_front_start_slew(&st, t0 + 150000, 20e3, 1e6) > 90.9e3 &&
           talkman_front_start_slew(&st, t0 + 150000, 20e3, 1e6) < 90.92e3);
    assert(talkman_front_start_slew(&st, t0 + 150000, 105e3, 1e6) == 105e3);
    assert(talkman_front_start_slew(&st, t0 + 150000, 500e3, 70e3) > 104.99e3 &&
           talkman_front_start_slew(&st, t0 + 150000, 500e3, 70e3) < 105.01e3);   /* 1.5 x 70 */
    assert(talkman_front_start_slew(&st, t0 + 150000, 500e3, 40e3) == 100e3);       /* may stay, never forced down */
    assert(talkman_front_start_slew(&st, t0 + 100000 + TALKMAN_FRONT_START_SLEW_US, 500e3, 1e5) == 500e3);
    talkman_front_start_applied(&st, 250e3);
    assert(st.last_product == 250e3);
    talkman_front_start_applied(&st, 0);
    assert(st.last_product == 250e3);

    /* Lines for a product at fixed gain, in both directions, clamped. */
    assert(talkman_front_start_lines_for(280000.0, LL, VT, 4032, 16.f, 4032) == 1069);
    assert(talkman_front_start_lines_for(1056000.0, LL, VT, 1000, 16.f, 4032) == 4032);
    assert(talkman_front_start_lines_for(1056000.0, LL, VT, 1000, 8.f, 4032) == 4032);
    assert(talkman_front_start_lines_for(1.0, LL, VT, 1000, 16.f, 4032) == 1);
    assert(talkman_front_start_lines_for(0, LL, VT, 1000, 16.f, 4032) == 1000);
    assert(talkman_front_start_lines_for(1e5, LL, VT, 0, 16.f, 4032) == 0);
    assert(talkman_front_start_lines_for(1e5, LL, VT, 1000, 0.5f, 4032) == 1000);
}

int main(void)
{
    test_sensor_modes();
    /* Ducati full preview and a slower clock. Respect the frame margin. */
    assert(talkman_front_start_lines(2750, 168000000, 2037, 9) == 916);
    assert(talkman_front_start_lines(2750, 84000000, 1019, 9) == 458);
    assert(talkman_front_start_lines(2750, 168000000, 400, 9) == 391);
    assert(!talkman_front_start_lines(0, 168000000, 2037, 9));
    assert(!talkman_front_start_lines(2750, 168000000, 9, 9));

    test_front_start_gate();
    puts("PASS frontstart AEC query and register fill in 8 Ducati modes, cold/warm limits, hand-over gate and slew");
}
