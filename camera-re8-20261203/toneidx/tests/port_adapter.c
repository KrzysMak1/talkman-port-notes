#include "windows_base_gamma.h"
#include "windows_ltm_algo.h"
#include "windows_ltm_luts.h"
#include "windows_tone_index.h"

int gamma_from_sample(const struct windows_tone_sample *sample, uint32_t frame,
                      uint64_t now, uint16_t *out)
{
    struct tone_aec aec = {.frame = frame};
    if (!tone_index_valid(sample, sample->profile, 0x30000, &aec, now))
        return 0;
    windows_base_gamma_select(sample->profile, sample->index, out);
    return 1;
}

float ltm_from_sample(const struct windows_tone_sample *sample, int last_index,
                      float last_strength, unsigned gts, uint32_t *out)
{
    float strength = windows_ltm_strength(sample->gain_q8 / 256.f, sample->index,
        last_index, sample->count, sample->settled, last_strength, gts);
    windows_ltm_pack(out, windows_ltm_mc, strength);
    memcpy(out + 64, windows_ltm_sc, sizeof(windows_ltm_sc));
    windows_ltm_pack(out + 128, windows_ltm_ss, strength);
    return strength;
}
