#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "aec_protocol.h"
#include "../windows_gamma/isp_program_snapshot.h"

#if __has_include("gain_stats.h")
#include "gain_stats.h"
#else
struct talkman_gain_stats_history { unsigned unused; };
static uint32_t talkman_gain_stats_update(struct talkman_gain_stats_history *history,
    uint32_t frame, const struct talkman_gain_snapshot *gain,
    const struct talkman_isp_program_snapshot *isp)
{
    (void)history; (void)frame; (void)isp;
    return gain->digital_q8;
}
#endif

static uint32_t bits(float v)
{
    uint32_t bits;
    memcpy(&bits, &v, sizeof(bits));
    return bits;
}

int main(int argc, char **argv)
{
    struct talkman_gain_stats_history history = {0};
    struct talkman_gain_snapshot gain = {.version=1, .analog_q8=2048, .digital_q8=256};
    struct talkman_isp_program_snapshot isp = {.generation=1, .last_submit_us=1000,
                                               .residual_bits=bits(1.f)};
    if (argc == 3) {
        gain.analog_q8 = strtoul(argv[1], NULL, 10);
        const uint32_t digital = strtoul(argv[2], NULL, 10);
        gain.requested_q8 = ((uint64_t)gain.analog_q8 * digital + 128) >> 8;
        isp.requested_bits = isp.effective_bits = bits(digital / 256.f);
        assert(talkman_gain_stats_update(&history, 1, &gain, &isp) == 0);
        assert(talkman_gain_stats_update(&history, 2, &gain, &isp) == 0);
        printf("%u\n", talkman_gain_stats_update(&history, 3, &gain, &isp));
        return 0;
    }
    assert(argc == 1);
    const unsigned totals[] = {8, 32, 64, 8};
    const uint32_t expected[] = {256, 1024, 2048, 256};
    for (unsigned i = 0; i < 4; ++i) {
        gain.requested_q8 = totals[i] * 256;
        isp.effective_bits = isp.requested_bits = bits(totals[i] / 8.f);
        isp.last_submit_us += 1000;
        uint32_t frame = 100 + 8*i;
        uint32_t dg = talkman_gain_stats_update(&history, frame, &gain, &isp);
        assert(dg == 0);
        assert(talkman_gain_stats_update(&history, frame+1, &gain, &isp) == 0);
        dg = talkman_gain_stats_update(&history, frame+2, &gain, &isp);
        assert(dg == expected[i]);
        printf("%u %u %u\n", frame+2, totals[i], dg);
        assert(talkman_gain_stats_update(&history, frame+3, &gain, &isp) == expected[i]);
    }

    assert(talkman_gain_stats_update(&history, 130, &gain, &isp) == 0); /* gap */
    ++isp.generation;
    assert(talkman_gain_stats_update(&history, 131, &gain, &isp) == 0);
    assert(talkman_gain_stats_update(&history, 132, &gain, &isp) == 0);
    assert(talkman_gain_stats_update(&history, 133, &gain, &isp) == 256);
    isp.residual_bits = bits(1.25f);
    assert(talkman_gain_stats_update(&history, 134, &gain, &isp) == 0);
    isp.residual_bits = bits(1.f);
    assert(talkman_gain_stats_update(&history, 135, &gain, &isp) == 0);
    assert(talkman_gain_stats_update(&history, 136, &gain, &isp) == 0);
    assert(talkman_gain_stats_update(&history, 137, &gain, &isp) == 256);
    gain.requested_q8 = 8192; /* exact I2C byte match cannot disambiguate ISP-only step */
    assert(talkman_gain_stats_update(&history, 138, &gain, &isp) == 0);
    gain.digital_q8 = 1024; /* a legacy calculator result */
    isp.requested_bits = isp.effective_bits = bits(4.f);
    assert(talkman_gain_stats_update(&history, 141, &gain, &isp) == 0);
    assert(talkman_gain_stats_update(&history, 142, &gain, NULL) == 0);
    isp.requested_bits = isp.effective_bits = bits(1.333333f);
    gain.requested_q8 = 2048;
    gain.analog_q8 = 1536;
    gain.digital_q8 = 256;
    assert(talkman_gain_stats_update(&history, 143, &gain, &isp) == 0);
    assert(talkman_gain_stats_update(&history, 144, &gain, &isp) == 0);
    assert(talkman_gain_stats_update(&history, 145, &gain, &isp) == 341);

    /* A delayed Demux observation may still agree with an old sensor
     * program. Reject the disagreement once the next request is visible. */
    gain.analog_q8 = gain.requested_q8 = 2048;
    isp.requested_bits = isp.effective_bits = bits(1.f);
    for (uint32_t frame = 146; frame < 149; ++frame)
        assert(talkman_gain_stats_update(&history, frame, &gain, &isp) ==
               (frame == 148 ? 256u : 0u));
    gain.requested_q8 = 8192;
    assert(talkman_gain_stats_update(&history, 149, &gain, &isp) == 0);
    isp.requested_bits = bits(4.f);
    assert(talkman_gain_stats_update(&history, 150, &gain, &isp) == 0);
    isp.effective_bits = bits(4.f);
    ++isp.last_submit_us;
    assert(talkman_gain_stats_update(&history, 151, &gain, &isp) == 0);
    assert(talkman_gain_stats_update(&history, 152, &gain, &isp) == 0);
    assert(talkman_gain_stats_update(&history, 153, &gain, &isp) == 1024);
    return 0;
}
