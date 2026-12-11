#include "windows_srgb_registers.h"

/* WinISP 424e54, packet[1]=1. Only the WB fields in CAC are covered. */
void cac_wb(const uint32_t gains[3], const int16_t offsets[3], uint32_t words[5])
{
    talkman_srgb_wb_gain_registers(gains, words);
    words[2] = 1;
    words[3] = ((uint16_t)offsets[1] & 0x1fff) |
               (((uint16_t)offsets[2] & 0x1fff) << 16);
    words[4] = (uint16_t)offsets[0] & 0x1fff;
}
