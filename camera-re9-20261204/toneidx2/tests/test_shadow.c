#include <assert.h>
#include <stdio.h>
#include "tone_shadow.h"

int main(void)
{
    const struct tone_row rows[] = {{256, 1}, {256, 2}, {512, 1}, {256, 4}};
    struct tone_row_match a = tone_match_row(rows, 4, 512, 1);
    assert(a.index == 2 && a.exact_pairs == 1 && a.product_ties == 2 && a.error == 0);
    a = tone_match_row(rows, 4, 384, 1);
    assert(a.index == 0 && a.exact_pairs == 0 && a.product_ties == 3 && a.error == 128);
    a = tone_match_row(rows, 4, 8192, 100000);
    assert(a.index == 3 && a.error == UINT64_C(819198976));
    assert(tone_combined_gain(2048, 4096) == 32768);
    assert(tone_combined_gain(383, 513) == 767);

    struct tone_shadow s = {0};
    struct talkman_aec_request q = {.epoch = 1, .generation = 3, .session = 0x10000};
    for (unsigned f = 100; f < 114; ++f) {
        q.statistics.frame = f;
        tone_shadow_begin(&s, &q);
        unsigned base = 999;
        const uint32_t stamp = tone_shadow_lookup(&s, f, &base);
        if (f < 103)
            assert(stamp == 0 && base == 999);
        else
            assert(stamp == f - 3 && base == f - 3);
        tone_put(&s, TONE_HISTORY_HEAD, (f - 99) % 10 | (((f - 99) < 10 ? f - 99 : 10) << 16));
        const unsigned slot = (f - 100) % 10;
        tone_put(&s, TONE_HISTORY_START + 16 * slot, f);
        tone_put(&s, TONE_HISTORY_START + 16 * slot + 4, f);
    }
    q.statistics.frame = 117;
    tone_shadow_begin(&s, &q);
    unsigned base = 999;
    assert(tone_get(&s, TONE_HISTORY_HEAD) == 0 && tone_shadow_lookup(&s, 117, &base) == 0);
    q.statistics.frame = 118;
    tone_put(&s, TONE_HISTORY_HEAD, 0x00010001);
    ++q.generation;
    tone_shadow_begin(&s, &q);
    assert(tone_get(&s, TONE_HISTORY_HEAD) == 0);
    q.statistics.frame = UINT32_MAX;
    tone_shadow_begin(&s, &q);
    q.statistics.frame = 1;
    tone_shadow_begin(&s, &q);
    assert(tone_shadow_lookup(&s, 1, &base) == 0);
    puts("PASS row ambiguity, gain quantization, history wrap, gap and generation");
}
