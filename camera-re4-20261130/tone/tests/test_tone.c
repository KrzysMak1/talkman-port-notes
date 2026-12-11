#include <assert.h>
#include <math.h>
#include <stdio.h>
#include "tone_aec.h"
#include "windows_ltm_algo.h"
#include "windows_saturation.h"

int main(void)
{
    unsigned char payload[0xa4] = {0};
    struct tone_aec aec;
    assert(!tone_aec_decode(payload, &aec));
    uint32_t frame = 28, index = 137, settled = 1;
    float gain = 2.f;
    memcpy(payload, &settled, 4);
    memcpy(payload + 4, &gain, 4);
    memcpy(payload + 0x34, &index, 4);
    memcpy(payload + 0xa0, &frame, 4);
    assert(tone_aec_decode(payload, &aec));
    assert(aec.frame == 28 && aec.index == 137 && aec.settled == 1);
    payload[0x60] = 1;
    assert(!tone_aec_decode(payload, &aec));
    assert(tone_gain_matches(512, 256, gain));
    assert(!tone_gain_matches(512, 512, gain));
    assert(windows_ltm_strength(461.f / 256.f, 20, 0, 1, 1, 0, 256) == 1);
    assert(windows_ltm_strength(461.f / 256.f, 120, 100, 19, 0, 1, 256) == 0);
    assert(windows_ltm_strength(461.f / 256.f, 120, 100, 20, 0, 1, 256) == .9f);
    assert(windows_ltm_strength(461.f / 256.f, 120, 100, 20, 1, 1, 256) == 0);
    assert(windows_ltm_strength(461.f / 256.f, 20, 0, 1, 1, 0, 320) == 1.25f);
    assert(windows_sat_gain(0, 8192) == 1);
    assert(windows_sat_gain(0, 16384) == 108.f / 128);
    assert(windows_sat_gain(1, 4096) == 108.f / 128);
    float identity[] = {1,0,0,0,1,0,0,0,1};
    windows_sat_matrix(identity, .8f);
    for (unsigned row = 0; row < 3; ++row)
        assert(fabsf(identity[3*row] + identity[3*row + 1] + identity[3*row + 2] - 1) < 1e-6f);
    for (unsigned col = 0; col < 3; ++col) {
        const float y[] = {.299f, .587f, .114f};
        assert(fabsf(y[0]*identity[col] + y[1]*identity[3+col] + y[2]*identity[6+col] - y[col]) < 1e-6f);
    }
    puts("PASS AEC ABI fixture, gain gate, LTM boundaries, saturation matrix");
}
