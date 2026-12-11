#include "windows_srgb_registers.h"

void ccm(const int32_t matrix[9], const int32_t offsets[3],
         float global_gain, uint32_t registers[13])
{
    talkman_srgb_ccm_registers(matrix, offsets, global_gain, registers);
}

void wb_gain(const uint32_t gains_q8[3], uint32_t registers[2])
{
    talkman_srgb_wb_gain_registers(gains_q8, registers);
}
