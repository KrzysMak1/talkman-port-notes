#include <assert.h>
#include "gain_stats.h"

int main(void)
{
    struct talkman_gain_stats_history history = {0};
    struct talkman_gain_snapshot sensor = {.version=1, .analog_q8=2048,
        .digital_q8=514, .requested_q8=16384};
    struct talkman_isp_program_snapshot isp = {.generation=1, .last_submit_us=1,
        .requested_bits=0x407f0000u, .effective_bits=0x407f0000u,
        .residual_bits=0x3f800000u}; /* 1020 / 256 */
    assert(talkman_gain_stats_update_domain(&history, 1, &sensor, &isp, 1) == 0);
    assert(talkman_gain_stats_update_domain(&history, 2, &sensor, &isp, 1) == 0);
    assert(talkman_gain_stats_update_domain(&history, 3, &sensor, &isp, 1) == 2047);
    sensor.digital_q8 = 513;
    assert(talkman_gain_stats_update_domain(&history, 4, &sensor, &isp, 1) == 0);
    sensor.digital_q8 = 640;
    isp.requested_bits = isp.effective_bits = 0x3f800000u;
    unsigned pending = 0;
    for (unsigned i = 0; i < 10; ++i)
        assert(talkman_gain_stats_watchdog_domain(&pending, 0, &sensor, &isp, 1) == 0);
    assert(talkman_gain_stats_watchdog_domain(&pending, 0, &sensor, &isp, 1) == 640);
    assert(pending == 0);
    pending = 10;
    isp.residual_bits = 0x3f900000u;
    assert(talkman_gain_stats_watchdog_domain(&pending, 0, &sensor, &isp, 1) == 0);
    assert(pending == 0);
    assert(talkman_gain_stats_update(&history, 5, &sensor, &isp) == 0);
    return 0;
}
