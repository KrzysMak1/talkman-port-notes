#include <assert.h>
#include <stdio.h>
#include "lsc_live_pair.h"

int main(void)
{
    assert(talkman_lsc_pair_gain(2048, 256) == 2048);
    assert(talkman_lsc_pair_gain(511, 257) == 512);
    assert(!talkman_lsc_pair_gain(255, 256));
    assert(!talkman_lsc_pair_gain(256, 65536));
    assert(!talkman_lsc_pair_gain(2048, 65535));
    assert(talkman_lsc_pair_fresh(1, 2048, 1000000, 1250000));
    assert(!talkman_lsc_pair_fresh(1, 2048, 1000000, 1250001));
    assert(!talkman_lsc_pair_fresh(1, 0, 1000000, 1000000));
    assert(!talkman_lsc_pair_fresh(1, 2048, 1000000, 999999));
    assert(!talkman_lsc_pair_fresh(0, 2048, 1000000, 1000000));
    puts("PASS LSC paired gain: Q8 product, bounds, opt-in and 250 ms expiry");
}
