#include <assert.h>
#include "windows_tone_index.h"

int main(void)
{
    const struct tone_aec aec = {.frame = 100, .index = 374, .settled = 1, .gain = 4};
    const uint32_t session = 0x30000;
    const uint64_t now = 1000000;
    struct windows_tone_sample s = {
        .epoch = 7, .time_us = now - 10000, .session = session,
        .profile = 0, .aec_frame = 100, .source_frame = 97,
        .index = 119, .gain_q8 = 513, .count = 27, .settled = 0,
    };
    struct windows_tone_sample bad = s;
    assert(tone_index_valid(&s, 0, session, &aec, now));
    assert(!tone_index_valid(&s, 1, session, &aec, now));
    assert(!tone_index_valid(&s, 0, session + 0x10000, &aec, now));
    assert(!tone_index_valid(&s, 0, session, &aec, now + 250000));
    assert(!tone_index_valid(&s, 0, session, &aec, now - 20000));
    bad.aec_frame--;
    assert(!tone_index_valid(&bad, 0, session, &aec, now));
    bad = s;
    bad.source_frame = 101;
    assert(!tone_index_valid(&bad, 0, session, &aec, now));
    bad = s;
    bad.index = -1;
    assert(!tone_index_valid(&bad, 0, session, &aec, now));
    bad = s;
    bad.epoch = 0;
    assert(!tone_index_valid(&bad, 0, session, &aec, now));
    bad = s;
    bad.gain_q8 = 0;
    assert(!tone_index_valid(&bad, 0, session, &aec, now));
    bad = s;
    bad.settled = 2;
    assert(!tone_index_valid(&bad, 0, session, &aec, now));
    return 0;
}
