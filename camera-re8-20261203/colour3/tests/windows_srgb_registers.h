#ifndef TALKMAN_WINDOWS_SRGB_REGISTERS_H
#define TALKMAN_WINDOWS_SRGB_REGISTERS_H
#include <stdint.h>

/* Model of WinCore 46e674 -> 52306c -> 5234fc and WinISP 419ce4.
 * Matrix is the original Q14 SRGBMatrix in Windows storage order.
 * The caller resolves the product of the original global gain inputs. */
static inline void talkman_srgb_ccm_registers(const int32_t matrix[9],
                                              const int32_t offsets[3],
                                              float global_gain,
                                              uint32_t registers[13])
{
    static const unsigned permutation[] = {4, 5, 3, 7, 8, 6, 1, 2, 0};
    static const unsigned offset_order[] = {1, 2, 0};
    float peak = 0;
    for (unsigned i = 0; i < 9; ++i) {
        float magnitude = (float)matrix[i] / 16384.0f;
        if (magnitude < 0)
            magnitude = -magnitude;
        if (magnitude > peak)
            peak = magnitude;
    }
    unsigned q = 2 - ((double)peak > 3.99) - ((double)peak > 7.99);
    float factor = 1;
    if (peak > 15.99f)
        factor = 15.99f / peak;
    if (global_gain > 2.6f)
        global_gain = 2.6f;

    for (unsigned i = 0; i < 9; ++i) {
        float value = ((float)matrix[permutation[i]] / 16384.0f) * factor;
        value *= global_gain;
        double scaled = (double)value * (1u << (q+7));
        int32_t coefficient = (int32_t)(scaled + (scaled < 0 ? -0.5 : 0.5));
        registers[i] = (uint32_t)coefficient & 0xfff;
    }
    for (unsigned i = 0; i < 3; ++i)
        registers[9+i] = (0u - (uint32_t)offsets[offset_order[i]]) & 0x7ff;
    registers[12] = q;
}
/* Clark WB40's two gain registers. Offsets in Windows's WB packet
 * have no field in this two-word Clark command. This fixture represents
 * the archived zero-offset WB path, using its nonnegative Q8 gains. */
static inline void talkman_srgb_wb_gain_registers(const uint32_t gains_q8[3],
                                                  uint32_t registers[2])
{
    uint32_t red = ((gains_q8[0] + 1) / 2) & 0xfff;
    uint32_t green = ((gains_q8[1] + 1) / 2) & 0xfff;
    uint32_t blue = ((gains_q8[2] + 1) / 2) & 0xfff;
    registers[0] = green | (blue << 16);
    registers[1] = red;
}
#endif
