#include <assert.h>
#include <stdio.h>
#include "front_still.h"

int main(void)
{
    struct talkman_front_still sample = {TALKMAN_FRONT_STILL_MAGIC, 1, 21, 133000,
        125000, 320, 202, -6, 1000000, 1100000};
    assert(talkman_front_still_valid(&sample, 133000, 900000, 1350000, -6));
    assert(!talkman_front_still_valid(&sample, 133000, 900000, 1350001, -6));
    assert(!talkman_front_still_valid(&sample, 133000, 1000001, 1100000, -6));
    assert(!talkman_front_still_valid(&sample, 133000, 900000, 1100000, 0));
    assert(!talkman_front_still_valid(&sample, 200000, 900000, 1100000, -6));
    sample.limit_us=200000;
    sample.exposure_us=200000;
    assert(talkman_front_still_valid(&sample, 200000, 900000, 1100000, -6));
    sample.exposure_us++;
    assert(!talkman_front_still_valid(&sample, 200000, 900000, 1100000, -6));
    puts("PASS front still: 133/200 ms caps, active stream, EV and 250 ms sample deadline");
}
