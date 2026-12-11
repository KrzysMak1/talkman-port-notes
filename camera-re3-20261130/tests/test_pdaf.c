#include "af_pdaf.h"

#include <assert.h>
#include <stdio.h>
#include <string.h>

int main(int argc, char **argv)
{
    uint8_t packed[AF_PD_PACKED_BYTES], compact[AF_PD_COMPACT_BYTES];
    uint8_t info[AF_PD_INFO_BYTES] = {0x54, 3, 0, 0, 0, 0, 2};
    uint8_t calibration[AF_PD_CLARK_CAL_BYTES] = {0};
    uint16_t slopes[AF_PD_CLARK_SLOPES];
    struct af_pd_grid grid;
    if (argc == 2 && strcmp(argv[1], "--compact") == 0) {
        if (fread(packed, 1, sizeof(packed), stdin) != sizeof(packed) ||
            fgetc(stdin) != EOF || af_pd_compact(compact, packed, sizeof(packed)))
            return 1;
        return fwrite(compact, 1, sizeof(compact), stdout) != sizeof(compact);
    }
    if (argc == 2 && strcmp(argv[1], "--slopes") == 0) {
        uint8_t nvm[1932];
        if (fread(nvm, 1, sizeof(nvm), stdin) != sizeof(nvm) ||
            fgetc(stdin) != EOF || af_pd_eaca_slopes(slopes, nvm, sizeof(nvm)))
            return 1;
        for (unsigned index = 0; index < AF_PD_CLARK_SLOPES; ++index)
            printf("%u\n", slopes[index]);
        return 0;
    }
    if (argc == 2 && strcmp(argv[1], "--windows-payload") == 0) {
        uint8_t nvm[1932];
        struct af_pd_vectors out;
        if (fread(nvm, 1, sizeof(nvm), stdin) != sizeof(nvm) ||
            fread(compact, 1, sizeof(compact), stdin) != sizeof(compact) ||
            fgetc(stdin) != EOF || af_pd_eaca_slopes(slopes, nvm, sizeof(nvm)) ||
            af_pd_decode(&grid, compact, sizeof(compact)))
            return 1;
        af_pd_windows_vectors(&out, &grid, slopes);
        return fwrite(&out, sizeof(out), 1, stdout) != 1;
    }
    if (argc == 2 && strcmp(argv[1], "--defocus") == 0) {
        int phase, x, y;
        for (unsigned i = 0; i < AF_PD_CLARK_SLOPES; ++i) {
            unsigned value;
            if (scanf("%u", &value) != 1 || value > UINT16_MAX)
                return 1;
            slopes[i] = (uint16_t)value;
        }
        while (scanf("%d %d %d", &phase, &x, &y) == 3)
            printf("%d\n", af_pd_clark_defocus(slopes, phase, x, y));
        return feof(stdin) ? 0 : 1;
    }
    assert(argc == 1);
    for (size_t i = 0; i < sizeof(packed); ++i)
        packed[i] = (uint8_t)(i * 131 + 41);
    assert(af_pd_compact(compact, packed, sizeof(packed)) == 0);
    assert(af_pd_compact(compact, packed, sizeof(packed) - 1) != 0);
    assert(compact[4] == packed[5] && compact[771] == packed[963]);
    assert(af_pd_info_payload(info, sizeof(info)) == NULL);
    info[0x4c] = 4;
    info[0x4d] = 3;
    assert(af_pd_info_payload(info, sizeof(info) - 1) == NULL);
    assert(af_pd_info_payload(info, sizeof(info)) == info + 0x50);
    info[4] = 1;
    assert(af_pd_info_payload(info, sizeof(info)) == NULL);
    for (unsigned phase = 0; phase < 1024; ++phase) {
        compact[4] = 173;
        compact[5] = (uint8_t)(phase >> 2);
        compact[6] = (uint8_t)((phase << 6) | 43);
        compact[7] = 51;
        assert(af_pd_decode(&grid, compact, sizeof(compact)) == 0);
        assert(grid.cells[0].phase == (int)phase - (phase >= 512 ? 1024 : 0));
        assert(grid.cells[0].confidence == 173 && grid.cells[0].opaque == 51);
    }
    assert(af_pd_decode(&grid, compact, sizeof(compact) - 1) != 0);
    assert(af_pd_clark_slopes(slopes, calibration, sizeof(calibration)) != 0);
    memset(calibration, 0xff, sizeof(calibration));
    assert(af_pd_clark_slopes(slopes, calibration, sizeof(calibration)) != 0);
    calibration[94] = 0x34;
    calibration[95] = 0x12;
    assert(af_pd_clark_slopes(slopes, calibration, sizeof(calibration)) == 0);
    assert(slopes[0] == 0xffff && slopes[47] == 0x1234);
    assert(af_pd_clark_slopes(slopes, calibration, sizeof(calibration) - 1) != 0);
    uint8_t nvm[0xb8 + 8 + AF_PD_CLARK_CAL_BYTES] = {0};
    nvm[0x80] = 1;
    nvm[0xb6] = 0xb8;
    nvm[0xb8] = 8;
    nvm[0xba] = 1;
    nvm[0xbc] = AF_PD_CLARK_CAL_BYTES;
    for (unsigned i = 0; i < AF_PD_CLARK_SLOPES; ++i) {
        nvm[0xc0 + 2*i] = 0x12;
        nvm[0xc1 + 2*i] = (uint8_t)i;
    }
    assert(af_pd_eaca_slopes(slopes, nvm, sizeof(nvm)) == 0);
    assert(slopes[0] == 0x1200 && slopes[47] == 0x122f);
    assert(af_pd_eaca_slopes(slopes, nvm, sizeof(nvm) - 1) != 0);
    nvm[0xb8] = 7;
    assert(af_pd_eaca_slopes(slopes, nvm, sizeof(nvm)) != 0);
    memset(&grid, 0, sizeof(grid));
    for (unsigned i = 0; i < AF_PD_CLARK_SLOPES; ++i)
        slopes[i] = 9000;
    grid.cells[0] = (struct af_pd_cell){1, 255, 0};
    grid.cells[1] = (struct af_pd_cell){-1, 229, 0};
    grid.cells[2] = (struct af_pd_cell){-512, 255, 0};
    grid.cells[16 * 11] = (struct af_pd_cell){1, 255, 0};
    struct af_pd_vectors vectors;
    af_pd_windows_vectors(&vectors, &grid, slopes);
    assert(vectors.defocus[0] == 1 && vectors.defocus[12] == -2);
    assert(vectors.defocus[24] == 0 && vectors.confidence[24] == 255);
    assert(af_pd_limit_vectors(&vectors, &grid, 901) == 1);
    assert(vectors.confidence[11] == 0 && vectors.confidence[24] == 0);
    assert(af_pd_limit_vectors(&vectors, &grid, 621) == 0);
    puts("PDAF decoder: 1024 phases, packet limits, Clark calibration");
}
