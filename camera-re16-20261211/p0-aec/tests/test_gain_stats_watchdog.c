/* P0 claim 1 follow-up: Windows m_framePendingCounter > 10 watchdog (qccamcore 0x539028). */
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "aec_protocol.h"
#include "../windows_gamma/isp_program_snapshot.h"
#include "gain_stats.h"

static uint32_t bits(float v) { uint32_t b; memcpy(&b, &v, 4); return b; }

int main(void)
{
    struct talkman_gain_stats_history h = {0};
    struct talkman_gain_snapshot gain = {.version = 1, .analog_q8 = 2048, .digital_q8 = 256, .requested_q8 = 3477};
    struct talkman_isp_program_snapshot isp = {.generation = 1, .last_submit_us = 1000,
        .residual_bits = bits(1.f), .requested_bits = bits(1.7f), .effective_bits = bits(1.7148f)};
    unsigned pending = 0;
    /* Phone steady state (A-pdafall0 log): analog*isp != requested and the ISP program is
     * re-queued every frame, so the filter never settles. Windows forces AE on the 11th frame. */
    uint32_t n_forced = 0, first = 0;
    for (uint32_t frame = 100; frame < 100 + 66; ++frame) {
        isp.last_submit_us += 66666; /* new PROGRAM every frame */
        uint32_t dg = talkman_gain_stats_update(&h, frame, &gain, &isp);
        assert(dg == 0);
        dg = talkman_gain_stats_watchdog(&pending, dg, &gain, &isp);
        if (dg) { ++n_forced; if (!first) first = frame - 99; assert(dg == (uint32_t)(1.7148f * 256.f + .5f)); }
    }
    assert(first == 11 && n_forced == 6); /* frames 11,22,...,66 */
    printf("forced on frame #%u, %u of 66 frames\n", first, n_forced);

    /* A settled frame resets the counter. */
    pending = 7;
    assert(talkman_gain_stats_watchdog(&pending, 345, &gain, &isp) == 345 && pending == 0);
    /* Unavailable ISP breaks the run and never forces. */
    pending = 10;
    assert(talkman_gain_stats_watchdog(&pending, 0, &gain, NULL) == 0 && pending == 0);
    /* Wrong domain (sensor DG != 1x, ISP residual != 1, bad gain) is not forced after 10 frames. */
    for (int c = 0; c < 4; ++c) {
        struct talkman_gain_snapshot g = gain; struct talkman_isp_program_snapshot i = isp;
        if (c == 0) g.digital_q8 = 512;
        if (c == 1) i.residual_bits = bits(1.25f);
        if (c == 2) i.effective_bits = bits(32.f);
        if (c == 3) g.analog_q8 = 4096;
        pending = 10;
        assert(talkman_gain_stats_watchdog(&pending, 0, &g, &i) == 0 && pending == 0);
    }
    /* NULL counter is a pass-through. */
    assert(talkman_gain_stats_watchdog(NULL, 0, &gain, &isp) == 0);
    puts("PASS gain_stats watchdog");
    return 0;
}
