#include "windows_ltm_algo.h"
#include "windows_ltm_luts.h"

float strength(float gain, int index, int previous_index, unsigned frames,
               int settled, float previous, unsigned gts)
{
    return windows_ltm_strength(gain, index, previous_index, frames, settled, previous, gts);
}

void luts(float gain, uint32_t out[192])
{
    windows_ltm_pack(out, windows_ltm_mc, gain);
    for (unsigned i = 0; i < 64; ++i)
        out[64 + i] = windows_ltm_sc[i];
    windows_ltm_pack(out + 128, windows_ltm_ss, gain);
}
