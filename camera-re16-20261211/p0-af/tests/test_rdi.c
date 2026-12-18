#include "af_pdaf.h"

#include <assert.h>
#include <stdio.h>
#include <string.h>

static size_t read_bytes(const char *path, uint8_t *data, size_t capacity)
{
    FILE *file = fopen(path, "rb");
    assert(file);
    size_t size = fread(data, 1, capacity, file);
    assert(!ferror(file) && fgetc(file) == EOF);
    assert(fclose(file) == 0);
    return size;
}

static void check_cell(const uint8_t *raw, size_t bytes, unsigned index,
                       int confidence, int phase, unsigned layout,
                       int32_t defocus, int target, const uint16_t *slopes)
{
    assert(5 * (index + 2) <= bytes);
    struct af_pd_cell cell = af_pd_decode_cell(raw + 5 * (index + 1));
    assert(cell.confidence == confidence && cell.phase == phase && cell.opaque == 0x55);
    int column = index % AF_PD_COLUMNS;
    int row = index / AF_PD_COLUMNS;
    int32_t measured = af_pd_window_defocus(slopes, phase, column, row, layout);
    assert(measured == defocus);
    assert(901 - measured == target);
}

static int check_full_plane(const char *path)
{
    uint8_t plane[21376];
    uint8_t compact[AF_PD_COMPACT_BYTES];
    struct af_pd_grid grid;
    assert(read_bytes(path, plane, sizeof(plane)) == sizeof(plane));
    assert(af_pd_rdi_compact(compact, plane, sizeof(plane)));
    assert(af_pd_decode(&grid, compact, sizeof(compact)) == 0);
    unsigned confident = 0;
    for (unsigned i = 0; i < AF_PD_CELLS; ++i) {
        const struct af_pd_cell *cell = grid.cells + i;
        confident += cell->phase != -512 && cell->confidence >= AF_PD_NIPS_MIN_CONFIDENCE;
    }
    printf("PASS full capture: %s (%u of %u windows with confidence >= %u)\n",
           path, confident, AF_PD_CELLS, AF_PD_NIPS_MIN_CONFIDENCE);
    return 0;
}

int main(int argc, char **argv)
{
    if (argc == 3 && strcmp(argv[1], "--full") == 0)
        return check_full_plane(argv[2]);
    assert(argc == 7);
    uint8_t nvm[1932];
    uint16_t slopes[AF_PD_CLARK_SLOPES];
    assert(read_bytes(argv[1], nvm, sizeof(nvm)) == sizeof(nvm));
    assert(af_pd_eaca_slopes(slopes, nvm, sizeof(nvm)) == 0);
    assert(af_pd_rdi_layout(5344, 3744) == AF_PD_LAYOUT_FULL);
    assert(af_pd_rdi_layout(5344, 4016) == AF_PD_LAYOUT_FULL);
    assert(af_pd_rdi_layout(5344, 3008) == AF_PD_LAYOUT_WIDE);
    assert(af_pd_rdi_layout(1336, 752) == AF_PD_LAYOUT_LEGACY);

    for (int i = 2; i < argc; ++i) {
        uint8_t prefix[AF_PD_PACKED_BYTES], compact[AF_PD_COMPACT_BYTES];
        size_t bytes = read_bytes(argv[i], prefix, sizeof(prefix));
        size_t groups = bytes / 5;
        assert(groups == 96);
        assert(af_pd_rdi_groups_valid(prefix, groups));
        assert(!af_pd_rdi_compact(compact, prefix, bytes)); /* logcat cut */
        assert(!af_pd_rdi_groups_valid(prefix + 5, groups - 1)); /* wrong offset */
        if (i == 2) {
            check_cell(prefix, bytes, 15, 255, 79, AF_PD_LAYOUT_WIDE, 112, 789, slopes); /* P0: was 124/777 without the 504 px crop */
            check_cell(prefix, bytes, 42, 239, -292, AF_PD_LAYOUT_WIDE, -320, 1221, slopes); /* P0: was -318/1219 */
        } else if (i == 3) {
            check_cell(prefix, bytes, 15, 255, 140, AF_PD_LAYOUT_FULL, 221, 680, slopes);
            check_cell(prefix, bytes, 58, 255, -370, AF_PD_LAYOUT_FULL, -403, 1304, slopes);
        } else {
            struct af_pd_cell invalid = af_pd_decode_cell(prefix + 5);
            assert(invalid.confidence == 0 && invalid.phase == -512);
        }
        printf("PASS real RDI prefix: %s (%zu B)\n", argv[i], bytes);
    }
    puts("PASS EACA calibrated signed defocus and DAC targets");
    return 0;
}
