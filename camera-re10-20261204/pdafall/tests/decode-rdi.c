/* Diagnostic only. Apply RE3's decoder to a selected candidate envelope. */
#include "af_pdaf.h"

#include <stdio.h>

int main(void)
{
    uint8_t input[AF_PD_PACKED_BYTES + 1], compact[AF_PD_COMPACT_BYTES];
    size_t count = fread(input, 1, sizeof(input), stdin);
    const uint8_t *payload = input;
    if (count == AF_PD_PACKED_BYTES) {
        if (af_pd_compact(compact, input, count))
            return 1;
        payload = compact;
    } else if (count != AF_PD_COMPACT_BYTES) {
        return 2;
    }

    struct af_pd_grid grid;
    if (af_pd_decode(&grid, payload, AF_PD_COMPACT_BYTES))
        return 3;

    uint32_t hash = 2166136261u;
    unsigned high = 0, invalid = 0, changed = 0;
    for (unsigned i = 0; i < AF_PD_COMPACT_BYTES; ++i)
        hash = (hash ^ payload[i]) * 16777619u;
    for (unsigned i = 0; i < AF_PD_CELLS; ++i) {
        const struct af_pd_cell *cell = &grid.cells[i];
        high += cell->confidence >= AF_PD_NIPS_MIN_CONFIDENCE && cell->phase != -512;
        invalid += cell->phase == -512;
        changed += cell->phase != grid.cells[0].phase ||
            cell->confidence != grid.cells[0].confidence;
    }
    printf("hash=%08x header=%02x/%02x/%02x/%02x high=%u invalid=%u varied=%u",
           hash, grid.header[0], grid.header[1], grid.header[2], grid.header[3],
           high, invalid, changed);
    for (unsigned row = 0; row < AF_PD_ROWS; ++row) {
        printf("\n%02u", row);
        for (unsigned col = 0; col < AF_PD_COLUMNS; ++col) {
            const struct af_pd_cell *cell = &grid.cells[row * AF_PD_COLUMNS + col];
            printf(" %d/%u", cell->phase, cell->confidence);
        }
    }
    puts("");
    return 0;
}
